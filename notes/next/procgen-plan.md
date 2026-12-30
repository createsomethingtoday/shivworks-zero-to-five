# Making levels and worlds: what is decided, and who builds what

26 December 2026. The user has read the three papers and decided. This page goes before them where they differ.

## Decided
1. **Order:** 2D levels with their checker and finite islands first; then endless land; then towns from pieces.
2. **An old seed need not give the same world after an update of Bones**, only within one version. Finite levels are saved whole, and what a player changed is never lost.
3. **A wish that cannot be had:** the game goes on without it and says so in `left_out`; for tools and tests it is an error. What `prove` asks for is never given up.
4. **Players may write level texts.** They hold no code. Limits on size, tries and time are there from the first day, and every text from outside is taken as hostile (it goes into `games/fuzz`).
5. **No language model while the game runs.**
6. **Starters:** a new one, `--kind rogue`, and made levels as a choice in `--kind side`.
7. **Weight:** at most 90 kB packed for a game that uses `gen`; nothing for all others.

## Rules that hold for all
- **Plan first, then the world to fit it.** Learned tiles only dress what is decided, and are not in the first release.
- **The prover comes first.** It also takes levels drawn by hand.
- Same seed, same bits: native, wasm, any number of threads. Every new maker goes into `games/same` on its first day.
- Work is cut into steps of at most 2 ms for whoever makes things during play.
- Own code only. Ideas from elsewhere are named in the paper of the package, with their source.

## The packages
| Package | What | Depends on | Owner branch |
| --- | --- | --- | --- |
| `engine/seed` | one way to derive seeds | nothing | `v08/gen`, first of all |
| `engine/gen` | level texts, plan, rooms, pieces, fill, places, proof. Plain data, no pictures | `seed`, `math`, `geo` | `v08/gen`; the side view later by `v08/gen-side` |
| `engine/worlds` | `Chart`, the shared map; later sites, islands, endless land | `seed`, `math`, `geo`, and the makers it joins | `v08/chart` |
| `nav`, `geo`, `phys` | one and the same ground for both | | `v08/ground` |
| `dungeon` | slices, fixed rooms, a way in from outside | `seed` | `v08/crypt` |

The one name for the 2D package is `gen` (the paper of `procgen-2d` says `level`). Its form is proposal A of [procgen-ways](procgen-ways.md) and [a-gen](procgen-ways/a-gen.md), its working parts come from `games/trial_levels` on `v08/procgen-2d`.

### `engine/seed`, for all
```blood
@derive(Copy) pub struct Seed { … }                     // 64 bits
pub fn Seed.new(n: u64) -> Seed
pub fn Seed.from_words(s: str) -> Seed                  // "lonely harbour" is a seed too
pub fn Seed.of(s: Seed, name: str, n: u64) -> Seed      // a branch of the tree: s.of("floor", 3). A new name changes no other
pub fn Seed.at(s: Seed, x: i64, y: i64) -> Seed         // for cells of a map, in any order
pub fn Seed.small(s: Seed) -> u32                       // for the older packages, which stay as they are
pub fn Seed.dice(s: Seed) -> Dice                       // below(n), between(a, b), chance(p), pick by weight; whole numbers decide
```
Until it is in `join/0.8`, others write against this form.
