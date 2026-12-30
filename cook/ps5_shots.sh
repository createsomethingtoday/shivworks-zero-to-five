#!/bin/bash
set -euo pipefail
ROUND="${1:-r01}"
cd /Users/micahjohnson/Code/create-something-monorepo/packages/shivworks-bones
TMP="build/ps5_${ROUND}"
OUT="cook/stills/ps5_${ROUND}"
mkdir -p "$TMP" "$OUT"

./tools/bones screenshot shivworks --size 1280x720 --play "wait 20f, press F, wait 1.5s" --out "$TMP/P01_s1_gas.png"
./tools/bones screenshot shivworks --size 1280x720 --play "wait 20f, press Tab, wait 2.2s, press Space, wait 1.6s" --out "$TMP/P02_s2_atm.png"
./tools/bones screenshot shivworks --size 1280x720 --play "wait 20f, press Tab, wait 20f, press Tab, press V, wait 6.4s, press G, wait 0.45s" --out "$TMP/P03_s3_garage.png"
./tools/bones screenshot shivworks --size 1280x720 --play "wait 20f, press Tab, wait 20f, press Tab, wait 20f, press Tab, wait 2.8s" --out "$TMP/P04_s4_underpass.png"
./tools/bones screenshot shivworks --size 1280x720 --play "wait 20f, press B, wait 20f, press B, wait 20f, press B, wait 5.8s, press G, wait 0.45s, press G, wait 0.45s, press R, wait 0.4s" --out "$TMP/P05_s5_ecqc.png"
./tools/bones screenshot shivworks --size 1280x720 --play "wait 20f, press B, wait 2.5s" --out "$TMP/P06_s7_vcast.png"
cp "$TMP"/*.png "$OUT/"

# Build 3x2 labeled contact sheet for rapid visual review + measure luminance/contrast per shot
ffmpeg -y \
  -i "$OUT/P01_s1_gas.png" \
  -i "$OUT/P02_s2_atm.png" \
  -i "$OUT/P03_s3_garage.png" \
  -i "$OUT/P04_s4_underpass.png" \
  -i "$OUT/P05_s5_ecqc.png" \
  -i "$OUT/P06_s7_vcast.png" \
  -filter_complex "[0:v]scale=640:360[v0];[1:v]scale=640:360[v1];[2:v]scale=640:360[v2];[3:v]scale=640:360[v3];[4:v]scale=640:360[v4];[5:v]scale=640:360[v5];[v0][v1][v2]hstack=inputs=3[top];[v3][v4][v5]hstack=inputs=3[bot];[top][bot]vstack=inputs=2[grid]" \
  -map "[grid]" -q:v 2 "$OUT/grid_${ROUND}.jpg" 2>/dev/null

python3 - "$OUT" <<'PY'
import sys, os, subprocess
out = sys.argv[1]
print("=== MEASURED PIXEL STATS (YAVG / YMIN / YMAX / SATAVG) ===")
for f in sorted(os.listdir(out)):
    if not f.endswith(".png"): continue
    p = os.path.join(out, f)
    res = subprocess.run(["ffmpeg", "-i", p, "-vf", "signalstats,metadata=print:file=-", "-f", "null", "-"], capture_output=True, text=True)
    vals = {}
    for line in res.stdout.splitlines():
        for k in ("YAVG", "YMIN", "YMAX", "SATAVG"):
            if f"lavfi.signalstats.{k}=" in line:
                vals[k] = line.split("=")[1].strip()
    print(f"  {f:24s} YAVG={vals.get('YAVG','?'):>6s} YMIN={vals.get('YMIN','?'):>4s} YMAX={vals.get('YMAX','?'):>4s} SATAVG={vals.get('SATAVG','?'):>6s}")
PY
