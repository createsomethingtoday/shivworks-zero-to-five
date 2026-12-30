# Plants of a land without an end: the form of the calls

For `v08/endless`, 26 December 2026, branch `v08/plants`. All of it is there and tested (`woods.blood`, `follow.blood` and `roll.blood` in `engine/foliage`); measured in the README of `foliage`; the form stays.

```blood
let w = foliage.Woods.new(plan, foliage.Changes {})            // plan: a foliage.Planting without damp; Changes: what was saved
// w.plan.problem_anywhere() says what is wrong, "" if nothing. Seeds: Planting.seed is seed.small().

// A job for one tile, any rectangle, any order, any thread. The numbers name the rules that it plants; others are minded all the same.
let s = w.sow(foliage.Area.square(x, z, 128.0), [0, 1])        // trees: large tiles, far
let t = w.sow(foliage.Area.square(x, z, 64.0), [2, 3])         // ferns: small tiles, near
while !s.step(w, 300, { x, z, rule => foliage.Soil { y, up, kind: geo.GRASS, damp, room, share } }) {}   // one small step a call
let _ = w.put(key, s)                                          // key: a u64 of yours. It stands
let _ = w.drop(key)                                            // it goes; what was changed in it stays known

w.fell(id)            // Option<Stem>: for good. w.clear(x, z, radius); w.add(rule, species, pos, yaw, scale) -> id
w.log                 // foliage.Changes { felled, planted, cleared }: plain values, all that must be saved
w.near(x, z, 4.0)     // stems by id; w.trunks(x, z, 4.0) for physics; w.find(id); w.cover_at(x, z)

forest.follow(mut w)                                           // once a frame before compute: sends what came, went and changed
let turf = foliage.Turf.rolling(foliage.TurfDesc {}, foliage.RollDesc { distance: 100.0 })   // ground for `Grass` that goes with the eye
let grass = foliage.Grass.new(frame, turf, foliage.GrassDesc { distance: 100.0 })
turf.follow(eye.x, eye.z, 100, { x, z => height }, { x, z => (grass, crowns, bare, flowers) })   // at most 100 places a call; true when all is there
turf.redo(x, z, 12.0)                                          // after a tree fell or a hole was dug
grass.upload_on(frame, turf, movers)                           // instead of upload; compute, cast and draw as ever. Something else draws the ground
```

What the ground function must keep to:
- The same answer for a place whoever asks. It is asked up to `w.plan.reach(rules)` metres beyond the tile and never farther (for trees 5 m apart about 45 m), so gather roads and places that far out.
- `room`: metres to the edge of the nearest road, house or place. `Rule.verge` keeps away from it. `share`: 0..1, how dense the world wants it. `rule` is the number of the rule that asks, so a wood can thin its trees and not its ferns. No water is known: give `room` below zero there, or `height_min` in the rule.
- It is asked only for places that the plan and the neighbours have not ruled out already, about once for each plant.

Small plants vanish from the picture at `plan.kinds[k].sight()` metres, trees never.

A budget for a frame: do steps of `most` 250 (0.3 ms at most in wasm with the ground of the trial, 0.04 in the middle) until the time is used up; the last one goes over by that much. `put` costs nothing to speak of. At the start all cores can plant (`par.chunks`, see the README): on one thread the trial's 611 things took 2.2 s.
After loading a game: new `Woods` with the saved `Changes`, plant again, and `forest.follow` sees that these are others.
