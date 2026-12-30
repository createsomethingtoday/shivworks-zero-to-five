// A short round lens: glass splits light towards the rim and lets less of it through there.
//@shot
fn look_shot(q: Shot) -> vec3f {
  let far = q.r * q.r; let d = (q.uv - 0.5) * LOOK_FRINGE * 0.010 * far; var c = shot_fine(q.uv);
  if (LOOK_FRINGE > 0.0) { c = vec3f(shot_fine(q.uv + d).r, c.g, shot_fine(q.uv - d).b); }
  return c * (1.0 - LOOK_DIM * smoothstep(0.35, 1.08, q.r));
}
