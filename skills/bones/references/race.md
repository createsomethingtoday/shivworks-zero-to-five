# Race · Last lap

Drive through five gold lights around the circuit. Beat the clock and miss the red crossing guard. W accelerates, S brakes, A and D steer. Time runs nine times faster on contact.

```sh
node skills/bones/game.mjs race last_lap
tools/bones check last_lap
tools/bones test last_lap
tools/bones screenshot last_lap --play "hold W 1s"
tools/bones playtest last_lap --web
```

The first command makes the whole game. Or take `tools/bones new last_lap --kind race --empty` and apply these ten changes in order. In `games/last_lap/last_lap.blood`, → replaces text and ↓ adds the next line. Scene means `assets/world.scene`. A written `\n` starts another line.

In `step`, throttle and brake run from 0 to 1, steer from -1 to 1. The four road boxes belong to one entity. Keep the wheels on its top at Y = 0.06.

- **Hero** `vehicle.rally_car()` → `vehicle.sports_car()`
- **Place** Scene `color=#c9835a` → `color=#38778d`
- **Light** Scene `sky look=fair` → `sky look=golden_hour`. One word gives hour and weather. Try `moonlit` or `rain`.
- **Camera** `chase distance 6.2 height 1.5` → `chase distance 7.5 height 2.2`
- **Goal** Scene `entity point_1 of=point at=-40,0,-20` → `entity point_1 of=point at=-40,0,-10`. Take them in any order. For an ordered route check the Z of the first gate with `point.2.z` in the pickup loop.
- **Foes** Scene `end of scene` ↓ `entity guard at=-44,0,-25 tags=foe,ghost\n  mesh sphere size=1,1,1 color=#ef3028 glow=2\n  script lift to=8,0,0 period=5`.
  In Blood `g.level.step(mut g.k, at)` ↓ `for p in g.level.tagged("foe") { if at.distance(p) < 2.5 { g.round.left = (g.round.left - 8.0 * kit.TICK).max(0.0) } }`.
- **Words** `Gather all points before the time is up` → `Drive through gold and dodge red`. `"${g.round.points} / ${g.round.need}"` → `"Lights  ${g.round.points} / ${g.round.need}"`
- **End** `g.k.over("You found them all", if g.round.left > 30.0 { 3 } else { 2 }, rows)` → `g.k.ended("Lap complete", "All lights collected", true, rows)`
- **Sound** `k.sound("point", "coin")` → `k.sound("point", "short bright bell")`. The pickup already plays it.
- **Keys** `app.KEY_SPACE` → `app.KEY_F` for the handbrake. R restarts.

Use `tools/bones api kit.Level.tagged` for moving traps, `tools/bones guide scenes` for more scenery. Change the radius in the foe rule to adjust difficulty.
