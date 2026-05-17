#!/usr/bin/env bash
# Copies skills/ canonical source to .claude/skills/ (and .cursor/skills/ if present).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/skills"

if [[ ! -d "$SRC" ]]; then
  echo "Expected $SRC — aborting." >&2
  exit 1
fi

for skill_path in "$SRC"/*/; do
  skill_name=$(basename "$skill_path")
  if [[ ! -f "$skill_path/SKILL.md" ]]; then
    echo "Skipping $skill_name — no SKILL.md"
    continue
  fi
  for dest in "$ROOT/.claude/skills/$skill_name" "$ROOT/.cursor/skills/$skill_name"; do
    rm -rf "$dest"
    mkdir -p "$(dirname "$dest")"
    cp -R "$skill_path" "$dest"
  done
  echo "✓ Synced $skill_name"
done
