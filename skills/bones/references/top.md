# Top view · Watch patrol

Collect five lights with WASD. Jump with F or go around the red patrol. Time runs nine times faster on contact.

```sh
node skills/bones/game.mjs top watch_patrol
tools/bones check watch_patrol
tools/bones test watch_patrol
tools/bones screenshot watch_patrol --play "hold D 0.5s"
tools/bones playtest watch_patrol --web
```

The first command makes the whole game. Or take `tools/bones new watch_patrol --kind top --empty` and apply these ten changes in order. In `games/watch_patrol/watch_patrol.blood`, → replaces text and ↓ adds the next line. Scene means `assets/world.scene`. A written `\n` starts another line.

`move_world()` turns input to match the view. Keep `mouse_look: false`. Use X and Z for the map, Y for height. Adding `wide` removes perspective.

- **Hero** `anim.HumanDesc {}` → `anim.HumanDesc { head: 1.35, hair: math.Vec3.new(1.0, 0.35, 0.08), shirt: math.Vec3.new(0.02, 0.55, 0.96) }`
- **Place** Scene `color=#c9835a` → `color=#73849a`
- **Light** Scene `sky look=fair` → `sky look=spring`. One word gives hour and weather. Try `moonlit` or `rain`.
- **Camera** `top distance 14.5 pitch -54 fov 40 lead 0.25` → `top distance 15 pitch -58 wide 13`
- **Goal** Scene `entity point_1 of=point at=0,0,0` → `entity point_1 of=point at=2,0,0`. Keep a path around each obstacle.
- **Foes** Scene `end of scene` ↓ `entity guard at=-3,0,3 tags=foe,ghost\n  mesh sphere size=1,1,1 color=#ef3028 glow=2\n  script lift to=6,0,0 period=5`.
  In Blood `g.level.step(mut g.k, feet)` ↓ `for p in g.level.tagged("foe") { if feet.distance(p) < 0.95 { g.round.left = (g.round.left - 8.0 * kit.TICK).max(0.0) } }`.
- **Words** `Gather all points before the time is up` → `Avoid the patrol and take five lights`. `"${g.round.points} / ${g.round.need}"` → `"Lights  ${g.round.points} / ${g.round.need}"`
- **End** `g.k.over("You found them all", if g.round.left > 45.0 { 3 } else { 2 }, rows)` → `g.k.ended("Out of sight", "All lights collected", true, rows)`
- **Sound** `k.sound("point", "coin")` → `k.sound("point", "high bell")`. The pickup already plays it.
- **Keys** `app.KEY_SPACE` → `app.KEY_F` for jump. Bind before `k.ready()`.

Use `tools/bones api kit.Level.tagged` for moving traps, `tools/bones guide scenes` for more scenery. Change the radius in the foe rule to adjust difficulty.
