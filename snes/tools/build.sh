#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

if ! command -v picogo >/dev/null 2>&1; then
    echo "error: picogo not found on PATH. Install picogo from https://picogo.org and add it to PATH." >&2
    exit 1
fi
picogo tidy
rm -f -- winter-strike.sfc
picogo midi2score --format snes-spc --tracks 1,5,2,3,4 --bars 32 \
    -o assets/winter-spc-data.bin assets/winter.mid
picogo yaml2level -o assets/route.bin assets/level.yaml
picogo packmsg -o assets/messages.bin assets/messages.yaml
picogo yaml2chr -o assets/background.chr assets/background.yaml
picogo yaml2chr -o assets/objects.chr assets/objects.yaml
picogo yaml2pal -o assets/palette.bin assets/palette.yaml
# Asset size contracts with asm/go (exact generated sizes; fail loud on drift).
check_size() {
    size=$(wc -c < "$1" | tr -d ' ')
    [ "$size" = "$2" ] || { echo "error: $1 is $size bytes, expected $2 (asset size contract with asm/go)" >&2; exit 1; }
}
check_size assets/palette.bin 64
check_size assets/messages.bin 416
check_size assets/route.bin 2832
check_size assets/background.chr 3072
check_size assets/objects.chr 2048
picogo packer snes -t "WINTER STRIKE" -d 1 -o winter-strike.sfc main.go
