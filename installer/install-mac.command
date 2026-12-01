#!/bin/bash
# HNCS installer for macOS. Double-click it. No admin password, no internet.
# Copies the two HNCS profiles (.dcp) and the Lightroom module into your user account.
#
# For tests only: HNCS_HOME=/some/folder replaces your home folder.

set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
HOME_DIR="${HNCS_HOME:-$HOME}"
PROFILES_DIR="$HOME_DIR/Library/Application Support/Adobe/CameraRaw/CameraProfiles"
MODULES_DIR="$HOME_DIR/Library/Application Support/Adobe/Lightroom/Modules"
TRASH_DIR="$HOME_DIR/.Trash"
DCPS=("HNCS-Hasselblad-X2D-II.dcp" "HNCS-Hasselblad-X2D-100C.dcp")
PLUGIN="reglages-x2d.lrplugin"

finish() {
  # Keep the Terminal window readable when it was opened by a double-click.
  if [ -t 0 ] && [ -z "${HNCS_NOPAUSE:-}" ]; then
    echo
    read -r -p "Press Return to close this window. " _
  fi
  exit "$1"
}

fail() {
  echo
  echo "ERROR: $1"
  echo "The installation was stopped."
  finish 1
}

echo "HNCS installer"
echo "=============="
echo

# 1. Check that every file is here before touching anything.
for f in "${DCPS[@]}"; do
  [ -f "$HERE/$f" ] || fail "the file $f is missing next to this installer. Unzip the whole HNCS-Installer.zip again and run the installer from the unzipped folder."
done
[ -d "$HERE/$PLUGIN" ] || fail "the folder $PLUGIN is missing next to this installer. Unzip the whole HNCS-Installer.zip again and run the installer from the unzipped folder."
[ -f "$HERE/$PLUGIN/Info.lua" ] || fail "the folder $PLUGIN is incomplete (no Info.lua). Unzip HNCS-Installer.zip again."

if [ -z "${HNCS_NOCHECK_LR:-}" ] && pgrep -x "Adobe Lightroom Classic" >/dev/null 2>&1; then
  echo "Note: Lightroom Classic is running. The install works, but you must quit and reopen it afterwards."
  echo
fi

# 2. Profiles.
mkdir -p "$PROFILES_DIR" || fail "cannot create $PROFILES_DIR"
for f in "${DCPS[@]}"; do
  cp -f "$HERE/$f" "$PROFILES_DIR/$f" || fail "cannot copy $f to $PROFILES_DIR"
  cmp -s "$HERE/$f" "$PROFILES_DIR/$f" || fail "the copy of $f does not match the original"
  echo "Profile installed:  $f"
done

# 3. Module. The previous copy, if any, goes to the Trash.
mkdir -p "$MODULES_DIR" || fail "cannot create $MODULES_DIR"
if [ -e "$MODULES_DIR/$PLUGIN" ]; then
  mkdir -p "$TRASH_DIR" || fail "cannot reach the Trash"
  STAMP="$(date +%Y%m%d-%H%M%S)"
  mv "$MODULES_DIR/$PLUGIN" "$TRASH_DIR/$PLUGIN $STAMP" || fail "cannot move the previous module to the Trash"
  echo "Previous module:    moved to the Trash"
fi
cp -R "$HERE/$PLUGIN" "$MODULES_DIR/$PLUGIN" || fail "cannot copy the module to $MODULES_DIR"
find "$MODULES_DIR/$PLUGIN" -name ".DS_Store" -delete 2>/dev/null
# A downloaded file carries a "quarantine" mark that can stop Lightroom from loading the module.
xattr -dr com.apple.quarantine "$MODULES_DIR/$PLUGIN" 2>/dev/null
echo "Module installed:   $PLUGIN"

echo
echo "Done. Installed in:"
echo "  $PROFILES_DIR"
echo "  $MODULES_DIR"
echo
echo "Now quit Lightroom Classic completely (Cmd+Q) and open it again."
echo "If you had added the module before with File > Plug-in Manager > Add, remove that entry,"
echo "otherwise it appears twice."
finish 0
