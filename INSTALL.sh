#!/bin/bash

#
# mplayer3 installer launcher
# Creates the symlinks install_mplayer3.bin expects, then execs with elevated privs
#

set -euo pipefail

# Re-exec under sudo if not already root
if [[ $EUID -ne 0 ]]; then
    exec sudo -E "$0" "$@"
fi

# Dir containing this script (where bin/, utils/, mplayer3, install_helper reside)
#HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HERE="$(cd "$(dirname "$0")" && pwd)"
DIST="$HERE/install_mplayer3.dist"
BIN="$DIST/install_mplayer3.bin"

if [[ ! -x "$BIN" ]]; then
    echo "ERROR: $BIN not found or not executable." >&2
    echo "Run this script from the directory containing install_mplayer3.dist/." >&2
    exit 1
fi

# Symlink all siblings the compiled installer resolves via __file__'s parent
for name in bin utils install_helper mplayer3; do
    src="$HERE/$name"
    dst="$DIST/$name"
    if [[ ! -e "$src" ]]; then
        echo "ERROR: required sibling '$name' not found in $HERE" >&2
        exit 1
    fi
    if [[ -L "$dst" || -e "$dst" ]]; then
        rm -f "$dst"
    fi
    ln -s "$src" "$dst"
done

# Hand off to the real installer
exec "$BIN" "$@"
