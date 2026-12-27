#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

rm -f -- main.bin main.bin.publish.lock winter-strike.po \
    assets/route.bin \
    assets/messages.bin \
    assets/winter.ay \
rm -rf -- .picogo-build-*
