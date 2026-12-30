#!/usr/bin/env bash
set -euo pipefail

asset=crates/plotters-excalidraw/assets/Excalifont-Regular.ttf
release=a2ec2889babf7d2295469c6d90ebe77fae57df84
shard=Excalifont-Regular-a88b72a24fb54c9f94e3b5fdaa7481c9.woff2
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

curl -fsSL "https://raw.githubusercontent.com/excalidraw/excalidraw/$release/packages/excalidraw/fonts/Excalifont/$shard" \
    -o "$tmp/font.woff2"
PODMAN_USERNS=keep-id docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp \
    -v "$tmp:/work" -w /work \
    docker.io/library/python:3.13.18-slim-trixie@sha256:8ecf205d1da0963036b80808e1d91b2a92c6eb305ecf9e663b5b4934e33d0f1f \
    sh -ec 'pip install -q --target=/tmp/tools fonttools==4.69.1 brotli==1.2.1
            PYTHONPATH=/tmp/tools python -m fontTools.ttLib.woff2 decompress font.woff2 -o font.ttf'

case "$1" in
    check) cmp "$asset" "$tmp/font.ttf" ;;
    generate) cp "$tmp/font.ttf" "$asset" ;;
    *) exit 2 ;;
esac
