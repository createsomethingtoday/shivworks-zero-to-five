// Ink wash: two tones of wash with a pooled edge, everything thins into the paper with distance, and the brush runs dry.
//@light
//@with strokes.wgsl
fn look_blot_of(q: Ink) -> f32 { let p = q.at * q.unit; return ink_noise3(p * 1.7) * 0.5 + ink_noise3(p * 4.3 + 3.0) * 0.3 + ink_noise3(p * 11.0) * 0.2; }
fn look_light(q: Ink) -> vec3f {
  let sheet = ink_srgb(LOOK_PAPER); let soot = ink_srgb(LOOK_INK); let c = look_mark_own(q); let g = look_mark_grey(c); let hue = mix(vec3f(g), c, LOOK_HUE); let blot = look_blot_of(q); var l = max(look_mark_sun(q) * mix(0.3, 1.0, q.day), ink_grey(q.lamps)); if (look_mark_body(q)) { l = l * 1.2 + 0.18; } l += (blot - 0.5) * 0.45;
  let one = (1.0 - smoothstep(0.46, 0.56, l)); let two = (1.0 - smoothstep(0.10, 0.20, l + (blot - 0.5) * 0.2)); let pool = (1.0 - smoothstep(0.0, 0.10, abs(l - 0.50))) * 0.16; let dark = 1.0 - g; var o = mix(sheet, hue, saturate(0.30 + 0.62 * dark + (blot - 0.5) * 0.5));
  if (look_mark_small(q)) { o = mix(sheet, hue, 0.42 + 0.3 * (blot - 0.5)); } if (q.what == BONES_EYE) { return ink_linear(c); } let deep = select(0.35 + 0.35 * dark, 0.22, q.what == BONES_GROUND || look_mark_small(q));
  o = mix(o, mix(hue, soot, 0.45), one * 0.45 + pool); o = mix(o, soot, two * deep); return ink_linear(o * mix(0.45, 1.0, max(q.day, saturate(l)))) + q.glow;
}
fn look_sky(c: vec3f, d: vec3f) -> vec3f { let sheet = ink_srgb(LOOK_PAPER); let blue = saturate((c.b - c.r) / max(max(c.r, max(c.g, c.b)), 1e-4)); let day = ink_day(); let g = 0.02 + 0.13 * smoothstep(0.1, 0.6, blue) * smoothstep(0.0, 0.5, d.y) + 0.12 * (1.0 - smoothstep(0.25, 0.55, ink_grey(c))); return ink_linear(mix(sheet * 0.35 + ink_srgb(c) * 0.3, mix(sheet, vec3f(0.40, 0.50, 0.56), g), day)); }
fn look_water(q: InkWater) -> vec3f { let sheet = ink_srgb(LOOK_PAPER); let w = look_mark_wave(q); let k = 0.10 + 0.42 * (1.0 - smoothstep(0.40, 0.62, w)) + 0.12 * (1.0 - exp(-q.deep)); return ink_linear(mix(sheet, mix(vec3f(0.36, 0.46, 0.52), ink_srgb(LOOK_INK), 0.35 * (1.0 - q.shadow)), k) * mix(0.5, 1.0, q.day)) + step(0.12, q.foam) * 0.1; }
fn look_air(c: vec3f, w: vec3f, haze: vec4f) -> vec3f { let far = distance(w, bones.eye.xyz); let low = exp(-max(w.y - bones.eye.y + 2.0, 0.0) * 0.06); let k = 1.0 - exp(-max(far - 8.0, 0.0) * 0.69 / LOOK_MIST * (0.55 + 0.45 * low)); return mix(c, LOOK_PAPER * mix(0.2, 1.0, ink_day()), saturate(k + haze.a * LOOK_AIR * 0.3)); }
//@page
fn look_page(q: Page) -> vec3f {
  let px = look.size.y / 1080.0; let s = q.px / px; let fibre = ink_noise(vec2f(s.x * 0.6, s.y * 0.07)) * ink_noise(vec2f(s.x * 0.055, s.y * 0.53)); let g = ink_noise(s * 0.55) * 0.5 + ink_noise(s * 0.2) * 0.5; let e = 5.0 * px / look.size.xy;
  let c = page_c(q.uv + (vec2f(ink_noise(s * 0.11), ink_noise(s * 0.11 + 60.0)) - 0.5) * 4.0 * px / look.size.xy); let near = (page_c(q.uv + vec2f(e.x, 0)) + page_c(q.uv - vec2f(e.x, 0)) + page_c(q.uv + vec2f(0, e.y)) + page_c(q.uv - vec2f(0, e.y))) * 0.25; let pool = saturate(ink_grey(near) - ink_grey(c)); let k = 1.0 - ink_grey(c);
  let brush = smoothstep(LOOK_DRY * 0.6, LOOK_DRY * 0.6 + 0.16, ink_noise(s * 0.024 + 3.0) * 0.75 + ink_noise(s * vec2f(0.6, 0.23)) * 0.25); let o = c * (1.0 - pool * 0.5) * (1.0 + LOOK_SHEET * ((g - 0.5) * (0.06 + 0.36 * k) - fibre * 0.14)); let far = exp(-max(q.far - 8.0, 0.0) * 0.69 / LOOK_MIST);
  return mix(o, LOOK_INK, max(q.line, q.inner * 0.7) * brush * select(0.0, 0.25 + 0.75 * far, q.far < 9e4) * 0.92);
}
