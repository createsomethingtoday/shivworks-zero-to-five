//@light
//@with hand.wgsl
fn hand_air_of(d: vec3f) -> vec3f { let a = ink_shown(textureSampleLevel(bones_env, bones_linear, normalize(vec3f(d.x, max(d.y, 0.0) + 0.10, d.z)), 3.0).rgb); let s = max(dot(d, bones.sun_dir.xyz), 0.0) * bones.sun_dir.w; return mix(vec3f(ink_grey(a)), a, 0.8) * LOOK_VEIL * 0.85 / (ink_grey(a) + 0.20) + LOOK_WARM * (0.30 * pow(s, 7.0) + 0.25 * pow(s, 40.0)) * ink_day() * LOOK_SHINE; }
/// Seen from above the air is thin: it lies along the ground.
fn hand_level(down: f32) -> f32 { return 1.0 - 0.75 * smoothstep(0.30, 0.75, -down); }
fn look_light(q: Ink) -> vec3f {
  if (hand_person(q)) { bones_line = 0.5; }  // the page keeps its brush small on people, or eyes would run
  // Planes, not grain: soft light, deep shade, and a rim where the light stands behind the thing.
  let at = hand_on(q); let g = hand_grow(0.5, 60.0, at.foot); let m = hand_fbm(at.p / g.x * vec3f(1.6, 3.0, 1.6)); let key = hand_key(q); let t = smoothstep(0.05, 0.75, key.x + (m - 0.5) * 0.35); let own = max(hand_own(q), vec3f(0.004)); let up = saturate(q.n.y * 0.5 + 0.5);
  let c = own * hand_sum(mix(hand_cool(q) * (0.70 + 0.45 * up), q.warm, t), q.lamps) * mix(1.0, 0.75 + 0.50 * m, LOOK_GRAIN); let rim = pow(1.0 - saturate(dot(q.n, q.v)), 3.0) * saturate(q.facing * 0.6 + 0.6) * (0.25 + 0.75 * q.shadow); let behind = saturate(dot(-q.v, bones.sun_dir.xyz) * 0.5 + 0.5);
  return q.glow + c + (own * 0.7 + 0.05) * q.warm * rim * (0.25 + 1.3 * behind) * LOOK_RIM;
}
fn look_air(c: vec3f, w: vec3f, haze: vec4f) -> vec3f {
  // Thick near the ground, bright towards the light.
  let way = w - bones.eye.xyz; let far = length(way); if (bones_what == BONES_SKY) { return c; } let low = exp(-max(w.y - bones.eye.y + 2.0, 0.0) * 0.16); let k = 1.0 - exp(-max(far - LOOK_CLEAR, 0.0) * 0.018 * LOOK_AIR * (0.45 + low) * hand_level(way.y / max(far, 1e-3))); return mix(c, hand_air_of(way / max(far, 1e-3)), k * 0.95);
}
fn look_sky(c: vec3f, d: vec3f) -> vec3f { let low = 1.0 - smoothstep(0.0, 0.50, abs(d.y)); let day = smoothstep(0.02, 0.2, ink_day()); let a = hand_air_of(d); return mix(c, a, max(low, 0.25) * mix(0.5, 1.0, day)) + LOOK_WARM * 0.10 * pow(max(dot(d, bones.sun_dir.xyz), 0.0), 12.0) * bones.sun_dir.w * ink_day() * LOOK_SHINE; }
fn look_water(q: InkWater) -> vec3f { let r = reflect(-q.v, normalize(q.n + vec3f(0.0, 0.8, 0.0))); let sky = hand_air_of(vec3f(r.x, abs(r.y), r.z)); let flat_ = pow(1.0 - saturate(q.v.y), 3.0); let lit = hand_lit(q); let wave = hand_fbm(vec3f(q.w.xz * vec2f(0.4, 1.3) + q.time * 0.10, q.time * 0.1)); var c = mix(mix(q.color * lit, q.under, exp(-q.deep * 1.2) * 0.7), sky, 0.25 + 0.65 * flat_) * (0.85 + 0.30 * wave); return mix(c, vec3f(0.85) * lit, smoothstep(0.08, 0.3, q.foam)); }
//@page
fn look_page(q: Page) -> vec3f {
  // The calmest of four neighbouring patches: planes with firm borders.
  let r = look.size.y / 720.0 * LOOK_PLANES * look.size.zw * select(1.0, 0.45, abs(page_lined(q.uv) - 0.5) < 0.3); var best = 1e9; var o = q.c; if (LOOK_PLANES > 0.0) { for (var i = 0; i < 4; i++) { var s = q.c; var s2 = dot(q.c, q.c); let dir = vec2f(f32(i & 1) * 2.0 - 1.0, f32(i >> 1u) * 2.0 - 1.0) * r; for (var j = 0; j < 5; j++) { let c = page_c(q.uv + dir * array<vec2f, 5>(vec2f(1.7, 0.4), vec2f(0.4, 1.7), vec2f(1.8, 1.8), vec2f(3.4, 1.2), vec2f(1.2, 3.4))[j]); s += c; s2 += dot(c, c); } s /= 6.0; let v = s2 / 6.0 - dot(s, s); if (v < best) { best = v; o = s; } } }
  let e = (q.uv - vec2f(0.5, 0.48)) * vec2f(1.05, 1.0); return o * (1.0 - smoothstep(0.34, 0.80, length(e)) * 0.55 * LOOK_FRAME);
}
