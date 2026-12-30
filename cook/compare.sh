#!/bin/bash
set -eu
out=cook/compare/r$1
src=cook/stills/r$1
mkdir -p "$out"
while read -r id aspect height; do
  ref="cook/refs/R$id.png"
  current="$src/R$id.png"
  node ~/.claude/skills/cook/scripts/side-by-side.mjs --out "$out/R$id.jpg" --aspect "$aspect" --height "$height" "$ref" "$current"
  for f in "$ref" "$current"; do
    echo "$f"
    ffmpeg -v error -i "$f" -vf 'signalstats,metadata=print:file=-' -f null - | grep -E 'YAVG|SATAVG'
  done >> "$out/color.log"
done <<EOF
10 16:9 540
18 4:3 600
08 16:9 540
04 16:10 640
16 16:10 640
07 16:9 540
EOF
