# History

Dates are 2026 (Roblox project **ReefCast**, author: **Nugraha Andriawan**).

## 2026-12-07 — Foundations & First Grid
- Built code-only modelling kit (`MeshKit` / `SmoothMeshBuilder` loft, tube, mirror) tested headless in Lune and verified in Studio runtime.
- Measured hard Roblox client limit: ~6–8 live `EditableMesh`es per client; destroying a template erases its clones → architectural rule: **never destroy templates, 1 `EditableMesh` per slot/pair, clone L/R**.
- **Gloves (14 items):** OBB fit scaled by measured hand half-extents, 0.1-stud `FitDebug` grid + red limb box, grip channel for fishing rod.

## 2026-12-08 (Morning) — SVGS Audit & Footwear Overhaul
- Added spherical camera views (`Fibonacci` sphere), adaptive grid (`quadtree`), and automatic raycast clipping audit (`src/FitAudit.luau` + headless Lune check `tests/FitAudit.check.luau`).
- **Footwear "clown shoe" & motion fix (Slot 3 — 24 variants: Swallow, Boat, Deck, Wading × 6 themes):**
  - Measured bare R15 `RightFoot` vertices on a 7× fine grid (`0.0143 stud`).
  - Replaced boxy soles with organic `footContourRing` + curved oval sole pads.
  - Split high boots (`Deck`, `Wading`) at the ankle (`Foot` vamp 1 EM + `LowerLeg` calf shaft 0 EM) so ankle bend during Run/Jump never clips or swallows boot parts.
  - Verified in Studio (Idle, Mid-Run, Mid-Jump) → **APPROVED & snapshotted**.

## 2026-12-08 (Afternoon) — Jackets, Pants/Waders, & Full 106-Variant System
- **Slot 1 — Hats (14 variants):** Boonie, SunHat, BaseballCap, Beanie (Male & Female) with 64×64 procedural patterns & 16×16 embroidered pixel-art badges → **APPROVED**.
- **Slot 2 — Vests & Jackets (30 variants: Vest, Rain, Wading, Anorak, Insulated × 6 themes):**
  - Added tapered ball-joint caps on sleeves (`UpperArm` + `LowerArm`) to eliminate stiff boxy elbow edges.
  - Added `LowerTorsoHipWrap` welded to `LowerTorso` so butt/hips never poke out during Walk/Run → **APPROVED & snapshotted**.
- **Slot 4 — Pants & Waders (24 variants: Cargo, Shorts, Waders, Overpants × 6 themes):**
  - Built 1 `EditableMesh` leg tube cloned & scaled onto `LowerTorso` (seamless textured pelvis wrap, 0 extra EM), `UpperLeg`, and `LowerLeg`.
  - Verified in Studio with default avatar clothes stripped: Male Cargo Full Set Idle + Mid-Run (**0% butt/leg/boot poke-through**), Female `Shorts PinkPolka`, `Waders CoralMermaid`, `Overpants LavenderQuilt` → **APPROVED & snapshotted**.
- **Gloves Cuff 0-EM Optimization & In-Game Bag (`TAS [B]`):**
  - Converted Glove wrist cuff to 0-EM `Part` (cutting Gloves from 4 EM → 2 EM).
  - Integrated all 106 outfit variants into server-authoritative Player Bag (`TAS [B]`), Equipment Shop, starter kit (Sandal Jepit + Celana Pendek + Pancing Ranting + Reel Kayu), and 10s free default delivery.
  - All 444 Lune tests passing, `selene` 0 errors, `.rbxlx` rebuilt.

## Next (Production Scaling)
- Bake/upload generated meshes as Roblox `MeshId` assets to remove the client runtime `EditableMesh` cap completely when many players wear full 5-slot sets + rods simultaneously.

## Boot fit iterations (2026-12-08, detail)
Owner feedback rounds on the brown Deck boot: too big, sole too tall, sides boxy (convex preferred), then "still too big, not snug on the skin, ugly boxy side".
Root cause: the R15 `LowerLeg` is a box-cornered MeshPart, so any round shell that covers its corners must be 1.1-1.4x oversized.
Iterations: rounded-rect shaft, oval, superellipse with pillow and corner seams, then **hide the real `LowerLeg`, snug barrel-profile shell (k about 1.0-1.05) plus a skin-colour cylinder above the cuff**.
Last verified in Studio: the snug-oval version (shaft +3%/+2% over leg, body +8% over foot). The barrel profile is in `examples/` but was not photographed before the Studio connection dropped.

## 2026-12-09 - AE86 case study
- Added case-studies/ae86 (drivable car, 10-view silhouette carving / visual hull, 200x100 grid).
- SVGS skill: new optional step 3b (multi-view carving) with limits; references must be labelled (photo / blueprint / AI render).
- Synced examples/ with the latest Wading boot (hidden limb + convex barrel shaft) and the 32x32 mermaid emblem (PatternTexture.luau added).
