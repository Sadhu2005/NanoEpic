#!/bin/bash
# Stitch video clips then mux with voice. Run from container with /workspace mounted.
set -e

CLIPS_FILE="${1:-/workspace/clips.txt}"
VOICE_FILE="${2:-/workspace/voice.mp3}"
OUTPUT_FILE="${3:-/workspace/output/final.mp4}"

mkdir -p "$(dirname "$OUTPUT_FILE")"

# Concat clips (clips.txt has lines: file 'path/to/clip1.mp4')
ffmpeg -y -f concat -safe 0 -i "$CLIPS_FILE" -c copy /workspace/combined.mp4

# Overlay audio (voice). If no voice file, just copy video.
if [ -f "$VOICE_FILE" ]; then
  ffmpeg -y -i /workspace/combined.mp4 -i "$VOICE_FILE" -c:v copy -c:a aac -shortest "$OUTPUT_FILE"
else
  cp /workspace/combined.mp4 "$OUTPUT_FILE"
fi

echo "$OUTPUT_FILE"
