// Light is made stronger in a tube: it loses its colour, sparkles where there was little of it, and lamps get a round halo with a sharp edge.
//@shot
fn look_shot(q: Shot) -> vec3f {
  let px = q.scale / q.size; var l = dot(shot_c(q.uv), vec3f(0.38, 0.47, 0.15)); l = 0.6 * l + 0.1 * (shot_grey(shot_c(q.uv + vec2f(1.7, 0) * px)) + shot_grey(shot_c(q.uv - vec2f(1.7, 0) * px)) + shot_grey(shot_c(q.uv + vec2f(0, 1.7) * px)) + shot_grey(shot_c(q.uv - vec2f(0, 1.7) * px)));
  if (LOOK_HALO > 0.0) {
    // Points on two rings and within: a lamp anywhere on them lights this point, so the halo is an even disc.
    var h = 0.0; for (var i = 0; i < 24; i++) { let a = f32(i) * 2.399963; let r = sqrt((f32(i) + 0.5) / 24.0) * 46.0; h += smoothstep(0.93, 1.0, shot_grey(shot_c(q.uv + vec2f(cos(a), sin(a)) * r * px))); } l += LOOK_HALO * 0.42 * (1.0 - exp(-h * 0.35)) * (1.0 - l * 0.6);
  }
  l = mix(l, l * l * (3.0 - 2.0 * min(l, 1.0)), 0.75); let cell = q.px / max(q.scale * 1.6, 1.0); let n = shot_dice(cell, q.time * 60.0) + shot_dice(cell * 0.5 + 77.0, q.time * 60.0) - 1.0; let spark = step(0.9985, shot_dice(cell * 0.7 + 13.0, q.time * 60.0));
  l += LOOK_NOISE * (n * 0.17 * (1.15 - l) + spark * 0.35); l *= 1.0 - LOOK_LINES * 0.35 * (0.5 + 0.5 * cos(q.px.y / max(q.scale, 0.5) * 2.0944)); l = max(l, 0.0) + 0.012;
  let r = length((q.uv - 0.5) * 2.0 * vec2f(min(q.size.x / q.size.y, 1.06), 1.0)); l *= 1.0 - LOOK_TUBE * (0.25 * smoothstep(0.3, 1.1, r) + 0.75 * smoothstep(1.02, 1.30, r));
  let hue = pow(LOOK_HUE, vec3f(1.0 / 2.2)); return hue * l + (vec3f(1) - hue) * smoothstep(0.58, 1.05, l) * 0.8;
}
