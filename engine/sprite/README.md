# sprite

2D games: sprites, tile maps, camera, lights with shadows, platformer movement, physics and paths. Only `Painter` needs a GPU, so rules can be tested. Text and menus over the game come from `ui`.

```
let b = sprite.Batch.new()                                  // once
let hero = b.sheet.add(sprite.Art.from_text([".r.", "rrr"], [("r", 0xd04040)]))   // or Art { w, h, px } from an image
let map = sprite.Tiles.new(100, 24, .Square, 16.0, 16.0)
let _ = map.add(sprite.Kind { cells: ground, auto: true, solid: .Full, opaque: true })   // becomes kind 1
map.fill_text(rows, [("#", 1)])
let paint = sprite.Painter.new()
paint.set_field(sprite.Field.new(map, true))                // again whenever walls change; true: sky comes from above

walker.step(map, [lift], sprite.Feel {}, sprite.Wish { move_x: x, jump: hit, hold: held }, 1.0 / 60.0)   // every tick
camera.follow(walker.x, walker.y, 5.0, 1.0 / 60.0)

b.begin(camera.view(app.w, app.h))                          // every frame
b.tiles(map, 0, false)
b.put(sprite.Sprite { cell: hero, x: walker.x, y: walker.y, layer: 1 })
b.lights.push(sprite.Light { x: 40.0, y: 90.0, r: 120.0 })
paint.draw(mut b, sprite.Sky {}, mut cmd)
```

- **World units** are art pixels, y down. A sprite's place is its feet. `layer`, then `order`, then the order of `put` decide who covers whom; for a view from above use `order: y` and `upright: true`.
- **Pixel mode** (`Camera.pixel`, on by default) draws one pixel per art pixel, enlarges by a whole number and still scrolls smoothly. Off, sprites are smooth at any scale.
- **Gliding** (`Camera.glide`, off by default) keeps the pixels as large and as sharp, but lets everything move by single pixels of the screen. Take it for far layers and for a camera that follows softly: without it they tremble by one art pixel against each other. Turned sprites then have finer edges than the grid of the art, and glows (`blob`) larger than 16 are smooth.
- **Slow machines**: `camera.share = quality.scale` ([app.Quality](../app/README.md#quality)) draws gliding art with fewer pixels, for a third of the time at 4K. Its pixels stay as large and as sharp; things glide in halves or thirds of an art pixel, or in whole ones, and the camera as before.
- **Tiles**: `Square`, `Diamond`, `Hex`. `auto` picks among 16 pictures by joined edges or 47 by edges and corners (`blob_masks()` lists them in order; several sets of 47 are mixed). `center`, `cell_at`, `path` work on all three.
- **Land that stays the same**: `Batch.tiles` and the maps of [art](../art/README.md) put their tiles once, a quarter of the view further than it reaches, and draw them again from the graphics card until the map changes or the camera has gone that far. For other large parts of a picture: `if batch.begin_still(id, what) { … batch.end_still() }`, where `what` holds every number that decides how the part looks.
- **Walker**: late and early jumps, short hops, one-way planks, moving platforms, corner slip, extra jumps. `landed`, `jumped`, `wall` are for effects.
- **Levels made for this hero**: `rules.make_for(seed, sprite.Jumper.new(16.0, 16.0, feel, walker))` with a text of [gen](../gen/README.md). `Tiles.solids_of(level, 16.0, 16.0)` is its ground without pictures, `Wish.of_press(p)` plays `level.proof.presses`, from the tick on in which the hero stands at the start.
- **World**: balls and boxes with stacking, friction and bounce, against square tiles. `knock` is for sounds.
- **Light**: `Sprite.glow` 0 is lit, 1 keeps its own colours, above 1 blooms. `Sky.haze` shows lit air. Light colours bend softly towards white, 255 becomes 247; `Sky { exact: true }` without lamps gives every colour exactly as it is in the file. `bloom` above 0 also lifts dark beside white.
- **Isometric art**: `Art.solids([sprite.Lump.box(..), sprite.Lump.ball(..)], w, h, foot, false)` paints houses, trees and people from small solids, all in one light. `games/start_tiles` shows it.
- **Leaning pictures and nets**: `Batch.lean(x, y, ax, ay, bx, by, s)` draws a picture with its two half sides anywhere, `Batch.net(at, uv, triangles, s)` triangles that bend; both are lit, sorted and drawn with the sprites. Figures of bones: `engine/puppet`.
- **Thousands of sprites**: `Batch.put_all` makes them on several threads. A sprite is sixteen bytes for the card: place, angle, and where its look is; the card turns it. Those that agree in cell, size, pivot, `tint`, `glow` and `flash` share one look of 32 bytes, so a few fixed tints and sizes are cheaper than a new one for every sprite. An `upright` one always has a look of its own.
- **Your own art**, from `.png`, `.aseprite` and Tiled maps: [art](../art/README.md). `Sheet.add_all` takes many pictures at once.
- **Clips**: `Actor` plays the clips of a `Look`: `play("run")` every tick, `then("idle")` waits for the end, `cues` has the events of this tick (steps, blows), `box` a named rectangle such as the blade.
- **Frames that stretch**: `sheet.nine(cell, 6.0, 6.0, 6.0, 6.0)` once, `batch.nine(n, rect, sprite.Sprite { layer: 3 })` for signs and boxes of any size.
- **Also**: `Anim`, `Batch.parallax`, `rect`, `blob`, `Camera.kick`, `View.to_world`, `noise`, `debug_text`, `debug_rect`, `debug_world`.

Movement, physics and paths use no clock and no random numbers: the same input gives the same game.

## Painting pixel art

```
let p = sprite.palette("meadow") ?? sprite.Palette { name: "" }           // or none: then any colour goes
let (green, wood, stone) = (sprite.ramp(0x58a048, 6), sprite.ramp(0x8a5a3a, 5), sprite.ramp(0x8a8a9a, 6))
let a = sprite.Art.new(160, 100)
a.trunk(40, 90, 44, 5, wood)                                               // x, foot, height, half its width
a.crown(40.0, 36.0, 60.0, 44.0, green, 3)                                  // middle, size, ramp, seed: another number, another tree
a.crate(80, 90, 24, wood, 1)
a.rim(-1.0, -1.0, 0.8)                                                     // outlines, dark away from the light at the upper left
a.bricks(0, 91, 160, 9, stone, sprite.Course { w: 16, h: 9 }, 2)
a.to_palette(p, 0.0)
let cell = b.sheet.add(a)
```

- **Colours**: `ramp(colour, n)` makes 4 to 7 steps from shadow to light around a colour; shadows lean to violet and lights to gold (`ramp_with` changes that). Give every painter a ramp, not a colour. `tone(ramp, 0.7)` picks one.
- **Palettes**: `handheld` (four tones), `handheld grey`, `8-bit`, `home computer`, `16-bit`, `dusk`, `meadow`, `ember`, `frost`, `candy`. `p.ramp(colour, n)` is a ramp within one; `to_palette(p, 0.6)` mixes two colours in a pattern where one is missing.
- **Painters**, all on `Art`: `trunk crown leaves pine tufts` · `rock` · `cloud hills pines bands` (a sky in steps) · `bricks planks crate barrel` · `plate rivet tube dome wheel` for machines. `sprite.water(w, h, ramp, 4, seed)` and `sprite.flames(w, h, ramp, 8, seed)` give pictures that follow each other for ever. What none of them does: `rect`, `disc`, `line`, or `Art.from_text`.
- **Order**: paint things first, then `rim` over all of them, then the ground, which wants no outline. `settle()` takes away lonely points after painting of your own with `noise`.
- **Ground**: `map.add(sprite.Kind { cells: b.sheet.add_all(sprite.ground_tiles(16, earth, grass, 1)), auto: true, solid: .Full })`: grass along every free edge, right corners inside and out, three sets mixed. An empty ramp for the grass gives bare rock.
- **To `ui`**: `u.canvas.add_image(w, h, a.times(3).px)` for a picture in the interface that stays sharp.

## Dolls

```
let guard = sprite.Doll { tall: 32, coat: sprite.ramp(0xa03840, 5), hat: sprite.ramp(0x708090, 4), tool: sprite.ramp(0xb0b8c8, 4), reach: 0.5 }
let look = guard.look(mut b.sheet, 1)                                      // idle walk run jump strike hurt fall creep
actor.play("walk"); actor.tick(look, 1.0 / 60.0)
b.put(sprite.Sprite { x, y, layer: 1, ..actor.sprite(look) })
```

- **Who it is**: `tall` in points, `skin hair coat legs boots` as ramps, and what may be left out: `hat` with `brim` and `peak` (a cap, a traveller's hat, a wizard's), `hood`, `beard`, `scarf`, `cape`, `tool`. `hem` 0.5 is a long coat, 1 a robe; `broad`, `head`; `line` a closed line in one colour (below 28 points there is one by itself, with flat colours and a broader body: so few points need it); `around` a pale line that keeps a small figure apart from a busy ground; `only` holds it to a palette.
- **Sides**: 1 is a profile that looks to the right. With 8 the clips are called `walk 0` to `walk 7`, and `sprite.side_of(dx, dy)` says which one: 0 comes towards us, 2 goes right, 4 away. `above: 0.4` for a view from above.
- **Movements of your own**: `guard.look_with(mut b.sheet, 1, TEXT)`, where `TEXT` is in the form of `sprite.MOVES`: a head line `wave 8 0`, then a line of angles for each drawing. `moves_only("idle,walk")` leaves out what a figure never does; painting all eight from eight sides takes a moment while loading.
- **In 3D**: [standee](../standee/README.md).

## Checking it

`tools/bones sprite check FILE.png --with "palette=handheld size=16x24"` names every colour that does not belong with its nearest neighbour in the palette, lonely points, and a wrong size, each with its place. For a screenshot `--with screen`: how large the points are, which places have points of another size, and which lie between two points. In code `a.faults(sprite.Craft { palette: .Some(p) })` in a test keeps a fifth colour out of a game with four.

## Numbers (M4, least of 300 frames, machine shared with other builds)

| [`sprite_demo`](https://github.com/spacemandev-git/bones-games-engine/tree/v0.4.0/games/sprite_demo) of v0.4.0 | sprites | CPU frame | GPU sprites | GPU lights |
|---|---|---|---|---|
| platformer 1080p | 369 | 0.12 ms | 0.18 ms | 0.16 ms |
| village 1080p | 643 | 0.07 ms | 0.04 ms | 0.07 ms |
| platformer + 20 000 | 20 152 | 0.67 ms | 0.30 ms | 0.03 ms |
| the same at 4K | 20 152 | 0.87 ms | 0.32 ms | 0.03 ms |
| platformer 1080p, gliding | 137 | 0.05 ms | 0.39 ms | 0.02 ms |
| platformer 4K, gliding | 177 | 0.05 ms | 1.56 ms | 0.02 ms |
| platformer + 20 000 at 4K, gliding | 20 137 | 0.57 ms | 12.3 ms | 0.02 ms |

Enlarging to the screen adds 0.31 ms at 4K without gliding; the small bloom passes are not timed. All sprites are one draw, but for layers of a map that stay on the card. Two such layers with 16 000 tiles in view under a camera that moves take 0.06 ms a frame in Chromium on Linux instead of 0.73, and 0.007 instead of 0.32 natively; every 160th frame, when they are put anew, 2.3 and 0.9 ms. 200 stacked boxes take 1.5 ms a tick, a path across 116 x 32 cells 0.12 ms, a new `Field` for that map 7.6 ms. Timer slots 63 (lights) and 64 (sprites). Several pages of the sheet cost nothing that can be measured: sprites from 1, 3 and 5 pages take the same time and are still one draw.

50,000 pictures of 24 pixels that fly and turn, all given anew with `put_all` in every picture, in Chromium at 1920x1080 on a rented RTX 5090 (Linux, 16 cores of a shared host), for comparing the sides: middle of three runs by turns, in brackets the least and the most; the last column is one run a side.

| | thread | card | from picture to picture | sprites at 60 a second |
|---|---|---|---|---|
| Bones before, with 48 bytes a sprite | 2.71 ms (1.96 to 3.00) | 0.16 ms | 2.89 ms | 356,000 |
| Bones (56b5ef08) | 0.93 ms (0.74 to 1.22) | 0.16 ms | 1.96 ms | 841,000 |
| three.js 0.188.0 | 2.38 ms (2.37 to 2.40) | 0.23 ms | 2.54 ms | 334,000 |

Most of what is left on the thread is the scene's own loop, which works out where each one flies. From picture to picture, Chromium without a window takes up to about 2.5 ms for itself on Linux, so that column says little; thread, card and the number at 60 a second do.

The glow (seven small steps down and up again) is one compute pass, 0.011 instead of 0.021 ms at 1920x1080 on an RTX 5090 in Chromium, and is left out where `Sky.bloom` is 0. WebGL2 has no compute passes and draws the steps one by one.

## Limits

- Pictures of at most 2046 x 2046, on up to 8 pages of 2048 x 2048 (`sheet.most`; 16 MB each on the card and as much beside it; `sheet.full` tells), 255 kinds of tile, 256 lights on the screen.
- No slopes. Bodies never sleep, do not push the `Walker`, and fast small ones can pass through each other.
- Only tiles cast shadows. `Field` is made whole on the CPU, so walls that change every frame are too dear. On hex maps the sky is open everywhere.

Sources: Felzenszwalb and Huttenlocher, *Distance transforms of sampled functions* (2012); Hart, *Sphere tracing* (1996), and Aaltonen's soft-shadow estimate (GDC 2018); Hart, Nilsson, Raphael, A* (1968); Catto, *Iterative dynamics with temporal coherence* (2005); Macklin et al., *Small steps in physics simulation* (2019); Bjorge, *Bandwidth-efficient rendering* (2015) for bloom; Bayer (1973) dither.
