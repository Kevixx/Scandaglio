#!/usr/bin/env bash
set -euo pipefail

# Downloads and installs the latest (or specified tag) macOS release of
# Scandaglio from GitHub Releases without Gatekeeper quarantine.
#
# Install once on your MacBook:
#   mkdir -p ~/.local/bin
#   cp scripts/update-scandaglio.sh ~/.local/bin/update-scandaglio
#   chmod +x ~/.local/bin/update-scandaglio
#
# Usage:
#   update-scandaglio          # install latest release
#   update-scandaglio v0.2.0   # install a specific tag

REPO="${SCANDAGLIO_REPO:-Kevixx/Scandaglio}"
TAG="${1:-}"

if ! command -v gh >/dev/null 2>&1; then
  echo "Error: GitHub CLI (gh) is required. Install with: brew install gh && gh auth login" >&2
  exit 1
fi

TMPDIR=$(mktemp -d)
cleanup() {
  hdiutil detach "$TMPDIR/mnt" -quiet 2>/dev/null || true
  rm -rf "$TMPDIR"
}
trap cleanup EXIT

echo "Downloading Scandaglio-macOS.dmg from $REPO ${TAG:+(tag $TAG)}..."
if [[ -n "$TAG" ]]; then
  gh release download "$TAG" --repo "$REPO" --pattern 'Scandaglio-macOS.dmg' --dir "$TMPDIR"
else
  gh release download --repo "$REPO" --pattern 'Scandaglio-macOS.dmg' --dir "$TMPDIR"
fi

hdiutil attach "$TMPDIR/Scandaglio-macOS.dmg" -mountpoint "$TMPDIR/mnt" -nobrowse -quiet

APP_SRC=$(find "$TMPDIR/mnt" -maxdepth 1 -name "*.app" | head -n 1)
if [[ -z "$APP_SRC" ]]; then
  echo "Error: no .app bundle found inside Scandaglio-macOS.dmg" >&2
  exit 1
fi
APP_NAME=$(basename "$APP_SRC")

pkill -x "${APP_NAME%.app}" 2>/dev/null || true
rm -rf "/Applications/$APP_NAME"
ditto "$APP_SRC" "/Applications/$APP_NAME"
xattr -dr com.apple.quarantine "/Applications/$APP_NAME" 2>/dev/null || true

echo "Installed /Applications/$APP_NAME (your local database in Application Support is untouched)."
