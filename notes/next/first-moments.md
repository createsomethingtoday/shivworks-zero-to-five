# The first moments of a page: keys and stops after the title

Work of the night to 27 December 2026 on `v08/first-moments`, on a Mac mini M4 with Chromium 160 without a window. What was changed is in the engine; this page has the numbers and what is left.

## Can the fault be seen here?
Lost keys: yes, always. The stop of 1.3 to 3 s after the title: no. The worst stop here was 0.6 s, once; mostly it was 0.1 to 0.3 s. macOS keeps compiled Metal shaders for each browser outside its profile, so an empty profile is not a first visit: a copy of the browser under a name of its own was used, and its store emptied before every round.

Two games, `tools/bones new` with `third` and `top`. Enter 0.3 s after the first picture, then W held. Each number is one visit; `new` below is the branch before `v08/calm-parts` came in.

| First visit | longest stop after the first picture, ms | first picture, ms |
| --- | --- | --- |
| third, 0.7.0 | 102 202 115 97 101 117 | 4204 4019 3967 3775 3524 3461 |
| third, `join/0.8` | 102 82 334 289 349 101 110 293 100 98 101 | 4068 3865 4113 3725 3792 3845 3698 3765 3637 3502 3688 |
| third, new | 118 99 107 221 98 | 4085 3961 3810 4252 3808 |
| top, 0.7.0 | 145 248 185 130 100 120 | 3101 2711 3765 2758 2788 2701 |
| top, `join/0.8` | 137 135 125 115 185 78 315 101 234 135 194 | 2872 2784 3353 2844 2843 2816 2946 3077 2994 2866 2739 |
| top, new, by another meter | 36 34 48 | 3343 3031 2677 |

With `v08/calm-parts` merged, a later run, both sides by turns:

| First visit | longest stop, ms | all stops together, middle, ms | first picture, ms |
| --- | --- | --- | --- |
| third, `join/0.8` | 96 100 102 | 270 | 3834 3878 3637 |
| third, merged | 95 99 103 | 192 | 3850 3956 4019 |
| top, `join/0.8` | 100 116 234 93 | 365 | 3197 2933 2987 2897 |
| top, merged | 184 86 100 98 | 100 | 3113 2970 3303 3046 |

So the longest single stop is hardly shorter in the middle; there are fewer of them, and those in the midst of play are gone. The 34 to 48 ms of `top` did not come again.

Second visit: `third` 38 ms before and 52 after, `top` 35 and 37, one visit each.

## What stood still, and what was done
1. **The browser's own shader for the fade of the loading picture**, 0.1 to 0.3 s in the first pictures of the game. The loading picture now has `opacity: .996` from the start, so that shader is made behind it. In one trial of three rounds the stops of `top` fell from 151 to 273 ms to 34 to 48; a later run did not show that again.
2. **Four pipelines at once beside the game**, 0.12 to 0.24 s, 1 to 2 s after the first picture. No picture waited for them; the Mac's compiler holds up the page all the same. Now one at a time there, with a rest of half its time. Nothing changed for that on other systems.
3. **The small ones of the first particles** would hold up the game when it needs them all at once. On a Mac they are made behind the loading picture, beside the last large ones. The price: a first picture some 0.1 to 0.2 s later.
4. A tier of `app.Quality` waits until its pipelines are there.

## Left
- One stop of about 0.1 s is left between the first picture and the second, in both games. In two of three visits to `third` the game itself had no gap then: only the page showed nothing new. The last pipelines from behind the loading picture are still being compiled at that moment. Whether they are the cause was not tried; the next step is a visit without them.
- The 1.3 to 3 s are not explained. Whoever has seen them: `node tools/bench-loading.mjs --cold --detail --keys=Enter,KeyW GAME` on that machine lists every pipeline and every stop.
- Not measured with a window, on another Mac, on Windows or Linux, nor in Safari and Firefox.
- A browser that has no graphics card, and one with WebGL2, compile in another way; nothing was changed there but the keys.

## Tests
All of it on the merged state, 27 December, 02:40 to 02:53: `tools/test.sh check lint web-host web-profile no-adapter webgl2 tiers playtest host app input kit rhi gfx stage`, 228 of 228 tests and nine suites; in the browser `starter`, `start_third`, `start_top`, `start_tiles`, `start_first`.
