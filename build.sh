#!/usr/bin/env bash

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cd "$ROOT"

echo "Initialising DoubleTap submodules..."
git submodule update --init --recursive

echo "Building Kitty..."
(
    cd "$ROOT/kitty"
    ./dev.sh build
)

echo "Building Neovim..."
(
    cd "$ROOT/neovim"

    make deps

    cmake -S . -B build \
        -DCMAKE_BUILD_TYPE=Release

    cmake --build build --parallel
)

echo
echo "DoubleTap build complete."
