#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

rm -f -- main.bin winter-strike.pce main.bin.publish.lock \
    assets/route.bin \
    assets/messages.bin \
    assets/tile.chr \
    assets/sprite.chr \
    assets/glyph.chr \
    assets/winter.psg \
    assets/bowed-wave.bin
rm -rf -- .picogo-build-*
