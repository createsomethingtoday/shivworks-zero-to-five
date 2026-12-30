# The first picture of a plain page in the sun: half of its lit shader is for things it does not have

Measured on 26 December 2026 on an RTX 5090 (Linux, Chrome, WebGPU), page `shadowmap_csm` of the versus repository: boxes on a floor, one sun with four shadow maps, no lamp, no texture, no fog. It starts later than the plain page of three.js 0.188: 317 ms to the whole picture against 280 (first visit, middle of 5). The first picture waits for one pipeline, the lit shader, 179 ms.

## Letters say little, parts say more

The text has 57,020 letters, that of three.js 16,569. But some 36,000 of ours are blanks, where comments and left-out parts were. Code that the entries reach: **20,958 letters against 16,005**. Time does not follow letters either: the search for soft shadows costs nearly three times as much per letter as the lamps.

So single parts were taken out of the shader and the rest compiled, eleven times by turns (`examples/cut.mjs` in versus, rows in `bench/loading/cut-shadows.jsonl`). The whole shader takes 127 ms there, that of three.js 57 to 61.

| Part this page does not use | Letters of code | ms less without it |
| --- | --- | --- |
| lamps | 2,161 | 17 |
| search for the width of soft shadows (`Post.soft_sun`) | 762 | 16 |
| shadow filter of see-through surfaces (`bones_shadow_veiled`) | 2,023 | 9 |
| ambient occlusion | 806 | 7 |
| fog and haze | 1,288 | 6 |
| shadow of clouds | 423 | 2 |
| texture maps in `shade` | 942 | not clear: 120 to 216 ms from run to run |
| **all of these together** | 8,405 | **63: 64 ms are left** |

The order of the turns moves some rows by about 17 ms; compared are the middles of the quicker direction. Below 5 ms nothing is certain.

**What it would bring:** in the page the shader takes 179 ms and not 127, for others are compiled beside it. If the same share goes, that is about 85 ms, and the page would start before three.js. This is reckoned, not measured: nothing was built.

## The two late variants

About 0.9 s after the first picture two more lit pipelines are compiled, 55,999 letters each, some 150 ms, and no picture waits for them. They are the shader without texture maps, once for all meshes and once for closed ones (back faces culled). `Batch.prepare` asks for the shader with maps first on purpose, before anybody knows the materials: one is made sooner than two. A page without any texture so compiles its light three times.

## How to go about it

1. The parts exist as a means (`//#name`, `rhi.part_likely`, `part_spared`, `part_gently`), and `lamplist` and `ambient` in 0.8 are the pattern. New ones: `lamps`, `soft_sun`, `occlusion`, `haze`, `clouds`. `Frame.begin` knows all five before the first picture.
2. `bones_shadow_veiled` needs no part of its own at run time: only the blended and glass entries set `bones_veiled`. It should not be in the text of `fs` at all.
3. Begin with lamps, the soft-shadow search and the veiled filter: 42 of the 57 ms that the rows add up to.
4. Maps last, and only if a batch can say early that no material has a texture.

What to watch: every part that comes later is one more compile in the middle of play, and shows a picture or more late (`examples/dawn.mjs` tests that). Pictures have to stay the same (`examples/equal.mjs`). A game that uses all parts gains nothing. Many parts that come one by one could mean many compiles: those that a game asks for in one picture must join together.

## Second visits

They are not the trouble here: 185 ms to the whole picture against 206 in three.js, for the driver then has the lit shader in 48 ms. Until 26 December 2026 the second visits that versus measured on Linux with an NVIDIA card were first ones: the driver had no folder for its shaders (versus 7d4f047). With the mend for second visits (eced874a) the longest pipeline of such a visit takes about 10 ms more than without it on this card; why was not looked for.

Not tried: any of this on a Mac, on Windows, in Firefox or Safari.
