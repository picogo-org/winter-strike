#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

rm -f -- main.bin winter-strike.nes main.bin.publish.lock \
    assets/route.bin \
    assets/messages.bin \
    assets/winter.chr \
    assets/palette.bin \
    assets/winter.apu
rm -rf -- .picogo-build-*
