// Near and far tints: a thing is its brightness in the tint of its distance. No lines; edges are where two distances meet.
//@light
//@with strokes.wgsl
fn look_light(q: Ink) -> vec3f {
  let f = select(q.facing, 0.55 + 0.3 * q.facing, look_mark_small(q)); let lit = smoothstep(-0.10, 0.95, f) * q.shadow * mix(0.6, 1.0, q.cloud); let g = ink_grey(q.albedo); let keep = select(select(1.0, 0.8, q.living), 0.55, look_mark_body(q)); let c = mix(q.albedo, LOOK_NEAR * (0.55 + 3.2 * g), LOOK_TINT * keep);
  let nv = saturate(dot(q.n, q.v)); let back = pow(1.0 - nv, 3.0) * LOOK_RIM * saturate(0.5 - 0.8 * dot(q.v, bones.sun_dir.xyz)) * q.shadow; return c * (mix(q.cool * 1.7 + 0.03, q.warm * 2.1, lit) + look_mark_lamps(q) * 2.4 * vec3f(1.0, 0.8, 0.6)) + LOOK_FAR * q.day * back * select(0.6, 0.2, look_mark_small(q)) + q.glow;
}
fn look_sky(c: vec3f, d: vec3f) -> vec3f { let day = ink_day(); let g = ink_grey(c); let blue = saturate((c.b - c.r) / max(max(c.r, max(c.g, c.b)), 1e-4)); let s = mix(LOOK_FAR, LOOK_HIGH, smoothstep(0.02, 0.55, d.y)); let glow = pow(saturate(dot(d, bones.sun_dir.xyz)), 8.0) * 0.35; return mix(c, mix(s, mix(LOOK_FAR, vec3f(1.0, 0.92, 0.82), 0.6), (1.0 - smoothstep(0.15, 0.45, blue)) * 0.65) * (1.0 + glow), smoothstep(0.25, 0.6, day)); }
fn look_water(q: InkWater) -> vec3f { let w = smoothstep(0.45, 0.8, look_mark_wave(q)); let up = pow(1.0 - saturate(q.v.y), 3.0); return mix(LOOK_NEAR * 1.8 * (0.4 + 0.6 * q.day), mix(LOOK_FAR, LOOK_HIGH, 0.35) * q.day, saturate(0.15 + 0.75 * up + 0.22 * w)) + step(0.12, q.foam) * 0.25 * q.day; }
fn look_air(c: vec3f, w: vec3f, haze: vec4f) -> vec3f { let to = w - bones.eye.xyz; let far = length(to); let low = exp(-max(w.y - bones.eye.y + 2.0, 0.0) * 0.02); let k = 1.0 - exp(-max(far - 5.0, 0.0) * 0.69 / LOOK_DEPTH * (0.6 + 0.4 * low)); let day = ink_day(); return mix(c, mix(LOOK_NEAR * 0.5, mix(LOOK_FAR, LOOK_HIGH, 0.45 * (1.0 - low)), day), k * 0.94 * mix(0.5, 1.0, day)); }
