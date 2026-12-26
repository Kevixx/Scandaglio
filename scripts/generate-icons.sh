#!/usr/bin/env bash
set -euo pipefail

# Regenerates all macOS and iOS AppIcon PNGs from scandaglio_logo.svg.
# Requires: rsvg-convert (librsvg) and magick (ImageMagick).

ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
SRC_SVG="$ROOT_DIR/apps/scandaglio_app/assets/images/scandaglio_logo.svg"
MAC_DIR="$ROOT_DIR/apps/scandaglio_app/macos/Runner/Assets.xcassets/AppIcon.appiconset"
IOS_DIR="$ROOT_DIR/apps/scandaglio_app/ios/Runner/Assets.xcassets/AppIcon.appiconset"
STORE_ICON="$ROOT_DIR/apps/scandaglio_app/assets/images/scandaglio_icon_512.png"

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT

# 1. macOS icon SVG: Apple HIG squircle with ~10% outer canvas margin.
python3 - "$SRC_SVG" "$TMPDIR/macos_icon.svg" <<'PY'
import sys
svg = open(sys.argv[1]).read()
# Embed original 64x64 emblem scaled to 84% centered inside a 64x64 canvas.
inner = svg.split(">", 1)[1].rsplit("</svg>", 1)[0]
out = (
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="1024" height="1024">\n'
    '  <g transform="translate(5.12, 5.12) scale(0.84)">\n'
    f'{inner}\n'
    '  </g>\n'
    '</svg>\n'
)
open(sys.argv[2], "w").write(out)
PY

# 2. iOS icon SVG: full-bleed opaque square (iOS applies its own squircle mask).
python3 - "$SRC_SVG" "$TMPDIR/ios_icon.svg" <<'PY'
import re, sys
svg = open(sys.argv[1]).read()
svg = re.sub(
    r'<rect x="2" y="2" width="60" height="60" rx="15"',
    '<rect x="0" y="0" width="64" height="64" rx="0"',
    svg,
)
# Omit the rounded inner rim on iOS because iOS applies its own squircle mask.
svg = re.sub(r'\s*<rect data-rim="true"[^>]*/>\n?', '\n', svg)
open(sys.argv[2], "w").write(svg)
PY

for size in 16 32 64 128 256 512 1024; do
  rsvg-convert -w "$size" -h "$size" "$TMPDIR/macos_icon.svg" -o "$MAC_DIR/app_icon_${size}.png"
done

# Render opaque master 1024px iOS icon (strip alpha channel per App Store rules).
rsvg-convert -w 1024 -h 1024 "$TMPDIR/ios_icon.svg" -o "$TMPDIR/ios_1024_alpha.png"
magick "$TMPDIR/ios_1024_alpha.png" -background "#A84321" -alpha remove -alpha off PNG24:"$TMPDIR/ios_1024.png"

declare -A IOS_SIZES=(
  ["Icon-App-20x20@1x.png"]=20
  ["Icon-App-20x20@2x.png"]=40
  ["Icon-App-20x20@3x.png"]=60
  ["Icon-App-29x29@1x.png"]=29
  ["Icon-App-29x29@2x.png"]=58
  ["Icon-App-29x29@3x.png"]=87
  ["Icon-App-40x40@1x.png"]=40
  ["Icon-App-40x40@2x.png"]=80
  ["Icon-App-40x40@3x.png"]=120
  ["Icon-App-60x60@2x.png"]=120
  ["Icon-App-60x60@3x.png"]=180
  ["Icon-App-76x76@1x.png"]=76
  ["Icon-App-76x76@2x.png"]=152
  ["Icon-App-83.5x83.5@2x.png"]=167
  ["Icon-App-1024x1024@1x.png"]=1024
)

for name in "${!IOS_SIZES[@]}"; do
  px="${IOS_SIZES[$name]}"
  magick "$TMPDIR/ios_1024.png" -resize "${px}x${px}" PNG24:"$IOS_DIR/$name"
done

# 512px PNG icon for SideStore/AltStore apps.json source metadata.
magick "$TMPDIR/ios_1024.png" -resize 512x512 PNG24:"$STORE_ICON"

echo "Generated macOS, iOS, and store icons from $SRC_SVG."
