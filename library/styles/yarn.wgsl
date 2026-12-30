//@light
//@with hand.wgsl
/// One knitted stitch, x across and y along: its height 0..1.
fn hand_stitch(uv: vec2f) -> f32 { let x = fract(uv.x) - 0.5; let y = fract(uv.y + abs(x) * 1.15) - 0.5; let a = (abs(x) - 0.25) / 0.25; let b = y / 0.56; return sqrt(max(1.0 - a * a * 0.92 - b * b * 0.75, 0.0)); }
fn look_light(q: Ink) -> vec3f {
  let at = hand_on(q); let g = hand_grow(LOOK_STITCH, 9.0, at.foot); let sh = hand_sheet(at.p, at.n); let size = LOOK_STITCH * g.x; let uv = sh.uv / size * vec2f(1.0, 1.25); let foot = at.foot / size; let k = clamp(1.8 - foot * 7.0, 0.0, 1.0) * hand_kept(q); let kept = hand_kept(q);
  let h = hand_stitch(uv); let e = vec2f(0.05, 0.0); let d = vec2f(hand_stitch(uv + e.xy) - hand_stitch(uv - e.xy), hand_stitch(uv + e.yx) - hand_stitch(uv - e.yx)) * 5.0; let x = fract(uv.x) - 0.5; let ply = 0.5 + 0.5 * sin((abs(x) * 2.2 + uv.y * 1.15) * 25.0 + sign(x) * 1.5); let row = ink_hash(floor(uv) + 4.0);
  // Where two pieces meet they are sewn together: a dark line with a pale thread over and under it.
  let seam = (1.0 - smoothstep(0.5, 1.0, sh.fold * foot / 0.28)) * LOOK_SEAMS * kept; let whip = smoothstep(0.35, 0.65, fract((at.p.x + at.p.y + at.p.z) / size * 0.9)); let fluff = ink_noise3(at.p / size * 5.0);
  let w = at.turn * (sh.x * d.x + sh.y * d.y) * 0.24 * k * (1.0 - seam); let n = normalize(q.n - (w - q.n * dot(w, q.n))); let knit = mix(0.72, (0.34 + 0.80 * h) * (0.80 + 0.28 * ply), k); let sewn = mix(0.45, 1.05, whip);
  let self_ = hand_own(q); let own = mix(self_, vec3f(ink_grey(self_)) * vec3f(1.1, 1.0, 0.88), 0.08) * mix(1.0, 0.84 + 0.26 * row, kept) * mix(knit, sewn * mix(1.0, 0.85, k), seam * k) * mix(1.0, 0.88 + 0.24 * fluff, max(kept, 0.4)) * 1.45; let s = hand_sun(q, n, 0.15); let up = 0.65 + 0.35 * n.y;
  // Down on the wool catches light at a flat angle.
  let edge = pow(1.0 - saturate(dot(q.n, q.v)), 3.0); return q.glow + own * hand_sum(hand_cool(q) * up + (q.warm - q.cool * 0.45) * smoothstep(0.0, 0.8, s), q.lamps) + (self_ * 0.7 + 0.05) * (mix(q.cool, q.warm, q.shadow) + q.lamps) * edge * (0.5 + fluff) * 0.55 * LOOK_FUZZ;
}
/// A piece of felt in the colour `c`, patches of it over one another, each sewn on: `p` in stitches.
fn hand_patches(c: vec3f, p: vec3f, l: f32, n: f32) -> vec3f { let felt = ink_noise3(p * 2.4) * 0.5 + ink_noise3(p * vec3f(5.0, 1.4, 3.0)) * 0.5; let f = l * 6.0 + n; let e = fract(f); let s = pow((floor(f) + 0.5) / 6.0, 2.2); let hem = smoothstep(0.10, 0.04, abs(e - 0.12)) * step(0.45, fract((p.x + p.y * 0.8 + p.z) * 0.45)) * LOOK_SEAMS; return c * s / max(pow(l, 2.2), 1e-3) * (0.84 + 0.26 * felt) * (1.0 - hem * 0.35); }
fn look_sky(c0: vec3f, d: vec3f) -> vec3f { let c = hand_soft(c0); let l = pow(max(ink_grey(c), 0.003), 0.4545); return hand_patches(c, d * 90.0, l, (hand_fbm(d * 3.2) - 0.5) * 1.2); }
fn look_water(q: InkWater) -> vec3f {
  // Rows of thick wool, pushed together like waves.
  let r = reflect(-q.v, vec3f(0.0, 1.0, 0.0)); let sky = hand_mirror(r, 4.0); let wide = exp2(floor(log2(max(q.foot * 18.0, 0.10)))); let y = q.w.z / wide + (ink_noise(q.w.xz * 0.45) + 0.4 * sin(q.time * 0.6 + q.w.x * 0.5)) * 2.4; let e = fract(y) * 2.0 - 1.0; let h = sqrt(max(1.0 - e * e, 0.0)); let ply = 0.5 + 0.5 * sin((q.w.x / wide * 0.9 + e * 0.35) * 12.0); let one = ink_hash(vec2f(floor(y), 5.0)); let lit = hand_lit(q);
  let c = mix(sqrt(max(q.color, vec3f(0.002))) * vec3f(0.6, 0.8, 1.05), sky, 0.22 + 0.25 * step(0.6, one)) * (0.75 + 0.45 * one); return mix(c, vec3f(0.92, 0.90, 0.86), step(0.12, q.foam)) * lit * (0.30 + 0.80 * h) * (0.78 + 0.30 * ply);
}
//@page
fn look_page(q: Page) -> vec3f {
  // Fibres: past the rim of a nearer thing its colour goes on in single hairs.
  let k = look.size.y / 720.0; let p = q.px / k; let m0 = page_near(q.uv); var o = q.c; var hair = vec3f(0.0); var much = 0.0; if (LOOK_FUZZ <= 0.0) { return o; }
  for (var i = 0; i < 10; i++) { let a = f32(i) * 0.6283 + ink_noise(p * 0.09) * 5.0; let r = (2.0 + 6.0 * fract(f32(i) * 0.618)) * LOOK_FUZZ; let e = vec2f(cos(a), sin(a)); let at = q.uv + e * r * k * look.size.zw; let m = page_near(at); if (m > m0 * 1.05 && m > 0.0025) { let t = ink_noise(vec2f(dot(p, vec2f(-e.y, e.x)) * 1.1 + ink_noise(p * 0.2) * 3.0, dot(p, e) * 0.12) + f32(i) * 17.0); let w = smoothstep(0.60, 0.74, t) * (1.0 - r / (9.0 * max(LOOK_FUZZ, 0.01))) * saturate(30.0 * m); if (w > much) { much = w; hair = page_c(at + e * 1.5 * k * look.size.zw); } } }
  return mix(o, hair * 1.12 + 0.01, much * 0.75);
}
