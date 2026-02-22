#!/bin/bash
# Whisper base model -> SRT captions. CPU-friendly (~1-2 min per short).
# Usage: whisper_caption.sh /workspace/output/final.mp4 /workspace/output/captions.srt
set -e

VIDEO="${1}"
OUT_SRT="${2:-${1%.*}.srt}"

whisper "$VIDEO" --model base --output_format srt --output_dir "$(dirname "$OUT_SRT")"
# whisper outputs e.g. final.srt next to the file
SRT_DEFAULT="$(dirname "$VIDEO")/$(basename "$VIDEO" .mp4).srt"
[ -f "$SRT_DEFAULT" ] && mv "$SRT_DEFAULT" "$OUT_SRT" 2>/dev/null || true
echo "$OUT_SRT"
