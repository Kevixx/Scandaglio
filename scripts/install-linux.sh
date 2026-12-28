#!/usr/bin/env bash
set -euo pipefail

# Build and install Scandaglio as a native Linux desktop app under ~/.local/.
#
# Usage:
#   ./scripts/install-linux.sh             # builds prod release (reads .env)
#   ./scripts/install-linux.sh local       # builds local-env release
#   ./scripts/install-linux.sh offline     # builds offline-only release
#   ./scripts/install-linux.sh --uninstall # removes installed files (keeps DB)

export PATH="$HOME/.local/share/mise/shims:$HOME/.local/bin:$PATH"

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_DIR="$ROOT_DIR/apps/scandaglio_app"
ENV_FILE="$ROOT_DIR/.env"

INSTALL_DIR="$HOME/.local/opt/scandaglio"
BIN_LINK="$HOME/.local/bin/scandaglio"
UPDATE_BIN="$HOME/.local/bin/update-scandaglio"
DESKTOP_DIR="$HOME/.local/share/applications"
DESKTOP_FILE="$DESKTOP_DIR/com.scandaglio.scandaglio_app.desktop"
ICON_THEME_DIR="$HOME/.local/share/icons/hicolor"
ICON_PNG="$ICON_THEME_DIR/512x512/apps/scandaglio.png"
ICON_SVG="$ICON_THEME_DIR/scalable/apps/scandaglio.svg"

refresh_desktop_caches() {
  if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$DESKTOP_DIR" 2>/dev/null || true
  fi
  if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f -t "$ICON_THEME_DIR" 2>/dev/null || true
  fi
}

if [[ "${1:-}" == "--uninstall" ]]; then
  rm -rf "$INSTALL_DIR"
  rm -f "$BIN_LINK" "$UPDATE_BIN" "$DESKTOP_FILE" "$ICON_PNG" "$ICON_SVG"
  refresh_desktop_caches
  echo "Uninstalled Scandaglio from ~/.local/ (local data in ~/.local/share/com.scandaglio.scandaglio_app/ was preserved)."
  exit 0
fi

MODE="${1:-prod}"
case "$MODE" in
  prod|local|offline) ;;
  *)
    echo "Usage: $0 [prod|local|offline|--uninstall]" >&2
    exit 1
    ;;
esac

APP_VERSION="$(git -C "$ROOT_DIR" describe --tags --abbrev=0 2>/dev/null | sed 's/^v//' || true)"
if [[ -z "$APP_VERSION" ]]; then
  APP_VERSION="$(sed -n 's/^version:[[:space:]]*\([0-9][^ +]*\).*/\1/p' "$APP_DIR/pubspec.yaml" | head -n 1)"
fi

BUILD_ARGS=(--release)
if [[ "$MODE" != "offline" ]]; then
  if [[ -f "$ENV_FILE" ]]; then
    BUILD_ARGS+=(--dart-define-from-file="$ENV_FILE")
  else
    echo "Warning: $ENV_FILE not found; building without pre-configured Supabase sync." >&2
  fi
fi
BUILD_ARGS+=(--dart-define="SCANDAGLIO_ENV=$MODE")
if [[ -n "$APP_VERSION" ]]; then
  BUILD_ARGS+=(--dart-define="APP_VERSION=$APP_VERSION")
fi

if command -v flutter >/dev/null 2>&1; then
  FLUTTER_CMD=(flutter)
elif command -v mise >/dev/null 2>&1; then
  FLUTTER_CMD=(mise exec -- flutter)
else
  echo "Error: flutter not found on PATH (run 'mise install' first)." >&2
  exit 1
fi

report_status() {
  if [[ -n "${SCANDAGLIO_STATUS_FILE:-}" ]]; then
    local tmp="${SCANDAGLIO_STATUS_FILE}.tmp.$$"
    printf '%s\n' "$1" > "$tmp" 2>/dev/null && mv -f "$tmp" "$SCANDAGLIO_STATUS_FILE" 2>/dev/null || true
  fi
}

echo "Building Scandaglio Linux release (env: $MODE)..."
report_status "building|35"
(cd "$APP_DIR" && "${FLUTTER_CMD[@]}" build linux "${BUILD_ARGS[@]}")

BUNDLE_DIR="$(find "$APP_DIR/build/linux" -maxdepth 3 -type d -name bundle | grep '/release/bundle$' | head -n 1)"
if [[ -z "$BUNDLE_DIR" || ! -x "$BUNDLE_DIR/scandaglio_app" ]]; then
  echo "Error: Could not locate release bundle under $APP_DIR/build/linux." >&2
  exit 1
fi

echo "Installing bundle to $INSTALL_DIR..."
report_status "installing|85"
mkdir -p "$(dirname "$INSTALL_DIR")" "$(dirname "$BIN_LINK")" \
  "$DESKTOP_DIR" "$(dirname "$ICON_PNG")" "$(dirname "$ICON_SVG")"

STAGE_DIR="${INSTALL_DIR}.new.$$"
rm -rf "$STAGE_DIR"
cp -a "$BUNDLE_DIR" "$STAGE_DIR"
rm -rf "$INSTALL_DIR"
mv "$STAGE_DIR" "$INSTALL_DIR"

ln -sf "$INSTALL_DIR/scandaglio_app" "$BIN_LINK"

# Install a global `update-scandaglio` helper (atomic swap so running it can
# safely update itself) that works from any directory and supports `--relaunch`.
QUOTED_ROOT="$(printf '%q' "$ROOT_DIR")"
QUOTED_MODE="$(printf '%q' "$MODE")"
UPDATE_TMP="${UPDATE_BIN}.tmp.$$"
cat <<EOF > "$UPDATE_TMP"
#!/usr/bin/env bash
set -euo pipefail

export PATH="\$HOME/.local/share/mise/shims:\$HOME/.local/bin:\$PATH"
REPO_DIR=$QUOTED_ROOT
DEFAULT_MODE=$QUOTED_MODE

RELAUNCH=false
MODE="\$DEFAULT_MODE"
for arg in "\$@"; do
  case "\$arg" in
    --relaunch) RELAUNCH=true ;;
    prod|local|offline) MODE="\$arg" ;;
    *)
      echo "Usage: update-scandaglio [prod|local|offline] [--relaunch]" >&2
      exit 1
      ;;
  esac
done

LOG_FILE="/tmp/scandaglio-update.log"
report_status() {
  if [[ -n "\${SCANDAGLIO_STATUS_FILE:-}" ]]; then
    local tmp="\${SCANDAGLIO_STATUS_FILE}.tmp.\$\$"
    printf '%s\n' "\$1" > "\$tmp" 2>/dev/null && mv -f "\$tmp" "\$SCANDAGLIO_STATUS_FILE" 2>/dev/null || true
  fi
}

notify() {
  if command -v notify-send >/dev/null 2>&1; then
    notify-send -a "Scandaglio" "\$1" "\$2" 2>/dev/null || true
  fi
}

on_error() {
  report_status "failed|error"
  notify "Scandaglio update failed" "See \$LOG_FILE for details."
}

if [[ "\$RELAUNCH" == true ]]; then
  exec >"\$LOG_FILE" 2>&1
  trap on_error ERR
  notify "Updating Scandaglio…" "Pulling latest release and rebuilding in the background."
fi

if [[ ! -d "\$REPO_DIR/.git" ]]; then
  echo "Error: Scandaglio repository not found at \$REPO_DIR" >&2
  exit 1
fi

report_status "downloading|15"
git -C "\$REPO_DIR" pull --ff-only --tags
"\$REPO_DIR/scripts/install-linux.sh" "\$MODE"

if [[ "\$RELAUNCH" == true ]]; then
  report_status "restarting|100"
  if [[ -n "\${SCANDAGLIO_APP_PID:-}" ]]; then
    # Wait for the running app to close SQLite and self-exit cleanly.
    for _ in \$(seq 1 30); do
      kill -0 "\$SCANDAGLIO_APP_PID" 2>/dev/null || break
      sleep 0.2
    done
    if kill -0 "\$SCANDAGLIO_APP_PID" 2>/dev/null; then
      kill -TERM "\$SCANDAGLIO_APP_PID" 2>/dev/null || true
      for _ in \$(seq 1 15); do
        kill -0 "\$SCANDAGLIO_APP_PID" 2>/dev/null || break
        sleep 0.2
      done
    fi
    if kill -0 "\$SCANDAGLIO_APP_PID" 2>/dev/null; then
      kill -KILL "\$SCANDAGLIO_APP_PID" 2>/dev/null || true
      sleep 0.2
    fi
  else
    # Manual terminal invocation: match both binary and symlink process names.
    pkill -x scandaglio_app 2>/dev/null || true
    pkill -x scandaglio 2>/dev/null || true
    for _ in \$(seq 1 25); do
      pgrep -x scandaglio_app >/dev/null 2>&1 || pgrep -x scandaglio >/dev/null 2>&1 || break
      sleep 0.2
    done
  fi
  nohup "\$HOME/.local/bin/scandaglio" >/dev/null 2>&1 </dev/null &
  notify "Scandaglio updated" "Reopened with the latest version."
fi
EOF
chmod +x "$UPDATE_TMP"
mv -f "$UPDATE_TMP" "$UPDATE_BIN"

cp "$APP_DIR/assets/images/scandaglio_icon_512.png" "$ICON_PNG"
cp "$APP_DIR/assets/images/scandaglio_logo.svg" "$ICON_SVG"

cat <<EOF > "$DESKTOP_FILE"
[Desktop Entry]
Type=Application
Name=Scandaglio
Comment=Restaurant food costing and recipe pricing
Comment[it]=Food cost e prezzi per ristorazione
Exec=$INSTALL_DIR/scandaglio_app
Icon=scandaglio
Terminal=false
Categories=Office;Finance;
StartupWMClass=com.scandaglio.scandaglio_app
EOF

refresh_desktop_caches

echo ""
echo "Installed Scandaglio!"
echo "  Launcher: Scandaglio (Super + Space)"
echo "  Terminal: scandaglio"
echo "  Updater:  update-scandaglio"
echo "  Bundle:   $INSTALL_DIR"
