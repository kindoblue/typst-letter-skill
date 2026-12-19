#!/bin/sh
# Makes dist/typst-letter.zip, the skill as claude.ai wants it for upload:
# the skill folder at the root of the archive.
set -e
cd "$(dirname "$0")/.."
mkdir -p dist && rm -f dist/typst-letter.zip
(cd skills && zip -qr ../dist/typst-letter.zip typst-letter -x '*/__pycache__/*' '*.DS_Store')
ls -lh dist/typst-letter.zip
