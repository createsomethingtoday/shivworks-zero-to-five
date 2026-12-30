# SHIVWORKS // ZERO-TO-FIVE (Bones HDR PBR Edition)

A native macOS Apple Silicon (Metal) close-quarters self-defense simulator built in **Blood `0.0.25`** on the [Bones](https://github.com/spacemandev-git/bones-games-engine) HDR PBR engine.

Modeled on the **ShivWorks** curriculum (Craig Douglas / SouthNarc — [shivworks.com](https://shivworks.com/)), progressing through 7 urban night encounters from ambiguous social contact (**MUC**) to **0–5 ft** entanglement (**ECQC**), edged weapons (**EWO**), grounded survival, and multi-contact vehicle combatives (**VCAST**).

## Body mechanics, adopted cast, mocap & photogrammetry (`v3.1.0`)

See [the model, research and limits](BIOMECHANICS.md). Both the player and every contact run as **full-body 19-segment `.Dynamic` active ragdolls** inside a single shared `CombatWorld` (`skeleton_phys.blood`, `biomechanics_ext.blood`) grounded in 9 peer-reviewed biomechanics papers (de Leva 1996, Wu ISB 2002/2005, Seth 2016, Rajagopal/Hill 2016, Tan SPD 2011, Pratt Capture Point 2006, Yin SIMBICON 2007, Takhounts BrIC 2013, Lau/Viano VC 1986), with mass-ratio reciprocal recoil, solid barrier wall-slam disruption & cover credit, biomechanical stride/breathing/recoil camera feel, surface puddle/oil traction zones, dynamic urban props, dropped-weapon rigid-body physics (`props_phys.blood`), and 3D ballistic raycasts.

- **Adopted High-Detail Characters (`assets/characters/`, `adopted_cast.blood`)**: Drop-in `.glb` / `.fbx` character adoption via `cast.adopt` + sidecar `.map` enlivening (`player_defender.glb`, `player_fp_arms.glb`, `rock_sparring.glb`, and 6 CC0 MPFB2 everyday civilian fighters `civ_*.glb`).
- **Real Human Fighting Mocap (`assets/moves/`)**: Drop-in `.glb` / `.fbx` / `.bvh` motion capture retargeted onto every fighter via `cast.learn_on` (`fight_idle.glb` bladed stance + `muay_thai_combo.glb` jab/cross/clinch-knee/kick/slip slices) driving the 19-segment active ragdoll.
- **Photogrammetry Underpass & 7-Zone HDR PBR Urban Complex (`assets/urban.scene`)**:
  - Real-world decimated photogrammetry brick railway underpass (`assets/brick_underpass.glb`) integrated into Stage 4 alongside **real shadow-mapped photometric lighting**, **ambient occlusion (`ao=0.88`)**, **roof skylight occlusion (`roofs=0.92`)**, procedural PBR decals (`urban_asphalt.mat`, `puddle.mat`, `oil_stain.mat`, `footprint.mat`, `bullet_hole.mat`), and the custom **WGSL documentary physiology shader**.

## Launch

Double-click the signed macOS app bundle:

```bash
open "build/release/shivworks/ShivWorks Zero-to-Five.app"
```

Or run the standalone native binary directly:

```bash
./build/shivworks
```

## Progressive 7-Stage Curriculum (Aligned with `@shivworks` Tutorials)

1. **Stage 01 · MUC — The Gas Station Interview**: **Qualified Cooperation (`1`)** (*"Sure man, stay right there and we'll talk"*), **Boundary Reinforcement (`2`)**, **Hard Stop (`3`)**, **High & Compressed Fence (`F`)**, avoiding dual monologuing (*"if both are sending, no one's receiving"*), and distinguishing invitations from boundaries.
2. **Stage 02 · MUC → PCC — The ATM Sucker-Punch Ambush**: Surviving unequal initiative in the critical quarter-second via **Default Position (`Space`)** (*stay conscious & mobile long enough to get in or get out*), moving first (`X`), or non-lethal OC (`C`).
3. **Stage 03 · PUC — Parking Garage Clinch & Wall Pin**: **Vertical Fight Operating System** (*Pressure · Posture [Swivel/Tilt/Height] · Position*), **cutting the corner** to the flank around pillars, hook & tie / framing (`G`) for tactical wrestling's 4 goals (*Exit · Stay Upright · Keep Weapons Out · Get Weapons In*).
4. **Stage 04 · EWO — The Concealed Blade**: Detecting waistband checks early, never backing straight up in front of steel, and locking **2-on-1 wrist/bicep weapon-arm control (`G`)**.
5. **Stage 05 · ECQC — Zero-to-Five Feet IFWA**: Obeying the **IFWA Timing Rule** (controlling the near-side limb via `G` before drawing) and anchoring **Thumb Pectoral Index (`R`)** (*locked wrist, high elbow, flagged thumb*) inside wingspan — never **floating the gun** — transitioning to **Appropriate Extension** outside wingspan.
6. **Stage 06 · ECQC Grounded — The Horizontal Entangled Mess**: Ground-level camera (`0.46 m`), constant **Head & Hand Framing + Hip Escape (`G`)** off your back, **Modified Turkish Get-Up (`X`)** (upright, weapon-ready recovery on slick asphalt), or grounded IFWA rotating like a **tank turret** into Thumb Pectoral Index (`R`).
7. **Stage 07 · VCAST + Multi-Contact — The Parking Lot Pinch**: **Multiple Attacker Angle Dynamics** — 360° scanning (`Q/E`/mouse) + spatial footsteps to catch the flanker, never staying caught between two attackers trading shots, improving position and stacking both behind your sedan.

## Controls

- `WASD` + `Shift` (sprint) + Mouse Look / `Q` & `E` (360° scan)
- `1` Qualified Cooperation · `2` Reinforce Boundary · `3` Hard Stop
- `F` High & Compressed Fence · `Space` Default Position · `G` Frame / 2-on-1 / Head-Hand Hip Escape · `X` Disrupt / Modified Turkish Get-Up
- `C` OC Spray · `R` IFWA Thumb Pectoral Index / Appropriate Extension (satisfy Timing Rule via `G >= 72%` inside wingspan so the near-side limb doesn't foul your draw and you don't float the gun) · `T` Break Contact to Exit
- `M` Blind Unknown Contact Stress Drill (zero-spoiler randomized site & threat archetype) · `H` Controls Overlay
- `Tab` / `B` Switch Stage · `Esc` Pause, Scenario Chooser & Persistent Career Readiness Rank

## ShivWorks Pedagogy & Chronological Debrief

- **Reductive · Congruent · Binary**: Every stage models ShivWorks' core operating system (*Pressure · Posture · Position*) and clear primary/secondary binary strategies.
- **Moral · Legal · Technical Chronological Debrief**: Every evolution scores all 5 pillars, flags **Dual Monologuing**, **IFWA Timing Errors**, **Floating the Gun**, and unjustified force (*"Can you justify the draw?"*), and gives one concrete, ego-free **Next Rep** adjustment.
