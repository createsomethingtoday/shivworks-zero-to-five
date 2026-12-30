// The light is reckoned as if for each corner: soft, plain, without shine; then everything fades into fog, for further away there was no time to draw.
//@light
fn look_mist() -> vec3f { return LOOK_MIST * ink_day(); }
@diagnostic(off, derivative_uniformity) fn look_light(q: Ink) -> vec3f {
  let side = normalize(cross(dpdy(q.w), dpdx(q.w))); let n = normalize(mix(q.n, side * sign(dot(side, q.v) + 1e-6), select(LOOK_FLATS, 0.0, q.what == BONES_GRASS || q.what == BONES_LEAF || q.what == BONES_FACE)));
  let up = 0.5 + 0.5 * n.y; let sun = saturate(dot(n, bones.sun_dir.xyz)) * smoothstep(0.3, 0.7, q.shadow); let l = q.cool * mix(0.55, 1.0, up) * (0.45 + 1.1 * LOOK_GLOOM) + q.warm * sun * 0.85; return q.albedo * (l + q.lamps) + q.glow;
}
fn look_sky(c: vec3f, d: vec3f) -> vec3f { return mix(look_mist(), c, smoothstep(0.10, 0.55, d.y)); }
fn look_water(q: InkWater) -> vec3f { let p = (floor(q.w.xz * 12.0) + 0.5) / 12.0; let t = floor(q.time * 6.0) / 6.0; let w = ink_noise(p * 3.1 + vec2f(t * 0.35, 0.0)) * ink_noise(p * 4.3 - vec2f(0.0, t * 0.3)); let lit = mix(q.cool, q.warm, q.shadow); let c = mix(q.color * lit * 1.4, q.under, 0.45 * exp(-q.deep * 1.5)); return c * (0.9 + 0.5 * w) + lit * 0.045 * smoothstep(0.26, 0.50, w); }
fn look_air(c: vec3f, w: vec3f, haze: vec4f) -> vec3f { let far = distance(w, bones.eye.xyz); return mix(c, look_mist(), smoothstep(LOOK_SHORT * 0.30, LOOK_SHORT, far) * select(1.0, 0.0, bones_what == BONES_SKY)); }
//@shot
fn look_shot(q: Shot) -> vec3f {
  let b = max(round(q.size.y / LOOK_ROWS), 1.0); let k = floor(q.px / b); let m = (k + 0.5) * b; let o = b * 0.25; let c = (shot_c((m + vec2f(o, o)) / q.size) + shot_c((m + vec2f(-o, o)) / q.size) + shot_c((m + vec2f(o, -o)) / q.size) + shot_c((m - o) / q.size)) * 0.25; let n = LOOK_LEVELS - 1.0; return floor(c * n + mix(0.5, shot_bayer(k), LOOK_DITHER)) / n;
}
