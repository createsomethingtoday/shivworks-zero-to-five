# What Bones generates today

State: `v08/base` (be7ac5d4), 26 December 2026. From the READMEs, the source, and my own runs. "README" = its author's number, mostly on an M4 Max. "Here" = my run on this machine (Core Ultra 9 285K, Linux, shared with other work), wasm in Node, one thread, times after the first call. How long the same things take natively was not measured (see the end).

## 1. The table

**Same bits**: "yes, tested" = in the scenarios of `games/same`, which compares native and web; "yes, here" = only checked by me; "not tested" = should be, by the rules of the engine, but no test says so.
**Slices**: can the work be spread over frames. **Edits**: does what a designer or player changed survive a new build.

| Package | Goes in | Comes out | Time | Same bits | Slices | Edits | Joins with |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `terrain` | text of steps, or a sentence of about 290 words; seed | heights, slope, water, soil on a grid; meshes, a map for `phys` | README 0.2 s dunes, 1.6–3 s alps. Here 3.0–3.4 s (1024 samples) | yes, tested | `Builder.step`, but **in large bites**: 37 steps, middle one 77–96 ms, longest 367–372 ms here. The whole map must exist (water runs across all of it) | brushes, roads, flat places, in a list that can run again | `town`, `foliage`, `nav`, `stage` by plain functions |
| `globe` | seed and a few numbers | a planet, any tile by its place | README about 2 ms a tile | not tested | **yes, endless, in any order** | no | little: no plants, no rivers |
| `foliage` | recipes and rules; seed | plants as instances, the plants' meshes | README 72 ms for 162,000 plants. Here 0.42 s for 290,000 on 1 km² | yes, tested | `Planter.step`, **in large bites**: 21 steps, longest 118 ms here | yes: remove, erase, paint, add | any ground given as a function |
| `stage` | seed, some dials | one valley, 448 m, ready to look at | – | not tested | no | no | nothing |
| `voxel` | sentence or 11 land forms; seed | blocks, meshes, light | README 2.2–3 ms a column. Here 2.3 ms | yes, tested | **yes, endless, in any order** | **yes, saves only what changed** | sketches and stamps by hand |
| `town` | sentence or recipe | village, castle or island: houses with rooms, streets, solids, a sketch for blocks | README 0.3 s for 25 houses. Here 174–202 ms ("river village") | yes, tested | no | rectangles to keep free, terraces; says what it left out and why | ground given as a function |
| `dungeon` | sentence or recipe | rooms, storeys, doors, keys, loot, lights, solids, a map, notes | here 5.9–6.7 ms | **yes, here**: 200 recipes of 200 | no | no fixed rooms | gives plain solids and a walkable map |
| `floorplan` | drawing or text | one storey as data, with a critique | – | not tested | no | the text **is** the edit | `town` in part |
| `city` | recipe, OpenStreetMap data or a plan file | streets, blocks, houses, in tiles | README 0.2 s; about 2 ms a tile | yes, tested | meshes only | plan file | `terrain` |
| `sprite` | rows of text (`fill_text`), tile sets | tile maps, edges chosen by neighbours, paths, a walker | here 22 ns a `Walker.step` | yes, tested | – | the map is data | **makes no level at all** |
| `scene` | text of a world; rules such as "scatter 40 trees avoiding road" with a seed | things with places | – | not tested for `place` | no | yes: operations, undo, merge | models, towns by name |
| `kit` | `Country`, `Land`, `Voxels`, `Level` | ready combinations for the starters | – | in part | `Later` runs work in spare time | some | the layer that joins today |
| `model`, `mat` | text; parameters, seed | things, surfaces | – | model yes, tested; `mat` is made on the graphics card, never the same bits | – | text | everything |
| `cast`, `figure` | sentence, look, seed | people, animals | – | not tested | – | text | – |
| `vfx`, `draw`, `mixer` | text, seed | effects, line pictures, music | – | mixer and draw yes, tested | – | text | – |

Size of a `game.wasm` that holds nothing but that generator, raw and gzip -9 (the empty program is 6 kB and 3 kB): tiles, path and walker 16 kB (7), voxel land 210 kB (88), dungeon 312 kB (115), terrain 354 kB (141), town 662 kB (263).

## 2. What no package can do
1. **Make a level for a 2D game.** No roguelike floor, no platformer level, no farm map. `bones guide` sends the agent to `logic.Rng` and `Tiles.path`: write it yourself.
2. **Take pieces drawn by hand and join them.** `dungeon` throws its own rooms; `town` its own houses. A "boss room like this one, somewhere far from the entrance" cannot be said anywhere.
3. **Take rules for tiles** beyond edges by neighbours: no solver, no rewriting, no "never a door beside a torch".
4. **Promise that this hero can do it.** `dungeon` proves keys before doors and `nav` proves ways for a walker whose jump was typed in by hand. Nothing derives `nav.Walker.jump_far` from the body in `phys` or the `Feel` in `sprite`. In a platformer nothing knows how far the hero jumps.
5. **One seed for a game.** `terrain`, `town` and `dungeon` want a small number, `logic` and `net` a 64-bit one, and everybody mixes their own way. `dungeon` tries again with `seed + 7919 × turn`, so seed 7920 starts with the second try of seed 1.
6. **An endless land with things on it.** `voxel` and `globe` go on for ever; villages, crypts, roads and rivers do not come with them.
7. **Put a crypt under a village on an island by rule.** `games/together` does it in tests, by hand and with fixed places.
8. **Say in the finished game what was wished and what came.** `dungeon` and `town` have notes, the rest do not, and there is no common form.
9. **Look at many results at once.** No tool shows 40 seeds beside each other, or says how much they differ or how many failed.

## 3. Findings that matter for any plan
- **No generator but `voxel` and `globe` keeps to 2 ms a frame today.** `terrain` and `foliage` have steps, made for a loading picture: on one thread in wasm the longest took 372 and 118 ms. `town` and `dungeon` have none (174–202 and 6–7 ms at once). Small pieces of land help `foliage` (its work grows with the area), not `town`. `voxel` needs 2.3 ms for a column, so just over.
- **Every package has its own noise.** I counted about 25 separate noise or hash functions in Blood and WGSL. Moving them to one would change every world made so far and gain nothing the player sees. New work should share one; old work can stay.
- **`foliage` cannot be used in tiles as it is.** It counts its grid from the corner of the land it is given (`engine/foliage/scatter.blood`, near lines 243–300). Two neighbouring tiles with the same seed get the *same* pattern of candidates, and plants on both sides of the edge know nothing of each other. The grid should be counted from the origin of the world.
- **`terrain` cannot be endless as it is.** `World.follow` makes fine tiles, but from a coarse map of everything that is in memory. Water needs that map. This is a property of the method, not a fault.
- **Only `voxel` and `sprite` hold what a player changes in a form that is small to save.**
- `dungeon`, `globe`, `floorplan`, placement rules of `scene`, `stage`, `cast` and `figure` are **not** in `games/same`. `dungeon` passed my check (200 recipes: 5 styles, 6 to 65 rooms, 1 to 2 storeys, 0 to 4 locks, all different, all equal native and in wasm). It should get in there anyway.
- `dungeon` is used by no engine package and by no game except tests. It is good, and an agent has to find it by luck.
- **What works well and should be copied:** a recipe one can say in a sentence *or* in fields; `left_out` with reasons (`town`); keys laid by playing it through (`dungeon`); a builder that is stepped (`terrain`, `foliage`), with smaller steps; saving only changes (`voxel`).

## 4. How I measured
Seven small programs, built with the release's own tools, deleted afterwards. Wasm times are from one run of five seeds each, on a machine that others used at the same time (load 7–17): good for the order of size, not for a comparison to the last tenth. The first call is 2 to 3 times slower, because the browser engine has not yet compiled the code (dungeon 17 ms, town 383 ms, five columns 21 ms). Steps: three seeds each; the clock was read after every step.

Not measured: the same things natively. The run waited for the measuring lock while tests of 0.7 went on, and was given up in their favour. `procgen-3d` measured natively, for a whole island: land 255 ms, village 130, plants 70, the rest 40.
