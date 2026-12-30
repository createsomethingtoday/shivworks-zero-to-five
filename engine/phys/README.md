# phys

Rigid bodies at a fixed 60 ticks per second. The same calls give the same bits on 1 or 10 threads, native and wasm.

- **Shapes**: sphere, box, capsule, cylinder, convex hull (`World.hull`, `Hull.from_points`), compound, triangle mesh, height field, grid.
- **Grids**: `World.grid(GridDesc)` is a block of cells, one bit each, for worlds one can dig: its flat faces have no seams to stumble over. `set_cells` changes it in place and wakes who lay on it.
- **Weight**: `World.ballast(shape, center, inertia)` copies a shape with its centre of mass where you put it: cars, boats, tumblers. The inertia is `.Some(yours)`, or `.None` to have it worked out.
- **Joints**: `ball_joint`, `hinge`, `slider`, `weld`, `rope` (distance), `cone_twist`, and `join` for any mix of six axes. Limits, motors, springs, breaking. `drive_to` turns one body towards a rotation, for muscles that follow an animation. `ragdoll` builds a jointed person.
- **Heavy on light**: `BodyDesc.steady` works out one body, and all that hangs together with it, in 8 small steps with stiffer contacts and joints. For a long chain or a tow rope, one `World.rope` from its first body to its last, beside the joints, holds the length and costs next to nothing: 20 links with 100 times their weight at the end give way by 0.1 mm instead of 306.
- **World**: triggers, layers and masks, enter/stay/exit events with impulse, kinematic platforms, forces, impulses, blasts, surface kinds, sleep.
- **Casts**: `ray`, `sweep`, `overlap`, `closest`; `_if` takes a filter closure, `_all` returns every hit. All answer with `geo.Hit`.
- **Character**: steps, slopes, ledges, crouch, jump, moving platforms, pushing. `CharacterDesc.stride` tells `nav.Walker.of` what it can climb and leap, so ways are planned for this very body.

```blood
let w = phys.World.new()
w.add(phys.BodyDesc { shape: w.box(v(50.0, 1.0, 50.0)), kind: .Static, pos: v(0.0, -0.5, 0.0), ground: geo.ROCK })
let crate = w.add(phys.BodyDesc { shape: w.box(math.Vec3.ONE), pos: v(0.0, 4.0, 0.0), density: 400.0, events: true })
let motor = w.hinge(phys.WORLD, arm, v(5.0, 4.0, 0.0), math.Vec3.Z, -1.0, 1.0)
w.drive(motor, 3, phys.Drive { mode: .Speed, target: 2.0, most: 50.0 })     // axes 0-2 slide, 3-5 turn
let doll = w.ragdoll(phys.person(v(-4.0, 1.0, 0.0), math.Quat.IDENTITY, 1.8), phys.RagdollDesc {})
let hero = w.character(phys.CharacterDesc { pos: v(0.0, 0.0, 8.0) })
// hero.d.coyote and hero.d.jump_buffer allow late and early jump presses in seconds (0.1 each, zero disables).
// Send the press once. Play takeoff effects when hero.jumped is true after the step.
// Every tick: move platforms (`move_to`), then characters, then the world.
hero.step(mut w, phys.Walk { go: v(0.0, 0.0, -3.0), jump: false })
w.step()
for e in w.events { if e.phase is .Enter && e.impulse > 100.0 { thud(e.pos) } }
let hit = w.ray(eye, look, 50.0, phys.Filter { skip: hero.body })
let saved = w.snapshot(); let _ = w.restore(saved); let h = w.hash()
```
`readme_tests.blood` runs the whole example. `step` needs `std.tasks.Tasks`: `std.tasks.PoolTasks` native, `par.Web` on the web.

## Numbers

Linux arm64 on fast cores (Cortex-X925), nothing else on them; ms per tick, median and slowest of ticks 60 to 200, mean of two runs. In brackets: before contacts were kept, joints went in lanes and threads kept their share (0.7's solver, built with the same compiler).

| Scene, all awake | 1 thread | 4 threads | 10 threads |
|---|---|---|---|
| Heap of 5,000 mixed shapes | 10.9, slowest 16.4 (16.6, 18.0) | 4.3, 6.0 (6.8, 7.6) | 4.1, 5.7 (5.2, 7.1) |
| 4,000 bodies on a triangle mesh | 10.5, 19.3 (26.2, 27.0) | 4.0, 6.8 (8.5, 9.3) | 3.1, 4.8 (5.1, 6.8) |
| Pyramid of 5,050 boxes | 7.8, 8.2 (10.3, 10.5) | 3.1, 3.4 (4.7, 6.2) | 2.3, 5.3 (3.6, 6.6) |
| 160 ragdolls in a pile | 2.7, 4.6 (4.8, 6.3) | 1.3, 2.3 (2.5, 3.9) | 1.4, 2.3 (1.9, 4.1) |

While things fall and tumble little can be kept, so the slowest ticks gain less than the median. Snapshot of the heap: 580 bytes per body, 5,000 bodies in about 2 ms.

**Same bits**: `phys_bench hash 3000` plays 420 bodies of all kinds, ragdolls, a bridge, a lift, a trigger and a character for 3,000 ticks, with a rollback of 60 ticks in the middle. Native with 1, 4 and 10 threads and wasm in node (`node games/phys_bench/hash.mjs 3000`) all end at `5658000524613357213`.

[`phys_demo`](https://github.com/spacemandev-git/bones-games-engine/tree/v0.4.0/games/phys_demo) of v0.4.0 at 1080p: drawing takes 0.1 to 0.6 ms of CPU. GPU (opaque / late / post) 0.8 / 0.5 / 0 for the bridge and 2.0 / 2.2 / 2.5 for 1,000 boxes. The heap of 5,000 read 14 / 13 / 2 at best and up to three times that; the GPU was shared with other programs, and even a nearly empty scene read 2.4 to 17, so measure again on a quiet machine. The shadow slot always read 0.

## Contacts that are kept

What was worked out for a pair of bodies (points, normal, levers) stays until the two have moved against each other by a quarter of the smaller one's inner radius, at most 5 cm, or turned by one degree; only the gaps are measured anew. A body that was put somewhere (`teleport`) or whose shape changed (`set_shape`, `recompound`, `reheight`, `set_cells`) starts afresh.

The levers stay as they were, in the world's directions. Levers that turn with the bodies lean a tower further with every tick, and it falls. They do follow a turn about the contact's normal, and ground that is moved by hand, or a crate would slide off a deck that turns.

A snapshot holds the kept contacts: 20 bytes a point and 48 a pair that has any.

## Limits

- A heap of 10,000 awake bodies takes the whole frame. 5,000 is a sensible most.
- Height fields cannot move. Meshes are one-sided, and static or kinematic only.
- Hulls keep at most 48 corners. Cut concave things into a `compound`.
- Fast bodies are swept against fixed ones always, against moving ones only with `bullet`.
- A tower of 20 one-metre boxes sinks about 7 mm per box. Rolling resistance belongs to a body, not to a pair.
- Snapshots do not hold shapes: make the same shapes in the same order before `restore`. Nor do they hold `events` and `broken`, which are empty until the next `step`.
- Shapes live until `drop_shape`, which gives back the memory of one that no body uses, or as long as their world. Balls, boxes, capsules and cylinders of one size are shared; every call to `hull`, `compound`, `mesh` or `heights` adds one, so reuse the id. `recompound` gives a compound other parts, `rehull` a hull other corners, `reheight` a height field other ground, and none of them adds one. Where somebody may stand on ground that rises, use `raise` once a tick: it carries them, and `reheight` alone would leave them inside the earth, where they fall.
  Debris in random sizes costs about 1 KB for each new size: round sizes, or make a few and use them again.
- No soft bodies, cloth or fluids. Vehicles: push a ballasted body with the wrench `vehicle` returns ([a car that drives](../../docs/RECIPES.md#a-car-that-drives)).

## Papers

Macklin et al., *Small Steps in Physics Simulation* (2019). Catto, *Soft Constraints* (GDC 2011). Catto, *Contact Manifolds* (GDC 2007), for points that live longer than a tick. Gilbert, Johnson, Keerthi (1988). van den Bergen, *Proximity Queries and Penetration Depth Computation* (2001). Gregorius, *The Separating Axis Test between Convex Polyhedra* (GDC 2013). Mirtich, *Impulse-based Dynamic Simulation* (1996), for conservative advancement. Lauterbach et al., *Fast BVH Construction on GPUs* (2009), for trees along a Morton curve.
