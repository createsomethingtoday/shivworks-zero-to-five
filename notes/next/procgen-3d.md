# Making worlds in 3D: three trials

26 December 2026, branch `v08/procgen-3d`, from `v08/base` (be7ac5d4), Blood 0.0.23. Three games under `games/`: `trial_isle`, `trial_pieces`, `trial_endless`. Nothing under `engine/`, `library/` or `tools/` was changed. Times: a desktop with an arm64 chip (20 cores, NVIDIA GB10), shared with four other agents, natively unless named.

## 1. Findings

1. **Plan first, then make the world fit the plan.** With the same generators and the same seeds, an island whose places were planned before the land was made worked at the first go 90 times of 100; one whose land was made first and then searched for places, 19 times. The towns say the same more sharply: a solver for neighbours alone made 100 towns of 100 without a broken rule, and in **none** of them could one walk to the top.
2. **The generators do not lack quality, they lack knowledge of each other.** Of the island's 1,185 lines 640 are glue. Nearly all of it answers one question in different places: *what lies here already?* (river, slope, road, house, hole). One shared chart would replace most of it.
3. **An endless land is within reach, and cheap.** Land, rivers, woods, places and roads as functions of place and seed: 1,040 lines, 85 kB zipped in wasm. A walk of ten minutes out and ten back: 2.0 ms of a frame wanted and 2.4 at worst, no frame in which something came too late, memory level, and of 1,087 things made again on the way back none was different.
4. **Proof belongs on the triangles, not on the rules.** The table called a square with a well walkable, `nav` said no: the well's roof was too low to pass under, in 1 town of 39. No rule would have found that.
5. **A player who builds is the easiest part.** 1,085 changes to the towns: none broke a rule or cut off the way to the top; 0.1 ms to decide, at most 1.65 ms in a frame to show.

## 2. Which method for what

| Want | Take | Not |
| --- | --- | --- |
| who stands where, what leads to what | a plan: a graph of places, ways by cost over the land (A*, dynamic programming) | search in finished land; a solver |
| land under places and roads | recipe with the plan's areas in it, or a function that bends to them | flattening afterwards: the pit fills with water |
| houses, walls, stairs that fit each other | table of pieces; plan first; a solver only for what the plan leaves open | a solver alone |
| a player who builds | solve again only round the change, everything else fixed | the whole anew |
| land without an end | functions of place and seed in cells; whatever needs its surroundings asks for a wider rectangle | erosion, drainage: they need the whole map |
| rivers without an end | lines where a slow noise is zero, all at height 0 | flowing water: it would have to know its source |
| roads without an end | one for each pair of neighbouring cells, worked out from the two places alone | roads grown from where the player began |

## 3. Trial 1: one seed, one island (`games/trial_isle`)

Mountains, river, woods, village, roads, bridges, a ruin and a crypt under it. The hero lands on the beach, walks through the village, down the stair into the crypt and back.

![Twelve seeds from above](pictures/isle-12.jpg)
![Village, ruin, crypt, beach](pictures/isle-near.jpg)

| 100 seeds each | places planned first | land first, places searched |
| --- | --- | --- |
| made at the first go | **90** | 19 |
| `nav` finds a way beach, village, stair, crypt | 86 | 18 |
| a body in `phys` walks it; there and back | 83; 82 | 17; 17 |
| all houses found room | 87 | 5 |

- Of 100 planned islands 9 had no level ground for the village and 1 no way from the beach. After that 4 ways failed in `nav`, and 4 bodies stuck, at furniture and doors in the crypt.
- Time to make: 0.45 s (land 0.21, village 0.14, plants 0.03, crypt and roads 0.02); on one thread in wasm 0.99 s in the middle, 1.3 s at worst. The whole start natively 3.7 s, most of it pictures of plants and materials. To prove it: 0.3 s for the mesh, 0.13 s for `phys`, 0.06 s for the walk. Memory 169 MB, wasm 199 MB. Picture at 1920x1080: 6.1 to 8.4 ms.
- The same bits on 1, 3 and all threads and in wasm: 8 seeds of 8. Size: 7.0 MB, zipped 2.72; that is 1.37 more than a game with only the kit.

### What had to be glued

| Glue | Lines | Why |
| --- | --- | --- |
| a chart: heights, distance to river, lake and sea, what is closed | 84 | nobody can be asked where the river runs |
| cheapest way, with a heap | 72 | `terrain`, `town` and `dungeon` each have one, none is public |
| roads and bridges: grade, banks, deck, one bed for all | 113 | `town.Edit.Path` lets the later leg of a hairpin win; it knows no bridges over somebody else's river |
| the plan: mountain, river, village and court before the land | 64 | `mountains` in a recipe have no position; what is flattened before the river becomes a lake |
| the village kept out of the water | 39 | `town` knows only its own river and lays its streets through `terrain`'s and into the sea |
| a way into the crypt, and the hole for it | 85 + 32 | `dungeon` has no way in from outside, `terrain` can have no hole |
| solids for `phys` and `nav` | 43 | four forms of box and capsule in four packages |
| two walking meshes, joined | 43 | one mesh has one cell size: 0.3 m for the land, 0.15 for the crypt |
| village and river in the picture | 45 | `kit.Country` knows no rivers, and no `town.View` gets into its passes |
| trodden earth, nothing growing in the pit | 17 | roads of `town` do not reach the ground cover |

**The packages answered well** where they say what they could not do: `town`'s `left_out` and `notes` are the model for all others. `Recipe.keep`, meant for a quay, was the one way to tell `town` about somebody else's land.

**As a player.** Seeds 3, 4 and 11 one remembers: mountain, river, and a village with its fields at the mouth of the river, in one look. Seeds 7, 9 and 10 show the back of a mountain and nothing to go for. What made the better ones better is that two places see each other over something in between. Poor: the court round the ruin is a large flat plate; from above the village is small.

## 4. Trial 2: towns of pieces and rules (`games/trial_pieces`)

25 pieces as `model` recipes (walls, arches, stairs, bridges, roofs, gardens, a well), 59 with their turns, on an irregular grid of about 200 columns and 6 storeys.

![Solver, plan, both, and after six changes](pictures/pieces-ways.jpg)
![Twelve seeds of the plan](pictures/pieces-12.jpg)
![From the landing](pictures/pieces-near.jpg)

| 100 seeds | solver alone | plan alone | the plan's way, solver for the rest |
| --- | --- | --- | --- |
| made at the first go, no rule broken | 100 | 100 | 100 |
| a way from the landing to the top, on the table | **0** | 100 | 100 |
| the same with `nav` on the real triangles | – | 100 | 100 |
| of its lanes and squares, within reach | 4 % | 100 % | 100 % |
| time, middle and worst | 1.7; 1.9 ms | 0.24; 0.35 ms | 7.8; 11.6 ms |
| about 600 changes: done, refused, broken | – | 570, 27, **0** | 515, 82, **0** |
| pieces that move with a change, middle | – | 3 to 4 | 10 to 11 |

- After every tenth change `nav` looked again: 108 towns of 108 can still be walked.
- A change shows in slices: 49 districts, one in each frame, 0.6 ms in the middle, 1.65 at worst, with `Batch.remesh`. The first try, one model for each kind of piece, took 26 to 40 ms.
- The same bits on 1, 3 and all threads and in wasm: 12 of 12. Size: 29 kB zipped more than a game with only the kit. Picture at 1920x1080: 2.6 ms.
- Lines: table of pieces 136 (that is what an agent writes for another town), grid 150, solver 224, plan 299, building, proof and change 160.

**As a player.** The plan's towns are places: a stair leads up from the landing, a square opens, a garden lies beside it, and each has an outline of its own. The solver alone has the best surprises, long walks high over the roofs, and nobody can ever get up there. Both together come out too full, a sea of roofs: the solver fills whatever is left. **Best would be the plan, with one or two of the solver's high walks as an order in the plan.** I did not try that.

Poor: all roofs are of one red, and all houses of one width. A second table of pieces for a second quarter would do more than more seeds.

## 5. Trial 3: a land without an end (`games/trial_endless`)

![Twelve seeds, from the road to the nearest place](pictures/endless-12.jpg)
![From above](pictures/endless-high.jpg)

How it works: the height is a function. Rivers lie where a slow noise is zero. Each cell of 360 m has the best of eight spots for a place, of seven kinds. Neighbouring places are joined by the cheapest of fifteen lanes (dynamic programming, 0.04 ms), with bridges of at most 64 m. The ground bends to places and roads. Tiles of five sizes, from 64 m with a point every 2 m to 1 km; trees, small plants and places in cells of their own. All of it are jobs in small steps.

| | |
| --- | --- |
| same result in another order, everything forgotten in between | 40 seeds of 40 |
| same bits on 1, 3 and all threads and in wasm | 12 of 12 |
| roads that `nav` walks on the real triangles, bridges included | 76 of 76, 340 m in the middle |
| a tile of ground; trees of 128 m; small plants of 64 m | 1.5; 0.04; 0.4 ms (worst 5.2; 0.9; 1.7) |
| longest single step | 0.9 ms |
| start: all 604 things in sight | 0.28 s |
| cells with a place | 89 of 100; 174 of 2,266 places have no road |
| roads refused, mostly for wide water | 818 of 3,289 |
| a change of detail when one has gone 48 m, share of pixels that differ by more than 8 of 255 | 0.1 to 0.2 % |
| size | 85 kB zipped more than a game with only the kit |

**The long walk**: straight on for ten minutes at 6 m a second (3.6 km), then back, with a tree felled and a hole or heap made every 30 s. 72,000 frames at 640x360, on a shared machine.

| | |
| --- | --- |
| slice of a frame: middle; one in a hundred; one in a thousand; worst | 0; 2.00; 2.06; **2.42 ms** |
| frames in which coarse land stood in for fine | **0** |
| made again on the way back; of them different | 1,087; **0** (with 19 trees felled and 20 holes and heaps still there) |
| memory of the whole program after 1, 10 and 19 minutes | 395; 404; 406 MB |
| whole frame, mean of four in a row: middle; one in a hundred; worst | 3.8; 10.3; 21 ms (the slow ones made nothing: the card was shared) |
| in sight | about 175 tiles, 26,000 to 38,000 plants and stones |
| **not in slices yet**: a tree felled and a hole dug at once | 4.4 ms in the middle, 7.6 at worst |

**Changes** are kept as what was done, not as what it became: the cells of felled trees and a list of holes and heaps. That is the whole save file.

**As a player.** Seed 2 (a willow by a ruined chapel, snowy mountains behind), seed 8 (stones in the evening light) and the tower on the snow over the lake are places I would walk to. The road does it: it leads the eye, and one wants to know what comes at its end. After an hour one would know the seven kinds of places. Seen from high up it is one kind of country everywhere, hills with rivers: it lacks regions.

Two faults that only the pictures showed: roads ran straight into houses (now a place turns until its roads come in between them), and bridges crossed whole lakes.

Poor: the ground is bare near the eye. `foliage.Grass` wants a map with an end; I took tufts.

## 6. What belongs in the engine

Sizes zipped in wasm; 29 kB is measured, the others and the days are estimates. The names `gen` and `worlds` are those of [procgen-ways](procgen-ways.md) on its own branch.

| | What | Wasm | Days for one agent | Risk |
| --- | --- | --- | --- | --- |
| 1 | **`worlds.Chart`**: one plain map that every generator reads and writes: height, water, slope, who claimed what. With the cheapest way, roads and bridges on it | about 15 kB | 4 to 6 | low |
| 2 | **`gen` for pieces in 3D**: table, irregular grid, plan, solver, change, proof | 29 kB | 6 to 8 | middle: agents must be able to write a table; mine took several tries until all sides fitted |
| 3 | **`worlds.Endless`**: cells, jobs in slices, tiles, change log; the game gives the functions | 20 to 40 kB | 8 to 10 | middle: `phys`, `nav`, `water` and grass must follow too |
| 4 | **Entrance and hole**: `dungeon.Recipe.gate`, holes in `terrain` | small | 3 to 4 | middle: `terrain`'s shader and `phys` need the hole too |

```
let c = worlds.Chart.of(land)                       // height, rivers, lakes, sea
c.claim("village", x, z, 46.0)                      // others keep out; or why not
let r = c.road(from, to, worlds.RoadDesc { grade: 0.25 })?   // with bridges; fails with words
let t = town.build_on(recipe, c)                    // streets know the river
let w = worlds.Endless.new(seed, worlds.Rules { height, places, plants })
w.follow(mut k.batch, eye, mut k.spare)             // the share of the frame that the kit has already
w.log                                               // what the player changed: text
```

### What must change so that one seed is enough and all know of each other

1. **One way to derive seeds**: `seed.of("village", 3)`, the same in all packages. Today some want 32 bits, some 64, and neighbouring seeds overlap.
2. **Every generator takes a chart and says what it claimed.** `town` first: `keep` becomes "everything the chart calls water, steep or taken".
3. **`terrain`**: a position for `mountains`; `Flatten` after the river, at the ground's own height; a hole; `describe` must say when "island with river" gives none (the catchment of 0.6 km² does not shrink with the land).
4. **`dungeon`**: a way in from outside, at a given height and direction.
5. **`nav`**: read `geo.Heights` as the triangles that `phys` stands on. Today it calls banks walkable on which a body stops: 3 ways of 11 arrived with it as it is, 11 of 11 with triangles. And finer cells in one part of a mesh.
6. **`foliage`**: a scatter for a rectangle that agrees with its neighbours, and a `Forest` in which plants can go and come. Today its list only grows.
7. **`kit.Country`**: rivers and lakes, and passes for others.
8. **One form for solids**, which `town`, `dungeon`, `foliage` and `model` hand out and `phys` and `nav` take.

### A fault in the engine, found on the way

`Batch.add_levels` with `Far { tile: 64 }` for a model with pictures of 512 pixels: the far pictures are drawn into the same array of pictures that they read from, and the card reports "conflicting usages" in every frame. `size_for(tile * 8)` gives 512 too. 128 works with plants. To see it: `games/trial_endless/things.blood`, `Far.NONE` back to `Far { tile: 64 }`.

## 7. What does not work

- A solver for neighbours as the only maker. It keeps every rule and has no aim.
- Searching for places in finished land: 19 of 100.
- Erosion and drainage in an endless land. Whoever wants both takes endless land with islands or regions of the first kind in it; not tried.
- A rule "walkable" without a look at the real triangles.
- Making things only when they are needed: 383 frames of 7,200 showed coarse land. With a third of lead: none.

## 8. Not tried

A solver that keeps ways open while it solves; learning rules from an example; pieces drawn by hand in `studio`; a town of pieces as a place in the endless land; `phys` and `nav` that follow in the endless land (the walk there is a camera on the height); caves and overhangs (`voxel` can do them); regions with a style of their own; two players far apart; Windows and the Mac; times in a browser (`trial_pieces` and `trial_endless` were only looked at there, in Chromium: same picture, no errors; `trial_isle` ran in wasm without a picture).
