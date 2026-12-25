#!/usr/bin/env bash
set -euo pipefail

# Build and install Scandaglio as a native Linux desktop app under ~/.local/.
#
# Usage:
#   ./scripts/install-linux.sh             # builds prod release (reads .env)
#   ./scripts/install-linux.sh local       # builds local-env release
#   ./scripts/install-linux.sh offline     # builds offline-only release
#   ./scripts/install-linux.sh --uninstall # removes installed files (keeps DB)

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_DIR="$ROOT_DIR/apps/scandaglio_app"
ENV_FILE="$ROOT_DIR/.env"

INSTALL_DIR="$HOME/.local/opt/scandaglio"
BIN_LINK="$HOME/.local/bin/scandaglio"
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
  rm -f "$BIN_LINK" "$DESKTOP_FILE" "$ICON_PNG" "$ICON_SVG"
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

echo "Building Scandaglio Linux release (env: $MODE)..."
(cd "$APP_DIR" && "${FLUTTER_CMD[@]}" build linux "${BUILD_ARGS[@]}")

BUNDLE_DIR="$(find "$APP_DIR/build/linux" -maxdepth 3 -type d -name bundle | grep '/release/bundle$' | head -n 1)"
if [[ -z "$BUNDLE_DIR" || ! -x "$BUNDLE_DIR/scandaglio_app" ]]; then
  echo "Error: Could not locate release bundle under $APP_DIR/build/linux." >&2
  exit 1
fi

echo "Installing bundle to $INSTALL_DIR..."
mkdir -p "$(dirname "$INSTALL_DIR")" "$(dirname "$BIN_LINK")" \
  "$DESKTOP_DIR" "$(dirname "$ICON_PNG")" "$(dirname "$ICON_SVG")"

STAGE_DIR="${INSTALL_DIR}.new.$$"
rm -rf "$STAGE_DIR"
cp -a "$BUNDLE_DIR" "$STAGE_DIR"
rm -rf "$INSTALL_DIR"
mv "$STAGE_DIR" "$INSTALL_DIR"

ln -sf "$INSTALL_DIR/scandaglio_app" "$BIN_LINK"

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
echo "  Bundle:   $INSTALL_DIR"
