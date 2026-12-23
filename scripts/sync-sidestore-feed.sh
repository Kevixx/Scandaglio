#!/usr/bin/env bash
set -euo pipefail

# Private-repo helper for Omarchy + Tailscale Serve + SideStore/AltStore.
# (If Kevixx/Scandaglio is public, you do NOT need this script — add
#  https://github.com/Kevixx/Scandaglio/releases/latest/download/apps.json
#  directly as a source in SideStore.)
#
# Usage:
#   ./scripts/sync-sidestore-feed.sh [https://your-host.your-tailnet.ts.net] [tag]

REPO="${SCANDAGLIO_REPO:-Kevixx/Scandaglio}"
STORE_DIR="${SIDESTORE_DIR:-$HOME/app-store}"
BASE_URL="${1:-}"
TAG="${2:-}"

if [[ -z "$BASE_URL" ]]; then
  if command -v tailscale >/dev/null 2>&1; then
    DNS_NAME=$(tailscale status --json | python3 -c "import json,sys; print(json.load(sys.stdin)['Self']['DNSName'].rstrip('.'))")
    BASE_URL="https://${DNS_NAME}"
  else
    echo "Usage: $0 https://<your-omarchy>.<tailnet>.ts.net [tag]" >&2
    exit 1
  fi
fi
BASE_URL="${BASE_URL%/}"

mkdir -p "$STORE_DIR"

echo "Downloading iOS IPA and metadata from $REPO ${TAG:+(tag $TAG)}..."
ARGS=(--repo "$REPO" --dir "$STORE_DIR" --clobber
  --pattern 'Scandaglio-iOS-unsigned.ipa'
  --pattern 'scandaglio_icon_512.png'
  --pattern 'apps.json')
if [[ -n "$TAG" ]]; then
  gh release download "$TAG" "${ARGS[@]}"
else
  gh release download "${ARGS[@]}"
fi

python3 - "$STORE_DIR/apps.json" "$BASE_URL" "$STORE_DIR/Scandaglio-iOS-unsigned.ipa" <<'PY'
import json, os, sys

path, base_url, ipa_path = sys.argv[1], sys.argv[2], sys.argv[3]
with open(path, encoding="utf-8") as f:
    feed = json.load(f)

feed["iconURL"] = f"{base_url}/scandaglio_icon_512.png"
for app in feed.get("apps", []):
    app["iconURL"] = f"{base_url}/scandaglio_icon_512.png"
    for ver in app.get("versions", []):
        ver["downloadURL"] = f"{base_url}/Scandaglio-iOS-unsigned.ipa"
        ver["size"] = os.path.getsize(ipa_path)

with open(path, "w", encoding="utf-8") as f:
    json.dump(feed, f, indent=2)
    f.write("\n")
PY

echo "Updated SideStore feed in $STORE_DIR"
echo "Source URL for SideStore: $BASE_URL/apps.json"
echo "If not running yet, expose once with: tailscale serve --bg $STORE_DIR"
