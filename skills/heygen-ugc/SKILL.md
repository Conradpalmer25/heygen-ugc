# HeyGen UGC Skill

Generate short-form mortgage education videos using Conrad Palmer's HeyGen avatar. Fully automated: topic → script → compliance → HeyGen API → download.

---

## Every session: read MASTER_CONTEXT.md first

Before doing anything, read `MASTER_CONTEXT.md`. It contains:
- `HEYGEN_AVATAR_ID` and `HEYGEN_VOICE_ID` (Config section)
- Topics already covered (Topic Library) — don't repeat them
- Compliance learnings — phrases to avoid on first-pass

If `MASTER_CONTEXT.md` doesn't exist, copy `MASTER_CONTEXT.template.md` to `MASTER_CONTEXT.md`.

---

## Workflow

### Step 1 — Write the script

Follow the formula in `skills/heygen-ugc/prompting/script-guide.md`.

If the user gave a topic that matches a seed file in `skills/heygen-ugc/prompting/topics/`, read that file for key points. Otherwise, use your mortgage knowledge.

Target: 45-75 seconds of spoken content (~115-190 words). Structure:
- **Hook** (first 3 seconds): stop-the-scroll question or fact
- **Body**: one concept, plain English, one example
- **CTA**: one clear action

### Step 2 — Compliance check

Pass the script through the post-grader compliance skill. If it flags anything, rewrite the flagged section and re-check. Do not proceed until the script passes.

Record any flagged phrases in `MASTER_CONTEXT.md` under Compliance Learnings so future sessions avoid them on first-pass.

If compliance fails after 3 rewrites, stop and ask the user for guidance.

### Step 3 — Load credentials

```bash
source .env
```

Confirm `HEYGEN_API_KEY`, `HEYGEN_AVATAR_ID`, and `HEYGEN_VOICE_ID` are set. If any are missing, tell the user to run `./scripts/setup.sh`.

### Step 4 — Submit to HeyGen

```bash
curl -s -X POST "https://api.heygen.com/v2/video/generate" \
  -H "X-Api-Key: $HEYGEN_API_KEY" \
  -H "Content-Type: application/json" \
  -d "{
    \"video_inputs\": [{
      \"character\": {
        \"type\": \"avatar\",
        \"avatar_id\": \"$HEYGEN_AVATAR_ID\",
        \"avatar_style\": \"normal\"
      },
      \"voice\": {
        \"type\": \"text\",
        \"input_text\": \"$SCRIPT_TEXT\",
        \"voice_id\": \"$HEYGEN_VOICE_ID\",
        \"speed\": 1.0
      }
    }],
    \"dimension\": {
      \"width\": 1080,
      \"height\": 1920
    }
  }"
```

Save the `video_id` from `data.video_id` in the response.

If the response contains a non-null `error` field, report it to the user and stop.

### Step 5 — Poll for completion

Check status every 30 seconds:

```bash
curl -s "https://api.heygen.com/v1/video_status.get?video_id=$VIDEO_ID" \
  -H "X-Api-Key: $HEYGEN_API_KEY"
```

Keep polling until `data.status` is `completed` or `failed`. Typical wait: 2-5 minutes.

If `failed`: log the failure and report to the user. Do not retry.

### Step 6 — Download

Once `completed`, download using `data.video_url`:

```bash
SLUG=$(echo "$TOPIC" | tr '[:upper:]' '[:lower:]' | sed 's/ /-/g' | tr -cd '[:alnum:]-')
DATE=$(date +%Y-%m-%d)
FILENAME="outputs/${DATE}-${SLUG}.mp4"
curl -L "$VIDEO_URL" -o "$FILENAME"
echo "Downloaded: $FILENAME"
```

### Step 7 — Log and update MASTER_CONTEXT.md

Append to `logs/heygen-api.jsonl` (one JSON object per line):

```json
{"ts":"2026-05-17T10:30:00Z","topic":"What is LVR?","slug":"what-is-lvr","video_id":"abc123","output":"outputs/2026-05-17-what-is-lvr.mp4","compliance_rewrites":0,"status":"completed"}
```

Append to the Changelog section of `MASTER_CONTEXT.md`:

```markdown
### YYYY-MM-DD
- **Topic:** What is LVR?
- **Script summary:** One sentence describing what the script covered
- **Compliance rewrites:** None (or describe what changed)
- **Output:** outputs/YYYY-MM-DD-what-is-lvr.mp4
```

Add the topic to the Topic Library section of `MASTER_CONTEXT.md` so it won't be repeated.

---

## Error handling

| Error | Action |
|-------|--------|
| HeyGen 401 | API key invalid — tell user to check `.env` |
| HeyGen 400 | Bad request — log full response body and report to user |
| Video status: `failed` | Log and report — do not retry automatically |
| Compliance fails after 3 rewrites | Stop and ask user for guidance |
| `.env` missing or incomplete | Tell user to run `./scripts/setup.sh` |

---

## Reference

See `skills/heygen-ugc/api-reference.md` for full endpoint documentation with request/response examples.
