# Proposal B: a graph of steps as text

**The idea.** As in Houdini or Unreal PCG, but written instead of wired: every line makes one named *stream* (points, boxes, paths, cells, heights, meshes) from others. The engine has some forty small steps; every generator is a text, also the ones we have today. The agent sees the result after every line.

Nothing of this exists either. One package, `graph`, plus a table of steps from each package that wants to offer some.

## 1. The five texts in full

### Roguelike floor
```
graph undercrypt(depth=1)
area    = rect 64x40
rooms   = boxes in=area count=12+depth size=5x4..11x8 gap=2 tries=300
near    = triangulate rooms
tree    = span near
extra   = sample near not=tree share=0.2
ways    = join tree extra
start   = pick rooms by=left
goal    = farthest rooms from=start over=ways
dead    = filter rooms where=links==1 not=start,goal
vault   = pick dead by=farthest from=start
gate    = edges ways where=to==goal
halls   = route ways cells=area cost=4 reuse=0.5 width=1
floor   = cells rooms halls as='.'
wet     = automaton area share=0.45 rounds=4 as='~' in=rooms
wall    = grow floor by=1 as='#'
doors   = crossings halls rooms as='+' share=0.6
lock    = set doors on=gate key=bone_key
key     = scatter 1 in=vault centre
foes    = scatter 4..8 in=rooms not=start,goal apart=4
check   = walk from=start to=goal keys=key locks=lock
retry check max=20
out cells=floor,wet,wall,doors spots=start,goal,key,foes
```

### Platformer level
```
graph ridge(hero)
steps   = walk1d count=60 dx=2..hero.reach*0.8 dy=-2..hero.rise*0.8 bias=curve(0,0.1, 0.4,0.6, 0.8,0.9, 1,0.2)
ground  = extrude steps width=3..9 down=8 as='#'
holes   = between steps where=dx>2
spikes  = floor holes as='^' depth=3
flat    = filter steps where=width>=5
foes    = scatter 3..6 in=flat apart=12 from=first:20
arcs    = jumps steps hero
coins   = along arcs every=1.5 share=0.6
secret  = attach room.txt to=steps at=under count=1..2
check   = play from=first to=last hero reach=0.95
retry check max=40
out cells=ground,spikes,secret spots=first,last,foes,coins
```

### Farm map
```
graph farm
area    = rect 80x65
yard    = stamp yard.txt at=52,6
gate    = point on=area.south
mine    = stamp mine.txt at=pick(area.north away=yard:15)
brook   = path from=pick(area.north) to=pick(area.east) wobble=0.4
water   = widen brook 2..3 as='~'
roads   = route star(yard, gate, mine) cells=area cost=1 water=8 wobble=0.3 width=2 as='_'
bridges = cross roads water as='='
fields  = boxes in=area count=3 size=14x9..22x14 not=yard,water,roads near=yard:4..25
woods   = noise area scale=12 above=0.6 as='T' not=roads,fields,yard,water
stones  = scatter share=0.03 as='o' in=area not=roads,fields,yard,water,woods
forage  = scatter 6..10 near=woods apart=6
check1  = walk from=yard to=gate,mine,fields
check2  = count fields min=350
retry check1 check2 max=10
out cells=water,roads,bridges,woods,stones,yard,mine spots=forage
```

### Endless 3D world
```
graph wild
@4096 region  = choose green:4 burnt:2 drowned:1
@4096 cont    = noise scale=6000 octaves=3
@2048 cand    = scatter apart=700 blue
@2048 flat    = filter cand where=slope(base,60)<0.12
@2048 village = take flat near=water:200 max=2
@2048 ruin    = take cand where=slope(base,30)>0.2 max=3
@2048 roads   = route pairs(village within=2500) over=base cell=16 slope=0.15 margin=2048
@128  base    = heights cont*300 + ridge(scale=900)*120*cont
@128  worn    = gullies base strength=0.6
@128  ground  = flatten worn with=village:90,roads:3 blend=12
@64   trees   = scatter share=biome(ground).trees not=roads:3,village:90,ruin:12
@near homes   = call town "timber village" at=village on=ground
@near crypts  = call dungeon "small crypt with one locked door" under=take(ruin max=1)
@near stones  = call scene pick(towers,chapel,ring) at=ruin
check = walk pairs(village)
out ground trees homes crypts stones
```

### Island with a village and a crypt
```
graph isle
land    = call terrain "rocky island with a sandy bay and pine forest"
shore   = contour land at=0.5
bay     = pick shore where=slope(land,90)<0.08 by=sheltered
quay    = box 40x18 on=bay
land2   = flatten land with=disc(bay,90) blend=20
homes   = call town "fishing village with a chapel" at=bay on=land2 houses=14 keep=quay
chapel  = find homes.places name=chapel
crypt   = call dungeon "damp crypt on two storeys" rooms=16 locks=2 under=chapel
cape    = pick shore by=height from=bay:400..900
light   = call scene lighthouse.scene at=cape
road    = route homes.gate cape over=land2 slope=0.2 width=2
land3   = flatten land2 with=road:2
plants  = call foliage "pines, gorse, sea grass" on=land3 not=road:2,homes:3,light:3
key     = spot in=light name=chapel_key
gate    = lock crypt.mouth key=key
check   = walk quay chapel cape crypt.goal keys=key
retry check max=5
out land3 homes crypt light road plants key
```

## 2. API
```blood
let g = graph.parse(text, steps)?                    // steps: graph.Steps.standard(); packages add theirs as a table
let run = g.run(seed.of("floor", 3), [graph.arg("depth", 3), graph.arg("hero", hero)])
run.cells("wall")  run.points("foes")  run.why        // by name
let b = g.runner(seed)                                // a step of a step at a time, for k.spare
b.near(x, z)                                          // graphs with @SIZE: which chunks to make next
run.look("halls")                                     // the picture after this line
```
Because closures cannot be kept, a new step from a game needs the pause that proposal A has too (`own`).

## 3. The six demands
| | |
| --- | --- |
| One seed | each line has the seed `hash(run, name of the line)`. Good: a new line changes no other. Bad: renaming a line changes the world |
| In slices, no edge | `@SIZE` in front of a line; the engine works out the margin from what the line reads. This is the strong side of a graph: it **knows** what depends on what |
| Changes | the inputs are texts; what a player changed is a stream added at the end. Without stable names: "the third foe" is another one after a change to any line before |
| Proof | only as steps (`walk`, `play`) that the author must remember. In A it is there without asking |
| In words, what could not be had | weak: the engine knows "`filter` gave 0 points", not "there is no room for a second treasure" |
| Plain data | yes |

## 4. What changes, size, effort, risk
- `terrain`, `town`, `dungeon`, `foliage` get a table of steps each, besides the changes that joining needs anyway (A, section 8). In the end `terrain`'s own steps and `foliage`'s rules would move into the graph: a rebuild of what works.
- Size: a parser for expressions, types of streams, forty steps: **250 to 400 kB** estimated, 90 to 150 packed, and all steps are in even if a text uses five (unless the text is read when the game is built).
- Effort: types and the language 3, forty steps 6, margins and chunks 4, tools that show each step 2.5, tables for four packages 3, starters, documents, tests 3.5: **about 22 days**.

| Risk | |
| --- | --- |
| It becomes a second programming language beside Blood, with worse errors and no debugger. `where=slope(base,60)<0.12` is code | high |
| The agent writes 25 lines where A needs intent. The platformer above has no pieces, no pace by hand, and it is the longest road to something good | high |
| Forty steps are never enough | sure |
| Endless worlds come out of it nearly for free | (the gain) |

**What to take from it:** look at every step (`bones level steps`), names instead of numbers for seeds, and the margin worked out by the engine. **When it would be right:** if people were to wire it in an editor. Agents write Blood just as well.
