#!/bin/sh
# Download the official SolidCraft web build (GitHub Release asset) and unpack it
# into entry/src/main/resources/rawfile/web/.
#
#   sh scripts/fetch-web-assets.sh [version]
#
# Default version: 0.79.0
set -e
VERSION="${1:-0.79.0}"
ROOT=$(cd "$(dirname "$0")/.." && pwd)
DEST="$ROOT/entry/src/main/resources/rawfile/web"
URL="https://github.com/tangency-labs/solidcraft/releases/download/v${VERSION}/solidcraft-web-${VERSION}.zip"
TMP="${TMPDIR:-/tmp}/solidcraft-web-$$"

echo "Downloading $URL"
mkdir -p "$TMP"
curl -fL --retry 3 -o "$TMP/web.zip" "$URL"

rm -rf "$DEST"
mkdir -p "$DEST"
python3 - "$TMP/web.zip" "$DEST" <<'PY'
import os, shutil, sys, zipfile
zip_path, dest = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(zip_path) as z:
    root = z.namelist()[0].split('/')[0]
    z.extractall(dest)
    src = os.path.join(dest, root)
    for name in os.listdir(src):
        shutil.move(os.path.join(src, name), os.path.join(dest, name))
    os.rmdir(src)
print('Unpacked web build into', dest)
PY
rm -rf "$TMP"
echo "done: $DEST"
