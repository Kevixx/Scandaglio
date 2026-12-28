#!/usr/bin/env bash
set -euo pipefail

# Downloads and installs the latest (or specified tag) macOS release of
# Scandaglio from GitHub Releases without Gatekeeper quarantine.
# Uses `gh` when installed and authenticated (works for private repos),
# and falls back to built-in `curl` for public repos (no Homebrew needed).
#
# Install once on your MacBook:
#   mkdir -p ~/.local/bin
#   curl -fsSL https://raw.githubusercontent.com/Kevixx/Scandaglio/main/scripts/update-scandaglio.sh \
#     -o ~/.local/bin/update-scandaglio
#   chmod +x ~/.local/bin/update-scandaglio
#
# Usage:
#   update-scandaglio              # install latest release
#   update-scandaglio v0.2.0       # install a specific tag
#   update-scandaglio --relaunch   # install latest and reopen Scandaglio

REPO="${SCANDAGLIO_REPO:-Kevixx/Scandaglio}"
TAG=""
RELAUNCH=false
for arg in "$@"; do
  case "$arg" in
    --relaunch) RELAUNCH=true ;;
    *) TAG="$arg" ;;
  esac
done

TMPDIR=$(mktemp -d)
report_status() {
  if [[ -n "${SCANDAGLIO_STATUS_FILE:-}" ]]; then
    local tmp="${SCANDAGLIO_STATUS_FILE}.tmp.$$"
    printf '%s\n' "$1" > "$tmp" 2>/dev/null && mv -f "$tmp" "$SCANDAGLIO_STATUS_FILE" 2>/dev/null || true
  fi
}
cleanup() {
  local rc=$?
  if [[ "$rc" -ne 0 ]]; then
    report_status "failed|exit_$rc"
  fi
  hdiutil detach "$TMPDIR/mnt" -quiet 2>/dev/null || true
  rm -rf "$TMPDIR"
}
trap cleanup EXIT

DMG_PATH="$TMPDIR/Scandaglio-macOS.dmg"
echo "Downloading Scandaglio-macOS.dmg from $REPO ${TAG:+(tag $TAG)}..."
report_status "downloading|"

if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  if [[ -n "$TAG" ]]; then
    gh release download "$TAG" --repo "$REPO" --pattern 'Scandaglio-macOS.dmg' --dir "$TMPDIR"
  else
    gh release download --repo "$REPO" --pattern 'Scandaglio-macOS.dmg' --dir "$TMPDIR"
  fi
else
  if [[ -n "$TAG" ]]; then
    URL="https://github.com/$REPO/releases/download/$TAG/Scandaglio-macOS.dmg"
  else
    URL="https://github.com/$REPO/releases/latest/download/Scandaglio-macOS.dmg"
  fi
  curl -fSL --progress-bar "$URL" -o "$DMG_PATH"
fi

report_status "installing|85"
hdiutil attach "$DMG_PATH" -mountpoint "$TMPDIR/mnt" -nobrowse -quiet

APP_SRC=$(find "$TMPDIR/mnt" -maxdepth 1 -name "*.app" | head -n 1)
if [[ -z "$APP_SRC" ]]; then
  echo "Error: no .app bundle found inside Scandaglio-macOS.dmg" >&2
  exit 1
fi
APP_NAME=$(basename "$APP_SRC")

if [[ -w "/Applications" ]]; then
  INSTALL_DIR="/Applications"
else
  INSTALL_DIR="$HOME/Applications"
  mkdir -p "$INSTALL_DIR"
fi

report_status "restarting|100"
if [[ -n "${SCANDAGLIO_APP_PID:-}" ]]; then
  for _ in $(seq 1 25); do
    kill -0 "$SCANDAGLIO_APP_PID" 2>/dev/null || break
    sleep 0.2
  done
  if kill -0 "$SCANDAGLIO_APP_PID" 2>/dev/null; then
    kill -TERM "$SCANDAGLIO_APP_PID" 2>/dev/null || true
    for _ in $(seq 1 15); do
      kill -0 "$SCANDAGLIO_APP_PID" 2>/dev/null || break
      sleep 0.2
    done
  fi
  if kill -0 "$SCANDAGLIO_APP_PID" 2>/dev/null; then
    kill -KILL "$SCANDAGLIO_APP_PID" 2>/dev/null || true
    sleep 0.2
  fi
else
  pkill -x "${APP_NAME%.app}" 2>/dev/null || true
  for _ in $(seq 1 25); do
    pgrep -x "${APP_NAME%.app}" >/dev/null 2>&1 || break
    sleep 0.2
  done
fi
rm -rf "$INSTALL_DIR/$APP_NAME"
ditto "$APP_SRC" "$INSTALL_DIR/$APP_NAME"
xattr -dr com.apple.quarantine "$INSTALL_DIR/$APP_NAME" 2>/dev/null || true

echo "Installed $INSTALL_DIR/$APP_NAME (your local database in Application Support is untouched)."

if [[ "$RELAUNCH" == true ]]; then
  open "$INSTALL_DIR/$APP_NAME"
fi
