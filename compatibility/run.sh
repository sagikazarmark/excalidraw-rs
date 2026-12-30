#!/usr/bin/env bash
set -euo pipefail

# Playwright v1.66.1-noble, matching playwright-core in package.json.
image=mcr.microsoft.com/playwright@sha256:6e51ecafc37cbc4a35e851b5610767561f89e7f0de7d2e91032b74a24f854199
profile=$1
suite=${2:-full}
mkdir -p compatibility/results
results=$(mktemp -d "$PWD/compatibility/results/$profile-XXXXXX")
echo "Evidence: $results"

mounts=()
case "$profile" in
    examples|charts)
        # Examples refuse to overwrite files. Never use the developer's output/.
        cargo build --locked --all-features --examples -p excaliplot -p plotters-excalidraw \
            --message-format=json-render-diagnostics |
            jq -r 'select(.reason == "compiler-artifact" and .target.kind == ["example"] and .executable) | .executable' |
            while IFS= read -r example; do
                (cd "$results" && "$example")
            done
        [[ $profile == examples ]] && exit 0
        mounts+=(-v "$results/output:/work/output:ro")
        ;;
    release|snapshot)
        # Static helpers run in the browser container without a Nix store.
        target="$(uname -m)-unknown-linux-musl"
        cargo build --locked -p excalidraw-document --all-features --examples \
            --target "$target" --config "target.$target.linker=\"rust-lld\""
        target_dir=$(cargo metadata --locked --no-deps --format-version 1 | jq -er .target_directory)
        mounts+=(-v "$target_dir/$target/debug/examples:/helpers:ro"
                 -v "$PWD/crates/excalidraw-document:/work/crates/excalidraw-document:ro")
        ;;
    *) echo "Unknown profile: $profile" >&2; exit 2 ;;
esac

# Keep npm installs and the source checkout separate from local development.
PODMAN_USERNS=keep-id docker run --rm -i --shm-size=1g \
    --user "$(id -u):$(id -g)" -e HOME=/tmp \
    -v "$PWD/compatibility:/source:ro" -v "$results:/results" \
    "${mounts[@]}" "$image" bash -s -- "$profile" "$suite" <<'BROWSER'
set -euo pipefail
mkdir -p /tmp/work/compatibility
cd /tmp/work/compatibility
cp -R /source/{*.mjs,*.jsx,index.html,package*.json,document} .
npm ci --no-fund --no-audit
CHROMIUM_PATH=$(node -p "require('playwright-core').chromium.executablePath()")
export CHROMIUM_PATH

if [[ $1 == charts ]]; then
    ln -s /work/output ../output
    case "$2" in
        full) ;;
        composition|library|callouts|links) export "${2^^}_ONLY=1" ;;
        *) echo "Unknown chart suite: $2" >&2; exit 2 ;;
    esac
    RESULTS_DIR=/results/browser node verify.mjs
    exit 0
fi

ln -s /work/crates ../crates
if [[ $1 == snapshot ]]; then
    export EXCALIDRAW_SOURCE=/tmp/excalidraw
    snapshot=afa3a653fc5d2b742adcbd5a6063187b056d2419
    git init -q "$EXCALIDRAW_SOURCE"
    (
        cd "$EXCALIDRAW_SOURCE"
        git fetch -q --depth=1 https://github.com/excalidraw/excalidraw.git \
            "$snapshot" refs/tags/v0.18.1:refs/tags/v0.18.1
        git checkout -q --detach "$snapshot"
        npm exec --yes --package=yarn@1.22.22 -- yarn install --frozen-lockfile --ignore-scripts
    )
    node document/audit.mjs
fi
DOCUMENT_EXAMPLES_DIR=/helpers DOCUMENT_RESULTS=/results DOCUMENT_EXTENDED=1 node document/run.mjs
BROWSER
