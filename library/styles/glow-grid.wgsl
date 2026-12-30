// A glowing grid at night, whatever the hour in the game: dark things with shining edges, lines in the world on all that is level, a sun in stripes.
//@light
//@with strokes.wgsl
@diagnostic(off, derivative_uniformity) fn look_grid_on(p: vec2f) -> f32 {
  let w = fwidth(p); let g = abs(fract(p - 0.5) - 0.5); let one = (1.0 - smoothstep(vec2f(0.0), vec2f(0.012) + w * 1.3, g)) / (1.0 + w * 14.0); let halo = exp(-g * 16.0) * 0.14 * (1.0 - smoothstep(vec2f(0.1), vec2f(0.4), w)); return max(one.x, one.y) + halo.x + halo.y;
}
fn look_light(q: Ink) -> vec3f {
  let small = look_mark_small(q); let c0 = look_mark_own(q); let g = look_mark_grey(c0); let own = ink_linear(saturate(mix(vec3f(g), c0, 1.5))); let sky = 0.5 + 0.5 * q.n.y; let violet = vec3f(0.09, 0.03, 0.22); let f = mix(0.35, 1.0, saturate(q.facing) * q.shadow);
  var c = own * (violet + LOOK_BODY * f * vec3f(0.75, 0.55, 1.0)) * (0.5 + 0.5 * sky) + vec3f(0.006, 0.002, 0.022); if (look_mark_body(q)) { c = own * (0.30 + 0.45 * f) * vec3f(0.95, 0.75, 1.0); } if (small) { c = vec3f(0.010, 0.030, 0.055) + LOOK_EDGE * 0.05 * g * f; }
  c += LOOK_EDGE * pow(1.0 - saturate(dot(q.n, q.v)), 3.0) * LOOK_RIM * select(0.45, 0.0, small || q.n.y > 0.9); if ((q.n.y > 0.80 && !small && !q.living) || q.what == BONES_GROUND) { c += LOOK_LINES * look_grid_on(q.w.xz / LOOK_FIELD) * 0.9; } return c + own * look_mark_lamps(q) * 0.7 + q.glow * 1.3;
}
@diagnostic(off, derivative_uniformity) fn look_sky(c: vec3f, d: vec3f) -> vec3f {
  let t = saturate(d.y); var o = mix(vec3f(0.42, 0.04, 0.36), vec3f(0.045, 0.012, 0.13), smoothstep(0.0, 0.28, t)); o = mix(o, vec3f(0.008, 0.004, 0.035), smoothstep(0.28, 0.8, t)); let k = floor(d * 150.0); o += vec3f(step(0.9976, ink_hash3(k + 200.0))) * smoothstep(0.08, 0.4, d.y) * 0.8;
  let s = normalize(vec3f(-bones.sun_dir.x, 0.0, -bones.sun_dir.z) + vec3f(0, 0, 1e-4)); let ahead = dot(d, s); if (LOOK_SUNSET > 0.0 && ahead > 0.0) { let x = dot(d, vec3f(-s.z, 0, s.x)) / ahead; let y = d.y / ahead - 0.24; let r = length(vec2f(x, y)); let w = saturate((0.30 - y) / 0.60); let stripe = select(step(0.10 + 0.62 * w, fract(y * 19.0)), 1.0, y > 0.10); o += vec3f(1.0, 0.12, 0.45) * exp(-max(r - 0.30, 0.0) * 6.0) * 0.30; o = mix(o, mix(vec3f(1.0, 0.03, 0.30), vec3f(1.0, 0.66, 0.08), smoothstep(-0.30, 0.30, y)), (1.0 - smoothstep(0.298, 0.302, r)) * stripe * LOOK_SUNSET); }
  return o;
}
@diagnostic(off, derivative_uniformity) fn look_water(q: InkWater) -> vec3f { let m = reflect(-q.v, normalize(q.n + vec3f(0, 1.5, 0))); let up = pow(1.0 - saturate(q.v.y), 3.0); let w = look_mark_wave(q); return vec3f(0.006, 0.015, 0.06) + look_sky(vec3f(0), normalize(vec3f(m.x, abs(m.y), m.z))) * (0.25 + 0.6 * up) + LOOK_EDGE * smoothstep(0.64, 0.70, w) * (1.0 - smoothstep(0.72, 0.78, w)) * 0.5 + LOOK_EDGE * step(0.12, q.foam) * 0.5; }
fn look_air(c: vec3f, w: vec3f, haze: vec4f) -> vec3f { return mix(c, vec3f(0.30, 0.03, 0.28), 0.75 * smoothstep(60.0, 900.0, distance(w, bones.eye.xyz))); }
//@page
fn look_page(q: Page) -> vec3f { return q.c + LOOK_EDGE * max(q.line * 0.95, q.inner * 0.5) * exp(-max(q.far, 0.0) * 0.008); }
