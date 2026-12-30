# SHIVWORKS // ZERO-TO-FIVE

An open-source, native macOS (Apple Silicon Metal) **0–5 ft close-quarters self-defense training simulation** written in **Blood** on top of the [Bones](https://github.com/spacemandev-git/bones-games-engine) HDR PBR engine — built by [CREATE SOMETHING](https://github.com/createsomethingtoday/create-something-monorepo) out of deep respect for the **ShivWorks** curriculum ([shivworks.com](https://shivworks.com/) · [theshivworksnetwork.com](https://theshivworksnetwork.com/)).

> **Status (Active Development — January Desktop Test Target):** Core 7-stage curriculum, 19-segment full-body biomechanics physics, weapon-hand grip geometry, and native macOS Apple Vision camera+hands controls are running live today. We are actively iterating on close-quarters physics, animation fidelity, and visual realism ahead of a standalone desktop build for testing this January.

---

## Current Live Engine vs. Target Visual Bar

![Current Live Engine vs Target Visual Quality Bar](docs/screenshots/current_vs_target_quality_bar.jpg)

Left: real-time captures from our current Metal desktop engine build. Right: concept paint-overs showing the visual realism bar we are actively iterating toward.

### Current Build — 6-Scenario Overview

![Overview of Current Scenarios](docs/screenshots/overview_6panel.jpg)

---

## Doctrinal Scope (7 Progressive Stages)

1. **Stage 01 · MUC — The Gas Station Interview** (`22 ft`): Qualified Cooperation (`1`), Boundary Reinforcement (`2`), Hard Stop (`3`), High & Compressed Fence (`F`), exit awareness, and avoiding dual monologuing.
2. **Stage 02 · MUC → PCC — The ATM Sucker-Punch Ambush** (`6.4 ft`): Surviving unequal initiative via Default Position (`Space`), preemptive disruption (`X`), or non-lethal OC (`C`).
3. **Stage 03 · PUC — Parking Garage Clinch & Wall Pin**: Vertical Fight Operating System (*Pressure · Posture · Position*), cutting the corner, framing and pummeling (`G`).
4. **Stage 04 · EWO — The Concealed Blade**: Detecting pre-attack waistband cues, off-line movement, and 2-on-1 weapon-arm control (`G`).
5. **Stage 05 · ECQC — Zero-to-Five Feet Retention / IFWA** (`3.7 ft`): Satisfying the IFWA timing rule before accessing, anchoring Thumb Pectoral Index / Retention #2 (`R`) inside wingspan without floating the gun, and transitioning to appropriate extension.
6. **Stage 06 · ECQC Grounded — Horizontal Entanglement**: Ground-level perspective, Head & Hand Framing + Hip Escape (`G`), Modified Turkish Get-Up (`X`), or grounded retention draw (`R`).
7. **Stage 07 · VCAST + Multi-Contact — The Parking Lot Pinch**: 360° scanning (`Q`/`E` or head-turn camera tracking), spatial footsteps, and stacking multiple contacts behind cover.

Every run ends with a **Moral · Legal · Technical Chronological Debrief** highlighting timing, justification, and one concrete next-rep adjustment.

---

## Physics & Biomechanics Research

See [`games/shivworks/BIOMECHANICS.md`](games/shivworks/BIOMECHANICS.md) and [`games/shivworks/README.md`](games/shivworks/README.md) for full details:

- **19-segment active ragdoll (`CombatWorld`)** grounded in 9 peer-reviewed biomechanics papers (de Leva 1996, Wu ISB 2002/2005, Seth 2016, Rajagopal/Hill 2016, Tan SPD 2011, Pratt Capture Point 2006, Yin SIMBICON 2007, Takhounts BrIC 2013, Lau/Viano VC 1986).
- **Close-quarters hand & weapon solvers** (`games/shivworks/hand_physics.blood`, `combat_motion.blood`, `skeleton_phys.blood`): 4-finger-enclosed blade grip geometry, high-tang Retention #2 pistol seating, mass-ratio reciprocal recoil, wall-slam disruption, and puddle/oil traction zones.
- **Native macOS Camera + Hands Engine** (`engine/plat/native/vision_hands.m`, `games/shivworks/cam_hands.blood`): Optional on-device Apple Vision hand & body pose tracking (`[K]` toggle, `[Y]` recenter) so Fence, Default Guard, 2-on-1 Frame, Retention #2, and 360° head scans can be driven directly with your hands and head on a laptop — alongside standard keyboard/trackpad controls.

---

## Repository Layout

- [`games/shivworks/`](games/shivworks/) — Game source (Blood), biomechanics & hand-physics solvers, scenarios, debrief rules, camera+hands controller, and unit tests.
- [`engine/`](engine/) — Bones HDR PBR Metal/WGPU engine + native macOS Apple Vision backend (`engine/plat/native/vision_hands.m`).
- [`cook/PS5_ROUNDS.md`](cook/PS5_ROUNDS.md) — Visual & physics iteration log and quality rubric.
- [`docs/screenshots/`](docs/screenshots/) — Current build stills and target visual quality bar renders.
- [`BONES_README.md`](BONES_README.md) — Upstream Bones engine documentation & build guide.

---

## Build & Run Tests (macOS Apple Silicon)

```bash
./tools/bones check shivworks
./tools/bones test shivworks
./tools/blood build shivworks.main -o build/shivworks
./build/shivworks
```

---

## Credits & Related Repositories

- **CREATE SOMETHING Monorepo:** [createsomethingtoday/create-something-monorepo](https://github.com/createsomethingtoday/create-something-monorepo)
- **Upstream Engine:** Built on [spacemandev-git/bones-games-engine](https://github.com/spacemandev-git/bones-games-engine) (MIT License — see [`LICENSE`](LICENSE) and [`THIRD_PARTY.md`](THIRD_PARTY.md)).
- **Doctrinal Inspiration:** [ShivWorks](https://shivworks.com/) / [The ShivWorks Network](https://theshivworksnetwork.com/). This is an independent research & training-simulation project shared openly for review and feedback.
