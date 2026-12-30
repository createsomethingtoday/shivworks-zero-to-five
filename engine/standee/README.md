# standee

Figures of pixel art that stand in a 3D scene: turned to the eye about their feet, with hard points, lit point by point, with a shadow, and seen from the side they show. All of them together are one draw call for the picture and one for each view of the shadows, so hundreds are cheap.

In a game with `kit` nothing has to be set up:

```blood
let guard = k.doll(sprite.Doll { coat: sprite.ramp(0xa03840, 5), tool: sprite.ramp(0xb0b8c8, 4) }, 8)     // once: all movements, from eight sides
k.stand(guard, guard.pose("walk", k.app.time.to_f32()), standee.Standee { at, turn })                     // every frame, before `show`
```

In the text of a scene, without code:

```
entity guard at=4,0,2 yaw=90
  standee coat=#a03840 hat=#708090 tool=#b0b8c8 clip=walk
```

- **What stands there**: `k.doll(doll, sides)` paints a [`sprite.Doll`](../sprite/README.md#dolls); `k.standee(clip, pictures, fps, sides)` takes pictures of your own, drawn with `sprite.Art` or read from a file. `sides` is 8 or 4 for a figure one walks round, 1 for a profile that looks to the right and is mirrored, 0 for something that never turns round, such as a bush.
- **Which pose**: `kin.pose(clip, seconds)` for those that only repeat a clip. A hero has a `sprite.Actor`: `actor.tick(kin.look, dt)`, then `actor.pose(kin.look)`.
- **`Standee`**: `at` is the middle of the feet, `turn` in radians with 0 along -z as everywhere, `high` in metres, `glow` 0 lit by the scene (0.1 to 0.2 keeps faces readable against the light) and 1 its own colours in the dark too, `flash` for hits, `tint`.
- **One size of points**: give every figure of a scene the same number of metres a point, `high` = `tall` times that number, or their points do not match. `tools/bones sprite check SHOT.png --with screen` finds the ones that do not.
- **Light**: each point is lit in its middle, so shadows have the edges of the points too. A figure looks a little round, from its outline alone. Its shadow is that of the picture turned to the light, so it never shrinks to a line.
- **Without `kit`**: `standee.Standees.new(frame)`, then `put` for each, `upload` before the shadows, `cast` in each shadow view, `draw` in the opaque pass. `Standees.with` takes shading of your own, as `gfx.Batch.extend` does.

## Limits

- Pages of 1024 x 1024 points, each 9 MB on the card with its smaller levels and its second page for the light, and 8 MB beside it. A doll of 32 points with all movements from 8 sides takes about a third of one.
- They turn about the upright axis only: seen steeply from above they look flat.
- A figure is a picture: walls cut it off where they stand before it, and two of them do not reach into each other.
