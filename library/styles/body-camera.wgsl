// A chip the size of a nail behind a drop of plastic, saved as a small film.
//@shot
fn look_shot(q: Shot) -> vec3f {
  let far = q.r * q.r; let d = (q.uv - 0.5) * LOOK_FRINGE * 0.012 * far; let e = LOOK_FRINGE * 1.6 * q.scale * smoothstep(0.35, 1.0, q.r) / q.size; var c = vec3f(0);
  for (var i = 0; i < 5; i++) { let o = vec2f(cos(f32(i) * 1.257), sin(f32(i) * 1.257)) * e; c += vec3f(shot_c(q.uv + d + o).r, shot_c(q.uv + o).g, shot_c(q.uv - d + o).b) * 0.2; }
  let l = shot_grey(c); c = mix(c, vec3f(l), LOOK_PALE); c = mix(c, vec3f(1.0, 0.99, 0.95), smoothstep(mix(1.0, 0.60, LOOK_BURN), mix(1.02, 0.96, LOOK_BURN), l) * LOOK_BURN);
  // Squares show where little happens: dark, even places; each keeps its fault for a while.
  let sq = 8.0 * max(round(q.scale * 1.5), 1.0); let b = floor(q.px / sq); let slow = floor(q.time * 6.0); let quiet = 1.0 - smoothstep(0.25, 0.75, l);
  let mean = shot_c((b + 0.5) * sq / q.size); c = mix(c, mean, LOOK_BLOCKS * 0.30 * quiet * (1.0 - smoothstep(0.02, 0.10, abs(shot_grey(mean) - l)))); c += (shot_dice(b, slow) - 0.5) * 0.035 * LOOK_BLOCKS * (0.4 + quiet);
  let g = shot_dice(q.px / max(q.scale * 1.5, 1.0), q.time * 60.0) + shot_dice(q.px / max(q.scale * 1.5, 1.0) + 51.0, q.time * 60.0) - 1.0; c += g * 0.085 * LOOK_NOISE * (1.25 - l);
  return c * (1.0 - LOOK_DIM * smoothstep(0.45, 1.05, q.r));
}
