**Which goals can be reached** (Mac mini M4, the same picture): `glass` at 1.2 times three.js over the whole circle is within reach by proposal 1 alone (measured -13 % at its worst view, estimated 1.25 to 1.3 over the circle; it stands at 1.12), though at the sun's side it stays behind (0.95). `show_players` at 1.2 needs about 0.65 to 1.2 ms less of 4.5 to 4.7: proposals 1 to 4 together are estimated to give 0.5 to 0.9, so it is at the edge and **not proven**. `sparks` at 1.2 is **not reachable** with the same picture (its scene pass is 1.69 ms against 1.03 and three.js's spark is one value and one line); level is. `shadowmap_csm` and `postprocessing_ao` with TAA can come to level or a little over. `skinning_instancing` and `meshlets_city` hang on what a value from corner to pixel costs there (proposal 2), and the city on clusters (9). Pictures that stand are not the card's to win. STATE: 27 December 2026, 02:45; all rounds on the RTX 5090 and all rows of the M4 are in but one asked last of the M4 (proposal 2, each value once); what is not measured says "estimated".

# What the graphics card has to do for a picture, and how to ask less of it

Research only, no change to the engine. Branch `v08/research-card` (never to be merged); tools and raw rows on `v08/research-card` of the versus repository, folder `card/`; the M4's rows on versus `bench/judge-m4-card` (5366e42), folders `card/rows` and `card-m4`.
Bones 3a688d87 (`join/0.8`), three.js r188 `WebGPURenderer`. Here: RTX 5090, Linux, Chromium of Playwright 1223, headless, 1920x1080, shared with seven other agents. The M4: Mac mini (Mac16,10), macOS 26.2, Chrome 160 in a window, 1920x1080, five rounds by turns, run by the agent judge-m4 from my scripts.

**The scene pass is where Bones loses, all three times** (M4, each pass left out in turn, ms a picture, Bones / three.js): `glass` 12.66 / 10.65, `sparks` 1.69 / 1.03, `show_players` 2.24 / 1.78. Not the passes round it, not memory, not shadow maps.

## The proposals, ranked by gain for players against work and risk

**1. Put the lit shader together from what the scene has.** *Middling.* **Proven on both cards, the picture the same to the pixel.**
- What: lamps, cloud shadow, occlusion, haze, the search for soft shadows and contact shadows are in every lit shader and are skipped by a number at run time. Bones's solid shader is 57,000 letters, three.js's 21,000. Leave out what a scene does not have, by a few kinds of shader.
- Why it works: on Apple's card a larger shader holds more registers and so runs fewer pixels at once (Apple [A2]); a branch not taken is not free there.
- Gain, **measured on the M4** (`card/spared-variants.mjs`, shader text swapped in the page, scene pass by the card's clock): `glass` at the sun's side **11.82 against 13.57 ms, -13.3 %** (three.js 11.21). Alone: haze -5.2 %, occlusion -3.2 %, lamps -1.5 %, cloud shadow -1.3 %, soft-shadow search and contact shadows nothing. `still` (solid things): -2.3 %, with one of the seven texts not fitting. The picture is the same to the pixel (not compared again on the M4). **On the RTX 5090** (five rounds, headless): `glass` **0.586 against 0.640 ms, -8.2 %** (three.js 0.545), and the picture is the same to the pixel (0 of 2,073,600 differ); `still` -1.5 % (0.211 against 0.216).
- Scenes: every lit one; most where blended or lit pixels fill the picture (glass, players, skinning, csm).
- Could break: more kinds of shader to compile at the start; so few kinds, chosen by what the scene holds, not by thing.
- Test: `node stress/lab.mjs glass --variants card/spared-variants.mjs --pictures DIR`, then the engine's picture tests.

**2. Hand fewer values from corner to pixel.** *Middling.* **Proven on the RTX 5090, and shown from the dear side on the M4.**
- What: Bones hands nine values (29 numbers) for a solid thing and eleven for a blended one, three.js five (15 numbers). Three of the nine (`mid`, `lay`, `spot`) say again what `w`, `n`, `uv`, `local` say, measured at the pixel's middle for steady slopes at edges. A spark of Bones hands five values, one of three.js one (`uv`).
- Why: a card that paints in tiles keeps every corner's values in memory until the tile is painted.
- **Measured on the M4**: three values more for solid things make the scene pass of `still` **3.12 against 2.05 ms, +52 %** (the variant `solid` below, whose pixel does less, not more). In the lab 980,000 triangles of two pixels take 1.43 ms with one value, 2.83 with two, 4.54 with three, 6.56 with four, but 3.95 with six, unexplained. And the M4's earlier rows for sparks: less handed over brings their pass from 2.66 to 2.16 to 2.24 ms (three.js 2.14).
- Gain, **measured on the RTX 5090** (`card/values-variants.mjs`, five rounds, scene pass by the card's clock): each value handed once, three fewer (`once`): `crowd` **0.406 against 0.530 ms, -23.4 %**; `copies` **1.101 against 1.308, -15.8 %**; `still` 0.215 against 0.217, -1.0 % (four rounds). Three empty values more (`more3`): `still` **+22.7 %** (0.267 against 0.217) with the picture the same to the pixel, so it is the handing over that costs and nothing else. On the M4 the gain of `once` is **estimated** at more than here, since three more cost twice as much there; that run is asked for and not in. three.js's scene pass in `crowd` is 0.252 ms.
- Scenes: still, crowd, copies, skinning, meshlets_city, sparks, players. Both cards, Apple twice as much.
- Could break: the doubles are there for steady slopes of textures at the edges of triangles; without them pixels at the edges of triangles differ: at 1920x1080 on the RTX 5090 28,996 of 2,073,600 by at most 2 of 255 in `crowd`, 4,684 by at most 23 in `still`, 176,525 by at most 13 in `copies` (triangles of a pixel's size). So `once` is an upper bound, and the way to the gain is slopes taken from the pixel's own place, or the doubles only where a texture needs them. And it is not straight-line: in `still` three more cost a fifth and three fewer give back a hundredth, so each scene has to be measured.
- Test: `node stress/lab.mjs still --variants card/values-variants.mjs --only base,once,more3 --pictures DIR`.

**3. Half precision in the lit pixel, where the card offers it.** *Middling.*
- What: colours, normals and the lamp sums in `f16` (`enable f16`), places and shadow depths stay whole.
- Why: Apple [A2]: "use half and short for arithmetic wherever you can". **Measured on the M4** in the lab: 32 lamps on every pixel take 1.956 ms against 2.575, **24 % less**, and the picture is off by 0.09 of 255 in the mean, 7 at most.
- Gain in Bones: estimated 10 to 20 % of the scene pass on Apple; nothing on NVIDIA, whose driver here does not offer `shader-f16`.
- Scenes: skinning (lit pixels are 1.07 ms of its 2.45), csm, glass, players. Could break: bands in dark slopes, and wrong places if a place is halved; two texts of the shader to keep.
- Test: lab test E, then the picture tests with the feature on and off.

**4. Fewer and cheaper passes round the scene in `show_players`.** *Middling.*
- What, from the budget below: the depth copied to one sample in a pass of its own (0.22 ms; three.js has no such pass) can be read where the occlusion is made; tone, edges, the finish and the second pass into the window are four whole-picture passes (0.70 ms together; three.js about 0.2 for the same steps) and can be two; what is counted and summed by compute (0.2 ms) costs three.js 0.03.
- Why: Apple [A1]: every pass loads and keeps. **Measured on the M4** in the lab: a whole-picture pass more costs 0.11 ms in `rgba16float`, 0.05 in `rgba8unorm`, 0.29 as a compute pass (RTX 5090: 0.008, and 0.011 as a compute pass).
- Gain: estimated 0.3 to 0.5 ms of 4.5 in `show_players`, 0.3 of 2.66 in `postprocessing_ao` (its small passes round TAA are 0.45 against 0.15).
- Could break: nothing in the picture if the steps stay the same; the order of passes is touched.
- Test: `card/leave-out.mjs` before and after.

**5. One sample in the room when TAA is on.** *Small.* three.js's example draws one sample with TAA, Bones four. Rows of another machine (GB10, `notes/next/room-light.md`): one sample 0.292 against 0.725 ms for the room's light pass; the M4's lab: one sample halves a cheap solid pixel (0.131 against 0.250 ms). With 4 this brings `postprocessing_ao` with TAA from 0.85 to about level or 1.1 (estimated). It is what the other side draws, so no loss.

**6. Sparks: one value, a cheap pixel, moved 60 times a second.** *Small.* Apple only: on the RTX 5090 Bones's sparks are ahead by the card's clock (scene pass 0.130 against 0.157 ms, all passes 0.173 against 0.187, five rounds). M4: scene pass 1.69 against 1.03 ms, and Bones's compute passes that count and pack the sparks 0.25. Cheaper pixels and less handed over end close to three.js in the earlier rows. three.js moves them 60 times a second, Bones in every picture. Together about level. **Not** by compute, by half size or after the samples are joined: all slower on the M4 (2.66, 1.64, 1.88 against 1.30 ms).

**7. Large blended things after the samples are joined.** *Middling, and another picture.* Lab: 64 panes take 1.65 against 2.26 ms on the M4 (0.73), 0.303 against 0.435 ms on the RTX 5090 (0.70). But edges of panes are then not smoothed and a pane cuts a solid edge by the pixel: a gain by drawing less, so only if that is said and wanted. Wrong for sparks (1.45 times as long on the M4).

**8. What in finding the cascade is dear: not known yet.** The M4's earlier rows put 2.71 of the 4.22 ms of a pane's shadow on finding the cascade and the place in it. My guess, the four matrices a pixel, was wrong (see "tried"). three.js picks the cascade by the depth from the eye and multiplies once (`examples/jsm/csm/CSMShadowNode.js`); that way is still untried here, and it moves the edge between two cascades, so it is another picture unless both tests are kept.

**9. Clusters with levels of detail and a visibility buffer for very many small triangles.** *Large.* Burns and Hunt [P1], Karis [P2]; three.js r188 has both as an experiment (`examples/jsm/pipelines/`), and it is what `meshlets_city` loses to (14.5 against 9.75 ms). On Apple the card already removes hidden surfaces, so the gain is in triangles left out and in values not handed over (proposal 2), not in overdraw.

## A budget by pass for the M4
`card/leave-out.mjs` leaves one pass at a time out of the running page (the pass is begun on a target of one pixel and its calls are dropped) and so prices each pass where the card's own clock is of no use. M4, five rounds, at most two pictures on their way on both sides (judge-m4's gate), ms a picture; the costs do not add up to the picture, since passes overlap. Rows: `card/rows/leave-out-players-gate-m4.txt`, `leave-out-stress-m4.txt`.

| `show_players` in play | Bones | three.js | to be 1.2 ahead (estimated) |
| --- | --- | --- | --- |
| the whole picture | 4.47 | 4.59 | 3.83 |
| the scene, four samples | 2.24 | 1.78 | 1.85: proposals 1 to 3 |
| occlusion at half size, and softening it | 0.26 + 0.04 | 0.45 | as it is |
| depth copied to one sample | 0.22 | – | 0.05: read where the occlusion is made |
| tone / edges / finish / second pass into the window | 0.28 / 0.10 / 0.14 / 0.19 | 0.16 / 0 / 0.05 / – | 0.45 in two passes |
| glow and the sky's light | 0.2 (compute) | 0.5 (eleven draw passes) | as it is |
| counting, summing, exposure by compute | 0.2 | 0.03 | 0.1 |
| shadow maps | under 0.1 | 0.15 | as it is |
| sum of the passes | 3.22 | 2.86 | 2.6 |

In the judged run (free, in motion) it stood at 4.73 against 4.23, where 1.2 means 3.53: the same steps would have to give 1.2 ms, more than is estimated here. So `show_players` at 1.2 is at the edge.

| `glass` | Bones | three.js | to be 1.2 ahead |
| --- | --- | --- | --- |
| the scene pass at the sun's side (T=3) | 13.63 | 11.21 | 9.34; with proposal 1 it is 11.82 (measured) |
| the scene pass across the sun (T=19) | 9.15 | 12.43 | reached: 1.36 |
| the whole circle, judged run | 10.51 | 11.79 | 9.82; with proposal 1 estimated 9.1 to 9.3 |
| all other passes | 0.05 | 0.2 | – |

In `glass` everything is the lit pixel of a pane: of the 13.6 ms the sun's shadow is 4.2 (the M4's earlier rows), haze 0.7, occlusion 0.4, lamps and cloud shadow 0.2 each though the scene has none of the four.

| `sparks` | Bones | three.js |
| --- | --- | --- |
| the whole picture | 2.96 | 1.93 |
| the scene pass | 1.69 | 1.03 |
| compute: counting and packing the sparks | 0.25 | – |
| tone | 0.08 | 0.10 |

## The lab on the Mac mini M4 (measured, not by me: agent judge-m4)
`card/card-lab.mjs`, no engine, only WebGPU. Mac mini M4, Chrome 160 in a window, 1920x1080, five rounds by turns, the middle; time is what the card needs to finish pictures sent one after the other (its own clock is of no use there). Rows: versus `bench/judge-m4-card` 17adada, `card/rows/card-lab-m4.txt`, `values-m4.txt`. "Off by" is the mean distance of the picture from the first way, of 255.

| What | ms | Says |
| --- | --- | --- |
| Four small steps over the whole picture: four passes / one pass / four passes in `rgba8unorm` / four compute passes | 0.432 / 0.105 / 0.258 / 1.157 | **a whole-picture pass more costs 0.11 ms** in `rgba16float`, 0.05 in `rgba8unorm`, and **0.29 as a compute pass** |
| 64 blended panes: four samples / one / after the samples are joined / half size / `rgba8unorm` / `rg11b10ufloat` | 2.26 / 1.59 / 1.65 / 0.52 / 2.39 / 2.26 | four samples cost blending 30 %; smaller formats bring nothing; half size is another picture (off by 0.18) |
| 200,000 sparks of 2 to 8 pixels: four samples / one / after the join / half size / by compute | 1.30 / 1.09 / 1.88 / 1.64 / 2.66 | every other way of drawing small sparks is **slower** there |
| 480 solid sheets 30 deep, cheap pixel: nearest first / farthest first / one sample / samples and depth kept | 0.250 / 0.254 / 0.131 / 0.272 | the order is nothing, as Apple says [A1]; four samples double a cheap pixel; keeping the samples costs 9 % |
| the same, dear pixel: nearest / farthest / farthest with depth before | 1.807 / 1.811 / 2.070 | **a depth pass costs 15 % and gains nothing** |
| 32 lamps on every pixel: whole precision / half | 2.575 / 1.956 | **half precision: 24 % less**, off by 0.09 (7 at most) |
| 980,000 triangles of two pixels handing 1 / 2 / 3 / 4 / 6 / 10 values of four numbers to the pixel | 1.43 / 2.83 / 4.54 / 6.56 / 3.95 / 6.08 | values are dear where triangles are tiny, but four dearer than six is unexplained: no rule from it yet. On the RTX 5090: 0.177 / – / – / 0.255 / – / 0.430 |

What follows for Bones against three.js, read from both sides' shader texts (`card/texts.mjs`): Bones hands **nine values (29 numbers)** from corner to pixel for a solid thing and eleven for a blended one, three.js **five (15 numbers)**; three of Bones's nine say again what three others say, once inside the triangle and once at the pixel's middle, for steady slopes at edges. Bones's lit shader is 57,000 letters, three.js's 21,000. And Bones makes its glow and exposure by compute passes, three.js by draw passes. What each is worth is in proposals 1, 2 and 4.

## The lab on the RTX 5090
The same lab, headless, 1920x1080, five rounds, ms (`card/rows/turn-c-5090.txt`).

| What | ms | Against the M4 |
| --- | --- | --- |
| four whole-picture passes / one / four in `rgba8unorm` / four compute passes | 0.066 / 0.041 / 0.046 / 0.075 | a pass more costs 0.008 ms, a fourteenth of the M4's; compute hardly more than a draw pass |
| 64 blended panes: four samples / one / after the join / half size / `rgba8unorm` / `rg11b10ufloat` | 0.435 / 0.281 / 0.303 / 0.113 / 0.240 / 0.408 | the same shares as on the M4, but `rgba8unorm` halves it here and brings nothing there (and the picture is off by 1.6) |
| 200,000 sparks: four samples / one / after the join / half size / by compute | 0.140 / 0.107 / 0.128 / 0.137 / 0.329 | compute is 2.4 times as long here too |
| solid sheets, cheap pixel: nearest first / farthest first / one sample | 0.057 / 0.345 / 0.097 | **the order is everything here and nothing on the M4** |
| dear pixel: nearest / farthest / farthest with depth before / nearest with depth before | 0.073 / 1.357 / 0.210 / 0.092 | a depth pass saves a badly ordered scene here; on the M4 it only costs |
| 32 lamps a pixel, whole precision | 0.095 | no `shader-f16` on this driver |
| 980,000 small triangles handing 1 / 4 / 10 values | 0.177 / 0.255 / 0.430 | values cost here too, a tenth of what they cost on the M4 |

## What earlier rows already say about each loss (not measured by me)
All on the Mac mini M4, 1920x1080, Chrome in a window; versus `bench/judge-m4`.

| Scene | Bones / three.js, ms a picture | What the rows say the difference is |
| --- | --- | --- |
| `show_players` in motion | 4.73 / 4.23 (0.89); standing 4.17 / 4.23 | `demos/players/NOTES.md` says 39 draw passes and 10 compute passes against 20 and 1; counted now in play (`card/census.mjs`, RTX 5090) it is 11 draw passes and 6 compute passes with 26 dispatches against 20 and 1, and 2.4 million corners against 4.0 million |
| glass, whole circle | 10.51 / 11.79 (1.12) after `v08/blended` | lit pixel of a pane: the sun's shadow was 4.2 of 14.4 ms from the dear side, finding the cascade 2.7 of them (`blended/README.md`) |
| sparks | 2.92 / 2.28 (0.78) after `v08/blended` | the picture without sparks 0.66 against 0.43; the sparks themselves 2.00 against 1.71; Bones moves them in every picture, three.js 60 times a second |
| `postprocessing_ao` with TAA | 2.66 / 2.27 (0.85) | the small passes round TAA 0.45 against 0.15; four samples against one in the room |
| `shadowmap_csm` | 1.04 / 0.93 (0.89) | scene pass 0.52 against 0.31 though three.js also draws 0.41 of shadow maps: the lit pixel |
| `skinning_instancing` | 2.45 / 1.67 (0.68) | lit pixels of the dancers: a plain colour saves Bones 1.07 ms and three.js 0.09; with one sample the gap falls from 0.82 to 0.33 (`fixed-cost/README.md`) |
| `meshlets_city` | 14.5 / 9.75 (0.67) | three.js's visibility buffer with clusters, levels of detail and hidden clusters left out |

Two causes run through all of them: **what one lit pixel and its corners cost on Apple's card** (skinning, csm, glass, players, sparks) and, less, **the small passes round the scene** (players, ao).

## Tried, and it brought nothing
- **The place in the sun's four shadow maps worked out at the corners and handed over** (`card/seat-variants.mjs`; picture the same but for one pixel by 1 of 255): **slower on the M4**: `glass` +2.3 % for blended things, +3.8 % and +2.0 % with solid ones too (sun's side and across), `still` +52 %. The four matrices a pixel are not what is dear, and three values more from corner to pixel are (proposal 2). On the RTX 5090 (five rounds) nothing either: `glass` 0.637 against 0.636 ms for blended things, 0.641 with solid ones, `still` +22.6 %; the picture differs in 2 of 2,073,600 pixels by 1.
- **Sparks by compute into a buffer**: 2.05 times as long as triangles on the M4, 2.36 times on the RTX 5090.
- **Small sparks at half size**: 1.26 times as long on the M4, and the picture is off by 3.
- **Sparks after the samples are joined**: 1.45 times as long on the M4 (a pass more costs more than the samples save).
- **Smaller formats for blended things**: `rgba8unorm` 1.05, `rg11b10ufloat` 1.00 on the M4, and in the second the picture is off by 9 of 255 in the mean after 64 layers. On the RTX 5090 `rgba8unorm` takes 0.55 times as long, but the picture is off by 1.6 and the range is gone.
- **Depth first and nearest first on Apple**: farthest first costs nothing there (0.254 against 0.250 ms, dear pixel 1.811 against 1.807) and a depth pass costs 15 % more: Apple's card removes hidden surfaces itself [A1]. On the RTX 5090 farthest first costs a dear pixel 1.357 against 0.073 ms and a depth pass brings it to 0.210, so the order and `gfx.DepthFirst` stay right there; with the nearest first a depth pass costs a quarter more (0.092).
- **Deferred shading, variable rate of lighting**: WebGPU offers neither tile memory nor rates, see the table.
- **Blended things without order (WBOIT)**: two more targets at four samples on a card where a pass's memory is the price, and another picture.
- **Upscaling over time**: draws fewer pixels, so it is no gain by our rule.
- **Memory traffic as the reason for glass and sparks**: counted, and it is the other way round: three.js keeps 111 MB of samples a picture and loads 32 again, Bones keeps 16.

## What was built of it, and what it brought (27 Dec 2026)

**Proposal 1 is built** (branch `v08/lit-spare`). Lamps, fog and air, the shadow of clouds and occlusion are parts of `gfx.PRELUDE` (`lamps`, `haze`, `clouds`, `occlusion`), there from the start, left out in a browser when the start is over and had none of them, asked for gently when a scene gains one later. No game changes a line.
- **RTX 5090** (Chromium without a window, 1920x1080, scene pass by the card's clock, middle of five by turns, ms, before → with it; rows in versus `lit/lab.jsonl`): `glass` 0.597 → 0.554 (-7.3 %, three.js 0.544), `kinds` 0.209 → 0.193 (-7.3 %, three.js 0.248), `crowd` 0.259 → 0.242 (-6.6 %), `still` 0.217 → 0.211 (-2.4 %), `lights`, which keeps its lamps, 0.414 → 0.405 (-2.4 %), `copies` 0.900 → 0.888 (-1.3 %). The pictures are the same to the pixel in glass, crowd and copies; in still two pixels, in kinds and lights one differ by one step of 255 in one colour, the same pixels in every run, while each build is the same as itself to the pixel: taken for the order of sums the card's compiler chooses in the shorter shader, not proven.
- **M4** (measured by agent judge-m4; Chrome 160, 1920x1080, scene pass by the card's clock, five rounds, from 2 s on, 1cffa2ef5 against b5cd89056, whose shaders are those of the last commit): `glass` at the sun's side 13.468 → 11.686 (-13.2 %; three.js 11.209, so still 4 % behind), `glass` across 9.193 → 7.499 (-18.3 %; three.js 12.426), `kinds` 2.401 → 2.188 (-8.9 %), `crowd` 3.544 → 3.257 (-8.1 %), `copies` 7.266 → 6.707 (-7.7 %), `still` 2.048 → 1.999 (-2.5 %), `lights` 4.891 → 4.811 (-1.7 %). At most 12 pixels differ, by 1 of 255. The lab had said -13.3 % for glass: it held.
- **A game with lamps, a sky system, fog and occlusion gains nothing.** That is every starter and `show_players`: they make the shaders they made before (`start_third` 91 pipelines on a first visit and 92 on a second, `show_players` 99 and 96) and their scene pass is what it was.
- **Only Chromium gains.** The host leaves no part out once pipelines are being made where making one holds up the page (Safari, Firefox), and what a visit left out late is not kept for the next. Both need a change in `host.js`, which was not this piece's to touch: the next visit could then begin with the lean shaders, in every browser.
- **What the start taught, three times, each time by a turn at the card and not by a test.** (1) Left out at the first picture: a starter's lamps come a few pictures later, so every lit shader was made twice (`show_players` 99 → 109 pipelines, first picture 1923 → 2341 ms). (2) Left out after a second of pictures without the thing: wrong clock, for on a first visit the tier begins on Low, without occlusion, and climbs later. The rule now: a start is over after 120 pictures that drew with no pipeline for the first time (`rhi.Cmd.newest`) and kept their tier. (3) The fault that stayed through both, eight pipelines more in the middle of the first visit of `show_players` and a longer picture where the tier climbs, was neither: when a thing first came the frame asked `rhi.part_there`, and that call makes the host make again at once whatever waits for it, which in a start is much. A visit that left no part out now asks nothing. Two guesses at this cause were wrong and cost two turns; counting what the page does in the one picture (`lit/work.mjs`: pipelines, shader texts, writes to buffers and to localStorage) found it in one.
- **The start as it is** (212852fda; RTX 5090, by turns; rows in versus `lit/start.jsonl` and `lit/work.jsonl`). First picture, ms, before → with it, first and second visit: `show_players` 1131 → 1127 and 450 → 454, `start_third` 1025 → 1014 and 490 → 498, `glass` 258 → 257 and 145 → 146, `kinds` 379 → 382 and 170 → 172. Pipelines: `show_players` 99 = 99 and 96 = 96, `start_third` 91 = 91 and 92 = 92; `glass` 33 → 36 and `kinds` 33 → 35, 32 → 34, the shaders without the parts, asked for 1.9 to 2.05 s after the first picture with no stop then. `show_players` has a picture of 50 ms where its tier climbs, 0.93 s after the first, before the change as with it (middle of eight at a load of 1.4: 50.0 and 49.7 ms; six of eight visits each); in it the page does the same work on both sides, and in the second around it one write to localStorage more (the host notes that the game asked for `occlusion` in play). At a load of 40 to 88 the same picture fell on one side of 34 ms or the other by chance, which looked like a fault of the change in 31 of 36 visits against 13: times of a start need a calm machine.
- **The same picture by feature** (212852fda against 1cffa2ef5; `examples/equal.mjs`): 0 pixels apart with the thing there from the start (lamps, colours, fog, height, hues, glow, mirror, wet, room, panel, many lamps, occlusion), coming at picture 60, before anything is left out (lamps, fog, height, hues, occlusion), and coming at picture 300, after its part was left out (lamps, fog, height, hues, many lamps, occlusion; looked at at picture 700). No new stop when a sky and lamps come after their parts were left out (`examples/dawn.mjs`, three first and three second visits a side in both orders, longest picture in ms, before | with it): after the sky 35.9, 36.2, 35.9 | 38.5, 35.4, 35.6 on a first visit and 28.8, 27.7, 30.2 | 27.6, 27.1, 26.8 on a second; after the lamps 29.5, 27.0, 26.9 | 27.9, 27.7, 27.1 and 17.0, 17.2, 17.1 | 17.5, 17.0, 16.9.
- Not done: the drawn look (`ink`) works out its own haze whatever the scene has; lamps that come after their part was left out are dark until every shader has it and then there at once, while fog and occlusion fade in over 0.4 s.

**Proposal 2 is not built in, and should not be as it was proposed.**
- The gain of `once` on the RTX 5090 (crowd -23 %, copies -16 %) did not come from three values fewer. It came from one place in a pixel instead of two: Bones hands `w`, `n`, `uv`, `local` at the centroid, for edges under several samples, and `mid`, `lay`, `spot` at the pixel's middle, for steady slopes. A shader that reads both makes the card work out both places for every pixel; `once` read everything at one. That changes the pixels at the edges of triangles (M4: crowd 28,856 pixels by up to 2, still 4,619 by up to 23, copies 175,738 by up to 13), so it is another picture and stays out. A way to one place with the same picture was not found: the slopes need the middle, the edges need the centroid.
- What can be had with the same picture: things without textures hand over only what their shader reads, 16 numbers and not 29 (branch `v08/lit-spare-two`, ab6f9f235; the picture is the same to the pixel in five scenes). On the RTX 5090 it brings nothing (crowd 0.479 → 0.480, copies 1.256 → 1.246, glass 0.591 → 0.592, still 0.211 → 0.212, kinds 0.346 → 0.343): that driver drops what a shader does not read by itself. On the M4, where a tile keeps what a corner hands over, it brings nothing either (judge-m4: glass 11.692 against 11.689 ms, kinds 2.187 against 2.188, and so in all five). The rule agreed was two of five scenes with 5 %: it stays out for good.

**Proposal 3 (half precision) as an experiment** (branch `v08/lit-half`, f73c4ce95, not to be joined as it is). The colours of a surface and the light around it are summed in f16 where the card offers `shader-f16`; places, depths, shadows, the highlight and the lamps stay f32. It is one shader text: the host gives three small functions the other type, so nothing is sent twice (0.8 KB more, compressed). **It brings nothing on the M4** (judge-m4, f16 in seven of eight shader texts): glass +0.4 %, kinds -0.1 %, crowd +0.2 %. Closed. The turn on the RTX 5090 says nothing: its shaders were whole (same times, same pictures), probably because a game hands over its shaders before the device is there, so the host did not know yet what the card offers and skipped the swap; judge-m4's first run had the same. Whoever tries again must switch the text when the module is made for the card, not when it is handed over.

## What the vendors and the papers say, and whether it holds on Apple and on NVIDIA

| Technique | Source | On Apple (tiles, hidden surfaces removed by the card) | On NVIDIA (draws at once) | In WebGPU today |
| --- | --- | --- | --- | --- |
| Fewer passes; load and keep only what is needed | Apple [A1]: "load and store actions are executed for each render pass so you can minimize load and store traffic by reducing the number of render passes" | the first rule | small | yes |
| Depth first (prepass) | Apple [A1]: "if you only perform a depth pre-pass for performance, then hidden surface removal serves the same purpose on Apple GPUs" | no gain, costs all corners twice | gain where the pixel is dear and the order bad | yes (`gfx.DepthFirst` exists) |
| Nearest first | the same talk: "opaque draws can be in any order" | no gain | gain | Bones does it |
| Half precision in shaders | Apple [A2]: "use half and short for arithmetic wherever you can"; halves are free to convert and save registers | gain expected in large shaders | none expected, the card computes in 32 bits | `shader-f16` |
| Samples joined at the end of the pass, never kept | Apple [A1] ("store action improvement … multi-sampled apps"), Arm [R1] | must | small | Bones does it (`bones_weigh`) |
| Deferred shading inside a tile | Apple [A3]: programmable blending and tile shaders keep the G-buffer in tile memory | large, but only in Metal | – | **not offered**: a G-buffer must go to memory and back, so forward with clusters [P3] stays right |
| Visibility buffer | Burns and Hunt [P1], Karis [P2] | one lighting a pixel however small the triangles; the card already removes hidden surfaces, so the gain is in small triangles and four samples only | the same, and less overdraw | yes, with compute; three.js r188 has one as an experiment |
| Blended things without order (WBOIT) | McGuire and Bavoil [P4] | two more targets at four samples: more memory traffic, not less | saves the sorting on the thread only | yes; another picture |
| Sparks at half size | Cantlay, GPU Gems 3 [P5] | for large soft puffs; a spark of 2 to 8 pixels gains nothing | the same | yes |
| Points by compute | Schütz, Kerbl, Wimmer [P6] | no triangles to sort into tiles | no triangle setup | yes, with atomics |
| Shadow maps kept and scrolled | Acton [P7] | fewer passes with large depth targets kept | fewer corners | yes; Bones draws far cascades every 2nd and 4th picture, and none while nothing moves |
| Variable rate of lighting | Drobot [P8] | – | hardware has it | **not offered** |
| Upscaling over time (FSR 2 kind) | AMD [V1], Karis [P9] | fewer pixels lit; one more pass | the same | yes, in WGSL; draws less, so it is no gain by our rule |
| Subgroups | WebGPU [W1] | for compute that counts and packs | the same | feature `subgroups` |

## How it was measured
- `card/card-lab.mjs`: no engine, the same work sent in several ways by turns, the picture of each way set against the first.
- `card/census.mjs`: passes, targets, what is loaded and kept, calls and corners of a picture of any page. `card/texts.mjs`: the shader texts of both sides.
- `card/leave-out.mjs`: what a pass costs, by leaving it out of the running page. It worked on the M4 in a window. **Headless on the RTX 5090 it failed**: with the gate the pages ran at 6 to 400 ms a picture and the costs are noise (`card/rows/turn-b-5090.txt` and `leave-out-5090-void.jsonl`, kept as void).
- `stress/lab.mjs` of versus `v08/blended` with `card/*-variants.mjs`: the real page with a changed shader text, by turns with the unchanged one, pictures compared pixel by pixel.
- Every number of mine is the middle of five rounds by turns unless it says otherwise; what the M4 says was run there by judge-m4, five rounds too. The RTX 5090 was shared, with a load of 20 to 50 on its 24 cores while the turns ran, the measuring on cores of its own.

## Sources
- [A1] Apple, WWDC 2020, session 10632, "Optimize Metal Performance for Apple silicon Macs": https://developer.apple.com/videos/play/wwdc2020/10632/
- [A2] Apple, WWDC 2016, session 606, "Advanced Metal Shader Optimization": https://developer.apple.com/videos/play/wwdc2016/606/
- [A3] Apple, "Tailor your apps for Apple GPUs and tile-based deferred rendering": https://developer.apple.com/documentation/metal/tailor-your-apps-for-apple-gpus-and-tile-based-deferred-rendering ; and "Load and Store Actions" in the Metal Best Practices Guide: https://developer.apple.com/library/archive/documentation/3DDrawing/Conceptual/MTLBestPracticesGuide/LoadandStoreActions.html
- [R1] Arm GPU Best Practices Developer Guide: https://developer.arm.com/documentation/101897/latest/
- [P1] Burns, Hunt, "The Visibility Buffer: A Cache-Friendly Approach to Deferred Shading", JCGT 2013: https://jcgt.org/published/0002/02/04/
- [P2] Karis, "Nanite, A Deep Dive", SIGGRAPH 2021: https://advances.realtimerendering.com/s2021/Karis_Nanite_SIGGRAPH_Advances_2021_final.pdf
- [P3] Olsson, Billeter, Assarsson, "Clustered Deferred and Forward Shading", HPG 2012: https://www.cse.chalmers.se/~uffe/clustered_shading_preprint.pdf
- [P4] McGuire, Bavoil, "Weighted Blended Order-Independent Transparency", JCGT 2013: https://jcgt.org/published/0002/02/09/
- [P5] Cantlay, "High-Speed, Off-Screen Particles", GPU Gems 3, chapter 23: https://developer.nvidia.com/gpugems/gpugems3/part-iv-image-effects/chapter-23-high-speed-screen-particles
- [P6] Schütz, Kerbl, Wimmer, "Rendering Point Clouds with Compute Shaders and Vertex Order Optimization", 2021: https://arxiv.org/abs/2104.07526
- [P7] Acton, "CSM Scrolling", SIGGRAPH 2012: https://advances.realtimerendering.com/s2012/insomniac/Acton-CSM_Scrolling(Siggraph2012).pdf
- [P8] Drobot, "Software-based Variable Rate Shading in Call of Duty: Modern Warfare", SIGGRAPH 2020: https://advances.realtimerendering.com/s2020/
- [P9] Karis, "High Quality Temporal Supersampling", SIGGRAPH 2014: https://advances.realtimerendering.com/s2014/
- [V1] AMD FidelityFX SDK (FSR 2 and 3): https://github.com/GPUOpen-LibrariesAndSDKs/FidelityFX-SDK
- [W1] WebGPU: https://www.w3.org/TR/webgpu/
- three.js r188: `src/renderers/webgpu/WebGPUBackend.js` (what is loaded and kept, lines 966 to 1068), `examples/jsm/pipelines/MeshletDrawingPipeline.js`, `VisibilityBufferDrawingPipeline.js`.
