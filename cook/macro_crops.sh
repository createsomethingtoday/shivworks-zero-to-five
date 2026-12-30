#!/usr/bin/env bash
set -euo pipefail
TAG="${1:?usage: cook/macro_crops.sh <round-tag>}"
DIR="cook/stills/ps5_${TAG}"
OUT="${DIR}/macro"
mkdir -p "$OUT"
crop() {
  local src="$DIR/$1" dst="$OUT/$2" w="$3" h="$4" x="$5" y="$6"
  if [ -f "$src" ]; then
    ffmpeg -y -v error -i "$src" -vf "crop=${w}:${h}:${x}:${y}" "$dst"
  fi
}
crop "P01_s1_gas.png"       "M01_p01_hands_pump.png"   960 460 120 260
crop "P02_s2_atm.png"       "M02_p02_face_fists.png"   940 480 80  220
crop "P03_s3_garage.png"    "M03_p03_clinch_macro.png" 520 610 260 70
crop "P04_s4_underpass.png" "M04_p04_alley_macro.png"  700 400 320 300
crop "P05_s5_ecqc.png"      "M05_p05_cqc_macro.png"    600 470 440 220
crop "P06_s7_vcast.png"     "M06_p06_vcast_macro.png"  960 440 0   270
crop "P04_s4_side.png"      "M07_side_profile.png"     380 640 260 60
ls -lh "$OUT"
