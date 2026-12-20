#!/bin/bash
# Installs the latest patched CotEditor build from this fork's releases.
#
# Usage: ./install.sh [release-tag]
# Requires the GitHub CLI (gh). Files downloaded with gh carry no quarantine
# attribute, so Gatekeeper does not block the ad-hoc signed app.

set -euo pipefail

REPO="larena1/CotEditor"
APP="/Applications/CotEditor.app"
BUNDLE_ID="com.coteditor.CotEditor"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

echo "Downloading ${1:-latest release} from $REPO ..."
gh release download ${1:+"$1"} --repo "$REPO" --pattern 'CotEditor-*.zip' --pattern 'CotEditor-*.zip.sha256' --dir "$work"

cd "$work"
shasum -a 256 -c CotEditor-*.zip.sha256
ditto -x -k CotEditor-*.zip .
xattr -dr com.apple.quarantine CotEditor.app 2>/dev/null || true
codesign --verify --deep --strict CotEditor.app

version=$(defaults read "$work/CotEditor.app/Contents/Info" CFBundleShortVersionString)

# quit a running CotEditor; it restores its documents on the next launch
if pgrep -qf "$APP/Contents/MacOS/CotEditor"; then
    echo "Quitting CotEditor ..."
    osascript -e "tell application id \"$BUNDLE_ID\" to quit"
    while pgrep -qf "$APP/Contents/MacOS/CotEditor"; do sleep 0.5; done
fi

# use sudo only if the existing app is not writable (e.g. installed by the App Store)
sudo=""
if [ -e "$APP" ] && [ ! -w "$APP" ]; then
    sudo="sudo"
fi
if [ -e "$APP" ]; then
    $sudo mv "$APP" "$HOME/.Trash/CotEditor $(date +%Y%m%d-%H%M%S).app"
fi
$sudo ditto CotEditor.app "$APP"
# own the app so that later updates need no sudo
if [ -n "$sudo" ]; then
    sudo chown -R "$(id -un):staff" "$APP"
fi

echo "Installed CotEditor $version to $APP (previous version moved to the Trash)."
