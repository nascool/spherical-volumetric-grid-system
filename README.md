# Spherical Volumetric Grid System (SVGS)

**Author: Nugraha Andriawan** · English ([Ringkasan Bahasa Indonesia di bawah](#ringkasan-bahasa-indonesia))

A **100% code-only (Luau)** workflow and verification toolkit for building and fitting Roblox R15 3D wearables **without Blender**. Born out of necessity on a laptop that couldn't run Blender smoothly, SVGS was used in production for a personal Roblox fishing game (**ReefCast**) to build **106 verified outfit variants** (gloves, hats, vests/jackets, pants/waders, shoes/boots, plus procedural fishing rods and reels) that stay snug on R15 avatars — even during full run and jump animations.

> **Honest scope:** SVGS is a **parametric code workflow + automated fit audit**, not a Blender replacement for organic character sculpting or manual retopology. It is built for fast, lightweight, measurable Roblox wearables and gear.

---

## Why SVGS? (Compared to a Traditional Blender Pipeline)

| Dimension | Traditional Blender Pipeline | SVGS Script Pipeline (Luau) |
|---|---|---|
| **Iteration speed** | Edit mesh → UV → export `.fbx` → upload to Studio → test → repeat (minutes–hours per tweak) | Adjust numbers in Luau → sync/build → inspect in Studio (**seconds**). One builder + 6 procedural themes generates dozens of variants automatically. |
| **Hardware footprint** | Needs strong RAM/GPU to run Blender smoothly | Pure Luau scripts + Roblox Studio; **1 cloned `EditableMesh` per slot** + 0-EM detail parts. |
| **Ease of integration** | Re-rigging/caging per avatar proportion | Drop in the Luau modules; limbs are measured automatically via OBB (Oriented Bounding Box) and welded cleanly to R15 parts with zero manual rigging. |
| **Measurement precision** | Eyeballing proportions from ad-hoc camera angles | Exact stud measurements (fine 7× grid, 0.1-stud grid, local XYZ axes, 360° Fibonacci camera sphere, automated raycast audit). |

---

## Real Progression: From Script-Only Guessing to 106 Verified Variants

### Phase A — Script-Only Before Using Any Grid
At the beginning, wearables were coded by eye without a measurement grid. The real result showed immediate issues:
- Shoe width bloated to `1.39×` foot width, length `1.64×`, and the sole sunk `-0.233 stud` into the ground (`FloorGap = -0.233`).
- Flat boxy soles and collars created an oversized "clown shoe" silhouette.

![Phase A - Script only before grid](docs/images/00a-script-only-before-grid.jpg)

---

### Phase B — Measuring the Bare Avatar Foot with a 7× Fine Grid
First corrective step: **strip all outfits**, then overlay a 7× fine grid (`major yellow = 0.100 stud`, `minor cyan = 0.0143 stud`) directly on the bare R15 `RightFoot` + a green marker at `RightAnkle`.
- Exact measurements read directly from the avatar: `RightFoot = 0.721 × 0.820 × 1.243 stud`, sole-to-ankle height `0.471 stud`, and dorsal arch height per Z-slice (`0.328 → 0.471 → 0.718 → 0.820 → 0.796 → 0.717`).

![Phase B - Bare avatar foot on 7x fine grid](docs/images/00b-bare-foot-grid7x.jpg)

---

### Phase C — Transparent Shoe Mode Over the Bare Foot + Grid
Re-equipping the shoe in **transparent mode (`Transparency = 0.45`)** over the bare foot and fine grid revealed exact wall clearance around the toes, instep, and heel (`X = 1.17×`, `Z = 1.10×`, `FloorGap = -0.050`), allowing tight trimming so the boot hugs the avatar's real foot contour without oversizing.

![Phase C - Transparent shoe fit over bare foot and grid](docs/images/00c-transparent-shoe-grid7x.jpg)

---

### Phase D — The Four SVGS Stages (XYZ Grid + Fibonacci Camera Sphere)

#### Stage 0 — No Grid (Baseline Visual)
Viewing the assembled model with a normal camera: fast, but *"looks a bit big"* is guesswork rather than data.

![Stage 0 - No grid](docs/images/01-no-grid.png)

#### Stage 1 — Small 0.1-Stud Grid
A 0.1-stud grid centered on the limb mid-plane (yellow every 0.5 stud; blue every 0.1 stud) with a red wireframe box marking the exact R15 limb bounds (`src/FitDebug.luau`). Proportions become readable numbers.

![Stage 1 - Small 0.1-stud grid](docs/images/02-small-grid.png)

#### Stage 2 — Local XYZ Axis Grid
Three color-coded local axes (**X red**, **Y green**, **Z blue**) ticked every 0.5 stud in the limb's own local frame (not world space), eliminating front/side/top ambiguity across rotations and avatars.

![Stage 2 - Local XYZ grid](docs/images/03-xyz-grid.png)

#### Stage 3 — XYZ Grid + Fibonacci Camera Sphere & Adaptive Sampling (Full SVGS)
A sphere surrounds the item with evenly distributed **Fibonacci sphere** camera viewpoints (yellow) at uniform distance and FOV so no blind spots remain. Inside the volume, **adaptive quadtree sampling** places coarse cells on flat regions and dense cells near corners, joints, and seams; raycasts automatically flag uncovered limb skin (`FitAudit.Run`), and `Sweep` repeats the audit across run/jump poses.

![Stage 3 - XYZ grid + Fibonacci camera sphere](docs/images/04-xyz-sphere.png)

Key functions in `src/FitAudit.luau`: `SphereViews`, `Adaptive`, `BoxFaces`, `AuditBox`, `Run`, `Sweep`, `Orbit`. Headless pure-math test (Lune): `tests/FitAudit.check.luau`.

---

### Phase E — Final Verified Results in Roblox Studio (106 Variants)

All 5 outfit slots verified in Studio with default Roblox clothing stripped so any skin poke-through is immediately visible:

#### 1. Footwear & High Boots (Anatomic Foot Contour + Ankle Split)
Replaced boxy soles with an organic curved `footContourRing` + rounded oval sole pads, and split high boots at the ankle (`Foot` vamp 1 EM + `LowerLeg` calf shaft 0 EM) so ankle flex during Run/Jump never clips or hides boot parts.

| Side View | Back View |
|---|---|
| ![Boot side result](docs/images/05-result-side.jpg) | ![Boot back result](docs/images/06-result-back.jpg) |

#### 2. Male Full Set (Idle & Full Mid-Run Motion Test)
**Boonie Hat + Insulated Jacket + Cargo Pants + Wading Boots (`BlueCamo`)** with default clothes removed. Cloning the textured 1-EM pants tube onto `LowerTorso` and using rounded ball-joint caps on elbows/knees achieves **0% skin/butt/ankle poke-through during a full run stride**.

| Male Full Set (Idle 3/4) | Mid-Run Motion Check (Side-Back — 0% Clipping) |
|---|---|
| ![Male full set idle](docs/images/07-fullset-male-idle.jpg) | ![Male full set mid-run](docs/images/08-fullset-midrun.jpg) |

#### 3. Female Variants (64×64 Procedural Fabric + 16×16 Embroidered Badges)
Swapping cuts and procedural themes (`PinkPolka`, `CoralMermaid`, `LavenderQuilt`) produces Shorts, Waders, and 3-baffle quilted Overpants complete with bows, suspender clips, knee pads, and embroidered badges.

| Shorts (`PinkPolka`) | Waders (`CoralMermaid`) | Overpants (`LavenderQuilt`) |
|---|---|---|
| ![Shorts PinkPolka](docs/images/09-female-shorts.jpg) | ![Waders CoralMermaid](docs/images/10-female-waders.jpg) | ![Overpants LavenderQuilt](docs/images/11-female-overpants.jpg) |

---

## Case Study: Toyota AE86 (not a wearable)
SVGS also guided a drivable car built from `EditableMesh` lofts, using 10 reference views, a `200×100` grid and a **multi-view silhouette carving** check. Details, images, limits and scripts: [`case-studies/ae86/`](case-studies/ae86/README.md).

![AE86 final](case-studies/ae86/images/02-final-3q-front-right.jpg)

---

## Core Geometry & Motion Rules Learned
1. **Snug + organic over boxy R15 limbs:** R15 feet/hands have sharp box corners. For closed boots and gloves, hide the underlying `Foot`/`Hand` while equipped (storing original transparency in an attribute and restoring on unequip) so the outer shell stays sleek and convex rather than oversized.
2. **Avoid stiff boxy joints:** Use soft superellipse profiles with rounded ball-joint caps at shoulders, elbows, hips, and knees so limbs bend smoothly during run/jump animations.
3. **Articulate across joints:** Split high boots at the ankle (`Foot` + `LowerLeg`), and weld a textured pelvis wrap directly to `LowerTorso` so hips/butt never poke out while running.
4. **Numbers before pictures, pictures before claims:** Measure actual OBB dimensions first, then verify visually in Studio with default avatar clothing stripped.

---

## Assets Produced (ReefCast — 106 Outfit Variants)
All generated procedurally in Luau with 6 seamless `64×64` fabric/leather patterns and 6 `16×16` embroidered pixel-art badges:
- **Gloves:** 14 items (L/R pairs, 0-EM cuffs, fishing-rod grip channel)
- **Slot 1 — Hats:** 14 variants (Boonie, SunHat, BaseballCap, Beanie — Male & Female)
- **Slot 2 — Vests & Jackets:** 30 variants (Vest, Rain, Wading, Anorak, Insulated × 6 themes)
- **Slot 3 — Footwear:** 24 variants (Swallow, Boat, Deck, Wading × 6 themes)
- **Slot 4 — Pants & Waders:** 24 variants (Cargo, Shorts, Waders, Overpants × 6 themes)
- **Fishing Gear:** Procedural Rods (Tier 1–5), Reels, Lines, and Hooks.

Full chronological breakdown in [`HISTORY.md`](HISTORY.md).

---

## Repository Contents
| Path | Description |
|---|---|
| `src/FitAudit.luau` | Fibonacci camera sphere, adaptive quadtree grid, raycast clipping audit, pose sweeps |
| `src/FitDebug.luau` | 0.1-stud grid + local XYZ axes + limb wireframe box in Studio |
| `src/SmoothMeshBuilder.luau` | Lofted ring & tube builder → Roblox `EditableMesh` |
| `tests/FitAudit.check.luau` | Standalone pure-math test (runs headless in Lune) |
| `skill/SKILL.md` | Reusable skill guide for AI coding agents |
| `examples/` | Real production scripts from ReefCast (`SmoothFishingApparel.luau`, `SmoothOutfitVisual.luau`, `PatternTexture.luau` (32×32 mermaid emblem) — depends on project modules, not standalone) |
| [`case-studies/ae86/`](case-studies/ae86/README.md) | Second case study: drivable Toyota AE86 with multi-view silhouette carving (visual hull), images and scripts |
| `docs/OUTFIT-PRINCIPLES.md` | Fit, geometry, motion, visual, and verification checklist |
| `docs/images/` | 14 real progression photos from script-only before grid → 7× bare-foot grid → transparent fit → 4 SVGS stages → final 106-variant results |
| [`HISTORY.md`](HISTORY.md) | Date-by-date development log |

---

## Limitations (Honest Notes)
- **Roblox client `EditableMesh` cap (~6–8 live meshes):** In pure runtime procedural mode, wearing 4 outfit slots + a procedural rod/reel simultaneously already approaches the client cap. For large-scale production (all 5 slots + rod across many players), bake/upload the generated meshes to Roblox `MeshId` assets (0 live `EditableMesh`es).
- **Hiding underlying `Foot`/`Hand`:** Not intended for games relying on standard Roblox Layered Clothing on those limbs.
- **Raycasts read `CollisionFidelity=Box`:** Clipping audits inspect collision boxes rather than micro-chamfers.
- **Originality note:** Spherical cameras, adaptive quadtrees, and raycast audits are standard graphics techniques; the contribution here is their **practical integration into a code-only Luau workflow for Roblox wearables without Blender**.

## License
MIT (see [`LICENSE`](LICENSE)) — Copyright (c) 2026 **Nugraha Andriawan**.

---

## Ringkasan Bahasa Indonesia
**Spherical Volumetric Grid System (SVGS)** adalah alur kerja dan alat audit **100% dari kode Luau tanpa Blender** untuk membangun outfit & gear karakter R15 Roblox — **lebih cepat** (iterasi hitungan detik), **lebih ringan** (berjalan di laptop ringan, 1 `EditableMesh` di-clone per slot), dan **mudah diimplementasikan** (auto-fit OBB limb). Repo ini mendokumentasikan perjalanan nyata lengkap dari hanya script sebelum grid, ukur kaki asli pakai grid 7×, mode sepatu transparan, 4 tahap SVGS, hingga **106 varian outfit terverifikasi** di Roblox Studio (termasuk uji gerak lari dengan 0% kulit/pantat tembus).
