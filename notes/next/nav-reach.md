# `nav`: a few short ways that are longer than they have to be

Open, for whoever works in `engine/nav` after 0.7. Found while the ways of `v08/chart` were measured, after both faults in `changes/nav-winding.md` were mended.

**What happens.** On rough land 43 of 17,551 short ways (up to 8 m to each side) are more than a tenth and 0.3 m longer in one direction than in the other: they pass something small on the wrong side.
In 23 of them it is more than 1.3 times, at most about 1.7 times. The way that comes out is as long as the search believed: the search itself has settled for the longer one.
Long ways hide it, a metre in a hundred.

| Land | From (x, z) | To | There | Back |
| --- | --- | --- | --- | --- |
| 0 | 58.503906, 15.252647 | 65.42416, 7.409519 | 20.70 m | 14.75 m |
| 1 | 8.672913, -0.536293 | 10.494324, 2.1137667 | 5.86 m | 4.26 m |
| 1 | -75.150734, 72.30345 | -79.789215, 70.480354 | 7.24 m | 12.09 m |
| 2 | 4.3395233, -56.21673 | 7.8713493, -55.002 | 7.44 m | 4.38 m |
| 0 | 71.27382, -81.78901 | 75.36441, -89.12485 | 16.44 m | 18.65 m |

The 23, as land:way of the test below: 0:449 1:735 1:1532 2:586 2:896 3:473 3:709 4:195 4:581 4:866 5:252 5:929 5:1099 6:1083 6:1439 6:1552 7:397 7:520 7:1673 8:1307 9:85 9:220 9:1859.

**Where it probably comes from** (read in the code, not proven). `Search.reach` files a way to a portal only if none there is as good at both ends and at the nearest point between. It asks `Reach.onto` for these
three numbers, and that is an estimate: it bends once, at the end of the funnel, although the string may have to bend at several corners since. The estimate is too low then, and a way with too low a number
keeps a better one out. `LABELS = 4` for each portal may drop one too.

**Ways out.** Exact costs at both ends (walk the corners since the apex, as `onward` does when it bends) cost search time for every label, for a fault in one short way of 400. Cheaper: ask for the exact cost only
where a label is about to be refused with less than, say, a tenth between them. Measure the time of a search before and after.

**To see it**, as a test in `engine/nav`:

```blood
test "short ways are as long there as back" {
    provide { std.tasks.PoolTasks } {
        let s = Search.new()
        for seed in 0..10u64 {
            let k = seed.to_f32()
            let g = geo.Heights.from_fn(161, 1.25) { x, z => (x * 0.11 + k).sin() * (z * 0.09 - k * 0.7).cos() * 5.0 + (x * 0.37 + z * 0.21 + k * 2.1).sin() * 1.2 + (x * 0.9 - z * 0.7 + k).sin() * 0.35 }
            let w = World.new()
            w.ground(g)
            let m = Mesh.bake(w, Bake { cell: 0.3, walker: Walker { radius: 0.35, step: 0.4, slope: 0.6, jump_up: 0.0, jump_far: 0.0, drop: 0.0 } })
            for i in 0..2000u64 {
                let a = math.Vec3.new(noise(1, i) * 180.0 - 90.0, 0.0, noise(2, i) * 180.0 - 90.0)
                let b = math.Vec3.new(a.x + noise(3, i) * 16.0 - 8.0, 0.0, a.z + noise(4, i) * 16.0 - 8.0)
                a.y = g.height(a.x, a.z)
                b.y = g.height(b.x, b.z)
                let (p, q) = (m.path(mut s, a, b, Filter {}), m.path(mut s, b, a, Filter {}))
                if p.partial || q.partial || p.turns.len() == 0 || q.turns.len() == 0 { continue }
                assert p.length.max(q.length) < p.length.min(q.length) * 1.1 + 0.3
            }
        }
    }
}
```
