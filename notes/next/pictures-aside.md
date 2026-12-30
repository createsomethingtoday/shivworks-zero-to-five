# Pictures aside: a model's pictures are decoded apart from the model

Work of the night to 27 December 2026 on `v08/pictures-aside`, proposal 1 of `notes/next/faster-start.md`, which is on `v08/research-start`. Linux, RTX 5090, Chromium without a window, other agents building on the same machine; the page had processors of its own. Tools and rows: `bench/start` of versus, branch `v08/research-start`, rows `aside-*.jsonl`.

## What was built
- `gltf.coded` lists the pictures that a read of a `.glb` or `.gltf` would decode, `Coded.decode` decodes one, `gltf.read_with` and `read_any_with` build the model from them. The decoder is `held.picture` in both ways, so the model is the same to the byte, with every warning.
- `asset.Store` decodes these pictures, and a picture that is an asset of its own, before the asset is finished. With the helper threads of a browser build four side by side, and all pictures of the first asset in one tick, which is then finished at once. On one thread the same while the game starts, one after the other; in a game that runs, one picture a tick.
- A level of `kit` reads its models itself, not through the store. It decodes their pictures with `par.chunks`, on all threads of the game, natively too.
- A model is still never there with some of its pictures. Packed models, packed pictures, and the pictures of FBX and OBJ are read as before.

## Why this way
- **Not the browser's decoder:** its JPEG is not the same to the byte as `image`'s.
- **Not slices of 8 ms:** the `image` library has no decoder that can stop and go on. The smallest piece is one picture: 45 ms for a JPEG of 2048 px, under 3 ms at 512 px.
- **Not `par` in `asset`:** a package that names `par` needs the capability for threads, and so does every package that names it: every game with `asset` in its package file would change a line (tried: `engine/graft` was refused at once). So `asset` has `team`, a copy of `par.team` of seven lines, and `tools/wasm/threads.mjs` finds it by name beside `par.team`. That is the one change to a shared file, in a commit of its own.
- **The start is over by the store's own count:** on one thread the slices cost a start 120 ms and 60 ms (see the numbers), so they are only for what a running game asks for. The engine's sign for a start is the second bit of `plat.Plat.built()`, which stands as long as no picture of the game stands in a browser; but a read of it takes the first bit away, which `app` counts with, and `asset` names neither `app` nor `kit`, and a game with a store of its own would have to change a line to tell it. So the store keeps the plain rule: the start is over with the first tick that finds everything that was asked for ready or failed. What a store is asked for first is therefore taken at once, also late in a game: one stop, as it was before this change.
- **Not work that goes on while the game's thread is free:** the helpers only share a job that the game's thread waits for (`bones_team` in `tools/wasm/threads.c`). See "What is left".

## Numbers
Middles of 5 rounds, before and after by turns, first visit / later visit, ms from the navigation. `before` is `pipe-order` 082c9c9b9 with `join/0.8` 4977fc60a, `after` the same with this change; the newer `pipe-order` 4b8932bcd was merged afterwards and not measured.

| Page | | whole at | first picture | longest gap between pictures |
| --- | --- | --- | --- | --- |
| `loader_gltf`: a helmet, five pictures of 2048 px, two of 2048 × 1024 | before | 490 / 504 | 449 / 449 | 23 / 29 |
| | after | 458 / 433 | 420 / 406 | 23 / 19 |
| | three.js r188, one file | 575 / 453 | 238 / 243 | 68 / 65 |
| a dozen small models, each with five pictures of 128 to 512 px | before | 310 / 209 | 289 / 188 | 14 / 17 |
| | after | 300 / 202 | 291 / 177 | 6 / 20 |
| `loader_gltf` on one thread (`BONES_THREADS=0`) | before | 456 / 442 | 418 / 404 | 19 / 20 |
| | sliced at a start too: not kept | 576 / 501 | 229 / 211 | 256 / 233 |
| `start_third` with the helmet standing in its scene, read by `kit` | before | 2253 / 1620 | 1350 / 707 | 19 / 30 |
| | after | 2189 / 1557 | 1289 / 652 | 30 / 30 |
| `start_third` (3 rounds) | before | 2153 / 1439 | 1256 / 527 | 18 / 30 |
| | after | 2198 / 1436 | 1286 / 531 | 37 / 30 |

- `start_third` has recipes only and no picture to decode: its `game.wasm` is the same file to the byte, and the two rows are one build measured twice.
- **A dozen small models: no difference.** 7 to 10 ms, hardly more than the rounds differ among themselves. Their pictures are small, and the store finishes one asset a tick as before. A first policy, with a stop between every four pictures, gave the same (339 / 226 and 347 / 228).
- **The kit page** gains about 60 ms on both visits. A first turn for it was disturbed (rounds from 2348 to 7820 ms) and counts for nothing; its rows have the shorter note.
- **On one thread, with slices at a start too,** the first picture came about 190 ms sooner, and the whole picture 120 ms later on a first visit and 60 ms later afterwards: the model's pipelines are asked for later, as with the first policy below. The longest gap was the stop in which the model is built and handed to the card, 230 to 260 ms: it was there before, but before the first picture, where nobody counts it. Between the pictures of the decoding there were 11 to 28 ms. So "never more than about 8 ms" is not reached on one thread: one picture is the smallest piece, and the building of the model is not cut. A disturbed turn before this one had said 90 ms and 0 for the whole picture; the quiet one counts. By the coordinator's word a start is therefore taken at once, as it was, and the slices are for what a running game asks for: there they spare the stop for all pictures at once, and nothing waits behind them.
- three.js shows an empty background first; its first picture is not a picture of the model.
- The game file: `loader_gltf` 1,573,375 to 1,582,158 bytes (+0.56 %), the kit page 8,383,839 to 8,387,244 (+0.04 %).

### The rule for a start, one thread and with threads in one turn
Middles of 5 rounds, the four by turns, on a busy machine (load 56): every row is about 20 ms later than in the quiet turn above. `before` has `pipe-order` 4b8932bcd merged here. Rows `aside-start-rule.jsonl`.

| `loader_gltf` | | whole at | first picture | longest gap between pictures |
| --- | --- | --- | --- | --- |
| one thread | before | 477 / 468 | 442 / 424 | 21 / 23 |
| | after | 481 / 484 | 450 / 435 | 20 / 28 |
| with threads | before | 488 / 502 | 450 / 455 | 24 / 28 |
| | after | 453 / 436 | 417 / 407 | 24 / 18 |

- **One thread: as before.** No stop behind the first picture. The rounds of the whole picture lie between 454 and 539 before and between 461 and 485 after on a first visit, between 460 and 494 and between 464 and 488 on a later one.
- **One thread once more,** 8 rounds for the two by turns on a quieter machine (load 15): whole 446 / 458 before and 454 / 451 after, first picture 420 / 415 and 424 / 404, longest gap 18 / 27 and 18 / 26. The quiet turn of the table above had 456 / 442 and 418 / 404 before the change. Rows `aside-start-rule-one.jsonl`.
- **Threads against one thread, before the change:** whole 11 ms later on a first visit and 34 ms later afterwards. So the hint holds in one turn: a build with threads costs a start something of its own. After the change it is 28 and 48 ms sooner than one thread. Rows only; nothing was mended.

**The same picture:** `node examples/equal.mjs x-before x-aside 'ex_loader_gltf?T=2' ex_dozen` of versus reads the canvas of both builds once the page has settled: 0 values apart on both pages, 97 and 98 % of the picture lit, no error of the page or the card.

**Tests:** `gltf` (the same model from pictures decoded beforehand, all of them, some, one of a wrong size, a broken one) and `games/assettest` (a model never there with some of its pictures; a load given up after 0 to 9 ticks; by count: a start decoded in the tick that has the file, and in a game that runs a picture a tick; two models and a picture at once; a broken picture in a model and alone). `tools/test.sh --changed --no-gpu` on the merged state: 2338 tests in 74 packages and 24 suites; `bare` and `docs` failed beside the others and passed alone. After the rule for a start, the same for what it touches: 121 tests in 11 packages and 11 suites. Not run here: everything that opens a card or a browser, and `tools/test.sh threads`, which matters because `threads.mjs` changed.

## Why the gain is smaller than the note promised
The note said about 270 / 340 ms. A trace of the changed page shows the seven pictures decoded in 66 ms where they took about 200. But the page is now bound by something else:
1. The game's thread is still busy from the arrival of the file until the model is added (to 300 ms), so the device, which is there at about 100 ms, is taken up only then.
2. The pipelines that draw the model are asked for when it is added and first drawn, and take 100 to 137 ms.

A first policy with a stop between every four pictures was no faster (505 / 578): between two steps the game waited for the next animation frame, about 60 ms, and the model's pipelines were asked for later still. With slices the first picture came at 250 ms, though.

## What is left
1. **The model's pipelines asked for before its pictures are decoded.** The kinds of material and of vertices stand in the JSON of a glb. Not built, because it does not fit in one place without a line in a game: a batch makes its pipelines in `gfx.Batch.add` (`b.pipes`, by kind, tone and paint), and the store has no batch; the game hands the model over. In a level of `kit`, which has the batch, a model is read and added in one frame, and what is asked for in a frame reaches the card's process when the frame ends. And `host.js` makes a pipeline only when it is drawn or was drawn at the last start, so a first visit gains nothing without a change there. What it could give: pipelines asked at about 100 ms instead of 300, so a whole picture about 60 to 80 ms sooner on a later visit.
2. **Pictures decoded while the game's thread goes on.** A job that the helpers do alone needs its arguments kept somewhere else than on the stack of the game's thread, and a way to ask whether it is done: `threads.c` and `threads.mjs`. Then the device lands at 100 ms and not at 300, and no frame waits for a picture.
3. Both together reach what the note promised.
4. The store finishes one asset a tick as before; a page with many small models is not faster for that.

## The guard against the driver's crash, made beside the reading of shaders: left
Proposal 5 of the same note. `prime` in `host.js` makes the smallest of pipelines plainly, and everything behind it waits about 20 ms. Made with `createComputePipelineAsync`, shader texts could be read meanwhile, and every pipeline of the game would wait for it. Those that the game asks for with `Async` can wait. Two kinds cannot:
1. A pipeline without layouts of its own (`layouts: []` in `rhi.PipelineDesc`, `rhi.compute` without layouts): `build` in `host.js` makes it at once and plainly, because the game may ask for its layout.
2. A pipeline that is asked for its layout (`rhi.Pipeline.auto_layout`, `pipeline_layout` in `host.js`): made plainly in the same call.

Both give the pipeline back in the call, and a call of the game cannot wait for a promise. In the first 20 ms after the device that would be two first pipelines side by side, which is the crash. No package of the engine does either at a start (in all recorded rows the guard is the only pipeline made plainly), but `engine/stage/far.blood` and any game may. Two ways to close it, both outside that one place: such pipelines made only when they are first used, or the game held where it asks (the game can be held only in `bones_start`, and only where the browser has JSPI). The gain was estimated at 21 ms on a later visit and 12 on a first, on Linux with NVIDIA only.
