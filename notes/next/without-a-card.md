# Without a graphics card: what is left

Found on 26 December 2026 while small things were mended for 0.8. What was mended since is said where it belongs.

## In a browser the first picture waits for shaders that the processor makes into machine code

`start_third`, WebGL2 on SwiftShader, 10 cores of a busy arm64 machine, traced with every pass timed by itself (`readPixels` after each). The first picture stands after 30 to 36 s. Most of that is not drawing: a pass takes this long the first time and nearly nothing the second time.

| Pass | First time | Later |
| --- | --- | --- |
| the scene with its light, 589 x 331 (`vs_skin fs`, `vs fs`, `vs fs_blend`) | 11.3 s | 0.7 to 0.9 s |
| `screen`, 320 x 180 | 2.9 s | 0.01 s |
| `cube_face`, 128 x 128 | 2.8 s | 0.01 s |
| sky before anything stands in it (`vs_skin fs`, `vs sky`) | 2.5 s | 0.02 s |

SwiftShader translates a shader when it is first drawn with, not when the program is linked, and it does so on one thread, one after another. So `KHR_parallel_shader_compile` says "ready" long before it is. The page itself stands still for part of it (2.9 s and 8.3 s): `near` in `engine/rhi/web/webgl.js` reads back the 144 bytes of the light from the sky, and `readPixels` waits for all that was drawn before.

What might help, none of it small:
- **A smaller lit shader where `SOFTWARE` is true.** The three variants of `fs` are the 11.3 s. What they contain and never use there still has to be translated. This is work in `engine/gfx`.
- **Read back without waiting:** `readPixels` into a `PIXEL_PACK_BUFFER`, a fence, and `getBufferSubData` when it has passed. The page then answers while it loads; the first picture comes no sooner. The light would arrive a few frames later than today, so whoever reads it must be able to wait.

Mended already: after the first picture `app.Quality` counted a picture that took a second as a quarter of one, and showed about eleven that were too large before it drew fewer pixels.

## A native game without a card: what is left of the first picture

Mended for 0.8: the clouds' noise (16.9 s on five slow cores, now 0.4), the puffs of `vfx` (6 s, now 0.8), pipelines that the first picture does not need (34 of 84, about 4 s: the simulation, sorting and splatting of `vfx` and the like), and compute pipelines made by threads. Seconds until the picture is on the disk, 589 x 331, which is what a window draws:

| | SwiftShader before | after | lavapipe after |
| --- | --- | --- | --- |
| `start_third`, 10 fast cores | 21.2 | 9.3 | 8.2 |
| `start_top`, 10 fast cores | 13.4 | 8.2 | 6.1 |
| `start_third`, 10 slow cores | 35.7 | 16.3 | not measured |
| `start_top`, 10 slow cores | 24.3 | 15.8 | not measured |

- **The lit shader** is most of what is left: the driver translates it when it is first drawn with. Leaner texts of it are the way, as in the browser above.
- **A run without a window draws in full size**, for `app.Quality` works only in a window. `bones screenshot` at 1280 x 720 took 11.7 s for `start_third` on the fast cores.
- Threads make compute pipelines on Linux only. Windows (WARP) makes them when they are used; not measured there.

## A browser that refuses the card once and would give it later

`rhi` asks ten times, 2.3 seconds in all, but believes the first refusal where WebGL2 names a renderer on the processor. Such a page stays on WebGL2 for good. Asking once more after some 20 seconds costs nothing, but nothing can be done with a yes in the running page: its canvas belongs to WebGL2, every texture and buffer lives there, and `caps()` has been read by all packages. So it would take:
1. one `requestAdapter` after the first pictures, only where the first refusal was believed, and never with `?gpu=`;
2. a sentence for the player with a button that loads the page again, which `kit` or the page has to show and which must not cover a running game;
3. a word in the address or `sessionStorage`, so that a page that is refused again does not ask forever;
4. a test with a browser whose first `requestAdapter` gives null and whose second gives a card.

About half a day. Not begun, for a loss of the game's state by a reload is worse than a plain picture.

## Smaller things
- A recipe with `style art=` that a running game makes through `Kit.model` or `Stage.build` gets no style: `Making` passes on an empty `style.Choice`. `bones check` accepts such a recipe, for the command line makes it with its style.
- "bow" is no word for a sound at all, so "bow shot" is a gunshot. `bones check` says so.
