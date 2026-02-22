#!/bin/bash
# Coqui TTS: text -> WAV. Convert to MP3 with ffmpeg. CPU-friendly.
# Usage: tts_coqui.sh "Your script text" /workspace/voice.wav
set -e

TEXT="${1}"
OUT_WAV="${2:-/workspace/voice.wav}"
OUT_MP3="${OUT_WAV%.wav}.mp3"

# Use default Coqui model (tts_models/en/ljspeech/tacotron2-DDC)
tts --text "$TEXT" --out_path "$OUT_WAV"
ffmpeg -y -i "$OUT_WAV" -acodec libmp3lame -q:a 2 "$OUT_MP3"
echo "$OUT_MP3"
