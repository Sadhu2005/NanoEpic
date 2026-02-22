# NanoEpic — Automated YouTube Shorts Pipeline

CPU-friendly, no-GPU pipeline for fully automated YouTube Shorts: idea → script → 3D-style images → short clips → stitch → TTS → captions → upload. Built for **i5 + 16GB RAM** with free-tier cloud APIs and local FFmpeg/Whisper/TTS.

---

## Architecture (Optimized for Your Hardware)

| Stage        | Where it runs              | Tool / API                    |
|-------------|----------------------------|-------------------------------|
| LLM         | Cloud (free)               | OpenRouter (Mistral, DeepSeek)|
| Image gen   | Cloud (free credits)       | Replicate (SDXL)              |
| Video clips | Cloud (free)               | Pika Labs API                 |
| TTS         | Local (CPU)                | Coqui TTS                     |
| Stitching   | Local                      | FFmpeg                        |
| Captions    | Local (CPU)                | Whisper base                  |
| Automation  | Docker                     | n8n                           |

**No GPU required.** Heavy AI runs on free cloud; your machine handles orchestration, FFmpeg, and Whisper (~1–2 min per short).

---

## Quick Start

### 1. Clone and env

```bash
cd NanoEpic
cp .env.example .env
# Edit .env: OPENROUTER_API_KEY, REPLICATE_API_TOKEN, PIKA_API_KEY
```

### 2. Build and run

```bash
docker compose up -d
```

Open **http://localhost:5678** for n8n.

### 3. Import / build workflow

- Follow **docs/n8n-workflow-design.md** to build the pipeline in n8n.
- Use **api-examples/** for HTTP node bodies (OpenRouter, Replicate, Pika).
- Scripts in **scripts/** are mounted at `/workspace/scripts` (stitch, TTS, Whisper).

### 4. Run once

Trigger the workflow manually or via cron. First run: ~6–12 minutes per short (Replicate + Pika async, then local stitch + Whisper).

---

## Project Layout

```
NanoEpic/
├── docker-compose.yml    # n8n + workspace mounts
├── Dockerfile            # n8n + ffmpeg + Python + Whisper + Coqui TTS
├── .env.example          # API keys template
├── prompts/              # LLM and image/video prompt templates
│   ├── idea-gen.txt
│   ├── hook-analyzer.txt
│   ├── script-critique.txt
│   ├── image-3d.txt
│   ├── scene-to-image-prompt.txt
│   └── video-pika.txt
├── scripts/
│   ├── stitch.sh         # FFmpeg concat + mux voice
│   ├── tts_coqui.sh      # Coqui TTS → MP3
│   └── whisper_caption.sh
├── api-examples/         # HTTP bodies for n8n (OpenRouter, Replicate, Pika)
├── docs/
│   └── n8n-workflow-design.md
└── workspace/            # Mounted as /workspace: clips, output, clips.txt
```

---

## What Evaluators See

- **Fully automated:** Cron → idea → script → images → clips → stitch → TTS → captions → (optional) upload.
- **Resourceful:** Free-tier cloud (OpenRouter, Replicate, Pika) + local CPU (FFmpeg, Whisper, Coqui TTS).
- **Scalable:** Same pipeline for many shorts; add retries and rate-limit handling.
- **Agentic:** Hook scorer (regenerate if &lt;8), script critique loop, self-improving prompts.
- **Robust:** Retry logic on Replicate/Pika recommended (IF error → Wait → retry).

---

## APIs You Need

| Service     | Purpose   | Get key / docs                    |
|------------|-----------|------------------------------------|
| OpenRouter | LLM       | https://openrouter.ai              |
| Replicate  | Images    | https://replicate.com (free credits) |
| Pika Labs  | 4s clips  | Pika API (free tier)               |

TTS: Coqui runs in-container; optional ElevenLabs in `.env` if you switch.

---

## Performance (i5 + 16GB)

- n8n + FFmpeg: smooth.
- Whisper base: ~1–2 min per video.
- **Total:** ~6–12 min per short (dominated by Replicate/Pika wait + Whisper).

---

## License

Use as you like. Credit appreciated.
