# Which meshes are drawn without their far sides: what is known, and how to judge the next change

For whoever changes `engine/geo/closed.blood`, `engine/geo/proof.blood` or `engine/gfx/closed.blood`. A mesh is known to be closed in one of four ways: it brings its verdict along (`geo.Mesh.settle`, `kit.bake`, a `.glb` or a pack that Bones
wrote); every piece of it faces away from its own middle (`geo.outward`); the proof finds that no triangle has air behind it (`geo.Judge`); or, where the proof gives up, the old look behind every triangle does. The last two are done
in play only for what brings no verdict, a counted part in every picture.

## The test
`tools/test.sh far-sides`, a minute: `tools/far_sides` shoots rays at every mesh that comes with Bones and at every level of detail that `gfx` makes of it. On SpaceSpark, 26 December 2026: 1,990 meshes, 6,772 levels (2,000 rays each) and
24,804 meshes of houses, plans and dungeons (300 rays each), none wrong. That it can find faults was tried: with the look switched off it names 54 of the figures, vehicles, shapes and recipes, 67 with 20,000 rays.

## 32 levels that only `outward` calls closed
The looks said no to them before 0.7.0 and still do; `outward` says yes, and that is right: 0 of 640,000 rays met a far side first. The numbers are places in the list of all levels of a file, dull and shining after each other, so most shapes are there twice.

| From | Mesh | Triangles | Levels | Triangles the looks object to |
| --- | --- | --- | --- | --- |
| `car` | (no name) | 156 | 13, 9 | 24 |
| `drone` | (no name) | 64 | 20, 24 | 4 |
| `games/model_demo/assets/biplane.txt` | cowl | 262 | 5, 7 | 6 |
| `games/model_demo/assets/guitar.txt` | body | 118 | 2, 5 | 3 |
| `games/model_demo/assets/ship.txt` | gun_0_a | 912 | 4, 5 | 4 |
| `games/model_demo/assets/tower.txt` | mound | 584 | 0, 3 | 4 |
| `games/model_demo/assets/tower.txt` | mound | 244 | 1, 4 | 4 |
| `games/start_side/assets/pier.txt` | beam_a | 616 | 0, 1 | 8 |
| `games/start_side/assets/ship.txt` | gun_0_a | 912 | 4, 5 | 4 |
| `library/models/biplane.txt` | cowl | 262 | 5, 7 | 6 |
| `library/models/camera.txt` | low | 254 | 4, 7 | 1 |
| `library/models/guitar.txt` | body | 118 | 2, 5 | 3 |
| `library/models/ship.txt` | gun_0_a | 912 | 4, 5 | 4 |
| `library/models/tower.txt` | mound | 584 | 0, 3 | 4 |
| `library/models/tower.txt` | mound | 244 | 1, 4 | 4 |
| `tank` | (no name) | 14 | 3, 7 | 4 |

## What the rays corrected
- **The looks are more careful than they must be.** A coarser look (39a97235f, never released) called nine more meshes closed: parts of explorer, keeper, nora, tomas, ferryman, mender (two levels) and songbird (two levels). They were
  taken for missed folds and the finer look was put back. With 400,000 rays a mesh no far side of them is ever seen: most likely those folds only shut in some air. So there is something to gain here, once the look asks whether a pocket can be seen
  and not only whether it is there.
- **One level was wrong, in 0.6.0 as well**: the third level of a piece of cloth of `nora` (mesh 6, 78 triangles, 4 cm wide), folded through itself. It shows only where it differs by under a pixel. Meshes of up to 133 triangles are now looked at in 36
  places a triangle instead of 10. No level is wrong after that; 54 levels and one mesh keep their far sides that did not before. Small meshes that `outward` does not know take up to four times as many frames until they are known.

## Since 0.8: the verdict is made at build time
The numbers are of SpaceTower, 26 December 2026.
- **The proof.** Where a surface is cut nowhere by itself, all of a side of it has the same number of layers around it, so one ray for each patch between two cuts is enough, and beside each cut one place on either side. It knows more meshes than
  the look did and none wrong: 1,675 of 2,087 meshes in play (1,656 before), 1,705 when settled beforehand, which may take longer; of 7,060 levels 5,438 (5,228 before). A mesh of 384 triangles takes 88 microseconds instead of 581, one of 768 takes 181 instead
  of 470, one of 4,096 takes 989 instead of 1,290. Where cuts are many (the heap of a chest, the rib of a palm) it takes seconds at build time; in play it gives up early and the look goes on.
- **"Can this pocket be reached from outside?" is not asked.** The proof already forgives most of what the look objected to. About six of the 2,087 meshes keep far sides that no ray has seen (crowns of trees, parts of thornback, falconer, courier,
  explorer). A search through the air around a mesh would be more code than the whole proof, for these six.
- **Each level of detail has a verdict of its own.** Levels are still made on the player's machine and are asked there. The coarser meshes that `thin.blood` makes where the processor draws were not asked before 0.8 and went by the whole mesh: 399 of 1,421 of them
  showed a far side to 5,000 rays.
- **The sum.** A verdict is a sum over the bits of all places and the order of all triangles, with the answer in its last bit. A mesh that was changed after it was settled has another sum, and is asked again.
- **Corners that move.** A verdict holds for the places it was made for. A closed tube that a joint bends, by up to 3 radians, never shows a far side; wrung by 150 degrees and bent a little it does, in one of 4,000 rays, and a blended shape can turn a
  thing inside out (`proof_tests.blood`). So meshes with joints or blended shapes never use a verdict, unless the material says `sides: .Front`. Figures in real poses were not looked at: that is where more could be gained.

## What is left
- Make the levels of detail at build time, with their verdicts: they are the greater part of what is still looked at in play.
- A `.glb` of another program that a game loads by itself, and is in no scene, has no verdict until Bones writes it again.
- **A verdict says nothing about the eye inside.** The far sides are left out only where the eye is outside the box of the copy, and never for a mirror image (`closed.blood`: `outside`, `stand_of`). That stays a question of each picture.
- **Do not let rays decide, only judge.** They miss narrow gaps (54 found with 2,000 rays, 67 with 20,000). `tools/far_sides` asks `gfx.leaves_out`, with `--baked` for what is settled beforehand and `--rough` for what the processor draws.
- In a row of things placed one by one (`sheets.blood`) closed ones under `DRAW_WORTH` corners go along with open neighbours, for a call of their own costs more. More closed meshes make these rows whole, so count the calls as well as the time.
