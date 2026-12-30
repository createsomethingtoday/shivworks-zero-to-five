# Proposal A: one small package of rules, `gen`, and a joining layer, `worlds`

**The idea.** The agent writes a *plan*, some *drawings* and a few *rules*. The engine does what agents and papers get wrong by hand again and again: lay the plan out, make drawings fit, prove it, and say in words what could not be had. The big generators we have stay as they are; `worlds` puts them in one land from one seed.

Everything here is a proposal: no line of it exists, and the texts below have been run by nobody. The trials `procgen-2d` and `procgen-3d` have tried its main parts by hand; what they showed is worked in below.

- **`gen`**: a foundation-only package (`math`, `geo`). Seeds; cells; plan, pieces, fill, places, proof; stable names; changes. Knows neither `sprite` nor `phys`.
- **`worlds`**: a layer above `terrain`, `town`, `dungeon`, `foliage`, `voxel`, as `kit` is one. The text of a world with sites, and slices for endless worlds.

## 0. What was built, and where it differs from the text below

`engine/seed`, `engine/gen` and `sprite.Jumper` exist (branch `v08/gen`). The README of `gen` describes what holds today; the texts of §2 that belong to `gen` are `gen.CRYPT`, `gen.RIDGE` and `gen.FARM`, slightly changed. What came out differently, and why:

| Below | Now | Why |
| --- | --- | --- |
| no word on what fills a level | the first `kind` does | one rule for rock, grass, sea and air, instead of a guess from the flags |
| `fixed PIECE at=`, `keep x,y WxH` | one line `keep NAME at=x,y`, with a drawing or `size=` | both say "the designer decided this"; a name is needed anyway to say `from=yard:4` |
| `on=.,` with commas | letters side by side | a comma is often a kind itself |
| ruler row above a piece | it begins with `%` | else it cannot be told from a row of the drawing |
| `fill` after the plan | also before it: `fill` above `plan` is done first | islands: the land comes first, then places on it |
| `rewrite`, `fit`, `own` steps in `fill` | left out | a second small programming language in the text; `fit` changes looks only, and the game can do that with the finished cells. For anything of one's own: change the cells, then `prove` or `play` again |
| `bridges=` | left out | a way that crosses a stream always stays open; whether that is a bridge or a ford is a picture |
| hand-drawn levels as a separate call | the same text: `start @`, `goal X`, `lock R key=red` | players and agents then need one format, and get the proof for it |
| `lock` with a key behind a branch | also `lock way`: a gate on the way itself; `spent`: the key is used up | the usual lock of a roguelike; the proof covers both |
| `prove gap>=` | left out; `way>=20`, `every coin`, `no traps`, `reach X all`, `open X>=350` | gaps are kept by `reach*0.7` at laying; the others are what authors really ask |
| coins on computed arcs | on the arcs of the proved run | then nobody has to prove that they can be had |
| pits found by looking at cells | by searching all that the hero can get to | about 20 times the work of the plain proof (30 ms for 240 x 28), so only when `no traps`, `every` or `all rooms` ask for it |
| side ways from the side: not said | a cellar with a shaft, or an attic over planks, as deep and high as this hero jumps | they fit any landscape, and need no pieces made for them |
| one call for both views | `make` from above, `make_for(seed, hero)` from the side | size: a game then holds the code of its own view only |
| 60 to 90 kB packed (gzip) | 78 kB from the side, 105 from above, 128 for both, in a real starter | from above it is 15 over the 90 agreed. The rest is spread thin: checks for overflow 8 %, the reader of the text with its sentences a quarter, the proof a tenth. Less would mean fewer features or no overflow checks |
| foes in narrow passes: open | put elsewhere if there is another cell; else the proof says "it has to be beaten there" | whether a foe can be beaten is the game's business |

Not in it yet: ladders, moving platforms, wall jumps; locks and loops from the side; learned tiles (decided against for the first release).

## 1. The text of a level

One statement a line, `name word word key=value`, `//` comments as in scenes; drawings are indented rows. The order of the blocks is the order of work.

| Block | Says | Method behind it |
| --- | --- | --- |
| `level NAME view=top\|side size=WxH tries=20` | the frame; `view=side` means gravity | – |
| `kind C NAME solid\|top\|slow\|hurts\|door …` | what a letter means to rules. Not a picture: that is `sprite`, `kit` or the game | meaning and picture apart (LDtk, Tiled) |
| `pick NAME` + `WEIGHT WORD` | one large choice for the whole level; any later line may say `if=WORD` | against oatmeal: few, large, discrete |
| `plan`: `start` `goal` `way A -> B rooms=5..7` `loop … oneway` `branch 2..3 ends=ROLE` `lock ROLE key=ITEM behind=ROLE` | what leads where, without any place | graph first (Dormans, Unexplored); keys laid by playing (`dungeon` does this today) |
| `room ROLE size=6x5..11x8` | rooms the program draws | throwing, cutting |
| `piece NAME for=ROLE once turns weight=2` + drawing | rooms drawn by hand; `?` in it: `kind`, 50 % ; a ruler row (`%`) marks columns that may repeat, from `a=2` to `a=6` of them | Spelunky, Dead Cells |
| `join corridor\|touch\|path width=1..2 doors=0.6` | how rooms meet | A* with cheap reuse, as in `dungeon` |
| `fill`: `blobs` `noise` `scatter` `edge` `stream` `rewrite` `fit` | all that lies between | cellular automata, noise, blue noise, path, rewriting, a small solver with going back |
| `place ROLE NAME 4..8 in=… apart=4 from=start:8 near=…` | things in cells | Poisson, distances over the walkable cells |
| `keep x,y WxH` / `fixed PIECE at=x,y` | what the designer decided | fixed first, the rest around it |
| `prove goal\|all rooms\|loops>=1\|gap>=…` | what must be true of the result | walk with keys, or play with the hero's reach |

The plan is laid on a coarse grid first, one room to a field with uneven borders, as Spelunky does and as the trial did (300 of 300 at the first go). Fixed and large pieces may take several fields. The program tries `tries` times with different numbers from the same seed. If nothing satisfies all, it gives up the wish named **last** and tries on, and says so. `start`, `goal` and what `prove` asks for are never given up: then `ok` is false, with the reason.

`fit` (wave function collapse with going back) may only choose *how a place looks*, never *where one can walk*: all cells keep their solidity. So it can fail without harm; what fails keeps its plain kind and is noted. The trial says why: floors whose *walls* were learned from an example worked at the first go in 1 of 60 cases and needed four repairs each.

## 2. The five texts in full

### Roguelike floor (`crypt.level`)
```
level undercrypt view=top size=64x40 tries=20
kind # wall solid
kind . floor
kind , rubble slow
kind ~ water slow
kind + door door

pick mood
  5 dry
  3 flooded
  1 collapsed

plan
  start stairs_up
  goal stairs_down
  way start -> goal rooms=5..7
  loop start -> goal rooms=3..5 oneway        // its last door opens from the goal's side
  branch 2..3 rooms=1..2 ends=treasure
  branch 1 ends=shrine chance=0.3             // rare: people remember it
  lock goal key=bone_key behind=treasure

room way size=6x5..11x8
room branch size=4x4..6x6
piece vault for=treasure turns once
  #######
  #,.$.,#
  #.....#
  ###+###
piece shrine for=shrine once
  ##~~~##
  #..A..#
  #.....#
  ###+###
join corridor width=1 doors=0.6

fill
  blobs ~ share=0.18 on=. if=flooded away=door:2
  blobs , share=0.14 on=. if=collapsed

place hero hero 1 in=start
place item bone_key 1 in=treasure on=$
place foe rat 4..8 in=way,branch apart=4 from=start:8
place foe guard 1 in=goal near=door:3
place light lamp 8..14 on=wall apart=7

prove goal
prove all rooms
```

### Platformer level (`ridge.level`)
Rows go down. `<` and `>` are where the hero comes in and leaves; the next piece meets there. A ruler row (`%`) names columns that may repeat; `reach` is the furthest jump of **this** hero on the level, measured, not typed.
```
level ridge view=side size=240x28 cell=16 tries=30
kind # ground solid
kind = plank top
kind ^ spikes hurts
kind . air

pick weather
  4 clear
  2 storm                                      // narrower landings, fewer coins

plan
  start camp
  goal flag
  way start -> goal pieces=9..12 tension=0.1,0.4,0.6,0.2,0.7,0.9,0.2
  branch 1..2 ends=secret from=above

piece camp for=start
  ........
  ........
  <......>
  ########
piece flag for=goal
  ......
  ...F..
  <.....
  ######
piece gap for=way tension=0.3..0.6 a=2..reach*0.7
  %   aa
  ..........
  <........>
  ####..####
  ####^^####
piece leap for=way tension=0.7..0.9 a=2..reach*0.95 if=storm
  %  aa
  ........
  <......>
  ###..###
  ###..###
piece steps for=way tension=0.2..0.4
  ........>
  ......###
  ...######
  <..######
  #########
piece planks for=way tension=0.4..0.8 a=1..3
  %   a
  .........>
  .....=..##
  ...=....##
  <.......##
  ##^^^^^^##
piece rest for=way tension=0..0.2
  %  a
  .......
  <.....>
  #######
piece cave for=secret once
  #######
  #.$.$.#
  <.....#
  #######
join touch

fill
  noise # below=ground depth=3..9
  edge auto

place coin coin 20..35 on=jump_arc if=clear
place coin coin 8..14 on=jump_arc if=storm
place foe crab 3..6 on=ground flat>=5 from=start:20 apart=12

prove goal
prove every coin
```

### Farm map (`farm.level`)
```
level farm view=top size=80x65 tries=10
kind . grass
kind : soil
kind ~ water solid
kind # fence solid
kind _ path
kind H house solid
kind T tree solid
kind o stone solid

fixed yard at=52,6                              // the designer's own corner: never touched
  HHHHHH....
  HHHHHH..B.
  HHHHHH....
  ..__......
keep 50,4 14x10                                 // nothing made may come in here

pick water
  4 pond
  3 brook
  1 lake

plan
  start yard
  goal gate side=south
  way start -> goal join=path
  branch 1 ends=mine side=north
  branch 1 ends=beach if=lake

piece mine for=mine once
  #oooo#
  #o__o#
  ..__..
join path width=2 kind=_ wobble=0.3

fill
  stream ~ from=north to=east width=2..3 if=brook bridges=way
  blobs ~ share=0.05 count=1..2 if=pond away=_:3
  blobs ~ share=0.18 count=1 side=west if=lake
  area field size=14x9..22x14 kind=. count=3 from=yard:4..25 clear     // room to farm; nothing else inside
  scatter T share=0.12 clumps=0.7 away=_:1,field:1
  scatter o share=0.03 away=_:1,yard:6
  edge T depth=2..4 except=goal,mine,beach

place spawn forage 6..10 in=grass near=T apart=6
prove goal
prove reach field all
prove open field>=350                           // cells one can really plough
```

### Endless 3D world (`wild.world`) – second release
```
world wild endless chunk=128 view=1200
land coast hills forest snow_high              // words of the land, all fields of the place alone
  heights -40..420
  wear 0.6                                     // erosion as a filter

pick region size=4096                          // one large choice for each region of 4 km
  4 green
  2 burnt
  1 drowned

layer sites size=2048
  site village 0..2 on=flat near=water:200 apart=700
  site ruin 1..3 on=slope,top apart=400
  site crypt 0..1 under=ruin
  promise something every 600                   // no walk of 600 m without a site
layer roads size=2048
  road village -> village within=2500 slope<=0.15 bridges
  road ruin -> road trail
layer plants
  foliage "mixed forest, meadow in the valleys" away=road:3,site:6
  foliage "dead trees" if=burnt

village: town "timber village" houses=8..16 keep=square
crypt: dungeon "small crypt with one locked door" rooms=8..12
ruin: piece towers.scene,chapel.scene,ring.scene once_in=4096   // the same ruin not twice near each other

prove road village walk
prove crypt goal
```

### Island with a village and a crypt (`isle.world`) – first release
```
world gull_isle size=1400 sea=0
land "rocky island with a sandy bay and pine forest"     // terrain's own sentence
  flat bay 220 near=water                                 // the land makes room for what follows

pick season
  3 harvest
  1 storm

site village at=bay size=180
  town "fishing village with a chapel" houses=14 wall=no
  keep quay 40x18 on=shore
site crypt under=chapel                                   // its mouth is in the chapel's yard
  dungeon "damp crypt on two storeys" rooms=16 locks=2
  entrance from=chapel_yard
  item lantern_oil in=treasury
site lighthouse on=headland from=village:400..900 once
  scene lighthouse.scene
road village -> lighthouse width=2 slope<=0.2
plants "pines, gorse, sea grass" away=road:2,site:3

place item chapel_key in=lighthouse                       // keys across sites
lock crypt key=chapel_key
place spawn hero at=quay

prove hero -> chapel -> lighthouse -> crypt.goal
```

## 3. The API of the game

```blood
let seed = gen.Seed.new(save.seed)                         // 64 bits, once for the game
let hero = gen.Reach.of_top(4)                              // walks in four directions; or sprite.reach(map.cw, my_feel)

let rules = gen.parse(app.text("crypt.level"))?             // errors name the line and the closest word
let made = rules.make(seed.of("floor", depth), hero)        // in one go: loading, tools, tests
if !made.ok { app.log(made.why) }
for s in made.left_out { app.log(s) }                       // "branch of 3: only 2 found room; make size 72x40 or rooms=4..6"

made.cells                  // Vec<u8>, w, h: kinds in the order of the text
made.rooms                  // role, name, rect, depth from the start, tension, doors
made.doors                  // cell, from, to, key or "", oneway
made.spots                  // id "floor/3/treasure/1/bone_key", role, name, cell, room, rng: a seed of its own
made.picked("mood")         // "flooded": for light, sound and music
made.proof                  // the way with its keys and jumps, as steps a tester can follow
made.print()                // the level as letters, for agents and tests
```

In slices, with what is there today (`k.spare`, `par.Later`):
```blood
let b = rules.builder(seed.of("floor", 4), hero)
let row: par.Later<gen.Builder> = par.Later.new()            // once
let _ = row.add(move b)
while row.turn(mut k.spare, now, { _t, mut b => if b.step() { par.Go.On } else { par.Go.Done } }) is .Some(done) { next = done.1.finish() }
```

Joining, kept outside `gen` so that it depends on nothing:
```blood
map.take(made.cells, made.w, tile_of)                       // sprite: a new function of about ten lines
let world = worlds.Isle.make(text, seed.of("isle", 0))?     // terrain, towns, dungeons, plants, all as their own types
world.heights  world.towns  world.dungeons  world.planters  world.roads  world.spots  world.left_out
```

**Own steps.** Blood cannot keep a closure, so a text cannot call code. A line `own graves` makes the builder stop: `b.waiting()` gives `"graves"` and the half-finished level, the game changes cells with any code, and goes on with `b.done()`. What it did is proved like the rest.

**The functions behind the text are public** (`gen.throw_rooms`, `gen.tree`, `gen.blobs`, `gen.rewrite`, `gen.fit`, `gen.spread`, `gen.distances`, `gen.walk`): an agent that wants something the text cannot say writes 100 lines of Blood and still has the proof.

## 4. One seed for everything
`Seed` is 64 bits; every child is a hash of the parent, a name and numbers. No order of calls matters, and a new child changes no other.

```blood
seed.of("floor", 3).of("loot", 0)       // tree of names
seed.at("plants", ix, iz)               // a place in an endless world
seed.rng()                              // numbers one after the other, as logic.Rng
seed.small()                            // 1 to 3,999,999,999: for terrain, town, dungeon, voxel, foliage, cast, mixer
```
`small()` never hands out two numbers that `dungeon`'s own retries (`+7919` a turn) could confuse in practice: neighbours in the tree are far apart in the numbers. No existing package has to change. In network play the server sends 8 bytes, and each machine makes the level itself: this needs the same bits everywhere, which `games/same` would have to watch over.

## 5. Going on while one walks
Layers of chunks. Each layer reads only the ones under it, with a margin known in advance; what crosses a border belongs to one chunk (the one with its middle in it), and a road between two sites belongs to the pair.

| Layer | Chunk | Reads | Work of one chunk |
| --- | --- | --- | --- |
| choice of region, sea and land | 4096 m | the seed | next to nothing |
| sites | 2048 m | land, 1 chunk around | trying places on a coarse grid |
| roads | 2048 m | sites, 1 chunk around | A* on a 16 m grid |
| ground | 128 m | land; flat places and roads that touch it | noise, filter, flattening: 16,641 samples |
| plants | 64 m | ground, roads, sites; margin = largest crown | `foliage` with its grid counted from the world's origin |
| contents of a site | the site | its flat place | `town` or `dungeon`, **in steps** |

- A site is planned kilometres ahead and built when the player is about 600 m off: at 10 m/s there are 60 seconds, 3,600 frames at 60 a second.
- **A slice of 2 ms works only if no single step is longer.** `foliage` has steps, but the longest took 118 ms in wasm for 1 km²; with chunks of 64 m, 1/256 of that area, it should fall under 1 ms (reckoned, not measured). `terrain`'s steps take up to 372 ms: it is for finite land made while loading, and the endless ground is new code. `town.build` takes 174 to 202 ms in wasm in one go and must be cut into steps; `dungeon` takes 6 to 7 ms and should be, after rooms, corridors, keys and furniture. There is no work beside the frame (`engine/par`), so a thread is no way out.
- Numbers as `f32` metres get coarse far from the origin (8 mm steps from 65 km on). Chunks count in whole numbers; places inside are relative to the chunk. The world ends at 60 km unless the game moves its origin.
- **Rivers** in the endless world are roads for water: planned downhill between low points in the layer of roads and cut into the ground. They will be plainer than those of `terrain`.

## 6. Saving what was changed
- Everything made has a name from its path in the tree: `floor/3/treasure/1/bone_key`. The save holds the seed, the version of the rules, and a list: taken, opened, moved, and changed cells as runs (as `voxel` does).
- **Finite levels and worlds are saved as they are**, packed. 64 x 40 cells are 2.5 kB before packing. A new version of the game then cannot break them.
- Endless worlds save the seed, `version` and the changes. Chunks that hold a change are saved whole, so they stay whatever happens to the rules; untouched ones may look new after an update.
- **A designer** who likes seed 41 except one corner: `bones level freeze crypt.level --seed 41` writes the result as drawings with fixed places. From then on it is a level made by hand. Or `keep` and `fixed` for the corner.

## 7. Proof
Three stages, each dearer and closer to the truth.

1. **In `gen`, for every level, always.** From above: walk the cells, take keys, open doors, until nothing new opens; every order must work. From the side: twice. *Laying* uses a table, `gen.Reach`: how wide a gap this hero clears onto ground so many cells higher or lower, measured once by letting the game's own `sprite.Walker` jump. *Proving* plays: a search with the same `Walker` from the start to the goal, whose result is a list of key presses. `procgen-2d` has built exactly this, and it is cheap: a level of 150 x 20 with its proof takes 0.53 ms (native, middle of 300). Since `gen` may not know `sprite`, the search takes the hero as a function that makes one step. `reach*0.95` leaves room for human fingers: a searching player hits the exact frame, a person does not.
2. **With the real bodies, on loading or in tests.** 3D: bake the `nav` mesh, shut the locked doors, ask `reachable` for each key in turn, open, go on (`games/together/dungeon_tests.blood` does this for `dungeon`). `nav.Walker` gets its jump from `phys.CharacterDesc` by a new function; today both are typed by hand and may disagree.
3. **By playing, for a few.** `made.proof` (rooms and keys, or presses) becomes the goals of `agent.goal`, and `bones playtest` plays some seeds with keys and pictures.

Tools, one command with parts:
```
bones level look crypt.level --seed 7         letters, notes, and a picture with rooms and the way
bones level steps crypt.level --seed 7        the same after every block of the text: where did it go wrong
bones level sheet crypt.level --seeds 40      forty small pictures on one page: do they differ?
bones level prove crypt.level --seeds 1000    how many failed and why; what was left out how often; the worst seed
bones level spread crypt.level --seeds 1000   how length, turns, share of open cells, picks spread; which piece is in every level
```
`spread` is the guard against oatmeal, as far as numbers can be one: it says "piece `vault` is in 100 % of all levels" and "mood changes nothing but the colour of 14 % of the cells". Whether a level is *fun* it does not say.

## 8. What of today's packages changes
| Package | Change | Size |
| --- | --- | --- |
| `sprite` | `Tiles.take(cells, …)`, `reach(cw, feel)` | about 80 lines |
| `foliage` | grid counted from the world's origin, as a choice; old lands keep theirs; shorter steps | small, needs care |
| `town` | **must be told where water and steep ground are**: today its streets run through `terrain`'s river and into the sea; `Builder.step`; a site (centre, size) instead of the whole land; names of yards as places | middle |
| `dungeon` | **a way in from outside**; `step`; fixed rooms; into `games/same` | middle |
| `nav`, `phys` | `Walker` from `CharacterDesc`; the same ground for both: `nav` reads a height map as smooth, `phys` stands on flat triangles, and with samples 2 m apart only 3 of 11 ways could be walked, 11 of 11 with triangles | small, urgent |
| `terrain` | `flat NAME size` that makes room; mountains and rivers one can place; a hole for a stair; later the filter as a step | small, then middle |
| `scene` | a block `level file=… seed=…`, so that an editor and the critic see it | small |
| `kit` | draws a `gen.Level` in 3D: floor, walls, doors from a set of models | middle |
| tools, guide | `bones level`; the words roguelike, platformer, farm, endless lead here | middle |
Nothing is thrown away and no old seed changes its result.

## 9. Size in `game.wasm`
Estimate, from what was measured of others: `dungeon` (3,300 lines, with its texts and furniture) weighs 312 kB, 115 kB packed. `gen` without furniture and without models: The trial's program with all its 14 ways, `sprite`'s walker and `dungeon` weighs 544 kB, 208 packed (measured), so without `dungeon` about 230 and 93. `gen` needs fewer ways, but a larger text: **150 to 230 kB, 60 to 90 kB packed**. For `start_tiles` (1.95 MB, 0.74 packed) that is 8 to 12 % more: at the upper end `tools/test.sh size` complains (a tenth), so a starter should hold it only if it makes levels. `worlds` itself 30 to 50 kB, plus the generators it uses. Whoever uses neither pays nothing.

## 10. Steps, effort, risk
One agent. Basis: `dungeon` (3,300 lines with tests) took less than a day, `puppet` (4,900) 1.3 days. I count more for `gen`, since its text is a promise that lasts.

| | Step | Days | Risk |
| --- | --- | --- | --- |
| 1 | seeds, cells, text with good errors, `print`, `look` | 1.5 | low |
| 2 | plan, laying it out on a coarse grid, locks and keys, loops, corridors | 1.5 | low to middle: the trial never failed with 12 rooms and 2 locks; unusual wishes are not tried |
| 3 | pieces, turning, `fill`, rewriting, small solver | 2 | middle: the solver may come to nothing; it is for looks only |
| 4 | side view: reach, stretching, laying pieces along, proof by playing | 2 | middle: the trial has it running for ground, planks and thorns; moving platforms and ladders are open |
| 5 | places, own steps, freezing, names, changes | 1 | low |
| 6 | `bones level`, guide, `prove`, `spread` | 2 | low |
| 7 | `worlds`, finite: land, sites, village, crypt, roads, proof with `nav`; the changes to `town`, `terrain`, `dungeon`, `nav` it needs | 4 | **high**: in the trial 81 of 100 islands have a way by `nav`, 71 by a body in `phys`; about 930 lines were needed for one kind of island, without a picture |
| 8 | two starters, documents, `games/same`, `games/fuzz`, web | 2 | low |
| | **First release** | **16** | |
| 9 | endless land, layers, `foliage` and `town` in steps, saving | 5–6 | **high**: seams, hitches, look of the land without drainage |
| 10 | villages and crypts by rule in `voxel` | 1.5 | low |

Steps 1 to 3 and 5 can go to one agent, 4 and 7 to others once the types of step 1 stand.

## 11. Weak points, said plainly
- **It is a new little language.** About ten words with their keys. An agent must learn it; a wrong word needs a good answer. `town` and `dungeon` show that this works here; their texts are half as large.
- The text will not reach as far as somebody's idea on day three. Then `own` and the public functions have to carry it.
- The trial's levels from above are sound and rather tidy: rooms in fields. Whether that looks good for long has to be judged by eye, with `sheet`.
- Same rules, same level only within one version of `gen`.
- `reach*0.95` is a number from thought, not from players.
