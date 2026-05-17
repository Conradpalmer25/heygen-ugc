#!/usr/bin/env bash
# Verifies HEYGEN_API_KEY works by calling the HeyGen avatars endpoint.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

if [[ -f "$ROOT/.env" ]]; then
  # shellcheck source=/dev/null
  source "$ROOT/.env"
fi

if [[ -z "${HEYGEN_API_KEY:-}" ]]; then
  echo "✗ HEYGEN_API_KEY is not set. Run ./scripts/setup.sh first." >&2
  exit 1
fi

echo "Checking HeyGen API connectivity..."
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" \
  -H "X-Api-Key: $HEYGEN_API_KEY" \
  "https://api.heygen.com/v2/avatars")

if [[ "$HTTP_CODE" == "200" ]]; then
  echo "✓ HeyGen API key is valid."
else
  echo "✗ HeyGen returned HTTP $HTTP_CODE. Check your API key." >&2
  exit 1
fi
