# v08/pixels: pixel art (gaps C, D and I of styles-result.md)

26 December 2026. Branch `v08/pixels`. Shown by `games/show_pixels` (`STYLE=02` to `100`, TAB goes on, C is the glass tube).

## What there is now

- **`sprite`, craft**: `ramp`, ten palettes, about twenty painters, `flames`, `water`, `ground_tiles`, `Doll` with eight movements set by hand (2 to 8 drawings), `rim`. Two recipes of 25 lines in `docs/RECIPES.md`.
- **`tools/bones sprite check`**: colours outside a palette, lonely points, wrong sizes, points of two sizes, places between points; each with place and advice.
- **`standee`**: pixel figures in 3D from up to 8 sides, lit point by point, with shadows; `k.doll`, `k.stand`, and `standee coat=#a03840 clip=walk` in a scene.
- **`mat.Screen.flat()`**: effects over 2D games; "glass tube", "dither", `mat.palette_effect`.
- **`Sky { exact: true }`**: colours to the bit. Before, `#f8f8f8` came out as `#f3f3f3`, and no check of a palette could work on a screenshot.

## The ten scenes, before and after

Lines a game writes itself. Before: `games/trial_drawn`; the painters (311 lines) were shared by 02 to 05 and 07.

| | before | now | the picture beside the old one |
|---|---|---|---|
| 02, 03 | 196 + painters | 110 for 02, 03 and 04 | 03 as good. In 02 the hero of 16 points is less clear than the one set by hand: at that size a drawing in text is still better |
| 04 | 147 + painters | in the 110 | clean and rich, but a plain day: the old one had an evening sky with stars, moss and plaster that came off |
| 05 | 237 + painters | 87 | as good; now with soldiers who creep up |
| 06 | 59, and the place | 0, scene of 38 lines | figures better (three people, 8 sides). House and stones have lost their pixel textures, so the mix is less of one piece |
| 07 | 247 | 166 | as good; the house is simpler |
| 09 | 198 | 17, scene of 42 lines | eight sides and movement instead of one side and two drawings. The old enemy near the eye had a hand-drawn grin that is more frightening; the hand at the gun is a ball |
| 93 | 268 with 100 | 39 | as good; the goblins are blocky |
| 94 | 43, and the place | 0, scene of 44 lines | figures as good; no snow on tree and roof |
| 100 | | 40 | as good, without the painted ground behind the shots |

All code: 1,671 lines before, 540 now (and 137 for the frame round it: keys, camera, start), and texts for models and scenes.

## Written from the guide alone

An icy cliff at dusk, a keeper who lights three fires with a wave of their own, tile ground, lamps, glass tube: 95 lines with nothing but the words of `engine/sprite/README.md`. It passed `check` at the first go and looked right at once but for two things, both mended in the engine: nothing painted fire (`leaves` gave cotton wool; now `sprite.flames`), and a hood hid the face.

## Faults found on the way

- Painters that tidy lonely points tidied the dithered sky behind them too: a box without a pattern round every cloud. Now they touch only what they painted (a test holds it).
- A ramp always ended near white, so black cloth had white edges. Its light end now lies at most 0.4 above its own colour.
- "glass tube" had grainy light round letters on black, from scattered samples. It now looks once at each corner between four points.

## Numbers

A desktop with an arm64 chip, busy with other agents' builds (22 to 39 % of the processor in use by them), 1920x1080, three runs a side by turns, the least of 600 pictures.

| | before (5f64fa17) | now |
|---|---|---|
| `show_sprites`, 19,150 sprites: put | 641 to 647 µs | 642 to 646 µs |
| the same: order and send | 21.5 to 22.2 µs | 21.3 to 24.1 µs |
| `show_sprites`, 300 sprites: put, send | 5.5 to 5.7, 3.9 to 4.0 µs | 5.7, 3.7 to 4.2 µs |
| `k.stand` for 300 and 1,200 figures | | 24 to 27 and 95 µs |
| `game.wasm`: start_third, start_tiles, show_sprites, starter | | +0.05, +0.06, +0.02, 0 % |

What standees cost the card was not measured: the time from picture to picture scattered more than they cost. All are one draw call, and one for each view of the shadows.

The same bytes: `tools/same.sh pixels` hashes every painter, water, flames, ground tiles, figures in all movements from eight sides in ten palettes, and what the check says: natively on 1, 3 and all threads, and in wasm.

## Weak, and not done

- Crowns of trees are made of tufts, and the check counts their points as lonely (2 % of picture 04). For pictures with much foliage: `--with "screen lonely=3"`.
- Figures below 20 points: a drawing in text is clearer than a `Doll`.
- `Doll` has no hand that holds something towards the eye, no face with an expression, and no four-legged animals.
- Ramps within a palette of few colours can miss their hue; `Art.to_palette` with a pattern helps.
- Not looked at: Safari, Firefox, phones, a real glass tube beside ours.
