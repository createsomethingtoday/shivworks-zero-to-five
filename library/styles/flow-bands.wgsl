// Flowing bands: one slow field runs through each thing and is cut into four colours, with a dark line where two meet. Things keep a part of their own colour, or nobody finds a way.
//@light
//@with strokes.wgsl
fn look_four(x: f32) -> vec3f { let k = u32(fract(x) * 4.0); return array<vec3f, 4>(ink_srgb(LOOK_ONE), ink_srgb(LOOK_TWO), ink_srgb(LOOK_THREE), ink_srgb(LOOK_FOUR))[min(k, 3u)]; }
/// A band and the line at its edge; `w`: how much of the field a pixel covers.
fn look_band(x: f32, w: f32) -> vec3f { let f = fract(x * 4.0); let d = min(f, 1.0 - f) / 4.0; let line = 1.0 - smoothstep(w * 0.7, w * 1.6 + 0.012, d); let calm_ = smoothstep(0.08, 0.25, w); return mix(look_four(x) * (1.0 - 0.88 * line), (ink_srgb(LOOK_ONE) + ink_srgb(LOOK_TWO) + ink_srgb(LOOK_THREE) + ink_srgb(LOOK_FOUR)) * 0.25, calm_); }
@diagnostic(off, derivative_uniformity) fn look_light(q: Ink) -> vec3f {
  // The farther away, the wider the bands, so that they stay as wide on the screen; two widths are mixed in the field, not in the colours.
  let lod = max(log2(q.foot / 0.006), 0.0); let s = LOOK_SIZE / exp2(floor(lod)); let p = q.at * q.unit * s; let t = q.time * LOOK_FLOW; let shift = vec3f(0.0, t * 0.3, t * 0.12); let a = ink_noise3(p + shift) + 0.4 * ink_noise3(p * 2.1 - shift); let b = ink_noise3(p * 0.5 + shift) + 0.4 * ink_noise3(p * 1.05 - shift);
  let x = mix(a, b, smoothstep(0.0, 1.0, fract(lod))) * 1.7 + q.mark * 0.19 + t * 0.12; let c0 = look_mark_own(q); let g = look_mark_grey(c0); var keep = LOOK_KEEP; if (look_mark_body(q)) { keep = 0.80; } if (look_mark_small(q)) { keep = 0.55; } if (q.what == BONES_EYE) { keep = 1.0; }
  let own = saturate(mix(vec3f(g), c0, 1.5)); let c = mix(look_band(x, fwidth(x)) * (0.55 + 0.75 * g), own, keep); var l = max(look_mark_sun(q) * mix(0.35, 1.0, q.day), min(ink_grey(q.lamps), 1.0)); let lit = ink_cut(l, 0.18, 0.02); return ink_linear(saturate(c * mix(vec3f(0.50, 0.42, 0.66), vec3f(1.05), lit))) + q.glow;
}
@diagnostic(off, derivative_uniformity) fn look_sky(c: vec3f, d: vec3f) -> vec3f {
  let t = bones.eye.w * LOOK_FLOW; let p = d * 1.5; let x = ink_noise3(p + vec3f(0, t * 0.1, 0)) * 1.1 + 0.4 * ink_noise3(p * 2.3 - t * 0.07) + d.y * 0.9; let g = ink_grey(c); let day = ink_day(); return ink_linear(mix(look_band(x, fwidth(x)), vec3f(1.0, 0.95, 0.85), 0.30 + 0.25 * smoothstep(0.4, 0.8, g)) * mix(0.30, 1.0, day)) + step(0.5, g) * (1.0 - day) * 0.5;
}
@diagnostic(off, derivative_uniformity) fn look_water(q: InkWater) -> vec3f { let t = q.time * LOOK_FLOW; let x = ink_noise(q.w.xz * vec2f(0.35, 0.8) + t * vec2f(0.5, 0.8)) * 1.2 + 0.4 * ink_noise(q.w.xz * vec2f(0.9, 2.0) - t) + 0.5; let c = look_band(x, fwidth(x)); let g = look_mark_grey(c); return ink_linear(mix(mix(vec3f(g), c, 0.5) * vec3f(0.35, 0.80, 1.05), vec3f(1), step(0.12, q.foam)) * mix(0.6, 1.0, q.shadow)) * mix(0.4, 1.0, q.day); }
