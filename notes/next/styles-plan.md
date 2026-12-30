# The styles of 0.8: what is decided, and who builds what

26 December 2026. A hundred art styles were tried ([styles-result.md](styles-result.md); the trials with pictures and shaders are on `v08/styles-made`, `-drawn`, `-form`, `-worlds`: take from them what is good, they are ours). The user has decided: gaps **A, C, D, E, F, G, H, I and J** go into 0.8. B, K, L, M, N, O only if there is room; P to T later.

## One form for all looks
A game gets a look with **one line**: `style art=NAME` in a scene's text, `KitDesc.style: "NAME"` in code. Settings stand behind the name as today (`style art=pencil paper=0.4 main=#bc3541`). The word `look` stays what it is for people (`look painted`).
- A style stays **one file**, `library/styles/NAME.style`, read by `engine/style`. It gets one more part, for running games: which light (tones, borders, colour of the shade), which lines (width, swell, breath, colour), which marks (hatching, dots, cuts, strokes), which paper, which own shader by name. `engine/style` opens no files and knows no shaders; it reads and checks.
- The light of a look is put in through the hooks that `Batch.extend` has (`bones_light`, `bones_fog`, sky), so that **models, ground, plants, water and living figures all follow**. A look that needs more says in its file what does not follow. A screen effect is the second half, never the whole.
- Marks stick to the things, not to the screen; they keep their distance on the screen when the camera comes near. Paper may stay on the screen.
- A game that names no style draws the same picture to the bit as before, builds the same shaders, and grows by less than 0.5 %. The shaders of a look are in a game only when it names that look.
- Browser first: every look is looked at in Chrome too, with WebGPU and WebGL2.
- **The picture decides, not the feature.** Lay each beside the words of the study, look at it at full size as a stranger would, and in motion. Say plainly what looks poor.

## Pieces
| Branch | Gaps | Owns | Waits for |
| --- | --- | --- | --- |
| `v08/ink` | A, first half: the form above, tones with hard borders, ink lines from depth and normals, hatching, dots, cuts, pencil, ink wash, clear line, one-bit, cel (01, 13 to 17, 19, 31, 39, 40, 52, 54, 62) | `engine/style`, the hooks in `engine/gfx/extend.blood`, a new `engine/gfx/ink.blood`, `KitDesc.style`, the scene's `style` line, those style files | nothing. **Pushes the form with one working look first** |
| `v08/paint` | A, second half: watercolour, oil, gouache, haze, clay, yarn, leaded glass, silhouette, paper (21 to 25, 27, 28, 30, 41, 47) | `engine/mat/looks/*` or what `ink` names for it, those style files | the form of `ink`; until then tune the shaders on more scenes than one yard (small, large, indoors, night) |
| `v08/pixels` | C and D: ramps, painters, check of colours and sizes, pixel pictures as lit things in 3D, screen effects over 2D games | `engine/sprite`, the check in `tools/bones` | nothing |
| `v08/letters` | E: text that turns, bends and has thick rims; faces of one width, of pixels, of seven bars; gloss | `engine/ui`, `engine/letters` | nothing |
| `v08/skin` | F and G: skin with a colour texture, which material of an imported model is skin, hair or eye; lamps without stripes | `engine/gltf`, `cast.adopt`, the shadows of lamps, the skin lines in `batch.blood` | nothing |
| `v08/exact` | H: colours that arrive as written, vertex colours in `mat.Painter`, a parallel camera | camera, clusters and grade in `engine/gfx`; `engine/mat/paint.blood` | nothing |
| `v08/scenes` | I: cracks and metals at the right size, facets for the ground, plants as a block, fog of two colours, clear car windows, small faults | `engine/kit`, `engine/scene`, materials of `engine/model`, `engine/vehicle`, `engine/sky` | nothing |
| `v08/cameras` | J: bent lens, night green, tape, blown-out light, early-console wobble | ready effects | the form of `ink` |

`gfx/batch.blood`, `post.blood` and `mat/paint.blood` still change for 0.7 (`many`, `lean`, `worlds`, `crowd`): keep changes there small and in one place, new things in new files, and take in `join/0.8` when told.
