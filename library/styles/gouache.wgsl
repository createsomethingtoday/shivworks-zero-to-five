//@light
//@with hand.wgsl
/// Dabs of a dry flat brush: 0 or 1 with ragged ends.
fn hand_dab(q: vec2f, much: f32) -> f32 { let n = ink_noise(q) * 0.75 + ink_noise(q * vec2f(2.4, 3.1) + 9.0) * 0.25; return smoothstep(1.0 - much, 1.03 - much, n); }
fn look_light(q: Ink) -> vec3f {
  let at = hand_on(q); let sh = hand_sheet(at.p, at.n); let g = hand_grow(0.16, 13.0, at.foot); let uv = sh.uv / g.x * vec2f(3.0, 7.5); let key = hand_key(q); let own = max(hand_own(q), vec3f(0.005));
  let k = key.x + (hand_fbm(at.p / g.x * 3.0) - 0.5) * 0.16; let mid = smoothstep(0.18, mix(0.36, 0.205, key.y), k); let high = smoothstep(0.66, 0.69, k); let pale = min(own * 1.25 + vec3f(0.035, 0.028, 0.010), vec3f(1.0)); let deep = mix(own * vec3f(1.0, 0.72, 0.68), own * vec3f(0.66, 0.70, 1.05) + vec3f(0.004, 0.005, 0.012), hand_kept(q)); var c = mix(mix(deep, own, 0.4), own, mid); c = mix(c, pale, high * 0.6);
  let keep = (1.0 - 0.6 * g.y) * LOOK_DRY; c = mix(c, pale, saturate(hand_dab(uv, 0.30) * mid * 0.55 * keep)); c = mix(c, deep, saturate(hand_dab(uv * 1.2 + 50.0, 0.25) * 0.40 * keep)); c = mix(c, own * 1.1 + vec3f(0.10, 0.085, 0.045), saturate(hand_dab(uv * 1.6 + 90.0, 0.17) * high * 0.7 * LOOK_DRY));
  let grain = 1.0 + (ink_noise3(at.p * 60.0) - 0.5) * 0.16 * LOOK_GRAIN * saturate(1.5 - at.foot * 90.0); let lamp = ink_grey(q.lamps); let f = log2(max(lamp, 1e-4)) / 0.8 + (ink_noise3(at.p * 1.3) - 0.5) * 0.4; let step_ = exp2((floor(f) + smoothstep(0.42, 0.58, fract(f)) - f) * 0.8); return q.glow + c * hand_sum(mix(hand_cool(q), q.warm, mid), q.lamps * step_) * grain;
}
fn look_sky(c0: vec3f, d: vec3f) -> vec3f { let c = hand_soft(c0); let l = max(ink_grey(c), 0.004); let n = hand_fbm(d * vec3f(3.0, 8.0, 3.0) + 8.0) - 0.5; let dry = smoothstep(0.62, 0.66, ink_noise3(d * vec3f(26.0, 80.0, 26.0))); let f = pow(l, 0.4545) * 10.0 + n * 1.6; let s = pow((floor(f) + 0.5) / 10.0, 2.2); return mix(vec3f(s), c * s / l, 1.15) * (1.0 + dry * 0.05 * LOOK_DRY); }
fn look_water(q: InkWater) -> vec3f {
  let r = reflect(-q.v, normalize(q.n + vec3f(0.0, 1.0, 0.0))); let sky = hand_mirror(r, 2.5); let lit = hand_lit(q); let flat_ = pow(1.0 - saturate(q.v.y), 3.0); let m = hand_fbm(vec3f(q.w.xz * vec2f(0.45, 1.5) + q.time * vec2f(0.10, 0.16), q.time * 0.12)); let body = mix(sqrt(max(q.color, vec3f(0.002))) * vec3f(0.55, 0.75, 1.0) * lit, q.under, exp(-q.deep * 1.2) * 0.7);
  var c = mix(body, sky, 0.12 + 0.50 * flat_); c = mix(c, body * 0.75, smoothstep(0.42, 0.43, 1.0 - m) * 0.5 * smoothstep(0.57, 0.56, 1.0 - m) + smoothstep(0.57, 0.58, 1.0 - m)); c = mix(c, mix(body * 1.5, sky, 0.35 + 0.4 * flat_), smoothstep(0.585, 0.595, m)); return mix(c, vec3f(0.93) * lit, step(0.12, q.foam));
}
//@page
fn look_page(q: Page) -> vec3f {
  let k = look.size.y / 720.0; let p = q.px / k; let w = vec2f(ink_noise(p * 0.05), ink_noise(p.yx * 0.05 + 40.0)) - 0.5; let f = vec2f(ink_noise(p * 0.35), ink_noise(p.yx * 0.35 + 8.0)) - 0.5; let c = page_c(q.uv + (w * 3.0 + f * 1.6) * k * look.size.zw * LOOK_WANDER);
  let h = ink_noise(p * 0.5) * 0.5 + ink_noise(p * 0.23) * 0.5; let g = ink_noise((p + 1.1) * 0.5) * 0.5 + ink_noise((p + 1.1) * 0.23) * 0.5; return max(c * (1.0 + (h - g) * 0.36 * LOOK_SHEET), vec3f(0.0));
}
