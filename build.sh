#!/bin/sh
# Packs what a GitHub release holds and the installers download: `akaire.zip`, laid out as mpv's
# config folder, and `akaire.conf`, kept apart so that unpacking an update never touches settings.
set -eu
cd "$(dirname "$0")"
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
mkdir -p "$stage/scripts" dist
cp -R akaire "$stage/scripts/"
cp LICENSE "$stage/scripts/akaire/"
rm -f dist/akaire.zip
(cd "$stage" && zip -qr - scripts) > dist/akaire.zip
cp script-opts/akaire.conf dist/
echo dist/akaire.zip
echo dist/akaire.conf
