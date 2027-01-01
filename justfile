set shell := ["bash", "-euo", "pipefail", "-c"]

# List the recipes.
[private]
default:
    @just --list --unsorted

# Run all pull request checks.
ci: fmt check-workflows check clippy test doc build audit deny check-fonts compatibility

# Build the workspace.
build:
    cargo build --workspace --all-features --locked

# Check formatting.
fmt:
    cargo fmt --all --check

# Lint GitHub Actions workflows.
actionlint:
    actionlint

# Check all feature combinations, including the transport without a provider.
check:
    cargo hack check --workspace --feature-powerset --all-targets --locked

# Run Clippy.
clippy:
    cargo hack clippy --workspace --each-feature --all-targets --locked -- --deny warnings

# Run the default suite and the HTTP client, retry and embedded document tests.
test:
    cargo test --workspace --locked
    cargo test --workspace --all-features --locked

# Build the documentation.
[env("RUSTDOCFLAGS", "--deny warnings")]
doc:
    cargo hack doc --workspace --each-feature --no-deps --locked

# Audit Cargo.lock for security advisories.
audit:
    cargo audit

# Check dependency policies. The audit recipe covers advisories.
deny:
    cargo deny --workspace --locked check bans licenses sources

# Run all browser checks in the pinned Playwright image.
compatibility: charts document

# Generate fresh chart fixtures under compatibility/results.
examples:
    bash compatibility/run.sh examples

# Test native chart editing (full, composition, library, callouts or links).
charts suite="full":
    bash compatibility/run.sh charts {{quote(suite)}}

# Run both extended document profiles.
document: document-release document-snapshot

# Check documents against the released editor.
document-release:
    bash compatibility/run.sh release

# Audit the source declarations and check documents against the pinned snapshot.
document-snapshot:
    bash compatibility/run.sh snapshot

# Regenerate the Excalifont metrics asset.
fonts:
    bash compatibility/font.sh generate

# Verify the committed metrics asset byte-for-byte.
check-fonts:
    bash compatibility/font.sh check

# Compare the live Excalidraw Plus API with the reviewed snapshot.
api-drift:
    #!/usr/bin/env bash
    set -euo pipefail
    live=$(mktemp)
    trap 'rm -f "$live"' EXIT
    if ! curl -fsSL --max-time 60 https://api.excalidraw.com/docs/json -o "$live"; then
        echo "::warning::Could not fetch the live OpenAPI document; drift not checked"
        exit 0
    fi
    pinned=crates/excalidraw-api/tests/fixtures/openapi.json
    if ! cmp -s "$pinned" "$live"; then
        echo "The published OpenAPI document changed. Review the API, OPENAPI_SNAPSHOT and tests/openapi_snapshot.rs before re-pinning."
        sha256sum "$pinned" "$live"
        exit 1
    fi

# Validate GitHub Actions workflows.
check-workflows:
    just actionlint
