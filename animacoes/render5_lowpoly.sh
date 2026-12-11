#!/usr/bin/env bash
# 5 frames do estilo low-poly (skills/low-poly do repo artemnovitckii/claude-animation-skills).
# Usa o `--snap` do build.py, que faz snapshots sem renderizar o vídeo inteiro,
# e junta os 5 PNG num clip curto + folha de contacto.
#
# Uso: CAS=/caminho/claude-animation-skills bash animacoes/render5_lowpoly.sh
set -euo pipefail
cd "$(dirname "$0")/.."

CAS=${CAS:-/tmp/claude-animation-skills}
SPEC=animacoes/lowpoly_ia.json
SNAPS=animacoes/lowpoly_ia.snaps
OUT=animacoes/out-lowpoly

# 0,8 s a cidade de pé · 1,8 s a onda a chegar · 2,6 s os quarteirões a tombar
# 3,6 s a poeira · 4,4 s o obelisco aceso sobre as ruínas
python3 "$CAS/skills/low-poly/build.py" "$SPEC" --snap 0.8,1.8,2.6,3.6,4.4

rm -rf "$OUT" && mkdir -p "$OUT"
# o HyperFrames devolve um frame a mais (o fim da composição); ficam os 5 primeiros
n=0
for f in "$SNAPS"/frame-*.png; do
  n=$((n + 1))
  if [ "$n" -le 5 ]; then cp "$f" "$OUT/frame$n.png"; fi
done
echo "snapshots: $(ls "$SNAPS"/frame-*.png | wc -l) -> 5 frames"
test -f "$OUT/frame5.png" || { echo "faltam frames"; exit 1; }

# 5 frames a 5 fps (0,2 s cada) => 1 s; repetido 4x => 4 s
ffmpeg -hide_banner -loglevel error -y -framerate 5 -pattern_type glob -i "$OUT/frame*.png" \
  -vf "scale=1080:1920:flags=neighbor,format=yuv420p" -c:v libx264 -crf 20 "$OUT/clip.mp4"
ffmpeg -hide_banner -loglevel error -y -stream_loop 3 -i "$OUT/clip.mp4" \
  -c copy -movflags +faststart "$OUT/lowpoly_5frames.mp4"
ffmpeg -hide_banner -loglevel error -y -framerate 1 -pattern_type glob -i "$OUT/frame*.png" \
  -vf "scale=270:480:flags=neighbor,tile=5x1" -frames:v 1 "$OUT/contactsheet.jpg"
ls -l "$OUT"
