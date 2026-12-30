# Water: foam has angular edges

Seen in games made with 0.7, looked up in the source on 27 December 2026, nothing changed yet.

**Why.** The foam is a height map (`PATTERN` in `engine/water/clip_wgsl.blood`), cut off where little water is broken. Its lines are the walls between the cells of a cell noise, `F2 - F1`: the walls of such cells are straight and meet in corners. At sea the cells are small on the screen; near the shore and in rapids, where one stands beside them, they are read as polygons. The bending that should hide it (`w = p + 0.045 … + 0.012 …`) is wider than a cell, so it moves whole cells and leaves each wall straight. This is read from the code, not yet proved by pictures.

**What it takes.** The pattern is made once at the start, so nothing here costs time in a frame.
1. Bend the walls themselves: a third, finer bend of about a quarter of a cell, or a smooth minimum in place of `min` in `cell`, which rounds the corners. Some ten lines, in one shader.
2. Look at the maps with it: calm, `swell` and storm at sea, surf on a shore, rapids and a fall, each from 2 m, 20 m and 200 m. A round pattern gets blurred lace more easily, so the cut (`1 - coverage`) may need new numbers.
3. The foam map near the camera has cells of 0.25 m, straight between their middles. If edges stay after 1, they come from there: read it with a cubic filter (four readings in place of one, about 0.1 ms on an M4, a guess) before anything finer.
4. The same through WebGL2 (`twins.blood` takes the pattern over), and new pictures where games have water: `start_boat`, `lakeside`, `show_worlds`.

About half a day with its pictures. Risk: every sea in every game looks a little otherwise, so it wants a yes from somebody who has looked at the pictures.
