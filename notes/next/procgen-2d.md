# Levels for 2D games from seeds: what was tried and what came of it

![Four kinds of level in the game](procgen-2d/game.jpg)

Trial of 26 December 2026 on branch `v08/procgen-2d`. Four kinds of level, nine methods, 14 pairs of them, all walked or jumped through in one game: `games/trial_levels` (**M** method, **N** seed, **K** kind, **E** without end, **H** show the way, **F** dig or build). The makers are a package without graphics, `games/trial_levels_make`; `trial_levels_count` measures, `trial_levels_sheet` draws the sheets on the processor.

## Findings

1. **Structure first, then form.** In all four kinds the best levels came from a method that decides first what the level is (a graph of rooms, a chain of beats, chambers and passages, an island with a mountain) and only then lays cells. They are also fast: under 1 ms a level in the middle.
2. **Tiles learned from an example (wave function collapse) are the weakest tool here.** They cost 30 to 120 times as much as the best method for the kind, only 2 to 8 of 100 floors and platform levels are right at the first go, and what comes out has the texture of the example but no plan. With a sketch as a wish they make good coasts. Worth having for *surfaces and edges*, not for *levels*.
3. **The prover is worth more than any method.** It plays the platform level with the very `sprite.Walker` of the game and gives back the presses. It found things no look at a picture finds: hand-made pieces with a pit one cannot leave (in 13 of 60 levels), coins nobody can take, three floor pieces whose way out led into rock. With a prover even a poor method gives playable levels: 100 % in all 14 pairs.
4. **All of it fits into a frame.** Nothing but `dungeon` (one call, up to 5.5 ms) and learning an example (once a game, 2.2 ms) takes longer than 0.9 ms in one piece.
5. **Worlds without an end work**, both kinds: 64 x 64 cells of land with coast, rivers, roads and villages for 4.9 ms in slices of at most 0.92 ms; 60 columns of platform level for 0.2 to 0.9 ms. The same bits from whichever side one comes, no edge to be seen, and what the player changed is still there.
6. **The same bits everywhere**: natively on 1 and on all threads and in wasm, for all 14 pairs and the platform levels without traps, although the prover counts in `f32`.

## Which method for which kind

| Kind | Take | Why | Second choice |
| --- | --- | --- | --- |
| Floor of rooms | **graph**, with **pieces** in its rooms | the graph gives gate, key and guard their order; the pieces give rooms a face | `dungeon` as it is, for the most natural plan |
| Platformer | **beats** for the way, **pieces** as beats of their own | beats fit any hero, pieces have the best single places | |
| Outdoor map | **noise** for islands and endless land, **regions** where the map has a purpose (farm, village) | both 0.7 ms and both look like places | learned coasts, if somebody draws the example |
| Cave | **graph** of chambers | lakes, narrow places, rings: one remembers where one was | automata for a wide open cave |

## Numbers

1,000 seeds for each row, a desktop with an arm64 chip, one thread, `nice -n 10`.

| Kind | Method | Time, middle / worst (ms) | Longest slice (ms) | First go | Proved | Different (closest two) | Route | Range | Lines besides the recipe |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Floor | graph | **0.04** / 0.07 | 0.05 | 100 % | 100 % | 38 % (17) | 89 % | 21 | 0 |
| | pieces | 0.06 / 0.13 | 0.07 | 100 % | 100 % | 49 % (14) | 83 % | 23 | 108 for 12 pieces |
| | learned | 5.0 / 31 | 0.22 | 2 % | 100 % | 42 % (27) | 86 % | 57 | 20 |
| | thrown (`dungeon`) | 2.4 / 5.5 | 5.4 | 100 % | 100 % | 46 % (25) | 83 % | 61 | 0 |
| Platformer | beats | **0.51** / 1.0 | 0.11 | 100 % | 100 % | 41 % (11) | 52 % | 41 | 0 |
| | pieces | 0.52 / 20 | 0.22 | 96 % | 100 % | 39 % (3) | 52 % | 42 | 133 for 17 pieces |
| | learned | 32 / 105 | 0.87 | 8 % | 100 % | 39 % (15) | 52 % | 62 | 16 |
| | beats, no traps | 12.5 / 17 | 0.83 | 100 % | 100 % | | | | 1 |
| | pieces, no traps | 14 / 34 | 0.84 | 70 % | 100 % | | | | 1 |
| | learned, no traps | 34 / 106 | 0.71 | 1 % | 100 % | | | | 1 |
| Land | noise | 0.80 / 1.6 | 0.18 | 99.6 % | 100 % | 52 % (31) | 91 % | 30 | 0 |
| | regions | **0.66** / 1.1 | 0.10 | 99.9 % | 100 % | 50 % (31) | 91 % | 58 | 0 |
| | learned | 47 / 103 | 2.15 | 95 % | 100 % | 53 % (34) | 91 % | 28 | 26 |
| Cave | automata | 0.30 / 0.58 | 0.08 | 72 % | 100 % | 54 % (36) | 88 % | **75** | 0 |
| | walkers | **0.15** / 0.18 | 0.07 | 100 % | 100 % | 52 % (23) | 90 % | 47 | 0 |
| | graph | 0.43 / 0.79 | 0.29 | 99 % | 100 % | 51 % (31) | 86 % | 63 | 0 |
| | learned | 14 / 29 | 0.72 | 85 % | 100 % | 50 % (35) | 87 % | 61 | 22 |

- *Time*: each row was measured three or four times on a machine others were using. Middle values agreed within 7 %, apart from the shortest. *Worst* and *longest slice* are the lowest of those runs, and a level with a slice over 1 ms (learned land 2.5) was made up to three times more, the lowest counting: the work is the same each time, so whatever goes away was another program. In single runs slices of 3 ms, up to 32 ms with all cores taken, were seen; a game on a full machine will see them too.
- *First go*: no second try, no mending, no tunnel dug to join parts. *Proved*: after at most 40 tries. When it cannot be done, the level says so in a sentence.
- *Different* (all pairs of the 1,000): share of cells that differ between two seeds, among those that are not the same in nine of ten levels anyway; in brackets the two most alike. *Route*: how much of the way from start to goal two levels do not share, in blocks of 4 x 4 cells. *Range*: openness and length of the way, each in steps; how many fields the 1,000 levels fill.
- *Lines*: a recipe is 3 lines at least (kind, method, seed) and 8 with every wish said, for all four kinds. The column counts what the method needs besides it.
- Memory of the whole wasm module after 25 to 200 levels: 1.1 MB, with tiles up to 2.1, `dungeon` 3.2. A level is 2 to 3.5 kB of cells and about 30 things of 12 bytes. In wasm (Node) a level takes 1.6 to 4 times as long, the short ones most (40 seeds).

**No traps** (`no traps` in the recipe) goes on searching until the hero has been everywhere. Pits one cannot leave get thorns, coins nobody can reach are taken away, and the proof is played once more. Before: beats 0 of 60 levels with a trap, pieces 13, learned 45. After: 0, 0, 0. It costs 12 ms more a level, in slices.

## As a player

Twelve seeds of each, looked at in full size. The small ones are in [procgen-2d/](procgen-2d).

- **Floor, graph** ([picture](procgen-2d/floor-graph.jpg)): a place. One sees the gate and asks where the key is. A bit boxy: the coarse grid shows.
- **Floor, pieces** ([picture](procgen-2d/floor-pieces.jpg)): the rooms with the most character, a chest behind water, halls of pillars. With 12 pieces the same room comes back within one level; 30 would do.
- **Floor, learned** ([picture](procgen-2d/floor-learned.jpg)): rooms and corridors at first sight, then ladders of parallel corridors and halls without a reason. Noise that looks like a dungeon.
- **Floor, thrown** (`dungeon`, [picture](procgen-2d/floor-thrown.jpg)): the best plan of all, rooms share walls as in a house. The rooms are empty and the hero starts in a corner.
- **Platformer, beats** ([picture](procgen-2d/side-beats.jpg)): reads like a level: rest, test, rest, a climb. Every silhouette is another.
- **Platformer, pieces** ([picture](procgen-2d/side-pieces.jpg)): the best single places, overhangs and a hidden cellar. One knows them all after three levels. Among 1,000 seeds the two most alike differ in only 3 % of the cells: 17 pieces are too few.
- **Platformer, learned** ([picture](procgen-2d/side-learned.jpg)): up and down without a rest, coins everywhere. Playable, but nobody meant anything by it.
- **Land, noise** ([picture](procgen-2d/land-noise.jpg)): convincing islands; one wants to go to the tower. Rivers still run straight for long stretches.
- **Land, regions** ([picture](procgen-2d/land-regions.jpg)): village, fields and wood have their quarters, bays and capes are bolder. Capes that meet the rim of the map are cut off straight.
- **Land, learned** ([picture](procgen-2d/land-learned.jpg)): pretty, but always the mountain in the middle and the wood as a ring around it.
- **Cave, automata** ([picture](procgen-2d/cave-automata.jpg)): fills the frame with pillars; no spot differs from the next.
- **Cave, walkers** ([picture](procgen-2d/cave-walkers.jpg)): the poorest. Straight cuts, square crumbs of rock.
- **Cave, graph** ([picture](procgen-2d/cave-graph.jpg)): the best. Chambers with a lake, a neck between them, a ring back.
- **Cave, learned** ([picture](procgen-2d/cave-learned.jpg)): winding burrows, a mole's work; good for a nest, tiring as a level.

**What makes one better than another**: a reason for each place (lock, guard, treasure behind effort); rests between the tests; one large thing to find one's way by; and few crumbs. None of it comes from the noise or the tiles; all of it comes from the plan. That is why a method is best judged by whether it *has* a plan.

## Going on for ever, fixed pieces, changes

- **Sideways** ([picture](procgen-2d/strip.jpg)): the height at each seam comes from the seed and the number of the seam. Each part is proved from its first ground to its last, so the whole is. 40 parts were also played through in one go (2,400 columns), for 2 methods and 2 seeds.
- **In all directions** ([picture](procgen-2d/world.jpg)): five layers: ground, rivers, one site a part, roads between neighbouring sites, the finished part. A layer looks only at finished layers below it and a fixed ring of neighbours; so the order does not matter. Of 105 sites in three worlds one can walk to 102 from the first village; the other three lie on islands, and nothing says so yet.
- **Learned tiles without an end** ([picture](procgen-2d/weave.jpg)): works too, with four layers of blocks, each shifted by half a block. 275 blocks without one contradiction and no seam, but 570 ms for 64 x 64 cells instead of 4.9, and the large forms are lost.
- **A fixed piece in the middle** (`fixed X Y` and rows of signs), 30 seeds for each pair: all levels proved, the piece whole in all but one platform level made from learned tiles, 5 cells in 30 learned lands, and its treasure can be reached. Walls of the piece are opened where a way in is needed. Two lessons: tiles that know only their example cannot be made to fit a foreign piece (0 of 60), so it is laid over them and then joined; and the graph needs 8 tries to get out of the piece's way. `dungeon` cannot do it: the piece is drowned.
- **Changes** lie on top as a list of cell and sign for each part, also as text for a save. A test digs, walks 1,000 cells away until the part is forgotten, comes back, and finds the hole.

## What an agent writes

```
level cellar
kind floor
way graph
seed 7
size 56 36
rooms 12
locks 2
foes 9
loot 6
fixed 24 16
#############
#...o...o...#
#.o...$...o.#
#############
end
```
The platformer takes `hard 0..100`, `jump 52`, `speed 105` and `no traps`; the land `water` and `wood`; `pieces … end` and `example … end` replace those of the trial. Not understood is told in words: `line 4: 'monsters' is no word of a level: …`, `beats` is taken when `graph` makes no platformer. Not to be had, too: `only 4 of 6 chests: no more hidden places`.

## What belongs in the engine

A package **`engine/level`** (plain data, no graphics), about 2,400 lines with tests, beside `dungeon`:

```blood
let l = level.make(level.read(text))        // all at once, or
let j = level.Job.new(recipe)               // in slices: `while j.step() {}` or with `par.Later` and `k.spare`
l.cells  l.things  l.rooms  l.notes         // signs, what stands where, what each room is for, what could not be had
l.tiles()                                   // for `sprite.Walker`, `Tiles.path`, `Field`
level.prove(l, feel) -> level.Proof         // .ok, .presses, .traps, .out_of_reach, .words
let w = level.World.new(recipe); w.work(x0, y0, x1, y1); w.cut(…); w.change(x, y, sign); w.changes()
```

| Part | From the trial | Effort (one agent) | Risk |
| --- | --- | --- | --- |
| Recipe, level, slices, prover from above, prover for `Walker` | `make`, `prove`, `noise` (700 lines) | 2 days | low: tested as it is |
| Floors and caves by graph, pieces, with the checker for pieces | `floor`, `cave` | 2 days | low |
| Platformer by beats, pieces as beats | `side` | 2 days | middle: heroes with wall jump, dash or double jump need acts of their own in the prover |
| Land by noise and regions, World and Strip | `land`, `forever` | 2 to 3 days | middle: islands without a way, long straight rivers |
| Learned tiles | `solve` (320 lines) | 1 day, later | leave out of the first release |
| `Brush`: edges and corners of grounds in `sprite` | `view.blood` | 1 day | low; `sprite.Tiles.blob` is close |

**The prover first**: it is useful for levels drawn by hand too (`bones check` could say "this coin cannot be reached with this hero"), and it makes every later method safe.

Two wishes for what is there: `dungeon` should work in slices and take a fixed piece; `app` lacks names for the keys H, K and N.

## What does not work, and what was not tried

- The prover presses in 11 patterns only. "No way" means "none found with these": a player with finer hands may still get out. It never calls something possible that is not.
- Foes are not part of the proof, nor is time: a level can be proved and unfair.
- **The playtester of Bones** wins the first floor (both keys and the way out) and the first land. It does not win the other two. In the cave a foe stands in a narrow pass and the tool walks into it until the hearts are gone: foes belong in the proof, or away from necks. In the platformer it hops at random and never makes the first exact jump; the prover's own presses do. For this the game has `STAY=1`, which leaves out the four keys that swap the level: without it the tool swapped the level on its way and reached neither the floor's goals nor the cave's.
- A bot in the tests, which follows the game's own way and the prover's presses, reaches the goal in all 14 pairs (two seeds each).
- Windows of 2 x 2 signs gave only noise for the land (12 % proved); 3 x 3 with wishes alone took 770 ms and five tries. Only the sketch as a hard wish, away from its borders, helped.
- The tests measure difference, not whether one likes it. No other person has played.
- Not tried: grammars of shapes, answer sets and other real solvers, large pieces in the manner of Dead Cells with several ways out at once, vertical platform levels, levels for two heroes, seasons of a farm, hexagons, any machine but that desktop.

## Where the ideas come from

Only ideas, no foreign code: overlapping tiles from an example (Gumin, WaveFunctionCollapse, 2016) and changing a finished pattern block by block (Merrell, 2007); caves from cellular automata (Johnson and others, 2010); beats and rhythm (Smith and others, Launchpad, 2009); locks and keys on a graph (Dormans, 2010); rooms from a grid with a sure way (as Spelunky does); layers with fixed neighbours for endless worlds (as LayerProcGen does). Signs, pieces, examples and pictures are our own.
