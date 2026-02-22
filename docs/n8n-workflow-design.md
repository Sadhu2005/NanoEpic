# n8n Pipeline — Node-by-Node Design

Use this as a blueprint to build the workflow in the n8n UI (or import a minimal JSON and extend).

---

## 1. Trigger: Cron

- **Schedule Trigger** — e.g. every 6 hours or daily.
- Output: one execution per run.

---

## 2. Idea + Script Generation (OpenRouter)

- **Read prompt**: load `prompts/idea-gen.txt` (or hardcode in a Set node).
- **HTTP Request**: POST to OpenRouter (see `api-examples/openrouter-idea-gen.json`).
- **Code node**: parse JSON from response; if invalid, throw so workflow fails visibly.
- **Optional — Hook analyzer**: 
  - Extract `hook` from idea JSON.
  - HTTP Request to OpenRouter with `prompts/hook-analyzer.txt` (replace `{{hook_text}}`).
  - Parse `score`; if `score < 8` and `improved_if_low` non-empty, replace hook and optionally re-run idea gen or use improved hook in script.

---

## 3. Script Critique Loop (Agentic)

- **HTTP Request**: OpenRouter with `prompts/script-critique.txt`, body = full script from idea.
- **Code node**: parse `score`, `improved_script`. If `score < 8` and `improved_script` present, replace `$json.script` and optionally re-run critique once (loop) or accept.
- Output: single script + `scene_list` array.

---

## 4. Scene Split + Image Prompts

- **Code node**: for each item in `scene_list`, output one item with `scene_description`.
- **HTTP Request** (per item or in loop): OpenRouter with `prompts/scene-to-image-prompt.txt` → get `image_prompt`.
- **Merge**: combine with 3D prefix from `prompts/image-3d.txt` (e.g. prepend template, replace `{{scene_description}}` with expanded prompt).

---

## 5. Replicate — Generate Images (Async + Poll)

- **HTTP Request**: Replicate create prediction (see `api-examples/replicate-sdxl.json`). Pass `image_prompt` from previous step.
- **Wait**: 10–15 seconds.
- **HTTP Request**: Poll Replicate (see `api-examples/replicate-poll.json`).
- **IF**: `status === 'succeeded'` → continue; else → **Wait** 5s and go back to Poll (max 3–5 retries).
- **On success**: take `output` or `urls.get` (image URL). Download with HTTP Request (GET, response format File) or use “Download” node.

---

## 6. Pika — Generate Video Clips (Async + Poll)

- **Set node**: build video prompt from `prompts/video-pika.txt` (same for all clips or per-clip).
- **HTTP Request**: Pika generate (see `api-examples/pika-generate.json`) with `image_url` from Replicate step.
- **Wait**: 15–20 seconds.
- **HTTP Request**: Pika get job status (check Pika docs for exact endpoint).
- **IF**: job ready → get video URL; else → **Wait** 5s, retry (max 5).
- **Download**: save clip to `/workspace/clips/clip_1.mp4`, etc.

---

## 7. Build clips.txt

- **Code node**: aggregate all clip paths; output lines `file '/workspace/clips/clip_1.mp4'` etc.
- **Write Binary File** (or run a small script): write to `/workspace/clips.txt`.

---

## 8. TTS

- **Execute Command**: `bash /workspace/scripts/tts_coqui.sh "{{ $json.script }}" /workspace/voice.wav`
- Output path: `/workspace/voice.mp3` (script echoes it).

---

## 9. FFmpeg Stitch

- **Execute Command**: `bash /workspace/scripts/stitch.sh /workspace/clips.txt /workspace/voice.mp3 /workspace/output/final.mp4`
- Captures stdout for path.

---

## 10. Whisper Caption

- **Execute Command**: `bash /workspace/scripts/whisper_caption.sh /workspace/output/final.mp4 /workspace/output/captions.srt`

---

## 11. Upload to YouTube (Optional)

- Use “YouTube” node (OAuth2) or HTTP to Upload API with refresh token. Upload `final.mp4` and set title from idea `title`.

---

## Retry Logic (Recommended)

- Wrap **Replicate** and **Pika** HTTP calls in a **Try/Catch** or sub-workflow; on error, **Wait** 10s and retry (e.g. 2 times). Shows robustness for rate limits.

---

## Environment in n8n

In Docker, pass `OPENROUTER_API_KEY`, `REPLICATE_API_TOKEN`, `PIKA_API_KEY` via `environment` in docker-compose. In n8n, use **Settings → Variables** or `$env.VAR_NAME` in expressions.
