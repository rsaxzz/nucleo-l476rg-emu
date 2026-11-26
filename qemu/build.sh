#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Baut qemu-system-arm mit der Maschine nucleo-l476rg.
#   qemu/build.sh [PREFIX]   (Standard-PREFIX: <repo>/build/qemu-install)
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
repo="$(dirname "$here")"
ver="$(cat "$here/VERSION")"
src="$repo/third_party/qemu-$ver"
bld="$repo/build/qemu"
prefix="${1:-$repo/build/qemu-install}"

mkdir -p "$repo/third_party"
if [[ ! -d "$src" ]]; then
    tarball="$repo/third_party/qemu-$ver.tar.xz"
    [[ -f "$tarball" ]] || curl -fL --progress-bar -o "$tarball" "https://download.qemu.org/qemu-$ver.tar.xz"
    tar -C "$repo/third_party" -xf "$tarball"
    for p in "$here"/patches/*.patch; do
        [[ -e "$p" ]] || continue
        echo "Patch: $(basename "$p")"
        patch -d "$src" -p1 --forward --quiet < "$p"
    done
fi

mkdir -p "$bld"
cd "$bld"
if [[ ! -f build.ninja ]]; then
    "$src/configure" --prefix="$prefix" --target-list=arm-softmmu \
        --disable-docs --disable-werror --disable-user --disable-tools \
        --disable-gtk --disable-sdl --disable-vnc --disable-opengl \
        --disable-spice --disable-curses --disable-slirp --disable-guest-agent
fi
make -j"$(nproc)"
make install >/dev/null
echo "Fertig: $prefix/bin/qemu-system-arm"
