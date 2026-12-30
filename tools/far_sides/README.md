# far_sides: may the far sides of a mesh be left out?

`gfx` draws a mesh without the far sides of its triangles where it takes it for closed (`engine/gfx/closed.blood`), which halves the work of filling. If it is wrong, a picture has a hole.
This tool judges that by rays, with code of its own: each comes from outside, goes to a triangle from behind, and must meet a near side before any far one.

```sh
tools/test.sh far-sides                                              # everything that comes with Bones, and its levels of detail: a minute
tools/blood build far_sides.main --release -o build/far_sides
build/far_sides --rays 20000 games/my_game/assets/chair.txt          # one recipe or .glb
build/far_sides --levels figures creatures                           # the coarser meshes that gfx makes by itself
build/far_sides --baked figures                                      # with the verdict that a mesh gets when a game is built
build/far_sides --rough figures                                      # the coarser ones where the processor draws
build/far_sides --all gustling                                       # also what is drawn with its far sides anyway
```
`WRONG`: drawn without far sides although one can be seen; the exit code is 1. `kept`: a far side can be seen, and is drawn. Sets are `shapes`, `vehicles`, `houses`, `figures` and `creatures`.

**What it cannot show.** Rays are chance: with 2,000 of them a narrow gap can escape. When every seamless mesh of the figures, vehicles, shapes and recipes was taken for closed on purpose, 2,000 rays a mesh
found 54 wrong ones and 20,000 found 67. So take `--rays 20000` after a change to the look. A ray that passes within a 20,000th of the mesh's size of a near side does not count, and the eye is always outside the mesh.
