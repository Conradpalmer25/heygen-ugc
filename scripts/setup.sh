#!/usr/bin/env bash
# First-run setup: creates .env and MASTER_CONTEXT.md, syncs skills.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "=== HeyGen UGC Skill Pack Setup ==="
echo ""

# ── Step 1: .env ──────────────────────────────────────────────────────────────
if [[ -f "$ROOT/.env" ]] && ! grep -q "your_api_key_here" "$ROOT/.env"; then
  echo ".env already configured — skipping."
else
  cp "$ROOT/.env.example" "$ROOT/.env"
  echo "Need your HeyGen API key. Find it at: https://app.heygen.com/settings/api"
  printf "Paste API key (input hidden): "
  read -rs HEYGEN_API_KEY
  printf "\n"

  echo "Need your HeyGen Avatar ID. Find it at: https://app.heygen.com/avatars"
  printf "Paste Avatar ID: "
  read -r HEYGEN_AVATAR_ID
  printf "\n"

  echo "Need your HeyGen Voice ID. Find it at: https://app.heygen.com/voice-library"
  printf "Paste Voice ID: "
  read -r HEYGEN_VOICE_ID
  printf "\n"

  # Write values into .env
  sed -i.bak \
    -e "s|your_api_key_here|$HEYGEN_API_KEY|" \
    -e "s|your_avatar_id_here|$HEYGEN_AVATAR_ID|" \
    -e "s|your_voice_id_here|$HEYGEN_VOICE_ID|" \
    "$ROOT/.env"
  rm "$ROOT/.env.bak"
  chmod 600 "$ROOT/.env"

  unset HEYGEN_API_KEY HEYGEN_AVATAR_ID HEYGEN_VOICE_ID
  echo "✓ .env created."
fi

echo ""

# ── Step 2: MASTER_CONTEXT.md ─────────────────────────────────────────────────
if [[ ! -f "$ROOT/MASTER_CONTEXT.md" ]]; then
  cp "$ROOT/MASTER_CONTEXT.template.md" "$ROOT/MASTER_CONTEXT.md"
  echo "✓ MASTER_CONTEXT.md created from template."
else
  echo "MASTER_CONTEXT.md already exists — skipping."
fi

echo ""

# ── Step 3: Sync skills ───────────────────────────────────────────────────────
"$ROOT/scripts/sync-skill.sh"

echo ""

# ── Step 4: Verify API ────────────────────────────────────────────────────────
"$ROOT/scripts/check-env.sh"

echo ""
echo "Setup complete. Open ~/heygen-ugc in Claude Code to start generating videos."
