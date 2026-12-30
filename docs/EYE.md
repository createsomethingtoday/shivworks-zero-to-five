# Look at a game

Run `tools/bones look at my_game`, then `tools/bones look at my_game --web`.
The same command is `review` in the terminal and over MCP. It opens a fresh game,
leaving a running one alone. It needs no service or key. The browser runs locally.

Open the sheet and the individual pictures named in the JSON report. Read the
worst five findings first. Each gives a place to look and a line to try. Change
one thing, take the same pictures and compare them. A finding or a runtime mistake gives exit code 1.
Even a clean report leaves three questions to answer with your eyes.

- `--play "hold D 2s, press Space"` chooses the walk. Without it the tool tries
  a key the game names. `--size 1280x720`, `--env NAME=value` and
  `--out build/look.png` work as for screenshot.
- A kit game opens its title, pause and settings. “Sample end” shows the kit’s
  layout with sample words. A real result needs a round that ends. Give the
  inputs from a fresh start with `--won "…"` and `--lost "…"`. The tool also
  tries waiting and the game’s PILOT where offered. It replays a reported round
  without the link, since linked games usually start over. Check the last page
  yourself, especially in games that draw lots or remember earlier rounds.
- Day and night studies change the sun or hour where the game allows it. They
  may show a different world, variant zero. A dark study alone earns no warning.
- If the work is deliberately spare or dark, put `// bones review: plain`,
  `// bones review: dark` or `// bones review: plain dark` in a game source file.
  The checks on words and clipping still apply.

The JSON gives the measurements, limits and reasons. Native recordings can
identify ground and the player. Browsers, drawing styles, split views and some cameras lack
those labels. Missing measurements are left unknown. Kit reports words that
overlap, run off the screen or lack contrast. Faces and nearby things are
estimates from the source, scene and named markers. A sharp dark edge could be
paint. A still cannot tell how someone walks. Look for that in play.

Treat each limit as a reason to look. In 35 pictures from five games, it caught
8 of 11 faults marked by eye. It missed two washed-out views and a dark path.
Twice it asked for cover where open grass suited the game. These pictures share
scenes. They give no odds for another game.
