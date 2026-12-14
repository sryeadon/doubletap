#!/usr/bin/env bash

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

KITTY="$ROOT/kitty/kitty/launcher/kitty"
NVIM="$ROOT/neovim/build/bin/nvim"

if [[ ! -x "$KITTY" || ! -x "$NVIM" ]]; then
    echo "DoubleTap has not been built."
    echo "Run ./build.sh first."
    exit 1
fi

# Isolated Neovim environment
export XDG_CONFIG_HOME="$ROOT/.runtime/config"
export XDG_DATA_HOME="$ROOT/.runtime/data"
export XDG_STATE_HOME="$ROOT/.runtime/state"
export XDG_CACHE_HOME="$ROOT/.runtime/cache"

export NVIM_APPNAME=nvim
export VIMRUNTIME="$ROOT/neovim/runtime"

exec "$KITTY" \
    --config "$ROOT/config/kitty/kitty.conf" \
    "$NVIM" \
    --cmd "set runtimepath^=$ROOT/config/nvim" \
    -u "$ROOT/config/nvim/init.lua"
