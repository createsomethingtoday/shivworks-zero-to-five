// For looks that paint, taken in behind `//@light`: where a mark lies on a thing, how big it is, and how light falls in a painter's eyes.
fn hand_fbm(p: vec3f) -> f32 { return ink_noise3(p) * 0.55 + ink_noise3(p * 2.03 + 17.0) * 0.29 + ink_noise3(p * 4.1 + 41.0) * 0.16; }
/// Where a mark lies: metres on the resting thing, the way it faces there, metres that a pixel covers, the turn from the resting thing to the world, and how
/// wide the thing is if it is ground or a box of the scene, else 0.
struct HandSpot { p: vec3f, n: vec3f, foot: f32, turn: mat3x3f, wide: f32 };
/// The way in the world from here to the pixel beside (`d` pixels), along the side of the thing.
fn hand_step(q: Ink, d: vec2f) -> vec3f {
  let n = select(q.n, bones_flat_normal, dot(bones_flat_normal, bones_flat_normal) > 0.5);
//#parallel
  if (bones.proj[3][3] > 0.0) { let b = bones_world_from_depth((q.px + d) * bones.screen.zw, 0.5) - bones_world_from_depth(q.px * bones.screen.zw, 0.5); let v = bones_to_eye(q.w); return b - v * dot(b, n) / select(-1e-4, dot(v, n), abs(dot(v, n)) > 1e-4); }
//#end
  let r = bones_world_from_depth((q.px + d) * bones.screen.zw, 0.5) - bones.eye.xyz; let r0 = bones_world_from_depth(q.px * bones.screen.zw, 0.5) - bones.eye.xyz; let h = dot(q.w - bones.eye.xyz, n); return r * h / select(-1e-4, dot(r, n), abs(dot(r, n)) > 1e-4) - r0 * h / select(-1e-4, dot(r0, n), abs(dot(r0, n)) > 1e-4); }
@diagnostic(off, derivative_uniformity) fn hand_on(q: Ink) -> HandSpot {
  let rx = dpdx(q.at); let ry = dpdy(q.at); let one = mat3x3f(1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0); let wx = hand_step(q, vec2f(1.0, 0.0)); let wy = hand_step(q, vec2f(0.0, 1.0));
  if (!q.sticks || dot(rx, rx) < 1e-18 || dot(wx, wx) < 1e-18) { return HandSpot(q.w, q.n, q.foot, one, 1e3); }
  let gr = normalize(cross(rx, ry) + vec3f(0.0, 1e-20, 0.0));
  // A box of a scene is one cube drawn out to its size: marks on it would be drawn out too, so they lie in the world. Its sides are half a metre from its middle, unlike the flat tip of a stone.
  let k = vec4f(dot(wx, wx) / dot(rx, rx), dot(wy, wy) / max(dot(ry, ry), 1e-18), dot(wx + wy, wx + wy) / max(dot(rx + ry, rx + ry), 1e-18), dot(wx - wy, wx - wy) / max(dot(rx - ry, rx - ry), 1e-18)); let g = abs(gr); let least = min(min(k.x, k.y), min(k.z, k.w));
  if (max(g.x, max(g.y, g.z)) > 0.9995 && (least > 2.25 || (max(max(k.x, k.y), max(k.z, k.w)) > 1.25 * least && abs(abs(dot(q.at, gr)) - 0.5) < 2e-3))) { return HandSpot(q.w, q.n, q.foot, one, sqrt(least)); }
  let unit = exp2(round(log2(q.unit) * 2.0) / 2.0); return HandSpot(q.at * unit + q.mark * 7.31, transpose(q.turn) * q.n, q.foot, q.turn, 0.0);
}
/// Whether this is what everything stands on: ground says so, or it is a wide box of the scene.
fn hand_ground(q: Ink, at: HandSpot) -> bool { return q.what == BONES_GROUND || at.wide > 1.5; }
/// Marks of `size` metres keep between `least` pixels (of a picture 720 high) and twice that: x = the factor on their size, y = how far on the way to the next.
fn hand_grow(size: f32, least: f32, foot: f32) -> vec2f { let l = max(log2(max(least * bones.screen.y / 720.0 * foot / size, 1e-6)), 0.0); let a = floor(l); return vec2f(exp2(a), l - a); }
/// The flat sheet a mark lies on: x and y along the thing, `fold` = pixels to the fold where the next sheet begins.
@diagnostic(off, derivative_uniformity) fn hand_wide(x: f32) -> f32 { return fwidth(x); }
struct HandSheet { uv: vec2f, fold: f32, x: vec3f, y: vec3f };
fn hand_sheet(p: vec3f, n: vec3f) -> HandSheet {
  let a = abs(n); let most = max(a.x, max(a.y, a.z)); let mid = a.x + a.y + a.z - most - min(a.x, min(a.y, a.z)); let t = mid / max(most, 1e-4); let fold = (1.0 - t) / max(hand_wide(t), 1e-5);
  if (a.y == most) { return HandSheet(p.xz, fold, vec3f(1.0, 0.0, 0.0), vec3f(0.0, 0.0, 1.0)); } if (a.x == most) { return HandSheet(p.zy + 13.7, fold, vec3f(0.0, 0.0, 1.0), vec3f(0.0, 1.0, 0.0)); } return HandSheet(p.xy + 29.3, fold, vec3f(1.0, 0.0, 0.0), vec3f(0.0, 1.0, 0.0));
}
/// The colour a painter takes for a thing. Metal has little of its own: dark, and pale where it sees the sky.
fn hand_own(q: Ink) -> vec3f { if (q.metal < 0.05) { return max(q.albedo, vec3f(0.003)); } let r = reflect(-q.v, q.n); return max(q.albedo * mix(1.0, 0.22 + 0.62 * smoothstep(-0.15, 0.55, r.y), q.metal), vec3f(0.003)); }
/// x = how much of the strongest light comes here, 0..1; y = 1 where the sun rules and borders are crisp, 0 where only lamps or a grey sky give light.
fn hand_key(q: Ink) -> vec2f {
  let sun = ink_grey(bones.sun_color.rgb) * bones.sun_dir.w * 0.3183 * q.cloud; let sky = ink_grey(bones_irradiance(vec3f(0.0, 1.0, 0.0), q.w)) + 1e-5; let hard = saturate(sun * 1.6 / (sun + sky)) * saturate(q.day * 1.6); let lamp = ink_grey(q.lamps); let small = q.what == BONES_GRASS || q.what == BONES_LEAF;
  let facing = select(max(q.facing, 0.0), 0.35 + 0.4 * max(q.facing, 0.0), small); let plain = smoothstep(-0.2, 1.1, q.n.y) * 0.8; return vec2f(mix(mix(plain, facing * q.shadow, saturate(sun / sky * 1.2)), 1.0, saturate(lamp * 1.1 - 0.05) * (1.0 - hard)), hard * (1.0 - saturate(lamp)));
}
/// A sky for paint: bright parts keep their colour instead of going white.
fn hand_soft(c: vec3f) -> vec3f { let l = max(ink_grey(c), 1e-4); let s = l / (1.0 + 0.55 * l * l); return max(mix(vec3f(l), c, 1.0 + 0.35 * saturate(l)), vec3f(0.0)) * s / l; }
/// Light on water: a low red sun does not take the blue from it. The page is told that marks of depth have no place here.
fn hand_lit(q: InkWater) -> vec3f { bones_line = 0.0; let c = mix(q.cool, q.warm, 0.45 + 0.55 * q.shadow); return mix(c, vec3f(ink_grey(c)), 0.6); }
fn hand_mirror(d: vec3f, rough: f32) -> vec3f { return hand_soft(ink_shown(textureSampleLevel(bones_env, bones_linear, vec3f(d.x, abs(d.y) + 0.04, d.z), rough).rgb)) * vec3f(0.80, 0.95, 1.10); }
/// Whether this is a person, clothes and all. The clothes of faceted ones say nothing, but they are matt as nothing else is.
fn hand_person(q: Ink) -> bool { return (q.what >= BONES_HAIR && q.what <= BONES_EYE) || (q.what == BONES_THING && q.sticks && abs(q.rough - 0.97) < 0.004); }
/// 1 where a thing is skin.
fn hand_skin(q: Ink) -> f32 { return select(0.0, 1.0, q.what == BONES_SKIN || q.what == BONES_FACE); }
/// White in the shade, for this thing: skin stays warm there.
fn hand_cool(q: Ink) -> vec3f { return mix(q.cool, vec3f(ink_grey(q.cool)) * vec3f(1.35, 0.95, 0.80), 0.8 * hand_skin(q)); }
/// Light and lamps together. What is brighter than paper grows paler and not only yellower.
fn hand_sum(c: vec3f, lamps: vec3f) -> vec3f { let a = max(lamps.r, max(lamps.g, lamps.b)); let l = c + lamps * (1.05 * (1.0 - exp(-0.45 * a)) / max(a, 1e-4)); let m = max(l.r, max(l.g, l.b)); if (m < 0.85) { return l; } let o = 0.85 + 0.27 * (1.0 - exp(-(m - 0.85) * 1.6)); return mix(l * o / m, vec3f(o), 0.40 * (1.0 - exp(-(m - 0.85) * 0.9))); }
/// How much of the sun comes here, without the lamps, softly over the edge of night by `wrap`; blades and leaves take it as the place does.
fn hand_sun(q: Ink, n: vec3f, wrap: f32) -> f32 { let f = saturate((dot(n, bones.sun_dir.xyz) + wrap) / (1.0 + wrap)); return select(f, 0.45 + 0.4 * f, q.what == BONES_GRASS || q.what == BONES_LEAF) * q.shadow * mix(0.5, 1.0, q.cloud); }
/// How much of its marks a thing bears: a face stays a face.
fn hand_kept(q: Ink) -> f32 { if (q.what == BONES_EYE) { return 0.0; } return 1.0 - 0.87 * hand_skin(q); }
/// Tilts a normal by the unevenness `h` (metres) of its ground, read from neighbouring pixels.
@diagnostic(off, derivative_uniformity) fn hand_bump(q: Ink, h: f32) -> vec3f { let x = hand_step(q, vec2f(1.0, 0.0)); let y = hand_step(q, vec2f(0.0, 1.0)); let a = cross(y, q.n); let b = cross(q.n, x); let d = dot(x, a); var g = (a * dpdx(h) + b * dpdy(h)) * sign(d); let l = length(g); let most = abs(d) * 1.2; if (l > most) { g *= most / l; } return normalize(abs(d) * q.n - g + q.n * 1e-20); }
