#!/usr/bin/env bash
# Renderiza 5 frames do projecto (stick 2D dentro de cenários 3D) e junta-os num vídeo curto.
# Uso: bash animacoes/render5.sh            (corre de stickforge/)
#      QUALITY=draft|standard|high bash animacoes/render5.sh
set -euo pipefail
cd "$(dirname "$0")/../stickforge"

P=../animacoes/stick3d_5frames.json
Q=${QUALITY:-draft}
OUT=out/5frames
rm -rf "$OUT" && mkdir -p "$OUT"

i=1
frame() { # frame <cena> <t segundos>
  node src/cli.js cframe "$P" "$1" "$2" --quality "$Q" -o "$OUT/frame$i.jpg"
  i=$((i + 1))
}

# 3 frames da primeira cena (entrada a andar -> aceno) + 2 da segunda (corte para a praça à noite)
frame rua 0
frame rua 0.5833
frame rua 1.25
frame praca 0.9167
frame praca 1.9167

# 5 frames a 5 fps (0,2 s cada) => 1 s; repetido 4x => 4 s
: > "$OUT/list.txt"
for n in 1 2 3 4 5; do
  printf "file 'frame%s.jpg'\nduration 0.2\n" "$n" >> "$OUT/list.txt"
done
printf "file 'frame5.jpg'\n" >> "$OUT/list.txt"

ffmpeg -hide_banner -loglevel error -y -f concat -safe 0 -i "$OUT/list.txt" \
  -vf "fps=5,format=yuv420p" -c:v libx264 -crf 18 "$OUT/clip.mp4"
ffmpeg -hide_banner -loglevel error -y -stream_loop 3 -i "$OUT/clip.mp4" \
  -c copy -movflags +faststart "$OUT/stick3d_5frames.mp4"
ffmpeg -hide_banner -loglevel error -y -i "$OUT/clip.mp4" -vf tile=5x1 -frames:v 1 "$OUT/contactsheet.jpg"
ls -l "$OUT"
