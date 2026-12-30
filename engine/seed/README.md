# seed

One seed for a whole game. Every part takes a branch of its own by name, number or place, so a new part changes no other, and nothing depends on the order in which things are made.

```blood
let root = seed.Seed.from_words("lonely harbour")     // or Seed.new(42); "42" typed by a player is the same as 42
let floor = root.of("floor", 3)                       // a tree: root.of("floor", 3).of("loot", 0)
let tree = root.of("trees", 0).at(x, y)               // a cell of a map without end, asked in any order
let old = floor.small()                               // u32, never 0: for terrain, town, dungeon, voxel, foliage, cast, mixer

let d = floor.of("foes", 0).dice()                    // numbers one after the other
d.below(6)                                            // 0..5
d.between(2, 5)                                       // 2, 3, 4 or 5
d.chance(0.2)                                         // true in one of five
d.pick([5, 3, 1])                                     // 0, 1 or 2, by weight
d.index(list.len())  d.shuffle(mut list)
d.unit()  d.span(0.8, 1.2)                            // f32, for looks
```

- Save `root.n`, eight bytes, and everything can be made again. In a network game the server sends them.
- Dice that live on in the state of a game are saved by `d.s`.
- Take new dice for each purpose. If foes and loot share a row of dice, one foe more changes all the loot.
- A name typed by a player may be large or small (a to z), with one space or several: it stays the same seed.

`logic.Rng` stays as it is, for chance while a game runs (it is saved with `logic.State`). `seed` is for what is *made*, and needs no other package.

## Same bits everywhere
Whole numbers only. The tests hold known values, and `games/same` compares native and wasm. They change only on purpose: with them changes every level and world made from a seed.
Two branches of one tree, or of two trees, meeting by chance: one pair in 2^64.

## Limits
Not for secrets: whoever sees a few numbers can work out the rest. `below(n)` is uneven by at most `n` parts in 4 billion.

## Papers
Steele, Lea and Flood 2014 (SplitMix64), Fowler, Noll and Vo (FNV-1a, for names).
