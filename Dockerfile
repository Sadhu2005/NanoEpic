# NanoEpic: n8n + FFmpeg + Whisper + Coqui TTS (CPU-friendly, no GPU)
FROM n8nio/n8n:latest

USER root

# FFmpeg + Python
RUN apt-get update && apt-get install -y --no-install-recommends \
    ffmpeg \
    python3 \
    python3-pip \
    python3-venv \
    && rm -rf /var/lib/apt/lists/*

# Whisper (base model is CPU-friendly)
RUN pip3 install --no-cache-dir openai-whisper

# Coqui TTS (CPU); use default model for smaller footprint
RUN pip3 install --no-cache-dir TTS

# Workspace for clips, output, and scripts
RUN mkdir -p /workspace/output /workspace/clips /workspace/scripts

USER node

WORKDIR /home/node

# n8n runs on 5678
EXPOSE 5678
