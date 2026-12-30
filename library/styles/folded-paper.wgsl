// Folded paper: every face has one tone, light comes through thin leaves, the cut edge is bright, and the fibres lie on the things.
//@light
//@with strokes.wgsl
@diagnostic(off, derivative_uniformity) fn look_light(q: Ink) -> vec3f {
  let e = cross(dpdy(q.w), dpdx(q.w)); var flat_n = e * inverseSqrt(max(dot(e, e), 1e-24)); flat_n *= select(-1.0, 1.0, dot(flat_n, q.v) > 0.0); let soft = look_mark_body(q) || q.what == BONES_HAIR; let n = normalize(mix(q.n, flat_n, LOOK_FOLD * select(1.0, 0.3, soft) * step(0.5, 1.0 - f32(look_mark_small(q)))));
  let p = q.at * q.unit; let near = saturate(1.6 - q.foot / 0.004); let fibre = (ink_noise3(p * vec3f(160.0, 24.0, 90.0)) - 0.5) * 0.22 * near + (ink_noise3(p * 7.0) - 0.5) * 0.08; var c0 = look_mark_own(q); if (look_mark_small(q) || q.what == BONES_GROUND) { let b = max(look_mark_grey(c0), 0.02); c0 = saturate(c0 * (floor(b * 7.0) + 0.6) / 7.0 / b); } let g = look_mark_grey(c0); var c = ink_linear(saturate(mix(vec3f(g), c0, 1.18) * 0.78 + 0.20) * (1.0 + fibre * LOOK_FIBRE));
  let f = dot(n, bones.sun_dir.xyz); let lit = smoothstep(-0.15, 1.0, select(f, 0.6 + 0.3 * f, look_mark_small(q))) * smoothstep(0.3, 0.7, q.shadow) * mix(0.7, 1.0, q.cloud); let up = 0.88 + 0.12 * n.y; let cool = select(q.cool, vec3f(ink_grey(q.cool)) * vec3f(1.25, 0.94, 0.82), look_mark_body(q)); return c * (mix(cool * up, q.warm * 1.08, (floor(lit * 4.0) + smoothstep(0.35, 0.65, fract(lit * 4.0))) / 4.0) * mix(0.55, 1.0, q.ao) + look_mark_lamps(q) * 0.9) + q.glow;
}
fn look_sky(c: vec3f, d: vec3f) -> vec3f {
  // Layers of card, each with its own soft shade below the edge.
  let day = ink_day(); let a = atan2(d.x, -d.z); var o = ink_linear(vec3f(0.62, 0.82, 0.90)); for (var i = 0; i < 4; i++) { let k = f32(i); let u = a * (4.0 + k * 1.5) + k * 1.7; let h = 0.44 - k * 0.11 + 0.10 * abs(sin(u)) * (0.6 + 0.4 * sin(u * 0.37 + k)) + 0.03 * sin(a * 2.0 + k); let tone = ink_linear(mix(vec3f(0.66, 0.85, 0.92), vec3f(0.98, 0.93, 0.84), (k + 1.0) / 4.0)); let y = h - d.y; o = mix(o * (1.0 - 0.22 * smoothstep(-0.05, 0.0, y)), tone, ink_cut(y, 0.0, 0.0)); }
  return mix(c, o, smoothstep(0.3, 0.6, day));
}
fn look_water(q: InkWater) -> vec3f { let w = look_mark_wave(q); let c = mix(vec3f(0.24, 0.55, 0.68), vec3f(0.42, 0.72, 0.80), ink_cut(w, 0.48, 0.0)); let e = mix(c, vec3f(0.94, 0.96, 0.95), ink_cut(w, 0.66, 0.0)); let shade = smoothstep(0.40, 0.48, w) * (1.0 - ink_cut(w, 0.48, 0.0)) * 0.2; return ink_linear(mix(e * (1.0 - shade), vec3f(1), step(0.12, q.foam))) * mix(q.cool, q.warm, q.shadow); }
//@page
fn look_page(q: Page) -> vec3f {
  // Each sheet throws a soft shade on the one behind it, as if they lay a little apart; and its cut edge is bright.
  let s = q.px / (look.size.y / 1080.0); let e = look.size.y / 1080.0 / look.size.xy; let m = page_near(q.uv); var shade = 0.0;
  for (var i = 1; i <= 4; i++) { let k = page_near(q.uv - vec2f(3.5, 4.5) * f32(i) * e); shade += smoothstep(1.03, 1.10, k / max(m, 1e-5)) * page_lined(q.uv - vec2f(3.5, 4.5) * f32(i) * e) * 0.25; }
  let c = mix(q.c, min(q.c * 1.4 + 0.07, vec3f(1)), max(q.inner * 0.55, q.line * 0.6)); return c * (1.0 - LOOK_LAYER * shade) * (0.97 + 0.06 * ink_noise(s * 0.8));
}
