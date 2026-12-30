# Ways to generate levels and worlds in Bones

26 December 2026, branch `v08/procgen-ways`, from `v08/base` (be7ac5d4). Reading, design and a few measurements; no trial games of mine. The numbers of `v08/procgen-2d` (17bcdc8f) and `v08/procgen-3d` (b3da7b8a) are worked in; both are still at work. Details: [inventory](procgen-ways/inventory.md), [research](procgen-ways/research.md), proposals [A](procgen-ways/a-gen.md), [B](procgen-ways/b-graph.md), [C and D](procgen-ways/c-join.md).

## 1. The finding
**Build one small package, `gen`, in which an agent writes a plan, a few drawings and a few rules, and the engine lays them out, proves the result and says what could not be had. Keep the big generators as they are, and join them with one seed in a thin layer, `worlds`.** First release: 2D levels from above and from the side, and a finite island with a village and a crypt. About 16 days for one agent. Endless land comes after that, 5 to 6 days more.

Three reasons:
1. **The gap is there, not in the big generators.** Bones makes land, villages, crypts and cities well, but not one level for a 2D game, and it cannot join pieces drawn by hand. The guide sends the agent to a random number.
2. **Plan first wins, in known games and in our trials.** Spelunky, Dead Cells, Unexplored and Diablo decide first what leads where, then take pieces, and dress them last. Ours: floors from a plan worked at the first go 300 times of 300, in 0.05 ms; floors learned from an example 1 time of 60, in 4 ms. Islands with places planned first: 81 of 100 can be walked, with places searched afterwards 18.
3. **Proof is what nobody offers, and what we can.** None of the seven tools I looked at says whether a level can be played. We have the hero's own movement, `nav`, and players that press keys; `procgen-2d` lets the real hero play a whole platform level, building included, in half a millisecond. The rules, `prove` and pictures of 40 seeds on one page give an agent something to correct itself by.

The weak side: it is a new little language. And the island is the hard part, not the levels: our generators do not know of each other, and 29 of 100 trial islands could not be made or walked.

## 2. What is there
Full table with times, seeds, slices and edits: [inventory](procgen-ways/inventory.md). Times: wasm in Node, one thread, this machine (Core Ultra 9 285K, shared), unless named.

| | Endless | In slices | Keeps changes | Same bits | Proves something |
| --- | --- | --- | --- | --- | --- |
| `terrain` | no: water needs the whole map | **steps up to 372 ms** | brushes, roads | tested | rivers arrive |
| `globe` | yes | yes, about 2 ms a tile (README) | no | not tested | – |
| `foliage` | **no: its grid starts at the corner of each land** | **steps up to 118 ms** | yes | tested | distances |
| `voxel` | yes | yes, 2.3 ms a column | yes, only what changed | tested | – |
| `town` | no | **no: 174–202 ms at once in wasm** | areas kept free | tested | doors and roads free; says what was left out |
| `dungeon` | no | no: 6–7 ms at once | no fixed rooms | 200 recipes of 200, my check; in no test | **keys before doors** |
| `city` | no | meshes | plan file | tested | – |
| `sprite` | – | – | the map is data | tested | `path` on a finished map |
| `scene` (`place`) | no | no | best of all: operations, undo, merge | not tested | a way for one walker size |

`stage`, `floorplan`, `model`, `mat`, `cast`, `figure`, `vfx`, `draw`, `mixer` and `kit` make things, people, pictures and music, not places to play in; they are in the full table.

**What no package can do**
1. A level for a 2D game: roguelike floor, platformer, farm.
2. Join pieces drawn by hand, or put "a room like this, far from the entrance".
3. Rules for tiles beyond neighbours that look alike.
4. Say whether **this** hero can make the jump. `nav.Walker` gets its jump typed in by hand, whatever the body in `phys` does.
5. One seed for a whole game. Some want 32 bits, some 64, each mixes in its own way, and `dungeon` seed 7920 begins with the second try of seed 1.
6. An endless land with villages, crypts, roads and rivers on it.
7. Show many results beside each other and say how much they differ.

**Found on the way, useful whatever is decided**
- **Almost nothing keeps to 2 ms a frame today.** `terrain` and `foliage` can be stepped, but in bites made for a loading picture. Whoever makes land during play gets a stop one can see.
- `foliage` in neighbouring tiles repeats one pattern and does not agree at the edges (read in `engine/foliage/scatter.blood`, near lines 243–300; not tried).
- `dungeon`, `globe`, `floorplan`, `scene place`, `stage`, `cast` and `figure` are missing in `games/same`.
- `dungeon` is good and used by no game. The guide should name it at "roguelike" and "dungeon".
- About 25 separate noise functions. Leave them: one for all would change every old world for nothing one can see.

## 3. What others know
Full tables with sources, dates and licences: [research](procgen-ways/research.md).

| Method | Take it for | Not for | Can it promise a playable level? |
| --- | --- | --- | --- |
| Plan as a graph, locks and keys | what leads where, pace, detours | forms | **yes, by making** |
| Pieces drawn by hand | places people remember | variety alone | yes, if each piece keeps its promise |
| Throwing and cutting rooms | crypts, houses | nature | joined, yes |
| Noise, fields, erosion | land, in any order | intent | no |
| Blue noise | plants, foes, loot | rows, meaning | distances only |
| Cellular automata, rewriting | caves, water, wear | far goals | check afterwards |
| Wave function collapse | choosing tiles that fit, last | plan, long thin things, large maps | check afterwards; can come to a stop |
| Answer sets, SAT | puzzles | time nobody can foretell, in a browser | yes, everything at once |
| Search with a critic | balance; choosing the best of 20 | speed | as good as the critic |
| Learned models at run time | style | same bits, small size | no |
| **Language model as author of the rules** | exactly our case | judging fun | what the engine checks |
| Layers of chunks with known margins | endless worlds with roads and sites | true drainage | as its layers |

What it comes to:
- **Order matters more than method:** large choice, plan, pieces, fill, things, proof. The games in the list differ in methods and agree on this.
- **Against ten thousand bowls of oatmeal** (K. Compton, 2016): few large choices instead of many small ones, rare exceptions, choices that depend on each other, one remembered place that comes once ([Oatmeal spice](https://www.boristhebrave.com/2026/07/05/oatmeal-spice/), 2026). Starfield's makers name the same faults: "very samey", "space quilts".
- **Endless does not mean blind.** With layers that read only lower layers, a road over kilometres comes out the same from both ends ([LayerProcGen](https://runevision.github.io/LayerProcGen/); its licence allows us the idea, not the code).
- **For agents:** when language models bred whole generators, the helpers they found again and again were validation, reachability and structure ([Siper, Khalifa, Togelius, August 2026](https://arxiv.org/abs/2608.17947)). These are the ones the engine should bring.

Code with free licences worth reading: WaveFunctionCollapse, MarkovJunior, DeBroglie, Edgar, Sturgeon, clingo (all MIT), stb herringbone (public domain or MIT), libtcod, rot.js (BSD-3), mapgen4 (Apache-2.0). Not to be read for code: LayerProcGen (MPL), Pixel Dungeon (GPL), Metazelda, Cataclysm, hauberk (unclear).

## 4. The proposals
| | **A: `gen` + `worlds`** | **B: graph of steps** | **C: ready kinds** | D: functions only |
| --- | --- | --- | --- | --- |
| The agent writes | plan, drawings, rules | 15 to 25 steps with expressions | dials, or a sentence | Blood |
| Roguelike floor / platformer, lines | 41 / 67 | 23 / 13 | 9 / 10 | about 440 (counted in the trial) |
| Something new, not foreseen | drawings and rules; `own` steps | new combination of steps | not possible | all |
| Proof | always, without asking | if the author writes it | always | if it is called |
| Says what could not be had | yes, in the words of the text | "filter gave 0 points" | yes | no |
| Endless worlds | second release | **strong** | only `voxel` | no |
| Danger | one more small language | a second programming language | all games alike | much code per game |
| Changes to what exists | small | large | smallest | smallest |
| Size, estimated, raw / packed | 150–230 / 60–90 kB | 250–400 / 90–150 kB | 60–100 / 25–40 kB a kind | less than A |
| Days for the first release | 16 | 22 or more | 15, for three kinds | 7 |

**I would take A**, and take over three things: from C the sentence as the way in ("a flooded crypt floor with a vault" gives a text to change, from a shelf in `library/`), from B a look at the result after every step, from D that all functions are public.

### What it looks like
A floor, shortened; all five texts are complete in [A, section 2](procgen-ways/a-gen.md#2-the-five-texts-in-full).
```
level undercrypt view=top size=64x40 tries=20
kind # wall solid
kind . floor
kind ~ water slow
kind + door door

pick mood                                  // one large choice
  5 dry
  3 flooded
plan                                       // what leads where
  start stairs_up
  goal stairs_down
  way start -> goal rooms=5..7
  loop start -> goal rooms=3..5 oneway
  branch 2..3 rooms=1..2 ends=treasure
  lock goal key=bone_key behind=treasure
room way size=6x5..11x8                    // drawn by the program
room branch size=4x4..6x6
piece vault for=treasure turns once        // drawn by hand
  #######
  #..$..#
  #.....#
  ###+###
join corridor width=1 doors=0.6
fill
  blobs ~ share=0.18 on=. if=flooded away=door:2
place hero hero 1 in=start
place item bone_key 1 in=treasure on=$
place foe rat 4..8 in=way,branch apart=4 from=start:8
prove goal
prove all rooms
```
```blood
let rules = gen.parse(app.text("crypt.level"))?                    // errors name the line and the closest word
let made = rules.make(seed.of("floor", depth), gen.Reach.of_top(4))
for s in made.left_out { app.log(s) }       // "branch of 3: only 2 found room; make size 72x40 or rooms=4..6"
map.take(made.cells, made.w, tile_of)       // plain letters, rooms, doors, spots with lasting names
```
For a platformer the same blocks with `view=side`: pieces with an entrance and an exit, a gap `a=2..reach*0.7` where `reach` is measured with the game's own `Feel`, and `tension` along the way. For the island: `land`, `site`, `town`, `dungeon`, `road`, `plants`, `lock … key=` across sites.

### How it meets the six demands
| Demand | Answer in A |
| --- | --- |
| 1. Same for the same seed | whole numbers wherever something is decided; seeds as a tree of names, `seed.of("floor", 3)`, so that a new part changes no other; `seed.small()` feeds the old packages, none of which has to change. Into `games/same` from the first day |
| 2. A few lines; says what it could not do | text of about ten kinds of lines; `left_out` with advice; the wish written last is given up first; `prove` never |
| 3. Proof | (a) in the generator, always: from above with keys in every order, from the side by playing it with the game's own hero; (b) with `nav` on the finished mesh, doors opened in turn; (c) with `playtest`, for a few seeds |
| 4. In slices, no edge | `Builder.step` for `par.Later` and `k.spare`, which are there. Endless: layers of chunks with margins. `town` has to be cut into steps first, and those of `foliage` made shorter |
| 5. Changes and fixed pieces | `keep`, `fixed`, `piece`; names such as `floor/3/treasure/1/bone_key`; `freeze` turns a seed one likes into a drawing. Finite levels are saved whole, endless ones as seed, version and changes |
| 6. Plain data | cells, rooms, doors, spots; `gen` depends on `math` and `geo` alone |

### First release
| In | Out, and why |
| --- | --- |
| `gen`: seeds, plan, rooms, pieces, corridors, fill, a small solver for looks only, places, proof | endless land of heights: needs `foliage` and `town` changed first, and most care for seams |
| Views from above and from the side, proved with the hero of `sprite` | moving platforms, ladders and wall jumps in the proof |
| `worlds`: a finite island or valley with villages, crypts, roads, keys across them | caves as meshes; rooms on top of each other in `gen` (`dungeon` has storeys) |
| `bones level look, steps, sheet, prove, spread, freeze` | an editor with wires and boxes |
| Two starters (a floor from above, a platformer), a shelf of 8 to 10 texts, words in the guide | WFC in three dimensions: `procgen-3d` has to show that it is worth it |
| `dungeon` with fixed rooms, `foliage` with a grid of the world, `nav` and `phys` on the same ground, `town` that knows water | answer-set solvers; models at run time |

Order: types and text → plan and proof → pieces and fill → side view → tools → `worlds` → starters. After the third step (about 5 days) roguelike floors and farm maps work, and one can stop there with something whole. Effort and risk of each step: [A, section 10](procgen-ways/a-gen.md#10-steps-effort-risk). The days rest on what packages of this kind took here (`dungeon`, 3,300 lines with tests: less than one), with a good deal added.

## 5. What the trials show so far
**2D** (`trial_levels`, 14 ways). I ran its counter here: native, one thread, 300 seeds (60 for "learned"). "First go": without a new try or a repair; with 60 seeds "worst 1 %" is the worst of all. In the end its own provers passed every level. Native and wasm gave the same bits for all 14 ways, 20 seeds each.

| | Middle | Worst 1 % | First go | |
| --- | --- | --- | --- | --- |
| Floor: plan first | 0.05 ms | 0.06 | 100 % | keys, loops, rooms with a purpose |
| Floor: pieces by hand | 0.05 ms | 0.09 | 100 % | |
| Floor: tiles learned from an example (WFC) | 4.1 ms | 8.9 | **2 %** | 4 repairs a level |
| Floor: `dungeon` of today | 2.1 ms | 3.7 | 100 % | in one bite |
| Platformer: beats within the hero's reach | 0.53 ms | 0.94 | 100 % | proof by playing included |
| Platformer: pieces by hand | 0.54 ms | 1.3 | 100 % | same |
| Platformer: learned | 19 ms | 69 | 2 % | 3 repairs a level |
| Land: noise / regions / learned | 0.73 / 0.67 / 42 ms | 1.1 / 2.5 / 94 | 99.6 / 99.6 / 95 % | |
| Cave: automata / diggers / chambers / learned | 0.50 / 0.14 / 0.42 / 11 ms | 1.2 / 0.2 / 0.6 / 22 | 73 / 100 / 99 / 75 % | |

**3D** (`trial_isle`, its own numbers, 100 seeds): one seed makes land, river, village, road and crypt in about 0.5 s.

| | Places planned first, land made to fit | Land first, places searched |
| --- | --- | --- |
| Made at the first go | 90 | 19 |
| `nav` finds the way beach, village, stair, crypt | 81 | 18 |
| A body in `phys` walks it there and back | 71 | 16 |

What this changed in the design:
- The plan is laid on a coarse grid. "How often does it not fit?" is answered for ordinary wishes: never in 300.
- Learned tiles may only dress what is already decided. They cost 25 to 80 times as much, and in floors and platformers they break the way.
- The proof from the side plays with the real hero instead of trusting a table. That was my largest risk; it is gone for standing ground, planks and thorns.
- The island costs more than I had thought: 4 days instead of 2.5. `town` lays streets through `terrain`'s river, `dungeon` has no way in, `terrain` no hole, and `nav` and `phys` disagree about steep ground (3 of 11 ways walkable, 11 of 11 once `nav` got the same triangles). **That last one is a fault of today, worth mending before any of this.**

Still open: do 40 levels side by side differ *to the eye*? How do unusual wishes fail (five locks in six rooms)? Does the plan still look good with pieces of very different sizes? Are villages and crypts from rules worth it in cells? If the finished reports say that plain Blood with a few helpers was easier for the agents than any text, D (7 days) deserves another look.

## 6. Questions only the user can decide
1. **What comes first?** My proposal: 2D levels and the finite island, then endless land. The other way round if the next show piece should be a world without an end: 5 to 6 days more before anything is out.
2. **Must an old seed give the same world after an update of Bones?** My proposal: no, only within one version. Finite levels are saved whole, and what a player changed is never lost. "Always" would freeze every mistake in the generators.
3. **When a wish cannot be had, stop or go on?** My proposal: in the game go on without it and note it; in tools and tests it is an error. What `prove` asks for is never given up.
4. **May players write level texts (mods, sharing)?** My proposal: yes. They hold no code; limits on size and tries come with the first release.
5. **Language models while the game runs?** My proposal: no. They write the rules before; the game stays small, free, offline and the same for everybody.
6. **Which starters?** My proposal: a roguelike floor (`--kind rogue`) and made levels as a choice in `--kind side`. A farm as a third only if you want farming games in the front row.
7. **Names and weight:** `gen`, `worlds`, `bones level`, and up to 90 kB packed for a game that uses `gen`, nothing for others. Agreed?

## 7. Not tried, not known
- No line of the proposals exists. The texts were checked by eye only. Sizes of `gen` and days are estimates; the basis is named beside them. The trial's levels I have seen only as letters, a handful of them.
- Talks and books were not opened, nor the source of any generator. For some papers I checked only title, year and place; `research.md` marks each as read, seen or known.
- Native times of the old generators: the run gave way to the tests of 0.7.
- Whether made levels are *fun* is not answered by any of this. `spread` and `sheet` show sameness; the rest needs people.
