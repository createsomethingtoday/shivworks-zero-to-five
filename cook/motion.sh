#!/bin/bash
set -eu
out="$1"
bin="${2:-build/shivworks}"
shift 2
for id in "$@"; do
  prefix='wait 5f, press B, wait 5f, press B, wait 5f'
  if [ "$id" -ge 31 ] && [ "$id" -le 35 ]; then prefix='wait 4f, press B, wait 3f, press B, press V, wait 2f'; fi
  ready="$prefix, 3x(press G, wait 23f)"
  case "$id" in
    26|31) seq="$prefix, wait 8f";;
    27|32) seq="$ready";;
    28|33) seq="$ready, press X, wait 15f";;
    29|34) seq="$ready, press X, wait 50f";;
    30|35) seq="$ready, press X, wait 50f, hold A 25f";;
    36) seq='wait 15f, press V, wait 15f';;
    37) seq='wait 5f, press Tab, wait 5f, press Tab, wait 5f, press Space, press V, wait 450f';;
  esac
  KIT_MENU=play node cook/capture.mjs "$out" "R$id" 1280x720 "$seq" "$bin"
done
