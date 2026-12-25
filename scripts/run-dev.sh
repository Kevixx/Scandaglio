#!/usr/bin/env bash
set -euo pipefail

# Launch Scandaglio on Linux using `.env` with an optional target override.
#
# Usage:
#   ./scripts/run-dev.sh          # uses SCANDAGLIO_ENV from .env
#   ./scripts/run-dev.sh local    # isolated local test SQLite (+ SUPABASE_LOCAL_*)
#   ./scripts/run-dev.sh prod     # production Supabase (SUPABASE_PROD_*)
#   ./scripts/run-dev.sh offline  # isolated offline SQLite sandbox (no cloud)

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ENV_FILE="$ROOT_DIR/.env"
MODE="${1:-}"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "Error: $ENV_FILE not found. Copy .env.example to .env first." >&2
  exit 1
fi

APP_VERSION="$(git -C "$ROOT_DIR" describe --tags --abbrev=0 2>/dev/null | sed 's/^v//' || true)"
ARGS=(--dart-define-from-file="$ENV_FILE")
if [[ -n "$MODE" ]]; then
  ARGS+=(--dart-define="SCANDAGLIO_ENV=$MODE")
fi
if [[ -n "$APP_VERSION" ]]; then
  ARGS+=(--dart-define="APP_VERSION=$APP_VERSION")
fi

cd "$ROOT_DIR/apps/scandaglio_app"
exec flutter run -d linux "${ARGS[@]}"
