# worlds

One plain map of a finite land that every maker reads and writes: height, slope, water, who has claimed what, and the roads. Instead of each part asking "what is already here?" with code of its own.

```blood
let m = terrain.build(recipe)?
let c = worlds.Chart.of(m, 4.0)                    // cells of 4 m; Chart.over(heights, tide, 4.0) for heights from anywhere, then c.add_river(line, widths)

let p = c.find(worlds.Wish { radius: 40.0, relief: 4.0, water: worlds.Span { hi: 60.0 }, far: [("village", 150.0)] })?
c.claim("tower", p.pos.x, p.pos.z, 40.0)?          // others are kept out from now on
c.owner(x, z)  c.from(x, z, "tower")               // who has it, metres to its edge

let t = c.town(town.Recipe { name: "Ford", x, z, houses: 14, seed }, m.heights)?    // claims its houses, closes them to roads, bridges the river
t.terrace(mut m.heights)
c.look(m.heights)                                  // the land has changed

let r = c.road("track", p.pos, "Ford", worlds.RoadDesc { grade: 0.25, bridge: 40.0 })?      // to the nearest street; road_to for a place
for b in r.bridges { ... }                         // from b.a to b.b, b.width wide: the deck is yours to draw and to stand on
c.pave(mut m, geo.DIRT)                            // cuts and fills the land for all roads, covers it anew, lays earth on them
```

- **Refusals are sentences.** `Refused.why` says who is in the way and how far to stay off, how many places each part of a wish cost and which to loosen first, or where a road fails and which field would help:
  "a bridge at 27, -111 would be 14 m long, and 5 are allowed (`bridge`)". Show them, log them, or put them into a `left_out` of your own and go on without.
- The lists of a `Chart` (`h`, `slope`, `sea`, `river`, `lake`, `who`, `shut`) are there to read: one number for each cell, row by row. `sea`, `river` and `lake` are metres to the nearest one.
- `find_by` takes a taste of your own on top of the wish: points for a view, for sun, for being near a planned spot. `toward` is the simplest one.
- `RoadDesc.through` names claims that a road may cross. Where it begins and where it ends it always may.
- `closed` ground (`c.close(plot)`) lets nobody through, whoever has it: houses, pits.
- `ground_for(name)` is the chart as `town.Recipe.build_on` reads it, if you want to build the settlement yourself.

## Rooms under the ground
`terrain` has one height for each place and so no holes. Dig a pit for the rooms (`town.Edit.Pad`), and lay `worlds.lid(land_before, box, holes, 0.4)` over it: the land as it was, as a mesh of its own, open where
the stair comes up. Give the mesh to `phys` and `nav` too.

## A whole island
`games/isle_demo` is the example: beach, village, road and crypt from one seed, about 440 lines without pictures and proof. The places are planned first, on paper, and the land is made to fit (`plan.blood`); then each maker asks
the chart for its place near the planned one (`isle.blood`); then `nav` and a body in `phys` walk it there and back (`proof.blood`). When a plan fails, the next branch of the same seed is tried.

| 200 islands, seeds 1 to 200 | |
| --- | --- |
| Made, by the first plan | 200, 200 |
| `nav` finds a way from the beach through the village into the last room of the crypt | 200 |
| A body in `phys` walks it there, and back | 200, 200 |
| Length of the walk | 310 to 738 m |
| With a bridge | 70 |
| Something of the village stands on its streets, or a street lies off the ground (`Town.check`) | 14 |
| A piece of a road that `nav` has to go round | 4 |
| To make one, 2 threads, busy machine, roughly | 0.8 to 3.8 s, mostly the land and the woods |

The demo was tuned on the first hundred; the second hundred had not been seen before. Without a chart a trial of the same island made 90 of 100, and 82 were walked there and back.

## A land without an end
`Endless` makes hills, mountains, fens, moors and red table land from a seed and plain rules, with rivers, woods, villages, roads and bridges, as far as anybody walks. It takes at most 2 ms of a frame, bodies and `nav` come along, and
what players dig and fell is a short text. Everything about it, with numbers and limits: [ENDLESS.md](ENDLESS.md). [`show_endless`](../../games/show_endless) is a whole game of it.
```blood
let w = worlds.Endless.new(seed.Seed.new(7), worlds.Rules { height: worlds.hills(), things, plants, places, regions })
w.follow(mut k.batch, eye, mut k.spare)            // once a frame
foot.follow(mut w, mut world, [hero.pos]); ways.follow(w, hero.pos, mut k.spare)      // ground for phys, and for nav
w.dig(x, z, 3.0, -1.0); w.fell(x, z, 4.0); let saved = w.log.text()
```

## Size
Packed (brotli) for the browser: a game with `terrain` in it grows by 19 kB with a chart that searches, claims, lays roads and paves them. `Chart.town` brings all of `town` along, 167 kB more. A game that does not name `worlds` pays nothing.

## Limits
- One height for each place, square cells, up to 65,000 claims. A chart is for a finite land; for land without end there is `Endless`, and `Endless.chart` gives a piece of it as a `Chart`.
- Places are looked at from 49 points whatever their size: a pillar of rock between them goes unseen.
- A road joins others only at its end. It does not cross them on a bridge, and has no tunnels or steps.
- Bridges go straight, from bank to bank at one height. A river wider than `bridge` needs a ford or a ferry of your own.
- Streets of a village may still end up with something of its own on them (see above); `Town.check` names the place.

## Built on
Cheapest ways over slope and water: Galin, Peytavie, Maréchal and Guérin 2010, *Procedural Generation of Roads*, on Dijkstra 1959. Distances over the grid: Borgefors 1986, *Distance transformations in digital
images*. Rounded bends: Chaikin 1974. Places first and land to fit them: Smelik et al. 2011, *A declarative approach to procedural modeling of virtual worlds*. The code is our own.
