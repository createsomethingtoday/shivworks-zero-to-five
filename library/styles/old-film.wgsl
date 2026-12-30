// A strip of film that was shown a thousand times. Each picture is kept for its eighteenth of a second, so all that is new comes with the next one.
//@shot
fn look_speck(p: vec2f, seed: f32) -> f32 {
  // One place in each square of the picture has a chance of a speck, bent by noise so that none is a dot.
  let i = floor(p); let r = vec3f(ink_hash(i + seed), ink_hash(i + seed + 19.0), ink_hash(i + seed + 47.0)); if (r.z > 0.03 + 0.11 * LOOK_DUST) { return 0.0; }
  let d = p - i - 0.25 - 0.5 * r.xy; let size = 0.02 + 0.09 * fract(r.z * 97.0) * fract(r.z * 53.0); return 1.0 - smoothstep(size * 0.6, size, length(d) + (ink_noise(p * 14.0 + seed) - 0.5) * size * 1.6);
}
fn look_shot(q: Shot) -> vec3f {
  let n = floor(q.time * 18.0 + 0.5); let wide = vec2f(q.size.x / q.size.y, 1.0); let go = vec2f(shot_drift(q.time, 1.3, 3.0) * 1.6 + shot_drift(q.time, 6.0, 5.0) * 0.5, shot_drift(q.time, 1.7, 9.0) * 2.2 + shot_drift(q.time, 7.0, 11.0) * 0.9) * LOOK_WEAVE * 2.4 * q.scale / q.size;
  // The picture is taken a touch larger, so that its wandering never shows an edge.
  let uv = (q.uv - 0.5) * (1.0 - 0.012 * LOOK_WEAVE) + 0.5 + go; let e = 0.9 * q.scale / q.size; var c = 0.4 * shot_c(uv) + 0.15 * (shot_c(uv + vec2f(e.x, 0)) + shot_c(uv - vec2f(e.x, 0)) + shot_c(uv + vec2f(0, e.y)) + shot_c(uv - vec2f(0, e.y)));
  let g0 = dot(c, vec3f(0.22, 0.60, 0.18)); let g = mix(g0, smoothstep(0.02, 0.96, g0), 0.6 * LOOK_PALE); let toned = mix(vec3f(g), pow(vec3f(g), vec3f(0.80, 1.0, 1.32)) * vec3f(1.0, 0.965, 0.87), LOOK_BROWN); c = mix(c, toned, LOOK_PALE);
  let p = q.px / max(q.scale * 1.35, 1.0); let grain = ink_noise(p * 0.75 + fract(n * 0.618) * 700.0) + shot_dice(p, n) - 1.0; c += grain * 0.16 * LOOK_NOISE * (1.1 - 0.75 * abs(2.0 * g - 0.9));
  c *= 1.0 + LOOK_FLICKER * 0.20 * shot_drift(q.time, 5.0, 23.0);
  if (LOOK_SCRATCH > 0.0) { for (var i = 0; i < 3; i++) { let life = q.time * 0.6 + f32(i) * 0.37; let s = floor(life); if (ink_hash(vec2f(s, f32(i) + 61.0)) > 0.25 + 0.65 * LOOK_SCRATCH) { continue; } let x = ink_hash(vec2f(s, f32(i) + 71.0)) + 0.0025 * ink_noise(vec2f(q.uv.y * 3.0, n * 0.4)) + 0.0008 * (ink_hash(vec2f(n, f32(i))) - 0.5);
    let here = 1.0 - smoothstep(0.3, 1.3, abs(q.uv.x - x) * q.size.x / max(q.scale, 0.6)); let part = smoothstep(0.35, 0.55, ink_noise(vec2f(q.uv.y * 5.0 + s * 9.0, f32(i) * 7.0 + n * 0.15))); c = mix(c, vec3f(select(0.92, 0.08, i == 1)), here * part * 0.55 * LOOK_SCRATCH); } }
  if (LOOK_DUST > 0.0) { let m = q.uv * wide; c = mix(c, vec3f(0.05, 0.04, 0.03), look_speck(m * 7.0, n * 1.37) * 0.85); c = mix(c, vec3f(0.96, 0.94, 0.88), look_speck(m * 9.0 + 40.0, n * 2.11) * 0.8);
    // A hair, in every sixth picture or so: a bent line, thin and dark.
    if (ink_hash(vec2f(n, 131.0)) < 0.30 * LOOK_DUST) { let o = vec2f(ink_hash(vec2f(n, 137.0)), ink_hash(vec2f(n, 139.0))) * wide; let a = ink_hash(vec2f(n, 149.0)) * 6.283; let d = m - o; let r = vec2f(d.x * cos(a) + d.y * sin(a), d.y * cos(a) - d.x * sin(a)); let bow = 0.05 * sin(r.x * 26.0) + r.x * r.x * 3.0; c = mix(c, vec3f(0.06), (1.0 - smoothstep(0.0009, 0.0022, abs(r.y - bow))) * step(abs(r.x), 0.075) * 0.8); } }
  c *= 1.0 - LOOK_DIM * smoothstep(0.35, 1.1, q.r); let edge = abs(q.uv - 0.5) * 2.0 * wide - (wide - 0.10); let out = length(max(edge, vec2f(0))) - 0.085; return c * (1.0 - LOOK_GATE * smoothstep(-0.018, 0.012, out + 0.01 * ink_noise(q.uv * 24.0)));
}
