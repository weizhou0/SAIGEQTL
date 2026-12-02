#!/usr/bin/env bash
# Build from a clean staging directory: R CMD build copies before excluding
# files, so invoking it directly in a Pixi checkout copies the whole environment.
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
mkdir "$stage/SAIGEQTL"
tar -C "$root" --exclude='./.git' --exclude='./.pixi' \
    --exclude='./binaries' --exclude='./test_output' \
    --exclude='./src/*.o' --exclude='./src/*.so' \
    --exclude='./SAIGEQTL_*.tar.gz' --exclude='./SAIGEQTL_*.tgz' \
    -cf - . | tar -C "$stage/SAIGEQTL" -xf -
R CMD build --no-build-vignettes "$stage/SAIGEQTL"
