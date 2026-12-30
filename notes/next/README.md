# The release after 0.7: two pieces that begin now

Wanted by the user on 26 December 2026. Nothing of this goes into 0.7, whose scope is closed. Research and trials first; what becomes part of the engine is decided afterwards, from the reports.

## Rules for everybody here
- Start from `v08/base`, own branch, own files. **No change under `engine/`, `library/` or `tools/`**: trials are games of their own under `games/` (`games/trial_NAME`), so nothing collides with 0.7. What the engine should get is written down, with the place it would go.
- `blood guide` and `docs/AGENTS_GUIDE.md` first. Build with `tools/blood` inside the checkout. Use what Bones has before you write something new, and say so when you did not find it: that is a finding too.
- Look at every picture yourself, at full size, before you call something good. Say plainly what looks poor.
- Ideas may come from anywhere, code only under MIT, Apache-2.0, ISC, BSD, zlib or public domain, with its notice named. No assets, characters, logos or names of commercial games in what we make.
- Reports in plain words, short, with numbers: `notes/next/NAME.md`. Name what was not tried.
- Tests of 0.7 come first on every machine: at most one heavy job of yours at a time, `nice -n 10`, and no graphics work while somebody holds the measuring lock (`~/bones-build/agents/measuring`).

## A. Procedural generation
What is there: `terrain`, `globe`, `foliage`, `stage`, `voxel`, `town`, `dungeon`, `plans`, `city`, `sprite` (tiles), `model`, `mat`, `vfx`, `cast`, `draw`, each with a seed or recipe of its own. What seems to be missing: levels for 2D games, a general way to say rules (tiles that fit, graphs, grammars), one seed for a whole game, worlds that go on while one walks, and proof that a level can be played.
Every solution must be able to:
1. give the same result for the same seed, bit for bit, natively and in browsers, on any number of threads;
2. be told what to make by an agent in a few lines of text, and say in words what could not be had;
3. prove what it promises: a way to the goal, keys before doors, jumps that this hero can make, no room without a door;
4. work in slices while a game runs (at most 2 ms of a frame), and go on without a visible edge;
5. keep what the player or a designer has changed, and fixed pieces beside made ones;
6. hand out plain data that `phys`, `nav`, `net` and saves can use.
Pieces: `procgen-ways` (research, inventory, the design), `procgen-2d` and `procgen-3d` (the same task by several methods, tried and measured).

## B. A hundred art styles
The guide is `art-styles.git` on the exchange (`README.md` with 100 studies, `samples/NN-a.jpg` and `-b.jpg`). Its pictures belong to their makers: look at them, never commit, publish or build them into anything.
For each style, **two marks**, because they are different questions:

| | Can Bones show it in a game? | Can an agent make the art for it with Bones alone, from text? |
| --- | --- | --- |
| 3 | yes, with what is there (style file, recipe, settings) | yes, and it looks like the style at first sight |
| 2 | yes, with code of the game's own (say how many lines: a surface shader, a screen effect) | partly: simple things yes, the main thing (say which) no |
| 1 | only roughly; name what is missing | hardly; art from outside is needed, and Bones can load it: say in which format |
| 0 | no | no |

- **A mark of 2 or 3 needs proof**: a small scene that moves and answers to keys, and a picture of it (1280x720) in `notes/next/styles/NN.jpg` (at most 150 kB). Where several styles rest on the same means, one trial game with a switch is better than many. A mark of 0 or 1 needs a trial or a reason from the source.
- Compare your picture with the two samples and with the study's own words ("a hard boundary separates …"). Then look once more as a stranger: which style would you call this? If the answer is another one, lower the mark.
- Styles that are mainly a subject (steampunk, Art Deco, brutalism): judge light, surfaces and forms that make it recognisable, on one small place.
- Costs: ms a frame of the trial where it is out of the ordinary, and whether it runs in a browser too (try one of each family there).
- A row for each style in `notes/next/styles-GROUP.md`: number, name, both marks, by what means, what is missing, picture. Then **the gaps**, each once: what is missing, which styles it opens or improves (numbers), where in the engine it belongs, effort (days for one agent) and risk.

| Group | Styles |
| --- | --- |
| `styles-drawn` | 01 to 20, 93, 94, 100 |
| `styles-made` | 21 to 30, 41 to 50, 76, 77, 96 |
| `styles-form` | 31 to 40, 51 to 66 |
| `styles-worlds` | 67 to 75, 78 to 92, 95, 97 to 99 |
