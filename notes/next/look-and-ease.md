# 0.8: a game made from words looks good by itself, and costs less to make

Programs made games and models from the same words with Bones 0.7 and without it. What was made worked equally well. With Bones it looked plainer to every judge, cost half as much again and took longer. The first picture came much sooner and the picture ran faster. This page says who changes what; each piece has one owner, and only its owner changes those files.

## Why
- **The look that nobody asked for.** Judges named flat or bare ground, a menu like a web page, clashing letters, stiff or crude figures, bare end screens, dark nights and hard shadows. Most of what would help is in the engine (`theme`, `letters`, `cover meadow`, paths, lamps), but nobody is led to it, and nothing says that a picture is bare. So the first remedy is the default, the second the page read first, the third a new part.
- **Reading.** A program that knows other libraries by heart has to read ours: for a 3D game about 440,000 letters of answers, 178,000 of them the engine's source, because `guide` and `api` did not answer.
- **Waiting.** A web build took 25 s at the median, `playtest` 41, `screenshot` 33, and every program still wrote a browser test of its own.

## Goals, measured on jobs that the makers of these pieces do not know
| | 0.7 | wanted |
| --- | --- | --- |
| votes on the look of 3D games, against a game made without an engine | none | half |
| list price of a game | 1.4 to 2 times | at most 1.1 times |
| letters of answers for a 3D game | 440,000, 178,000 of them source | 150,000, no source |
| a small change, until the page in the browser shows it | 25 s | 5 s |
| models: votes on the look | none | half, still cheaper |

Nothing is built for one kind of island, cart or card game. A remedy must help every game of its kind; one that would only fit a job somebody saw is left out.

## Pieces
| Piece | Owner of | Wanted |
| --- | --- | --- |
| `ground` | engine/terrain, engine/kit/{cover,land,country,paving,plants}, engine/foliage, engine/sky, light in engine/gfx | ground is never one flat colour unless asked: cover, stones, worn ways between places, by default in kit and new games; nights and low suns in which figures and goals can be read, soft shadows there, lamps that light the ground |
| `people` | engine/cast, engine/figure, engine/cloth, engine/anim | cloaks and hoods that hang, hats, faces and hands less crude, a stand and a walk that are not stiff |
| `stuff` | engine/mat, engine/model, engine/geo, library/materials, model export | wood, iron, cloth and stone with age by default; clean and new when asked |
| `screens` | engine/ui, engine/kit/{hud,page} | title, menu, counters and end screens from one theme, its letters everywhere; more finished themes; the scene stays visible behind an end screen. Begins when `v08/small-4` is in |
| `answers` | tools/agent/{api,guide,docs,idea,words}.mjs, AGENTS.md, skills/bones | short answers with one example and a way to more; one page for each kind of game that is enough to finish it; nobody has to open the source |
| `quick-web` | tools/build-web.sh, tools/wasm, tools/agent/{build,playtest,web-*}.mjs, tools/bones | only what changed is built; one command builds, opens the delivered page, plays it with real keys and reads its console |
| `eye` | tools/agent/eye*.mjs, a guide of its own | `tools/bones look at GAME`: takes the game's pictures, measures them and says plainly what a strict judge would: bare ground, mixed letters, hidden or tiny figure, dark, empty end screen; and names the line that mends each |
| `weight` | what goes into game.wasm, memory of a page | less sent and less held, for games that do not use a part. Begins last |

Speed beside three.js is looked into apart from this (`v08/research-*`): proposals with numbers, no change to the engine before they are chosen.

## Rules
- A default that changes how existing games look goes into `changes/` with the word that brings back the old look. The starters' pictures are looked at before and after, by eye, at day, dusk and night.
- No default costs the graphics card more than 10 % or the first picture more than 5 % on a middle card; quality levels below High may leave things out.
- Speed, size and tests stay as they are: `docs/ENGINE.md` holds.
- What two pieces need from each other is settled in a line on this page, by the one who coordinates.
