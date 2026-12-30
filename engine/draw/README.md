# draw

2D pictures from text recipes, as [model](../model/README.md) makes 3D models from them: cards, badges, icons, tiles, boards. One recipe gives one transparent picture, or a whole sheet of named pictures. The processor paints it, without a graphics card, and the same text gives the same bytes on every machine.

A painted lamp in `build/lamp.draw`:
```
picture lamp view=(100,100) size=256 palette=ember light=(-2,-3) finish=gouache
use brush
fire: flame at=(50,41) scale=0.8 hot=main glow=accent
bowl: curve [(12,68),(88,68),(75,84),(47,91),(25,85)] second stroke=ink width=2
lip: line [(12,68),(48,72),(88,68)] smooth=1 taper=(0,1,0) width=4 accent
```
```sh
tools/bones sprite draw build/lamp.draw --save build/lamp.png
tools/bones sprite guide paint
```
`finish` on a picture, frame, group or shape chooses gouache, ink, watercolour, pencil, paper or enamel. The shape carries its marks as it moves. Vary repeats with `seed=17+i`. Light points towards the lamp. The distance from the outline gives a rounded surface and a rim. Shadows fall only on other paint. Try `form=folds` or `form=facets`. `group body fuse=2 main stroke=ink` joins plain shapes with one inside rule. The radius softens the joins and may lose thin tips. For exact colours leave off the light and finish.

`palette=orchard`, `lagoon`, `heather`, `ember` or `arcade` gives `ink paper main second accent light dark ground`. [brush.draw](../../library/drawings/brush.draw) has eight original parts to recolour. `use brush` looks beside the recipe first, then in `library/drawings`. A finish replaces the surface effects of a style on that part.

In another look: `--style comic-ink`, or `style art=comic-ink` as a line of the recipe. Then outline, shadow, facets, dots and grain come from the [style](../style/README.md), and `paper`, `ink`, `main` and the other roles are its colours. `art=none` on a shape or group keeps that part as it is.

`--save` writes the clear picture and a `.json` beside it. `--out` names the preview; with `--transparent` that is the bare picture too.

<details>
<summary>A playing card, line by line</summary>

Save this example as `seven.draw`.
```
picture card view=(250,350) size=500           # units of your own, x to the right and y down; 500 pixels wide
param rank=7
color ruby = #c01f34

shape heart                                    # drawn once, used four times
  p: path "M0 40 C-12 24 -42 6 -42 -16 C-42 -32 -31 -40 -21 -40 C-11 -40 -3 -34 0 -25 C3 -34 11 -40 21 -40 C31 -40 42 -32 42 -16 C42 6 12 24 0 40 Z"
shape corner
  t: text rank at=(25,34) size=36 font=bold fit=30
  h: heart at=(25,68) scale=0.27

body: rect (244,344) at=(125,175) round=16 #fbf7ec stroke=#b9b2a0 width=2 edge=inside
group face ruby
  c1: corner
  c2: corner turn=180 about=(125,175)          # the same pixels, turned
  big: heart at=(125,175) scale=1.4
  shine: circle 9 at=(100,155) radial(white, fade(white,0))
```
```sh
tools/bones sprite draw seven.draw                                      # a preview to look at, and notes on what is surely not meant
tools/bones sprite draw seven.draw --with "rank=8 ruby=#1040a0 size=1000" --save games/NAME/assets/card.png
tools/bones sprite guide                                                # the language on one page; topics in full, one or several: recipes use paint shapes looks text place frames variants example
```
</details>

**A sheet**: each `frame NAME` block is a picture of its own. `tools/bones sprite guide example` prints a recipe for 52 playing cards:
```sh
tools/bones sprite guide example > games/NAME/art/cards.draw
tools/bones sprite draw games/NAME/art/cards.draw --save games/NAME/assets/cards.png
```
In the game, [`art`](../art/README.md) loads `cards.json`; the sheet is static, so every frame is a still under its own name, and `ruby-1` and `ruby-3` are two cards:
```blood
let cards = shelf.look(k.path("cards.json"))                                   // once
batch.put(sprite.Sprite { x, y, ..sprite.Actor.new("hearts-7").sprite(shelf.looks[cards]) })
```

**One recipe, many variants**: a list with one variant a line, `gold-7 rank=7 ruby=#c0a020`, instead of frames in the recipe or a command for each:
```sh
tools/bones sprite draw seven.draw --variants cards.txt --with "size=300" --save games/NAME/assets/cards.png
```
All come into one static sheet, each under the name of its variant; a recipe with frames gives VARIANT-FRAME, such as `gold-7-front`. `--with` holds for all, and a variant's own settings win. A wrong line stops all, with its number and its name. `tools/bones sprite guide variants` says how a list is written; [`bones model`](../model/README.md) reads the same lists.

**Shared parts**: `use parts/frame.draw` takes the shapes, params and colours of another recipe, and its other parts as one shape, `back: frame title="Lion"`. So a frame for a hundred cards is written once. `tools/bones sprite guide use` tells how. This package opens no files; whoever draws hands them over:
```blood
let (name, files) = model.read_recipe("cards/lion.draw", "", draw.language(), [""])   // from disk; model.collect takes a reader of your own
let d = draw.paint(draw.read_files(name, files)?, "size=256")?
```

In code:
```blood
let d = draw.pictures(text, "rank=8 size=256")?         // fails { model.Bad }: every mistake with its line and what to do
let p = d.pictures[0]                                   // name, w, h, px: RGBA with straight alpha; pivot_x, pivot_y
let a = sprite.Art { w: p.w, h: p.h, px: p.px.clone() } // then batch.sheet.add(a), or art.png(a)
for n in d.notes { … }                                  // shapes outside of the view, text that leaves it, letters no font has
```

- **Shapes**: `rect circle ellipse polygon star gear line arc path text curve leaf petal`, and your own. **Looks**: fill, stroke with joins, ends, dashes, inside or outside; gradients along a line or from a middle; opacity. **Blocks**: `group clip repeat row grid ring mirror if frame`, and `cut` for holes; `clip` and `cut` also take the name of a part.
- **Edges** are measured with 32 lines in each pixel, exact along them. On plain shapes, turns by 90, 180 and 270 degrees and mirrored copies around the middle of the picture are the same pixels as the first.
- **Colours** are mixed as they are written, encoded for a display, as `ui` and drawing programs do it. The words (`red`, `teal`, `white` …) are those of models and a little softer than pure colours; write `#ffffff` for pure white.
- **Limits**, each with a message that names the line: 4096 pixels a side and 67 million in all pictures together, 2000 frames, 50,000 shapes, 3 million corners, 12 of your own shapes inside each other, about ten seconds of painting. In one sheet a picture has at most 2046 x 2046 pixels.
- **Not there**: free painting, tracing, general blur, pictures inside a picture, fonts other than the four of `ui`, joined scripts such as Arabic, opacity of a group as a whole (it goes to each shape in it).

## Numbers

On Linux arm64 with a built tool, an 18-part gouache flower at 512 × 512 with light, preview, PNG and JSON took 0.30 s. A sheet of 40 at that size took 3.90 s. An x86-64 build under QEMU and the arm64 build gave identical PNGs for twelve frames at 96, 192 and 384 pixels.

The 52 cards of the example, 200 x 280 pixels each, with the sheet, the preview and both files: 0.15 s on one core of a Core Ultra 9 285K. One card of 1000 x 1400: 0.08 s. `draw` in `games/same` has the same hash natively, with 1, 3 and all threads, and as wasm.
