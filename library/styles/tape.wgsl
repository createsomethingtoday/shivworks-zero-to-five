// A tape keeps brightness in fine rows and colour in coarse, late ones, and what turns or stretches it moves whole rows.
//@shot
fn look_yiq(c: vec3f) -> vec3f { return vec3f(dot(c, vec3f(0.299, 0.587, 0.114)), dot(c, vec3f(0.596, -0.274, -0.322)), dot(c, vec3f(0.211, -0.523, 0.312))); }
fn look_rgb(c: vec3f) -> vec3f { return vec3f(c.x + 0.956 * c.y + 0.621 * c.z, c.x - 0.272 * c.y - 0.647 * c.z, c.x - 1.106 * c.y + 1.703 * c.z); }
fn look_shot(q: Shot) -> vec3f {
  let row = floor(q.uv.y * 480.0); let y = (row + 0.5) / 480.0; let t = floor(q.time * 30.0); let one = 1.0 / 720.0; var x = q.uv.x;
  // Every row sits a little elsewhere; now and then a handful of them is torn aside.
  let sway = (ink_noise(vec2f(row * 0.11, q.time * 3.0)) - 0.5) * 1.6 + (ink_hash(vec2f(row, t)) - 0.5) * 0.9; let tear = step(0.955, ink_noise(vec2f(row * 0.045, floor(q.time * 7.0) * 3.7))) * (ink_noise(vec2f(row * 0.35, t)) + 0.3); x += LOOK_SLIP * (sway * 1.5 + tear * 26.0) * one;
  // The band climbs once in about nine seconds and rests in between.
  let band = 1.25 - fract(q.time / 9.0) * 2.4; let near = 1.0 - smoothstep(0.0, 0.055, abs(q.uv.y - band)); x += LOOK_ROLL * near * (ink_noise(vec2f(row * 0.5, t)) - 0.3) * 30.0 * one;
  let foot = smoothstep(0.972 - 0.004 * ink_hash(vec2f(t, 3.0)), 1.0, q.uv.y); x += LOOK_HEADS * foot * (0.055 + 0.03 * ink_noise(vec2f(row * 0.9, t)));
  let w = LOOK_BLUR * 1.5 * one; let at = vec2f(x, mix(q.uv.y, y, 0.6 * LOOK_BLUR)); var l = 0.0;
  for (var i = -2; i <= 2; i++) { l += look_yiq(shot_c(at + vec2f(f32(i) * w * 0.75, 0))).x * array<f32, 5>(0.12, 0.23, 0.30, 0.23, 0.12)[i + 2]; }
  // Edges ring: the player sharpens what is left.
  l += LOOK_BLUR * 0.45 * (l - 0.5 * (look_yiq(shot_c(at - vec2f(5.0 * one, 0))).x + look_yiq(shot_c(at + vec2f(2.5 * one, 0))).x)) * 0.6;
  var k = vec2f(0); var sum = 0.0; let run = LOOK_BLEED * 3.6 * one; let low = (floor(q.uv.y * 240.0) + 0.5) / 240.0;
  for (var i = 0; i < 9; i++) { let g = exp(-f32(i) * 0.22); k += look_yiq(shot_c(vec2f(x + run * 1.2 - f32(i) * run, mix(at.y, low + 0.5 / 240.0, LOOK_BLEED)))).yz * g; sum += g; } k *= (1.0 + 0.12 * LOOK_BLEED) / sum;
  let snow = shot_dice(vec2f(q.uv.x * 480.0, row), q.time * 30.0) - 0.5; let hue = vec2f(ink_noise(vec2f(q.uv.x * 40.0, row * 0.3 + t * 5.0)), ink_noise(vec2f(q.uv.x * 40.0 + 90.0, row * 0.3 - t * 5.0))) - 0.5; l += LOOK_NOISE * snow * 0.14; k += LOOK_NOISE * hue * 0.07;
  let start = ink_hash(vec2f(row, t + 7.0)); let drop = step(0.9975, ink_hash(vec2f(row + 31.0, t))) * step(start, q.uv.x) * exp(-(q.uv.x - start) * 26.0); l += LOOK_NOISE * drop * 1.1;
  let torn = max(LOOK_HEADS * foot, LOOK_ROLL * near); let hiss = ink_noise(vec2f(q.uv.x * 130.0 + t * 17.0, row + t * 31.0)); l = mix(l, hiss, torn * 0.55 * step(0.45, ink_noise(vec2f(q.uv.x * 9.0 + t, row * 0.8)))); k *= 1.0 - 0.8 * torn;
  l = mix(l, 0.075 + l * 0.80, LOOK_FADE); k *= 1.0 - 0.25 * LOOK_FADE; return look_rgb(vec3f(l, k));
}
