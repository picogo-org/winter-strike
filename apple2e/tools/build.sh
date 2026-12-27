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
# message.asm assumes 13 lines x 32 columns = 416 bytes (lines 0-7 in
# first 256-byte span, 8-12 in second); fail loudly if packmsg differs.
size=$(wc -c < assets/messages.bin); set -- $size
if [ "$1" -ne 416 ]; then echo "error: assets/messages.bin is $1 bytes, want 416 (13*32)" >&2; exit 1; fi
picogo midi2score --format apple2e-mockingboard --tracks 1,5,2,3,4 --bars 32 \
    -o assets/winter.ay assets/winter.mid
# Remove any previous image before packing so a failed rebuild leaves no stale ROM.
rm -f winter-strike.po
picogo packer apple2 -o winter-strike.po main.go
