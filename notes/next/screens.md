# Screens: one look for every word of a game

Report of the piece `screens` of `look-and-ease.md`, branch `v08/screens`. Faults first. Commit `77b624b8` holds the work with `ground` and `pipe-order`; what comes after it is small and named below.

![Eight games: title and end, Bones 0.7 above, now below](pictures/screens-before-after.jpg)

## Not done, or not known

- **`size` fails**: `start_race` is 10.1 % and `start_boat` 10.2 % larger than in 0.6.0, the limit is 10 %. About 112 kB of raw wasm in every game with the kit come from this piece, some 3 % of `start_race`; the rest was there before. Measured before `ground` and `pipe-order` were merged. The numbers in `tools/test/size.mjs` are not touched: whether to raise them is for the join to say.
- Not run on this PC after the last changes, by agreement: `letters` (failed, then mended: see below), `size`, `web-host`, `ui_demo`, `kit`. The last pass of `ui_demo` and `kit` (177 of 177 together with `ui`) was before the last edits of `engine/ui/screens.blood` and before `ground` and `pipe-order`. `ui` alone ran again at the end.
- `docs` ran without the graphics card. What it draws, and the light turned in a running game, needs another system.
- `tools/bones look at` reviewed nothing: it steers a native game through a socket that Windows games do not have (`docs/WINDOWS.md`). My contrast figures come from the colours of the themes and the tests of `ui`, not from that tool. Somebody on another system should run it over the themes.
- `start_top` shows its hero from above and behind: the fixed camera of the game itself.
- With keys or a pad the first "down" only shows where the focus is, so "down, Enter" on the title starts the game. Bones 0.7 does the same; I left it.
- A game that draws its own counters on the title gets the title over them. `show_pixels` did; it leaves them away there now. Other people's games may need the same line, see the guide below.
- `show_endless` has a big red block in its play picture. It is the placeholder of its foe and stood there in 0.7 too.
- `show_worlds` gets Chalk, for its words speak of learning. Its neon alley would suit Neon better; one word in the game would say so.
- `start_click` draws its own hearts; they are hard to see before a flame. That is the game's own code.
- `show_styles` has a dense comparing interface of its own. It only takes the letters and colours; its order is unchanged.
- The kit picks a theme by words, camera, art style and light. A game about something it has no word for gets a fitting colour, not a fitting subject. One line in the console says which theme and how to change it.
- Judged by one pair of eyes, mine. No strangers have seen pictures of the new screens yet.

## The title camera keeps the place

![Eight titles: before above, now below](pictures/title-camera.jpg)

Faults first:

- Two of the eight are not better, only the same. `start_first` keeps its view: where the player looks first is what its maker built the temple for, and every other view I tried was worse. `start_world` sets its own camera on the title, and the kit leaves it alone.
- `start_boat` gains little: the lighthouse is clearer above the title, but still partly behind trees. The kit cannot know that: trees of a `Country` stop no ray, only the ground does.
- The kit knows no names. It goes by size, by how many there are of a kind, and by bones. A small thing that matters, such as a key on a table, counts for little. That is what the maker's word is for.
- What stands in the place is known when it was drawn once. The first picture of a program on the desktop is therefore still that of the round's camera, for one frame; a browser does not show it. Models that `Kit.model` finishes later are not weighed.
- Several players on one screen: the title is one picture with the first of them from the front. The end of a round with two or more keeps their parts of the window as they were.
- In a browser only one first visit of `start_third` was looked at (Chrome, this PC): 178 composed frames, and the old view is in none of them. The cover of the page fades straight into the chosen view.

  ![While the cover fades, and 1.6 s later](pictures/title-camera-browser.jpg)

- `size` was not measured with it: the choice is some 170 lines more in every game with the kit.
- Not run here after it: `ui`, `ui_demo`, the rest of `kit`, `web-host`, `letters`.

What it does, once for each title and end:

- 32 views: sixteen directions, each low and close, and higher and farther. In first person sixteen directions from the eye.
- For the view: large things, those alone of their kind, people; wholly in the frame, beside the hero and the words, not behind something; light from the side. Against it: something large before the lens or before the hero, walls, and far from the front for whoever cannot turn.
- **A person turns.** `start_third` starts with the hero looking at the village, so every view of their face had the village behind the camera. Now a `Hero` is drawn turned to the camera on the title and at the end. Only the drawing: `yaw`, body and game stay as they are.
- The maker's word: `entity title at=6,3,9` with `camera target=0,2,0 fov=45` in the scene, or `k.front` in code.
- Cost: 0.02 to 0.95 ms in the eight games (`start_split` the most, with 227 things). Nothing is left to chance: `start_third`, `start_split` and `start_race` gave the same picture twice, to the last pixel.
- Run: `check`, `lint`, `docs` without drawing, and in `kit` the two new tests with the one for cameras of a scene. Looked at: title and end of the eight, titles of `start_coop`, `start_party`, `start_platform`, `start_flight`, `show_isle`, two of them on a phone, the settings over the title of `start_split`, and a scene with an entity `title`.

If only one rule could stay: weigh what is alone of its kind and wholly in the frame, and let the hero turn.

## What a stranger would have called unfinished (Bones 0.7)

Pictures of title, play, pause and end of all starters and show games, and of six empty games with nothing said.

- Every game had the same blue buttons in the face of a web page, whatever it was about.
- The title was small, with a wash over 40 to 60 % of the picture that hid the hero or the goal; the hero stood with the back to us.
- Pause and end were the same dark card over a blurred scene in every game. Nothing told a victory from a defeat.
- Counters were tiny, white and in another face than the title. Hints were 14 units high.
- A display face stood in the title alone, with the buttons in another: the clash the judges named.

## My judgement of the pictures

Looked at one by one: 16 starters, 7 show games and 6 empty ones, with title, play and end, nearly all with pause and lost too; three games on a phone upright, across and at 4K; the menus under keys, pad and fingers; the browser with those named under tests.

- Clearly better in every game that uses the screens of the kit. Strongest: `show_sprites`, `show_pixels`, `start_world`, `start_blocks`, and the empty games, which no longer share one look.
- The same as before: `show_isle` and the own interface of `show_worlds`, which do not use them.
- Won and lost can be told apart at a glance: falling paper and light, or a dimmed scene.
- The empty games were made with the templates of 0.7, so the pictures do not show them with the new ground of `v08/ground`.

## What is there now

- **One theme for all.** Title, menu, settings, counters, hints, pause, end and `scene_text` take letters, colours, frames and spacing from it. Small hints stay in plain letters, because display faces clog there.
- **14 themes**: Midnight, Parchment, Redline, Meadow, Relay, Lagoon, and new Timber, Brass, Neon, Chalk, Blocks, Comic, Arcade, Plain. Each has its own frame, button, letters, lines, counters, way of moving and sound, drawn by code.
- **Nothing named**: the kit picks one, always the same for the same game, and says so in one line.
- **The scene stays.** The title stands beside the hero while the camera turns slowly, with a soft dark behind the words only. At the end the scene stays, brighter after a victory and darker after a defeat, with time, best time, count and what can be done next. 2D games as well.
- **Readable**: how deep the dark has to be is worked out from the colours of the theme, against white as the worst case. At full depth it gives 3.05 : 1 for plain titles and 1.9 : 1 where the letters have a thick rim. It is softer at its edges. Small words have a rim of their own.
- **The old look**: `KitDesc.theme: "old"`, or `"old Parchment"` and so on.

## Bytes

`gzip -9`, one thread, old and new:

| | game.wasm | whole page folder |
|---|---|---|
| empty third-person game | 2,323,362 → 2,368,256 (+44,894) | 2,663,010 → 2,964,326 |
| start_third | 3,174,547 → 3,220,381 (+45,834) | 3,571,649 → 3,617,694 |

The folder of the empty game grows by 301 KB because it names no theme: all faces lie on its host. A player fetches only the one worn (21,581 bytes there). A game that names its theme ships that face alone. Six new faces, 256 KB in the repository, free licence (OFL), listed in `THIRD_PARTY.md`.

## Times

RTX 5080, 1920x1080, Bones 0.7 and now in turn, three runs each, middle value:

| start_third | card, a picture | start, one picture, quit |
|---|---|---|
| title | 1.01 → 0.66 ms | 1360 → 1333 ms |
| play | 1.00 → 1.00 ms | 1369 → 1360 ms |
| pause | 1.04 → 1.05 ms | 1331 → 1333 ms |
| end | 1.04 → 0.66 ms | 1340 → 1336 ms |

- Pause is 1 % dearer, inside the limit of 2 %. The first picture is not later: the differences are smaller than those between runs.
- Title and end are cheaper partly because the camera looks at another part of the village. That is no saving to count on.
- Not measured: more games. The queue of this PC was full; speed is measured on the join.

## Keys, gamepad, touch

Tried in `start_third` with played inputs at 844x390 and 390x844. Keys and pad reach the settings and come back with Esc and B; the buttons show the sign of the pad. Under fingers title, pause and end get large buttons without key caps; a tap opens the settings.

## Tests

- On `77b624b8`: `check`, `lint`, `docs` without drawing.
- After it, one small change (in Timber no nail lies under the cap of a key): `check` and `ui`, 115 of 115.
- Titles in the browser, by eye, on the state with `ground` and `pipe-order`: `start_race`, `start_blocks`, `show_sprites`, `start_side`, `start_split`, `ui_demo`; earlier `start_third` and `start_rogue`. All like the native ones. `ui_demo` wears the letters of Midnight there, which it did not before the rule for faces was mended.

## Changed outside my files

- `tools/web-fonts.mjs`: the faces of themes go along with a page, also where the game names another face for one clock or sign. `tools/test/letters.mjs` follows. The suite `letters` found this: a game that named one face anywhere lost the letters of its theme in the browser, and the title fell back to the built-in ones without a word.
- `tools/agent/empty/*.blood`: the eight empty games no longer say `theme: "Meadow", letters: "bubble"`, which gave every one the same look.
- `games/show_sprites` (`theme: "Arcade"`), `games/show_pixels`, `games/start_tiles`, `games/start_split` (a line of letters less), `games/ui_demo`.
- `skills/bones/references/{blocks,first,race,side,third,top}.md`: the printed edits fit the empty games again, which name no theme and, since `ground`, take their light from one word.
- `THIRD_PARTY.md`, `engine/ui/packs/OFL-faces.txt`.

## Lines for the guide

- Say nothing and the kit dresses your game: title, menus, counters and end in one look. The console names it.
- To choose: `KitDesc { theme: "Timber", .. }`. All: Midnight, Parchment, Redline, Meadow, Relay, Lagoon, Timber, Brass, Neon, Chalk, Blocks, Comic, Arcade, Plain.
- A theme of your own: take the lines that `ui.Theme.named("Timber").text()` gives, change some, and put them into `KitDesc.theme`. Lines left out are those of the default theme, not of Timber.
- Your own words on the scene: `u.scene_text(words, size)`. In a panel: `u.counter(number, size)`. Do not call `u.wear` unless you want a face that differs.
- Draw counters of your own only `if k.playing()`: title and end write their words where counters stand.
- See every screen: `KIT_MENU=title`, `pause`, `over`, `lost`, `settings`.
- The look of 0.7: `theme: "old"`.
