// Few rows, sent through a long thin cable to a recorder that keeps weeks of them.
//@shot
fn look_shot(q: Shot) -> vec3f {
  let cell = q.size.y / LOOK_ROWS; let p = floor(q.px / cell); var at = (p + 0.5) * cell / q.size; let odd = p.y - 2.0 * floor(p.y * 0.5); at.x += LOOK_COMB * (odd - 0.5) * 1.6 * cell / q.size.x; at = mix(at, vec2f(q.uv.x, at.y), 0.45);
  var c = (shot_c(at) * 2.0 + shot_c(at + vec2f(cell, 0) / q.size) + shot_c(at - vec2f(cell, 0) / q.size)) * 0.25; let l0 = shot_grey(c); let sq = 8.0 * cell; let b = floor(q.px / sq); let mean = shot_c((b + 0.5) * sq / q.size);
  c = mix(c, mean, LOOK_BLOCKS * 0.5 * (1.0 - smoothstep(0.03, 0.12, abs(shot_grey(mean) - l0)))); c += (shot_dice(b, floor(q.time * 2.0)) - 0.5) * 0.04 * LOOK_BLOCKS;
  let l = shot_grey(c); c = mix(c, vec3f(l) * vec3f(0.96, 1.01, 1.0), LOOK_PALE); c += (shot_dice(p, q.time * 30.0) - 0.5) * 0.15 * LOOK_NOISE * (1.2 - l); c *= 1.0 - LOOK_DIM * smoothstep(0.4, 1.05, q.r);
  c = mix(c, 0.09 + c * 0.78, LOOK_FLAT); return c * (1.0 - 0.10 * LOOK_COMB * odd);
}
