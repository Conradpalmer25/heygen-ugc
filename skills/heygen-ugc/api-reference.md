# HeyGen API Reference

Base URL: `https://api.heygen.com`
Auth header: `X-Api-Key: {HEYGEN_API_KEY}` (from `.env`)

---

## 1. Generate video

**POST** `/v2/video/generate`

```json
{
  "video_inputs": [
    {
      "character": {
        "type": "avatar",
        "avatar_id": "{HEYGEN_AVATAR_ID}",
        "avatar_style": "normal"
      },
      "voice": {
        "type": "text",
        "input_text": "{script_text}",
        "voice_id": "{HEYGEN_VOICE_ID}",
        "speed": 1.0
      }
    }
  ],
  "dimension": {
    "width": 1080,
    "height": 1920
  }
}
```

Success response (`200`):
```json
{
  "error": null,
  "data": {
    "video_id": "abc123def456"
  }
}
```

Save `video_id` — you need it to poll status.

---

## 2. Check video status

**GET** `/v1/video_status.get?video_id={video_id}`

Poll every 30 seconds until `status` is `completed` or `failed`.

```json
{
  "code": 100,
  "data": {
    "status": "completed",
    "video_url": "https://files.heygen.ai/...",
    "thumbnail_url": "https://files.heygen.ai/..."
  }
}
```

Possible `status` values: `pending`, `processing`, `completed`, `failed`

If `failed`: log the error and report to the user. Do not retry automatically.

---

## 3. Download the video

Once `status` is `completed`, download `video_url`:

```bash
curl -L "{video_url}" -o "outputs/YYYY-MM-DD-{slug}.mp4"
```

The URL is temporary (expires after ~24 hours). Download immediately.

---

## 4. List your avatars (find avatar_id)

**GET** `/v2/avatars`

Returns all avatars on the account. Look for `avatar_name` matching "Conrad" and note the `avatar_id`.

---

## 5. List voices (find voice_id)

**GET** `/v2/voices`

Returns all available voices. Find the voice_id for the desired voice.
