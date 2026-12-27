#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

if ! command -v picogo >/dev/null 2>&1; then
    echo "error: picogo not found on PATH. Install picogo from https://picogo.org and add it to PATH." >&2
    exit 1
fi
# main.go hard-codes asset layout (routeEnd, message stride, VRAM slots);
# fail here rather than packing a silently truncated/oversized asset.
assert_size() {
    actual=$(wc -c < "$1" | tr -d ' ')
    if [ "$actual" != "$2" ]; then
        echo "error: $1 is $actual bytes, expected $2" >&2
        exit 1
    fi
}
picogo tidy
picogo yaml2level -o assets/route.bin assets/level.yaml
picogo packmsg -o assets/messages.bin assets/messages.yaml
picogo yaml2chr -o assets/tile.chr assets/chr/ground.yaml
picogo yaml2chr -o assets/sprite.chr assets/chr/sprites.yaml
picogo yaml2chr -o assets/glyph.chr assets/chr/font.yaml
picogo midi2score --format pce-psg --tracks 1,5,2,3,4 --bars 32 \
    -o assets/winter.psg assets/winter.mid
assert_size assets/route.bin 2832
assert_size assets/messages.bin 416
assert_size assets/tile.chr 512
assert_size assets/sprite.chr 1536
assert_size assets/glyph.chr 512
assert_size assets/winter.psg 10195
rm -f -- winter-strike.pce
picogo packer pce -o winter-strike.pce main.go
