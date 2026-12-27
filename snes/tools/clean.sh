#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

rm -f -- winter-strike.sfc \
    assets/route.bin \
    assets/messages.bin \
    assets/background.chr \
    assets/objects.chr \
    assets/palette.bin \
    assets/winter-spc-data.bin
rm -rf -- .picogo-build-*
