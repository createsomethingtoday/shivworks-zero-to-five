// Early role playing games: a light that comes from the upper left of the world for everybody, one tone for a triangle, few colours with a raster between them, and fog close by.
//@light
//@with strokes.wgsl
fn look_raster(px: vec2f) -> f32 { let q = vec2u(px / max(round(LOOK_CELL * bones.screen.y / 1080.0), 1.0)) % 4u; let i = q.x ^ q.y; return (f32(((i & 1u) << 3u) | ((q.y & 1u) << 2u) | (i & 2u) | ((q.y & 2u) >> 1u)) + 0.5) / 16.0; }
fn look_stepped(c: vec3f) -> vec3f { return ink_linear(floor(saturate(ink_srgb(c)) * (LOOK_LEVELS - 1.0) + look_raster(bones_pixel)) / (LOOK_LEVELS - 1.0)); }
@diagnostic(off, derivative_uniformity) fn look_light(q: Ink) -> vec3f {
  let e = cross(dpdy(q.w), dpdx(q.w)); var n = e * inverseSqrt(max(dot(e, e), 1e-24)); n *= select(-1.0, 1.0, dot(n, q.v) > 0.0); n = normalize(mix(q.n, n, LOOK_FLAT * select(1.0, 0.35, look_mark_body(q)))); if (look_mark_small(q)) { n = vec3f(0, 1, 0); }
  let l = 0.62 + 0.40 * dot(n, normalize(vec3f(-0.5, 0.75, 0.45))); return q.albedo * 1.15 * (l * mix(vec3f(0.22, 0.26, 0.44), vec3f(1.0, 0.98, 0.92), q.day) + look_mark_lamps(q) * 1.1) + q.glow;
}
fn look_veil() -> vec3f { return mix(vec3f(0.012, 0.016, 0.05), vec3f(0.42, 0.53, 0.66), ink_day()); }
fn look_sky(c: vec3f, d: vec3f) -> vec3f { let day = ink_day(); let blue = saturate((c.b - c.r) / max(max(c.r, max(c.g, c.b)), 1e-4)); let s = mix(look_veil(), mix(c, vec3f(0.12, 0.26, 0.62), 0.5 * day), smoothstep(0.0, 0.35, d.y)); return look_stepped(mix(s, vec3f(0.80, 0.84, 0.90), (1.0 - smoothstep(0.15, 0.42, blue)) * 0.6 * day * smoothstep(0.05, 0.25, d.y))); }
fn look_water(q: InkWater) -> vec3f { let p = floor(q.w.xz * 6.0) / 6.0; let w = ink_noise(p * vec2f(0.9, 1.8) + floor(q.time * 6.0) / 6.0 * vec2f(0.4, 0.6)); return vec3f(0.03, 0.12, 0.26) * mix(0.35, 1.0, q.day) + vec3f(0.16, 0.24, 0.28) * step(0.62, w) * q.day + step(0.12, q.foam) * 0.5 * q.day; }
fn look_air(c: vec3f, w: vec3f, haze: vec4f) -> vec3f { let far = distance(w, bones.eye.xyz); return look_stepped(mix(c, look_veil(), 0.92 * smoothstep(LOOK_VEIL * 0.25, LOOK_VEIL, far))); }
//@page
fn look_page(q: Page) -> vec3f { let b = max(round(LOOK_CELL * look.size.y / 1080.0), 1.0); return page_c((floor(q.px / b) + 0.5) * b / look.size.xy); }
