#!/bin/bash
# Builds release/HNCS-Installer.zip: the two profiles, the Lightroom module,
# the two installers and a short README.txt. Run it from anywhere.
# The zip keeps the executable bit of install-mac.command and contains no
# .DS_Store and no __MACOSX.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/release/HNCS-Installer.zip"
NAME="HNCS-Installer"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/hncs-installer.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

need() { [ -e "$1" ] || { echo "Missing: $1" >&2; exit 1; }; }
need "$ROOT/release/HNCS-Hasselblad-X2D-II.dcp"
need "$ROOT/release/HNCS-Hasselblad-X2D-100C.dcp"
need "$ROOT/release/HNCS-Lightroom-module.zip"
need "$ROOT/plugin/reglages-x2d.lrplugin/Info.lua"
need "$ROOT/installer/install-mac.command"
need "$ROOT/installer/install-windows.bat"
need "$ROOT/installer/README.txt"

# The module folder must be the one shipped in HNCS-Lightroom-module.zip.
mkdir "$WORK/check"
unzip -q "$ROOT/release/HNCS-Lightroom-module.zip" -d "$WORK/check"
diff -r "$WORK/check/reglages-x2d.lrplugin" "$ROOT/plugin/reglages-x2d.lrplugin" >/dev/null \
  || { echo "plugin/reglages-x2d.lrplugin differs from release/HNCS-Lightroom-module.zip" >&2; exit 1; }

STAGE="$WORK/$NAME"
mkdir "$STAGE"
cp "$ROOT/release/HNCS-Hasselblad-X2D-II.dcp" "$ROOT/release/HNCS-Hasselblad-X2D-100C.dcp" "$STAGE/"
cp -R "$ROOT/plugin/reglages-x2d.lrplugin" "$STAGE/"
cp "$ROOT/installer/install-mac.command" "$ROOT/installer/install-windows.bat" "$STAGE/"
cp "$ROOT/installer/README.txt" "$STAGE/README.txt"
chmod 755 "$STAGE/install-mac.command"
find "$STAGE" -name '.DS_Store' -delete

# Fixed modification time so that the same inputs give the same zip.
find "$STAGE" -exec touch -t 202611270000 {} +

rm -f "$OUT"
( cd "$WORK" && zip -X -r -q "$OUT" "$NAME" -x '*.DS_Store' -x '*__MACOSX*' )

echo "Built $OUT"
unzip -Z -l "$OUT" | sed -n '3,$p'
shasum -a 256 "$OUT"
