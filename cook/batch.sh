#!/bin/bash
set -eu
out="$1"
bin="$2"
shift 2
for id in "$@"; do
case "$id" in
01) set -- 1024x640 'wait 30f' play;;
02) set -- 1280x720 'wait 5f, press B, wait 32f' play;;
03) set -- 800x600 'wait 10f, press Enter, wait 20f, press H, wait 10f' play;;
04) set -- 1024x640 'wait 35f' title;;
05) set -- 1024x640 'wait 15f, press Enter, wait 20f, press Esc, wait 16f' title;;
06) set -- 800x600 'wait 20f, press Down, press Enter, wait 22f' title;;
07) set -- 960x540 'wait 20f, press Enter, wait 18f, press R, wait 40f' title;;
08) set -- 960x540 'wait 10f, press M, wait 25f, press H, wait 12f' play;;
09) set -- 1440x900 'wait 5f, press B, wait 5f, press B, wait 92f' play;;
10) set -- 960x540 'wait 10f, press B, wait 24f' play;;
11) set -- 800x600 'wait 10f, press Enter, wait 18f, press Esc, wait 12f, press Down, press Enter, wait 14f, press Esc, wait 15f' title;;
12) set -- 1024x640 'wait 15f, click 155 416, wait 15f, click 490 284, wait 25f' title;;
13) set -- 1280x720 'wait 12f, press Enter, wait 15f, press R, wait 30f, press Enter, wait 30f' title;;
14) set -- 1280x720 'wait 10f, press Enter, wait 10f, press Tab, press Space, wait 10s' title;;
15) set -- 960x540 'wait 15f, press Down, press Enter, wait 22f' title;;
16) set -- 1024x640 'wait 15f, press Down, press Down, press Enter, wait 15f' title;;
17) set -- 1280x720 'wait 12f, press Enter, wait 15f, press R, wait 30f' title;;
18) set -- 800x600 'wait 15f, press Enter, wait 20f, press B, wait 5f, press B, wait 90f' title;;
19) set -- 960x540 'wait 10f, press B, wait 24f, press H, wait 12f' play;;
20) set -- 1024x640 "wait 15f, click 155 416, wait 12f, press Esc, wait 17f" title;;
21) set -- 1024x640 "wait 15f, press Enter, wait 20f, press R, wait 28f, press Enter, wait 20f, press Esc, wait 15f, click 494 305, wait 20f" title;;
22) set -- 1024x640 "wait 15f, click 155 469, wait 18f" title;;
23) set -- 1024x640 "wait 15f, click 155 416, wait 12f, press Enter, wait 20f" title;;
24) set -- 1024x640 "wait 15f, click 155 416, wait 12f, click 494 160, wait 32f" title;;
25) set -- 1024x640 "wait 15f, press Enter, wait 20f, press R, wait 55f, click 380 554, wait 24f, click 155 416, wait 14f" title;;
esac
KIT_MENU="$3" node cook/capture.mjs "$out" "R$id" "$1" "$2" "$bin"
done
