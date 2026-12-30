# kit: what covers the ground
Blocks of a scene file, all beside or under its `terrain`. [Back to kit](README.md)

## Ground that is not bare
A `terrain` covers itself: what grows or lies there suits its colour, its tone changes over tens of metres, ways are worn between the places that the scene names, and it is wet and bare where water meets it. The words, all in the scene:
```
entity ground
  terrain size=130 color=#55752f second=#74703c
  cover meadow                                     // meadow, grass, lawn, dry, forest, leaves, earth, sand, snow, stones, none
  vary                                             // no two trees and rocks are alike
entity street
  path points=0,22;0,9;1,-10 width=3 of=cobbles    // stones, cobbles, planks
```
- **`cover`** grows grass that bends in the wind and round whoever walks through it, with flowers, ferns and stones, or lays leaves, ripples of sand or drifts of snow. At the foot it has the colour of the ground, so it fits every ground; `tips` names another colour for the top, and `thick`, `height`, `flowers`, `stones` and `reach` change the rest. Nothing grows on paths, in water, on steep ground, or where something stands or lies less than a metre above. `k.grows(land, look, "meadow")` does the same for ground of your own.
  It is one pipeline without compute shaders, so it also grows over WebGL2. It throws no shadows. `engine/foliage` has grass for whole countries, with more of everything.
- **Without the word** green is a meadow, dark green a forest floor, yellow sand, white snow, grey stones, brown dry grass or earth. Ground that says it is made (`material` of a floor, bricks, tiles, asphalt …), and hills of flat faces (`facets`), stay bare. **`cover none`** is ground of two colours and nothing else, as before 0.8.
- **`cover tones=0.5`** changes tones half as much, 0 not at all. **`ways=no`** wears no ways. They lead from `spawn who=player` to each `npc`, `goal`, `trigger` and door of a house, at most 20, and only where the scene has no `path` of its own.
- **`path` without `of`** is trodden earth.
- **What it costs:** a bare land of 130 m with nothing but a hero, 2560x1440 on an RTX 5090: a picture takes 0.63 ms with a meadow that nobody asked for and 0.58 with `cover none`; on Low 0.33 and 0.30. The timer counts in steps of 0.01.
- **`vary`** gives every copy of a plant or rock its own size, turn, lean and tint, with its collision. Other models differ in tint only, for a fence has to fit, and so do models that stand in one entity with others. `vary tint` leaves sizes alone, `vary none` beside one thing leaves it as it is.
- **`path … of=…`** lays stones, cobbles or planks along the points. They are to look at: feet stand on the ground between them, 3 to 6 cm lower.

## Trees and bushes
```
entity ground
  terrain size=130
  plants kinds="oak 2, birch, bush 0.5" spacing=7     // all over the land
entity pond at=20,0,-10
  water size=14,10
  plants kinds=reeds spacing=0.9 shore=yes reach=12   // round this place, along the water
```
- **`plants`** stands what [foliage](../foliage/README.md) grows: `kinds` with how often each comes, or a whole wood with its undergrowth from words, `say="autumn birch forest"`. `spacing`, `thick`, `bare`, `size`, `season` and `slope` say how. Without `season` they have that of the look: `sky look=autumn` colours them, `winter` and `snowfall` leave them bare and white. They move in the wind, cast the sun's shadow, get coarser with distance by themselves, and are one forest for the graphics card however many blocks there are.
- `clear=26` keeps the middle of its entity free: no plant within that many metres, so that a hero and a camera have room.
- Nothing grows on paths, in water, under a roof, within 2 m of a `spawn`, `npc`, `vehicle` or `body`, where a thing stands in the way of a trunk or a crown, or closer to an earlier block's plants than suits both. Trunks stop people, cars and shots, and ways lead round them (`solid=no`: they do not).
- A tree of its own look, or one at a fixed place, is still a `model` of a recipe. `k.woods[0].scatter` has every plant with place and size. A game with shadow passes of its own calls `k.cast_plants(mut c, view)` beside `k.cast`.
- At most 32 kinds (a tall one counts as two, for there are two shapes of it) and 15 rules in a scene; the log says when that is not enough. Growing them takes a moment when the level opens, and again after an edit that names other kinds.
