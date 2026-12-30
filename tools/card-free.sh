#!/bin/sh
# tools/card-free.sh: waits while somebody measures on the graphics card of this machine. `tools/blood test`, `tools/test.sh`, `tools/test-all.sh`, `tools/shot.sh` and every browser of `tools/browser.mjs` ask here first.
# BONES_CARD_LOCK=FOLDER turns it on; without it nothing waits. Whoever measures makes that folder (`mkdir`, so that only one can), puts an empty file NAME.PID into it, with the number of
# the process that measures, and removes both afterwards. What that process starts has its turn and does not wait. A folder whose process is gone counts for nothing, nor does one
# without such a file after 20 minutes. This only waits: it does not hold the card for a test, so look for running tests before you measure.
d=${BONES_CARD_LOCK:-}; [ -n "$d" ] || exit 0
ours() { q=$$; while [ "${q:-0}" -gt 1 ]; do [ "$q" != "$1" ] || return 0; q=$(ps -o ppid= -p "$q" | tr -d ' '); done; return 1; }
held() { # whether others hold it, and `who`
  [ -d "$d" ] || return 1; who=; named=
  for f in "$d"/*; do n=${f##*/}; p=${n##*.}; case $p in ''|*[!0-9]*) continue ;; esac; named=1; ours "$p" && return 1; if ps -p "$p" >/dev/null 2>&1; then who=$n; fi; done
  [ -z "$who" ] || return 0; [ -z "$named" ] || return 1; who="somebody without a name"; [ -z "$(find "$d" -prune -mmin +20 2>/dev/null)" ]
}
told=; while held; do [ -n "$told" ] || echo "waiting: $who measures on the graphics card ($d); BONES_CARD_LOCK= in front of the command goes ahead all the same" >&2; told=1; sleep "${BONES_CARD_LOOK:-2}"; done
