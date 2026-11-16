#!/usr/bin/env bash
# Adds a synthetic narration to the demo video with edge-tts (T51).
# This is a fallback for the silent video; a human recording remains preferable.
# Requires: edge-tts (pip install --user edge-tts), ffmpeg with aac.
# Usage: scripts/media/narrate.sh [texto.txt] [saida.mp4]
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TEXT="${1:-$ROOT/docs/narration.txt}"
OUT="${2:-$ROOT/assets/demo-narrado.mp4}"
VIDEO="${VIDEO:-$ROOT/assets/demo.mp4}"
VOICE="${TTS_VOICE:-pt-BR-FranciscaNeural}"
AUDIO="$(mktemp /tmp/soc-narration.XXXXXX.mp3)"
trap 'rm -f "$AUDIO"' EXIT

command -v edge-tts >/dev/null 2>&1 ||
  { echo "edge-tts ausente: pip install --user edge-tts; o vídeo silencioso continua em assets/demo.mp4" >&2; exit 1; }
command -v ffmpeg >/dev/null 2>&1 || { echo "ffmpeg ausente" >&2; exit 1; }
[ -s "$TEXT" ] || { echo "texto de narração ausente: $TEXT" >&2; exit 1; }
[ -s "$VIDEO" ] || { echo "vídeo ausente: $VIDEO" >&2; exit 1; }

edge-tts --voice "$VOICE" --file "$TEXT" --write-media "$AUDIO"
ffmpeg -y -v error -i "$VIDEO" -i "$AUDIO" -c:v copy -c:a aac -b:a 128k -shortest "$OUT"
printf 'narração: %s\n' "$OUT"
