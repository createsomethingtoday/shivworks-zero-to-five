# pieces

Towns, castles and stations from pieces that fit together, such as a corner of a lane, a stair or a gable. A set is a text: which side of a piece fits which, in words, and what may be built from it.
First comes a plan of what leads where, with a way to the top. Only then are pieces chosen, so there is always a way. Players may build on: the rest makes room.

## A set
Begin with one of the two there are: `tools/bones pieces print harbour --save build/mine.pieces` (or `station`, on squares). Then, after every change:
```sh
tools/bones pieces check build/mine.pieces     # what fits nothing, what is missing and the line to add, where one cannot walk
tools/bones pieces sheet build/mine.pieces     # a picture of all pieces with their sides named
tools/bones pieces look  build/mine.pieces --seed 7
```
```
pieces harbour cell=5 high=3 levels=8        // metres of a piece and of a storey; storeys at most (3 to 12)
side path open                               // open meets open: one walks through
side wall                                    // without a word it is shut, and meets all that is shut, also `air`
side ridge joins                             // meets only what joins: a roof that goes on
side head meets=wall                         // narrower: only these words
pick roofs                                   // one large choice for a whole town, with weights; use it with if=clay
  4 clay
  2 slate
paint tiles #c2593a,#a9482f per=house if=clay     // colours for a material: per= house, quarter or town
look                                         // lines before every recipe: materials and shapes of your own
  material tiles = brick color=#eeeae4
piece lane for=way front=path back=path rest=edge on=ground,rock
  s: box (5,0.12,5) at=(0,0.06,0) stone      // a recipe of `model`, front towards -z, floor at y=0
piece stair for=stair tall=2 front=path back=head rest=flank up.back=path on=ground,rock
plan
  grid loose rings=5                         // or: grid square size=12x11
  land hill high=3..4 if=hill                // hill ridge twins crater slope flat
  way start -> top
  square 1..2 size=5..9
  landmark 1 at=square
  branch 3..6                                // ways off; `high 1..2` are bridges over it all
  quarters 2..3
  houses share=0.7 tall=1..3 lot=1..3        // also: gardens share=, passages share=
prove top                                    // also: all ways, landmark
```
- `for=` is what the plan uses a piece for: base, way, stair, bridge, passage (a way under a house), house, cap (its roof), garden, wild, square, landmark. Pieces turn by themselves.
- `on=` names the tops it may stand on, `top=` the one it shows. Houses of one `kin=` stand together. `weight=2` is twice as often. `tall=4` for more storeys.
- What is wrong is told before anything is built: `fault, line 141: a roof that goes on at three sides is missing. Add: piece NAME for=cap front=pipe …`
- Side walls of a stair in one slanted piece, and nothing beyond an open side: a body catches on ends and corners. Two faces of one piece in one plane flicker.

## In a game
```blood
let s = pieces.Set.parse(TEXT)?                                   // fails pieces.Bad with line and word
let k = pieces.Shapes.new(s)
for i in 0..s.pieces.len() { k.take(s, i, model.build_text(s.recipe(i), "")?.finish(model.Bake { apart: true })) }
let t = s.build(root.of("town", 0))                               // t.left_out: wishes that found no room
for i in 0..t.parts() { let m = k.model(s, t, i); m.textures = k.textures.clone(); ids.push(batch.add(m)) }
let ground = k.solid(s, t, i)                                     // the same triangles, for phys and nav

let q = t.grid.cell_at(x, z)?                                     // the column a player points at
match t.change(s, q, .Up) {                                       // Up, Down, Way, Garden
    .Ok(c) => for i in c.parts { … }                              // shape one a frame: batch.remesh(ids[i], j, m.meshes[j], 0, 0) for each mesh
    .Err(why) => k.caption(why)                                   // "a way would end in the air"; nothing has changed
}
let bytes = t.save(s)                                             // s.load(bytes)?: whole, whatever later versions build
```
`k.take` also takes a model from elsewhere, `cell` metres wide about the origin. `t.spot(s, t.start.to_u64())` is where a player lands, `t.goal` the top.
`games/pieces_tool` is all of this in one window: click builds, right click takes away, G a garden, R a way.

## Numbers
A desktop with an arm64 chip, three rounds of 100 towns and 800 changes each, others at work beside it:

| | harbour, 5 rings, 320 columns | station, 132 columns |
| --- | --- | --- |
| to build: middle of a round, worst | 1.8 to 2.7 ms, 5.3 ms | 0.5 to 0.8 ms, 1.6 ms |
| to decide a change: middle, worst | 0.07 ms, 0.14 ms | 0.03 ms, 0.06 ms |
| to shape one district: middle, worst | 0.11 ms, 0.36 ms | 0.19 ms, 0.73 ms |
| saved | 17 kB | 7 kB |

In a browser build, packed: 62 kB to build and draw, 70 kB with changes and saving, on top of a game that has `model` (306 kB, if nothing else in the game uses it). A game without `pieces` pays nothing. A set is 2 to 3 kB.
Same seed, same bits: `games/same` compares threads, wasm, saved and rolled back. `games/together` walks a body from the landing to the top, also after changes.

## Limits
- 64 kB of text, 96 pieces, 256 tiles with their turns, 12 storeys, 9 rings or 40 by 40 columns. Players may write sets: hostile texts and saves are in `games/fuzz`.
- One landing and one top, stairs of one storey. No rooms inside: that is `town` and `dungeon`. An old seed may give another town after an update; save what is played.
- The check knows rules, gaps and what sticks out. Whether it is beautiful, only a picture says.

## Papers
Merrell 2007 (model synthesis) and Gumin 2016 (WaveFunctionCollapse) for choosing tiles by what their neighbours allow. The loose grid follows Oskar Stålberg's talks on Townscaper: hexagon of triangles, pairs joined at random, split into quads, relaxed. No code of theirs is here.
