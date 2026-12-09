# Case Study: AE86-style Benchmark for SVGS (unofficial research demonstration)

A second, independent use of SVGS: a **drivable car** (not a wearable) built procedurally with `EditableMesh` lofting, no Blender. It was done in a separate Roblox Studio baseplate (not the ReefCast project) by a different AI agent (Gemini + Roblox Studio MCP) following the SVGS method.

> **Unofficial research demonstration.** This is a technical benchmark of the SVGS method, not a product. It is not affiliated with, endorsed by, or sponsored by Toyota Motor Corporation. "Toyota", "Sprinter Trueno" and "AE86" are names/trademarks of their respective owners and are used only to describe the real car being studied. The car model itself and its build scripts are intentionally **not** distributed in this repo; the MIT license covers the SVGS code and scripts only, not the car design, and nothing here is cleared for commercial use of a Toyota replica.

> **Provenance / honesty.** The numbers below (angles, similarity scores, iteration notes) come from that session's own documentation. They were **not independently re-measured** for this repo. The reference images are **AI-generated** (green-screen "studio" renders), so they are not true orthographic photos or blueprints.

![Reference: AI-generated studio render, front-right 3/4](images/00-reference-front-right-3q.jpg)

*Reference images (green-screen panels) were generated with Google Gemini. License plates, emblems and badge text have been pixelated.*

## Pipeline (mapped to SVGS)

| SVGS step | What was done on the AE86 |
|---|---|
| 1. Reference | 11 AI-generated images: 1 cinematic + 10 green-screen studio views (front, rear, left, right, top, top-rear, four 3/4). |
| 2. Local frame / scale | Uniform scale `4.80 studs/m` → 20.184 × 7.800 × 6.408 studs (L×W×H), keeps real ratio and fits two R15 avatars. |
| 4. Volumetric grid | `20×20` grid, then `200×100` (0.10 stud) on the side view → read hood slope (~10.3°), windshield (~30.6°), fastback (~-18.7°), beltline (67–70% of height). |
| 3/5. Views + transparent inspection | XYZ rig with control spheres in Studio; transparent overlay against the reference. |
| 6. Audit | Silhouette comparison per view (front/side/rear/top) against the reference. |
| 8. Local correction | v1 → v12: boxy parts → lofted meshes, beltline fix, wheel-arch panda band, hollow tyres, 8-spoke wheels, pop-up lights, bumper trim tightened. |

![Side reference with measurement grid](images/03-reference-side-grid.jpg)

## New technique: multi-view silhouette carving (visual hull)

Added to SVGS from this case. Instead of eyeballing, all 10 views are turned into binary silhouette masks and a voxel grid is **carved**: a voxel survives only if it projects inside the silhouette in the views.

- Grid: `34 × 28 × 72 = 68,544` voxels; kept rule: inside **all 5 axis views** and **≥ 3 of 5 diagonal views**.
- Reported result: `33,584` solid voxels, `10,765` surface voxels. The script can export the hull as 36 Z-slices × 24 rays (a Luau ring table); that output file is intentionally not included in this repo.
- Rendered next to the model (cyan = carved hull, right = model `v12`):

![Visual hull vs model](images/01-visual-hull-vs-model.jpg)

What it was good for: a **volumetric sanity check** — roof line, windshield/fastback slopes, rear taper and beltline height matched the hull; one bumper trim corner stuck out and was pulled in (`3.74 → 3.56` front, `3.48` rear).

### Limits of this technique (read before reusing)
- A visual hull is an **upper bound**: it cannot carve concavities (wheel wells, cabin interior) and over-fills.
- The script normalizes each image to its **own bounding box** and treats the 3/4 views with an **orthographic** projection. Real perspective views will be off by a few percent; that is why 3/4 views only need ≥ 3 of 5 votes.
- AI-generated views are **not geometrically consistent** with each other, so the hull is blobby (visible in the cyan shape). Real photos or true ortho blueprints would carve much better.
- Resolution `~0.23 stud` per voxel: good for silhouette checks, not for panel gaps or trim.

## Results

Final model `v12` (`Workspace.AE86_Benchmark` in the Gemini session's baseplate): two seats (RHD driver + passenger), RWD drive script, flush pop-up headlights with `Motor6D` animation, panda two-tone band over the wheel arches, hollow 3D tyres with 8-spoke rims, brake discs and calipers.

![Final 3/4 front-right](images/02-final-3q-front-right.jpg)

Side-by-side reference vs model, four views (image files are named `v8` but were refreshed during later iterations):

| Front | Side |
|---|---|
| ![](images/04-compare-front.jpg) | ![](images/04-compare-side.jpg) |
| **Rear** | **Top** |
| ![](images/04-compare-rear.jpg) | ![](images/04-compare-top.jpg) |

## Files

| Path | Description |
|---|---|
| `scripts/svgs_10view_space_carving.ps1` | PowerShell + System.Drawing: chroma-key masks, voxel carving, surface export |
| `scripts/svgs_ref_grid.py` | Overlay measurement grid on a reference image |
| `images/` | Reference, hull comparison, final renders, 4-view comparisons |

The car's own build scripts live in the original Studio place and are **not** included here.

## Corrections this case fed back into SVGS
1. Added **multi-view silhouette carving** as an optional step (see `skill/SKILL.md`, step 3b).
2. Added a rule: **label references** (photo / blueprint / AI render) and do not trust AI renders for exact numbers.
3. Hull comparisons need **a fixed camera and the same normalization** for hull and model, otherwise scores are meaningless.
