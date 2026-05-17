# HeyGen UGC — Project Instructions

## First-time setup

If `.env` does not exist or still contains placeholder values, run:

```bash
./scripts/setup.sh
```

This will ask for your HeyGen API key, avatar ID, and voice ID, then verify connectivity.

## Every session

1. Read **MASTER_CONTEXT.md** before doing anything — it contains avatar ID, voice ID, brand voice, topic history, and compliance learnings.
2. Use the skill at `.claude/skills/heygen-ugc/SKILL.md` for all video generation.
3. Always run the post-grader compliance check before submitting any script to HeyGen.
4. Never submit a script that fails compliance.

## After each generation

- Log to `logs/heygen-api.jsonl`
- Append a dated entry to the Changelog in `MASTER_CONTEXT.md`
- Add the topic to the Topic Library in `MASTER_CONTEXT.md`

## Skill edits

Edit the canonical source in `skills/heygen-ugc/`. Then run:

```bash
./scripts/sync-skill.sh
```
