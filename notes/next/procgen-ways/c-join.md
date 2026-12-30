# Proposal C: only 2D levels as ready kinds, and joining what exists

**The idea.** No new language. Three new recipes like those of `town` and `dungeon` (a sentence or fields), one common seed, and a function that puts land, village and crypt together. The agent sets dials; the engine knows how a floor is made.

Packages: `levels` (`rogue`, `platform`, `farm`), and `worlds` with one kind, `isle`. Nothing of it exists.

## 1. The five texts in full

### Roguelike floor
```
rogue undercrypt
size 64 40
rooms 12
loops 0.3
locks 1
treasure 2
mood flooded
foes 4..8
piece vault.txt for treasure once
```
### Platformer level
```
platform ridge
length 240
height 28
pace 0.1 0.4 0.6 0.2 0.7 0.9 0.2
gaps 0.5
spikes 0.4
planks 0.4
secrets 1..2
foes 3..6
coins 20..35
```
### Farm map
```
farm willow
size 80 65
water brook
fields 3
woods 0.12
stones 0.03
mine north
gate south
yard yard.txt at 52 6
```
### Endless 3D world
```
land without_end
words snowy mountains with caves and pine forest
villages 1 every 800
crypts 1 every 1500
```
Only with `voxel`, which is endless already. An endless land of heights is **not** in this proposal.
### Island with a village and a crypt
```
isle gull
size 1400
land rocky island with a sandy bay and pine forest
village fishing village with a chapel
houses 14
crypt damp crypt on two storeys
under chapel
lighthouse lighthouse.scene from village 400..900
key chapel_key in lighthouse opens crypt
```

## 2. API
```blood
let r = levels.Rogue.describe("a flooded crypt floor with a vault")      // or parse; r.unknown; r.text()
let l = r.build(seed.of("floor", 3).small())                             // cells, rooms, doors, spots, left_out
let p = levels.Platform.parse(text)?.build(seed.small(), sprite.reach(map.cw, my_feel))
let i = worlds.Isle.parse(text)?.build(seed)                             // heights, town, dungeon, plants, spots
```

## 3. The six demands
| | |
| --- | --- |
| One seed | as in A: `Seed` with `small()`, about 100 lines |
| In slices | `voxel` as today; the rest while loading |
| Changes | finite levels are saved whole |
| Proof | built in, best of the three: a ready kind can guarantee it by the way it builds |
| Told in a few lines | the shortest of the three |
| In words, what could not be had | yes, as `town` |

## 4. What changes, size, effort, risk
- `sprite`, `foliage`, `town`, `dungeon`, `nav`: only what joining needs (see A, without the steps for slices).
- Size: each kind 60 to 100 kB estimated, 25 to 40 packed.
- Effort: seed and types 1, rogue 2, platform 3, farm 1.5, isle 4, villages in `voxel` 1.5, tools and documents 2: **about 15 days, for three kinds.** Each further kind (tower defence, metroidvania, town from above, puzzle) 1.5 to 3.

| Risk | |
| --- | --- |
| All games made with it look alike after a year: the same three programs with other dials. This is the complaint about oatmeal, built in | high |
| "Like that, but with …" ends at the dials. Then the agent writes everything itself, as today, without proof | high |
| Technical | low |

**What to take from it:** the sentence. `gen` should answer `rules_of("a flooded crypt floor with a vault")` with a level text from a small shelf (`library/levels`), which the agent then changes. So the short way of C is the *door* to A, not a wall in front of it. And its last step is the first of A: join what exists.

## Also looked at: D, no text at all
Only functions in Blood, with the proof and the tools of A. The nearest thing to what the study of August 2026 found (language models that write whole generators do best with helpers for validation, reachability and structure). An agent has all of Blood, no new language, errors from a real compiler. Against it: about 440 lines for one kind of floor in the trial (210 plan, rooms and ways, 45 proof, 185 tools such as distances and tunnels), instead of 41; a new build for every change; no text that a designer, a player or a mod can edit and no "left out, because". A holds D inside: the functions are public, and `prove` takes any cells. **If the user wants the smallest first step, take D: about 7 days** (steps 1, 5 and 6 of A, plus reach and the walk with keys).
