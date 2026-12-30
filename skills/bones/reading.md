# What it took to finish a small game

These are letters in answers, including spaces, line breaks and errors. One Unicode code point counts as one. The first measurement used checkout `3a688d874`, before changing the tools. Each row asks the same question again with the new tools. A guide now returns its first page and tells how to ask for another. A short error used to cost less than a useful answer.

## Trials before changing the tools

These three trials used `tools/bones new NAME --kind KIND --empty`, the papers, tool answers and the generated game. All three passed `tools/bones check` and both generated rule tests. Those tests cover the basic round, not whether a player can win the new game. The eight games in the guides are separate, playable examples.

- **Third person, Beacon.** Reach a single bright flare before eight seconds pass. How do I move the camera closer, lower the sun, light the flare, shorten the round, show time left, log a jump, play a bell and show the result? I read the starter (4,199 letters) and its scene (1,116). The frame guide explained when to log. The generated game says it runs at 60 ticks a second. I used that rate for the two deadlines. I guessed that a tick count had a `.min` method. Blood rejected it. I used `std.num.min` from the Blood skill instead.
- **Race, Dash.** Take three gates in order in fifteen seconds. How do I choose a car, set the chase distance, find where it starts, change the gates, steer, and tell which gate was taken? The starter (5,057) named the sports car. The scene (1,457) gave the positions. I inferred the third element of the pickup tuple was its position from the call to `hear_at`. The old API described only the first two. I wrote the order test using the Z coordinates and a tolerance. There was no gate-order recipe.
- **Tiles, Orchard.** Collect four pears in a new maze, sprint with Space and avoid a dangerous patch. What do the map marks mean, what blocks walking, where is the player, which way does Y go, how do I change the palette and sunset, how does the camera follow and how do I bind the dash? I read the generated game (8,548). I inferred the direction and units from how it draws the map, used the starter's movement test and added my own coordinate check for the hazard.

No trial opened engine code. The missing steps above required reading the generated game, making an inference or trying a compile. For a new mechanic, the timing inside an undocumented function or its handling of exceptional inputs can still require source. An example that type checks does not prove those behaviours.

## The questions by kind

| What runs and where do I make changes? | Before | After | What the old guide returned |
| --- | ---: | ---: | --- |
| `guide third` · walk, jump and collect | 885 | 2294 | error |
| `guide first` · aim through the hero's eyes | 885 | 2205 | error |
| `guide side` · keep the player in one plane | 883 | 2221 | error |
| `guide top` · see the ground and patrol from above | 881 | 2300 | error |
| `guide race` · drive through checkpoints | 1180 | 2309 | starter plan |
| `guide tiles` · make a maze and dash | 22349 | 2366 | the 2D manual |
| `guide blocks` · dig and gather lamps | 5633 | 2498 | texture compression |
| `guide board` · flip switches and test a solution | 1565 | 3530 | click game plan |

| Question | After `tools/bones` | Before | After |
| --- | --- | ---: | ---: |
| Where do I start? | `guide` | 11078 | 2588 |
| Which commands do I use? | `guide start` | 20554 | 2832 |
| How do I draw in 3D? | `guide 3d` | 20387 | 2662 |
| How do I draw in 2D? | `guide 2d` | 22349 | 2469 |
| How can I improve movement? | `guide gameplay` | 11434 | 3846 |
| Where do I put things? | `guide scenes` | 6235 | 3577 |
| How do I lay out controls? | `guide interface` | 16587 | 2491 |
| How do I make sounds? | `guide sounds` | 8852 | 3065 |
| How do I try the delivered game? | `guide web` | 35573 | 3230 |
| What does the game kit offer? | `api kit` | 19891 | 2455 |
| How do I set light and camera? | `api kit.KitDesc` | 3653 | 300 |
| How do I move and jump? | `api kit.Hero.step` | 731 | 372 |
| What did I pick up, and where? | `api kit.Level.take` | 196 | 360 |
| How do I mark a win or loss? | `api kit.Kit.ended` | 434 | 379 |
| How do I advance the car? | `api kit.Ride.step` | 875 | 334 |
| What goes in the controls? | `api vehicle.Drive` | 513 | 337 |
| How do I size the map view? | `api sprite.Camera` | 2125 | 335 |
| How do I colour the sky? | `api sprite.Sky` | 700 | 244 |
| May I enter this cell? | `api sprite.Tiles.walkable` | 259 | 298 |
| How do I bind an action? | `api kit.Kit.bind` | 281 | 293 |
| How do I play a bell? | `api kit.Kit.hear` | 95 | 242 |
| How do I show the countdown? | `api kit.Kit.caption` | 300 | 281 |
| How do I script a picture? | `help screenshot` | 1529 | 1615 |
| How do I play the game automatically? | `help playtest` | 1980 | 2317 |
| What can I put in a scene? | `scene blocks` | 15425 | 15425 |
| How do I log a press? | `api app.App.log` | 304 | 273 |

| Words after `api --find` | Before | After | First answer now |
| --- | ---: | ---: | --- |
| shake the camera | 1105 | 524 | seq.Shake.add |
| change time of day | 1192 | 620 | kit.KitDesc |
| enemy follows player | 1345 | 743 | kit.Chaser.step |
| mouse click | 944 | 499 | kit.Kit.pointer |
| dig a block | 1683 | 866 | kit.Voxels.dig |
| first person camera | 1507 | 671 | kit.KitDesc |
| lock movement to one axis | 1333 | 621 | kit.Hero.step |
| aim with mouse | 1102 | 658 | kit.Kit.pointer |
| detect a click on a square | 1244 | 668 | sprite.Tiles.cell_at |

## What a maker still had to find

The old `guide blocks` led to texture compression. The block starter also let a lamp rest on tall grass. To understand why two lamps were gone on the first frame I checked the voxel code after the trials. The blocks page now uses `Map.firm` to test for support and counts a lamp only once. The board example shows how to unbind controls the puzzle does not use. The first paper puts lighting, camera, browser input and logging together.

## Repeat the count

Run `node skills/bones/answers.test.mjs` or `tools/test.sh docs`. The count includes the longer of the two first papers, the entire Blood and frame references, the guide index, the game page, the game files, the kit map, a call, a search, the browser guide and the follow-up lookups on each page.

The first count includes one reading of every generated file. The next column reads those files once more. Replies include the creation message and measured stdout and stderr from check, test, native and browser screenshots and browser playtest. The replies column also charges every game the same 3,501 letters from trying all the optional first-page commands on an empty third-person game. This includes the two builds, real input on preview and delivery pages, the folder test, three console logs, the extra check and both picture reviews. The test games had names like `paper_third`. A different name, clock time or machine changes a few letters. Pictures, time spent playing, failed experiments during development and further questions are outside this path.

| Game | Papers, answers and files | Files again | Replies | Total |
| --- | ---: | ---: | ---: | ---: |
| third | 50586 | 7952 | 5769 | 64307 |
| first | 50451 | 7906 | 5619 | 63976 |
| side | 50799 | 8238 | 5637 | 64674 |
| top | 50590 | 7950 | 5665 | 64205 |
| race | 51695 | 9046 | 5660 | 66401 |
| tiles | 53910 | 11330 | 4980 | 70220 |
| blocks | 56916 | 10087 | 5548 | 72551 |
| board | 46212 | 3801 | 4655 | 54668 |

The test measures the papers, lookups and generated files afresh. It uses the measured replies above so it can run without a browser. The first count must stay below 60,000 letters and the total below 150,000. The test also checks the 4,000-letter page limit, checks API examples in their calling scopes and compiles the eight games.
