# Body mechanics in Zero-to-Five

This is an independent game prototype. It models visible motion and game performance. It cannot diagnose injury, establish safe exposure, predict incapacitation or assess real-world readiness.

## What the simulation computes

- The rules advance at 60 Hz. Each participant has a separate regional body state (`body.blood`) plus a full **19-segment de Leva (1996) / ANSUR II articulated Blood skeleton** (`skeleton_phys.blood`) inside a single shared 60 Hz deterministic `CombatWorld` (`phys.World` at `substeps = 6`).
- The 19 segments (`hips, lumbar spine, thorax, cervical neck, head`, plus bilateral `clavicle, upper arm, forearm, hand, thigh, shin, foot`) match `body.blood`'s regional mass fractions exactly (`Head+Neck = 0.0694`, `Trunk+Clavicles = 0.4346`, `Arm = 0.0494` each, `Leg = 0.1986` each; total = `1.0000`).
- Every joint is constructed at its **asymmetric ISB range midpoint** (`anatomical_midpoint_pose`), enforcing one-way anatomical hinges (`0°–145°` elbow flexion and `0°–142°` knee flexion with zero hyperextension and tight valgus/varus lock), forearm pronation/supination (`±80°`), sternoclavicular clavicle elevation/protraction (`-8°..+30°`), and glenohumeral cone + twist limits.
- **Both the player and all active contacts share ONE `CombatWorld`** alongside the floor and stage barriers. Standing and grounded fighters run continuous `.Dynamic` upper-body active-ragdoll PD muscle drives (`phys.World.drive_to`) scaled by bilateral grip strength, stamina, and regional load, with per-fighter collision layers so opponent limbs physically collide, deflect first-person hands (`hand_deflect_l/r`), and transfer impacts. Engaging 2-on-1 frame/weapon control (`G`) creates real breakable physical wrist-lock spring joints (`engage_wrist_lock`) between the defender's dynamic hands and the attacker's weapon forearm. Support loss releases all 19 segments to full dynamic gravity collapse onto pavement and barriers, logging real solver landing impulses per anatomical region.
- Pure-Blood 512×512 procedural PBR maps (`human_pbr.blood` `HumanPbrCache`) synthesize dermal pore/crease maps for living skin (`skin == 1.0`), distressed pebble leather, and diagonal denim/canvas twill while preserving Bones' face UV shine/openness shader (`skin == 2.0`).
- Disarmed or downed knife contacts detach their 3D blade from `grip_r` into a live dynamic rigid body (`props_phys.blood` `DroppedBlade`) that tumbles under gravity, triggers spatial metallic clatter on pavement contact, and rests on the ground. Retention #2 discharges cast 3D physical rays (`trace_retention_shot`) into `phys.World` (with angular dispersion on floating-index misses), stamping PBR `bullet_hole` decals onto impacted walls, pillars, vehicles, or asphalt. Small urban props (trash can, traffic cone, crate, barrel) run as dynamic rigid bodies in `urban.scene`.
- The encounter script still decides when lethal incapacitation or scenario scripted transitions occur, while physical limb collisions, hand deflections, 2-on-1 wrist locks, and 19-segment falls run directly in the shared Blood physics solver. The model remains a game simulation and does not estimate medical injury probability, tissue tearing, fractures, or clinical trauma.
- A rear-view player silhouette appears after contact when space permits. Grey means unloaded, amber means loaded, and red means over 0.55 on the game scale. The panel names the last region, mobility and grip. No score represents a medical probability.

## Evidence and design choices

1. **de Leva (1996)**, *Adjustments to Zatsiorsky-Seluyanov's segment inertia parameters*, J. Biomechanics 29(9):1223–1230 — exact 19-segment male mass fractions (`Head+Neck = 0.0694`, `Trunk+Clavicles = 0.4346`, `Arm = 0.0494`, `Leg = 0.1986`) AND Table 4 anisotropic principal radii of gyration (`de_leva_inertia_sq`) passed directly into Bones' `phys.World.ballast` for every segment.
2. **Wu et al. (2002, 2005)**, *ISB recommendations on definitions of joint coordinate system — Parts I & II*, J. Biomechanics — canonical anatomical local axes and asymmetric range-midpoint hinge/cone limits (0°–145° elbow, 0°–142° knee, ±80° forearm pronation/supination, sternoclavicular elevation).
3. **Seth, Matias, Veloso & Delp (2016)**, *A Biomechanical Model of the Scapulothoracic Joint*, PLOS ONE — `scapulothoracic_rhythm` coupling clavicle elevation & protraction to humeral elevation above 30° across Fence, Default Position, 2-on-1 Frame, and Retention #2.
4. **Rajagopal et al. (2016)**, *Full-Body Musculoskeletal Model for Muscle-Driven Simulation of Human Gait*, IEEE TBME — `hill_torque_scale` angle- and velocity-dependent active muscle torque ceilings (mid-range leverage > hyper-extended end-range; eccentric braking > concentric shortening).
5. **Tan, Liu & Turk (2011)**, *Stable Proportional-Derivative Controllers*, IEEE CG&A / SIGGRAPH — `spd_lookahead_target` implicit velocity look-ahead stabilizing high-gain active-ragdoll joints on lightweight links (`CLAVICLE`, `NECK`, `HAND`).
6. **Pratt, Carignan et al. (2006)**, *Capture Point: A Step Toward Humanoid Push Recovery*, IEEE-RAS Humanoids; **Yin, Loken & van de Panne (2007)**, *SIMBICON*, SIGGRAPH; **Hof, Gazendam & Sinke (2005)**, *The condition for dynamic stability* — `compute_capture_balance` computes the live 19-segment Capture Point against traction-scaled foot support (wet/oil slicks shrink reachable base) and drives SIMBICON COM-feedback recovery stepping bounded by solid obstacles.
7. **Takhounts et al. (2013)**, *Brain Injury Criteria (BrIC)*, Stapp Car Crash J.; **Lau & Viano (1986)**, *The Viscous Criterion (VC)*, J. Trauma — `compute_bric` reads simulated 3D cranial angular velocity (`w.spin_of(head)`) and `compute_viscous_criterion` evaluates blunt torso impact velocity × compression. Strictly a physics-grounded game simulation, not clinical diagnosis.
8. **Dupuis et al. (2021)** & **Gallina et al. (2025)** — side-specific arm reach and gait compensation under regional load.
9. **Kavan et al. (2007)**, *Dual Quaternion Skinning* (via Bones `geo.Mesh.firm`) + pure-Blood 512×512 procedural dermal mottle, pore/crease, distressed pebble leather, and diagonal denim twill synthesis (`human_pbr.blood`).

The game uses reduced mass times estimated closing speed for an incoming impulse. Its load curve uses J²/(2m) as a scale, with an assumed coupled mass and tunable coefficients. Each dose consumes a fraction of the remaining regional capacity. The action speeds, coupling, damping, guard coverage, support dimensions, thresholds, response curves and score changes are game tuning. The solver uses the flat urban floor and two-metre extrusions of the authored footprints. It omits detailed vehicle geometry, mutual ragdoll collisions and persistent hand-to-body constraints. Standard strikes use scenario events rather than swept fist colliders.

## Reproduction

From the Bones root run `tools/bones check shivworks` and `tools/bones test shivworks`. The tests include the rendered loading-dock character recipe without a GPU, joint separation and floor bounds, guard orientation, reset, mass sensitivity, and cover. Inspect the actual native views with the commands below.

```sh
tools/bones screenshot shivworks --play 'wait 5f, press Tab, press Space, wait 10s' --out build/guard.png
tools/bones screenshot shivworks --play 'wait 5f, press B, wait 5f, press B, wait 5f, 3x(press G, wait 23f), press X, wait 8f, press R, wait 3f, press R, wait 170f' --camera '70.8,1.55,-36.6,68,0.3,-35.15' --out build/drop.png
```

The physical bridge adapts the MIT-licensed Bones example in `games/together/doll_phys.blood`. Its license is included in the app.
