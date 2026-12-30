# ShivWorks Video-Derived Body Movement & Rig Reference

Biomechanical motion and rig calibration recorded directly from official `@shivworks` YouTube training footage (`https://www.youtube.com/@shivworks/videos`) to ground Bones/Blood skeletal poses, hand grips, and combat transitions in real force-on-force movement.

## Source Videos Audited

| Video ID | Title | Key Timestamps Analyzed | Primary Rig Takeaway |
|---|---|---|---|
| `NPaGEwfV8H4` | *The best way to keep someone off you* | `0:42`, `1:18` | Forward-driving boxing-jab knife thrust ("penetrate with the length of the blade"): tucked elbows, hip weight forward, blade aligned forward-straight along the forearm punch vector with off-hand check. |
| `SR8cQu-nE7w` | *What if they take your tool?* | `0:24`, `0:48` | Pre-contact MUC stance uses a wide staggered athletic split (`~shoulder-width+`, rear foot back & turned out, slight hip hinge, sloped relaxed shoulders, hands near thighs ready to rise). Ground entanglement drops hips heavy over the pinned torso with wide base and chest/arm posting. |
| `yo6hKEBfFms` | *Don't run from a knife - Do this first* | `0:20` | Close-quarters knife clinch drops defender's level (`8–10 cm`), angles hips/chest off-center (`~16°`) to fight for outside/back-take position, tucks chin into lead shoulder pocket (head offset to the side, never nose-to-nose), and clamps 2-on-1 tight at solar-plexus/waist height. |
| `-EFrDzVNy7o` | *The Clinch Pick* | `3:15` | Compact reverse/forward grip retention close to the torso with naturally sloped relaxed clavicles and elbows tight to ribs. |
| `JAzyhJNNM9Q` | *The Ambush* | `0:20` | Sudden predatory approach closes distance tightly with subtle chin-down forward stalk and minimal telegraphed arm flare. |

## Concrete Rig Updates Mapped to Blood Modules

1. **Wide Athletic Pre-Contact MUC Base (`games/shivworks/observer.blood` — `.Neutral`)**
   - Replaced narrow parallel stance with staggered athletic foot split (`FOOT_X = 0.068/0.075`, `FOOT_Z = +0.095/-0.095`, rear `FOOT_YAW = 16°`, subtle `HIP_Y = -0.022`, `HIP_LEAN = 2.0`, `SPINE_LEAN = 2.2`, relaxed elbows `16°/20°` with inward-turned palms).
2. **Off-Center Chin-Tucked Vertical Clinch (`games/shivworks/observer.blood` — `.Frame2on1`, `combat_motion.blood` — `.ClinchGrapple`, `rules.blood`)**
   - Defender drops level (`HIP_Y = -0.085`), angles hips/torso off-center (`HIP_TURN = -16°`, `SPINE_TURN = 10°`), tucks chin down toward lead shoulder (`HEAD_NOD = 7°`, `HEAD_TILT = -6°`) to protect the jaw and keep heads cleanly offset in clinch, while planting both feet flat (`LEG_IK = 1.0`, `FOOT_Y = 0.0`, `MIN_BODY_SEP = 0.84`).
3. **Craig Douglas Straight-Thrust Knife Vector & Deep Palm Seat (`games/shivworks/shivworks.blood` — `anatomical_blade_transform`, `hand_physics.blood` — `.BladeGrip`)**
   - Seated `knife.txt` deep inside the curled palm cavity (`seat_p = hand_w + 0.49 * along + 0.44 * curl`) so all 4 curled fingers visibly wrap over the hilt with thumb locked ulnarly across the index/middle phalanges.
   - Aligned the standing thrust blade vector forward-upward along the boxing-jab drive axis (`(-0.14, 0.42, -0.90)` forward drive with slight upward visibility) rather than an upright candle hold.
4. **Natural Sloped Shoulders (`games/shivworks/combat_motion.blood` — `tuck_walking_arms`)**
   - Dropped clavicles (`anim.CLAVICLE`, `-4.5°` chest-space depression) prior to gentle upper-arm adduction so approaching & conversational rigs hold real human shoulder slope instead of inflated linebacker pads.
