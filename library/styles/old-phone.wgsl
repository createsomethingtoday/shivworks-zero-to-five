// A slow chip with few steps of light: what is bright is white, lamps spill over their whole column, and the dark is mush.
//@shot
fn look_shot(q: Shot) -> vec3f {
  let cell = q.size.y / LOOK_ROWS; let at = (floor(q.px / cell) + 0.5) * cell / q.size; let place = mix(q.uv, at, 0.35 + 0.35 * LOOK_MUSH); let e = LOOK_MUSH * cell / q.size;
  var c = shot_c(place) * 0.4 + (shot_c(place + vec2f(e.x, 0)) + shot_c(place - vec2f(e.x, 0)) + shot_c(place + vec2f(0, e.y)) + shot_c(place - vec2f(0, e.y))) * 0.15; let l0 = shot_grey(c);
  if (LOOK_STREAK > 0.0) { var s = vec3f(0); for (var i = 0; i < 18; i++) { let y = (f32(i) + 0.5) / 18.0; let p = shot_c(vec2f(place.x, y)); s += p * smoothstep(0.94, 1.0, shot_grey(p)); } c += LOOK_STREAK * min(s * 0.055, vec3f(0.30)) * vec3f(1.0, 0.86, 1.0); }
  // Eight by eight squares of its own points, plain where it is dark.
  let sq = 8.0 * cell; let b = floor(q.px / sq); let mean = shot_c((b + 0.5) * sq / q.size); let dark = 1.0 - smoothstep(0.12, 0.5, l0); c = mix(c, mean, LOOK_MUSH * 0.45 * dark * (1.0 - smoothstep(0.03, 0.12, abs(shot_grey(mean) - l0)))); c = mix(c, floor(c * 26.0 + 0.5) / 26.0, LOOK_MUSH * 0.6);
  let p = q.px / cell; let t = q.time * 15.0; let n = vec3f(shot_dice(p, floor(t)), shot_dice(p * 0.5 + 31.0, floor(t)), shot_dice(p * 0.5 + 67.0, floor(t))) - 0.5; c += LOOK_NOISE * (vec3f(n.x) * 0.10 + vec3f(n.y, 0.0, n.z) * 0.10) * (0.35 + dark);
  c = mix(c, c * vec3f(0.90, 1.03, 1.06) + vec3f(0.0, 0.012, 0.016), LOOK_CAST); let l = shot_grey(c); c = mix(c, vec3f(1), LOOK_BURN * smoothstep(0.66, 0.90, l)); return mix(c, saturate((c - 0.5) * 1.18 + 0.5), LOOK_BURN);
}
