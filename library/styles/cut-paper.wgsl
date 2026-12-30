//@light
//@with hand.wgsl
fn hand_felt(p: vec3f) -> f32 { return ink_noise3(p * 70.0) * 0.5 + ink_noise3(p * vec3f(190.0, 60.0, 110.0)) * 0.3 + ink_noise3(p * 17.0) * 0.2; }
/// Dyed sheets: few colours, each flat.
fn hand_dyed(c: vec3f) -> vec3f { let l = max(ink_grey(c), 0.004); let f = log2(l) * 1.3; return clamp(mix(mix(vec3f(l), c, 1.18) * exp2((floor(f) + 0.5 - f) / 1.3 * LOOK_DYES), vec3f(0.80, 0.77, 0.70), 0.06), vec3f(0.004), vec3f(0.95)); }
fn look_light(q: Ink) -> vec3f {
  let at = hand_on(q); if (hand_ground(q, at)) { bones_line *= smoothstep(25.0, 60.0, distance(q.w, bones.eye.xyz)); } let g = hand_grow(0.014, 2.2, at.foot); let p = at.p / g.x; let near_ = saturate(1.3 - g.x / 14.0) * LOOK_GRAIN * mix(0.5, 1.0, hand_kept(q)); let h = hand_felt(p); let fibre = smoothstep(0.80, 0.87, ink_noise3(p * vec3f(26.0, 190.0, 40.0))) * near_; let n = hand_bump(q, h * 0.012 * g.x); let rub = dot(n - q.n, normalize(bones.sun_dir.xyz * bones.sun_dir.w + vec3f(0.0, 0.6, 0.0))) * near_;
  // A sheet is in the light, turned from it, or in the shadow of the one above.
  let key = hand_key(q); let lit = ink_cut(key.x, 0.13, 0.03) * 0.70 + ink_cut(key.x, 0.54, 0.02) * 0.30; let own = hand_dyed(hand_own(q)); let lamp = ink_grey(q.lamps); let f = lamp * 5.0; let lamps = q.lamps * (floor(f) + smoothstep(0.4, 0.6, fract(f))) / max(f, 1e-4);
  return q.glow + own * hand_sum(mix(hand_cool(q), q.warm, lit), lamps) * max(1.0 + rub * 0.9 + (h - 0.5) * 0.22 * near_, 0.2) + fibre * 0.05 * (q.warm * lit + q.lamps);
}
fn look_sky(c0: vec3f, d: vec3f) -> vec3f {
  let c = hand_soft(c0);
  // Sheets behind one another; each has a pale cut edge and throws a shadow on the next.
  let p = d * 160.0; let h = ink_noise3(p) * 0.6 + ink_noise3(p * vec3f(3.0, 1.0, 2.0)) * 0.4; let l = max(ink_grey(c), 0.003); let f = pow(l, 0.4545) * 6.0 + (hand_fbm(d * 4.8) - 0.5) * 1.2; let e = fract(f); let s = pow((floor(f) + 0.6) / 6.0, 2.2); let soft = hand_fwidth_of(f);
  let below = smoothstep(0.16, 0.0, e) * smoothstep(0.35, 0.05, soft); let lip = smoothstep(0.93 - soft, 0.95, e) * smoothstep(0.35, 0.05, soft); return (mix(vec3f(l), c, 1.15) * s / l * (1.0 + (h - 0.5) * 0.16 * LOOK_GRAIN)) * (1.0 - below * 0.22) + lip * 0.14 * s;
}
@diagnostic(off, derivative_uniformity) fn hand_fwidth_of(x: f32) -> f32 { return fwidth(x); }
fn look_water(q: InkWater) -> vec3f {
  // Strips of dyed paper, one behind another, each with a wavy upper edge.
  let r = reflect(-q.v, vec3f(0.0, 1.0, 0.0)); let sky = hand_mirror(r, 4.0); let wide = exp2(floor(log2(max(q.foot * 90.0, 1.0)))); let y = q.w.z / wide + sin(q.w.x / wide * 1.3 + floor(q.w.z / wide) * 1.7 + q.time * 0.4) * 0.22; let e = fract(y); let one = ink_hash(vec2f(floor(y), 3.0)); let lit = hand_lit(q);
  let h = ink_noise(q.w.xz * 60.0); let k = min(q.foot / wide * 1.5, 0.3); var c = mix(hand_dyed(sqrt(max(q.color, vec3f(0.002))) * vec3f(0.6, 0.8, 1.0)) * lit, sky, 0.10 + 0.30 * one) * (0.82 + 0.36 * one) * (1.0 + (h - 0.5) * 0.12 * LOOK_GRAIN); c *= 1.0 - 0.35 * smoothstep(0.30, 0.0, e); c = mix(c, c + 0.16 * lit, smoothstep(0.94 - k, 0.94, e)); return mix(c, vec3f(0.92, 0.90, 0.85) * lit, step(0.12, q.foam));
}
//@page
fn look_page(q: Page) -> vec3f {
  let k = look.size.y / 720.0; let px = k * look.size.zw; let m0 = page_near(q.uv); var c = q.c;
  // Sheets lie in layers: the nearer one is a little above and throws a soft shadow down to the right; where it was cut it shows its white core.
  var cut_ = 0.0; var both = 0.0; for (var i = 0; i < 6; i++) { let a = f32(i) * 0.5236; let v = vec2f(cos(a), sin(a)) * LOOK_CORE * px; let a1 = smoothstep(0.03, 0.07, 1.0 - page_near(q.uv + v) / m0); let b1 = smoothstep(0.03, 0.07, 1.0 - page_near(q.uv - v) / m0); cut_ += a1 + b1; both += a1 * b1; }
  let edge = smoothstep(0.10, 0.36, cut_ / 12.0) * (1.0 - smoothstep(0.10, 0.30, both / 6.0)) * step(q.far, 9e4) * step(0.02, page_lined(q.uv)) * step(0.01, LOOK_CORE);
  var dark = 0.0; for (var i = 0; i < 9; i++) { let r = 1.0 + f32(i) * 1.1; let a = f32(i) * 2.4; let n = page_near(q.uv - (vec2f(0.75, 1.0) * r + vec2f(cos(a), sin(a)) * r * 0.35) * px * LOOK_LIFT); dark += step(m0 * 1.03, n) * (1.2 - f32(i) * 0.06); }
  c *= 1.0 - saturate(dark / 6.0) * LOOK_DROP; let l = pow(max(ink_grey(c), 0.0), 0.4545); return mix(c, LOOK_PAPER * pow(clamp(l * 0.55 + 0.42, 0.0, 1.0), 2.2) * smoothstep(0.0, 0.20, l), edge * 0.9);
}
