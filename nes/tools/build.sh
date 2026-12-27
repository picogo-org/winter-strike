#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

if ! command -v picogo >/dev/null 2>&1; then
    echo "error: picogo not found on PATH. Install picogo from https://picogo.org and add it to PATH." >&2
    exit 1
fi
picogo tidy
picogo yaml2level -o assets/route.bin assets/level.yaml
picogo packmsg -o assets/messages.bin assets/messages.yaml
picogo yaml2chr -o assets/winter.chr assets/winter.yaml
picogo yaml2pal -o assets/palette.bin assets/palette.yaml
picogo midi2score --format nes-apu --tracks 1,5,2 --bars 32 \
    -o assets/winter.apu assets/winter.mid
# boot.asm uploads exactly 32 palette bytes (CPX #32).
palette_size=$(wc -c < assets/palette.bin | tr -d ' ')
if [ "$palette_size" != "32" ]; then
    echo "error: assets/palette.bin is $palette_size bytes, expected 32 hardcoded in boot.asm" >&2
    exit 1
fi
# message.asm reads 13 screens x 32 bytes = 416 (lines 0-7 in messages, 8-12 at +256).
messages_size=$(wc -c < assets/messages.bin | tr -d ' ')
if [ "$messages_size" != "416" ]; then
    echo "error: assets/messages.bin is $messages_size bytes, expected 416 (13 screens x 32) hardcoded in message.asm" >&2
    exit 1
fi
rm -f winter-strike.nes
picogo packer nes --mirror horizontal --chr assets/winter.chr -o winter-strike.nes main.go
