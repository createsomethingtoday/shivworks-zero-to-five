# The light pass of a room, and one sample a pixel under `taa`

26 December 2026. The scene is `postprocessing_ao` of the versus repository: a room of 50 meshes with lamps and ambient occlusion, `WAY=taa`, 1920x1080. The labs are on its branch `v08/room-light`: `examples/lab.mjs` with `room-variants.mjs` and `past-variants.mjs`.

## Where the light pass goes
GB10, Chrome 151, ms of the card.

| Variant | Rounds | Light pass | Whole picture |
| --- | --- | --- | --- |
| as it is | 3 | 0.725 | 1.399 |
| one sample a pixel | 3 | 0.292 | 0.974 |
| samples not averaged | 3 | 0.541 | 1.141 |
| nothing but the pass | 3 | 0.682 | 1.318 |
| a flat grey | 3 | 0.647 | 1.291 |
| no lamps | 3 | 0.703 | 1.364 |
| no reflection | 2 | 0.680 | 1.391 |
| no look at the occlusion | 2 | 0.692 | 1.355 |
| depth first, then light | 1 | 0.822 | 1.447 |
| three.js, both its passes | 1 | 0.488 | 1.294 |

- **The four samples are the reason.** All shading together is 8 to 9 % of the pass; the rest is the price of filling and averaging four samples.
- With four samples and the same picture less than 10 % is to be had. Depth first, as three.js does it, is slower here.
- The sun's shadow, the largest part in `glass`, does not count in this room.

## What `taa` itself costs
Bounds for its pass on the GB10, 3 rounds, ms by which it ends later than all before it: 0.266 as it was, 0.216 with a pipeline that knows that no smoke or glass is there and keeps one number of depth (built), 0.177 without any depth kept, 0.134 with nothing but two reads, 0.095 with nothing.
On an M4 the built one brought the pass from 1.32 to about 0.81 and the picture from 3.18 to 2.66 ms; there every part left out after that brings 0.04 to 0.06 (`results/judge-m4/room-light` of the versus repository).

- **Still open:** the depth of the last frame is `Frame.scene_depth` of that frame when the scene has the size of the screen. Two of them in turns would save writing it again (0.04 here, 0.06 on the M4), but games and `vgeo` hold that texture in groups of their own.
- **The small passes round it** (0.45 on the M4, three.js 0.15): the copy of the depth is there because of the four samples; tone could go into the pass of `taa` where no glow, lens or effect stands between, which most games have; the smoothing of the occlusion reads finished neighbours. Nothing was built.

In the browser on the GB10 (4 rounds, two of the older build's loud), ms from picture to picture and ms of the card: 1.75 and 1.36 before, 1.70 and 1.31 with it, three.js 1.62 and 0.96.

## Which kit games gain
With `taa` on (`KitDesc.taa`, off by default), native on the GB10, middle of 3 rounds. The cheaper pass needs a late pass in which nothing was drawn.

| | Before | The pass alone | And no clouds where none can stand before anything |
| --- | --- | --- | --- |
| `start_race` | 3.71 | 3.71 | 3.17 |
| `start_third` | 4.84 | 4.85 | 4.81 |
| `show_isle`, without kit | 1.34 | 1.28 | |

`Sky.draw_late` was in the late pass of every kit game with clouds as soon as `taa` was on. `Kit.clear_things` now asks `Kit.clouded` first, as `Kit.whole` does without `taa`. `start_third` still draws flat blended sheets there, and keeps its late pass.

**Outlines:** the shader `front` of the sky reads one depth a pixel. Where that is the sky's, it lays the clouds behind an outline over the outline too. Beneath the clouds that is gone. **Still open:** where a cloud can stand before something, outlines go on being eaten that way.

## One sample a pixel: a prototype, not built
Branch `v08/one-sample`. It is throwaway code: `SAMPLES` is 1 for everything. **Smoke, glass, water, labels and pictures without `taa` are wrong in it.**

**Speed**, native on the GB10, ms of the card with `taa`, middle of 3 rounds: `start_third` 4.85 to 3.82, `start_race` 3.71 to 2.74, `show_isle` 1.32 to 1.00.

**Picture**, 640x400, distance to the truth / flicker (how much that error changes from frame to frame), rms of 0 to 255. The truth is a picture of twice the size; for the wood the mean of 16 pictures shifted within a pixel, as at twice the size other levels of detail are drawn.

| | Four samples | One sample |
| --- | --- | --- |
| room, standing | 4.71 / 0.63 | 3.48 / 0.51 |
| room, slow pan | 6.99 / 7.41 | 6.88 / 7.59 |
| room, fast pan | 7.57 / 10.29 | 7.82 / 10.51 |
| room, a brick moves | 5.11 / 2.12 | 4.36 / 2.35 |
| cut-out leaves, standing | 15.3 / 1.56 | 12.1 / 1.94 |
| cut-out leaves, slow pan | 18.6 / 22.9 | 19.9 / 25.1 |
| wood, upper half (trees), slow pan | 7.79 / 5.90 | 7.72 / 5.73 |
| wood, lower half (grass), standing | 8.92 / 2.58 | 9.52 / 2.80 |
| wood, lower half (grass), slow pan | 11.0 / 14.4 | 11.8 / 15.5 |
| wood, lower half (grass), fast pan | 13.5 / 18.9 | 15.8 / 22.2 |
| **bright bars thinner than a pixel, flicker in a pan** | **18260** | **64886** |
| the same standing, largest jump of a pixel | 29 | 38 |

The last two rows are the sums of the tests in `games/gputest/taa_tests.blood`. Pictures (truth, four, one; standing above, slow pan below, a slightly earlier setting): `pictures/one-sample-bars-leaves.png`, `pictures/one-sample-trees-grass.png`. The bars there are grey and about a pixel wide, not the worst case. three.js did not draw these scenes.

What it needed, for whoever goes on:
- a shift of a whole pixel instead of half, 16 places instead of 8, 3 frames kept in motion instead of 5;
- the test for shadows that pass over speckled ground took the shimmer of leaves for a shadow and threw the past away: 8 of 8 neighbours instead of 6, and twice the threshold. The engine's test for such shadows still passed with that;
- no clamp to the colours around where nothing moves: the bars then jump by 38 instead of 154. Not checked: what this leaves behind where something changes that has neither depth nor motion.

**No cure was found for thin bright bars in a pan.** 5 frames kept bring 48971, 12 bring 31120, but then all else that moves gets worse. Keeping the past wherever only few neighbours changed brings 32842 with 5 frames, and leaves ghosts: the room in a slow pan goes to 7.66 already with 3.

So it is not what `taa` should do, at most a setting that is off by default, for games without fences, cables and rails.
