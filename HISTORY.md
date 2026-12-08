# History

Dates are 2026 (Roblox project "ReefCast").

## 2026-12-07 - Foundations
- Code-only modelling kit (MeshKit/EditableMesh loft, tube, mirror) tested headless in Lune; Studio runtime check passed.
- Hard limit measured: ~8 live EditableMeshes per client; destroying one erases clones -> never destroy, one mesh per body part, clone L/R.
- Gloves: OBB fit (scale by limb half-extents), 0.1-stud `FitDebug` grid + red limb box, claw/fist grip + rod simulation.

## 2026-12-08 - Outfit set
- Procedural tiles (6 patterns, 64x64) + embroidered badges (6, 16x16).
- Gloves (7 variants x L/R), hats, jackets, pants (incl. waders/shorts/over-pants), 24 shoes (Swallow, Deck, Wading, Boat x 6 themes), rods, reel/line/hook.
- Snapshots of each approved set kept under `_snapshots/<name>-<date>/` in the source project.

## 2026-12-08 - Boots, "clown" fix, SVGS added
- Brown Deck boot looked like a clown (boxy shaft, tan/white sole, mismatched colours): recoloured, lower sole (0.15 H), smaller body (+5%/+4% over foot).
- Added the three missing capabilities: spherical camera views (Fibonacci), adaptive grid (quadtree), automatic clipping audit -> `FitAudit.luau` + Lune check.
- Feedback rounds (owner): too big -> sole too tall -> sides boxy ("cembung" preferred) -> still too big, not snug on skin, ugly boxy side.
- Root cause: R15 lower leg is a box-cornered MeshPart; a round shell covering its corners must be ~1.1-1.4x oversized. Iterations: rounded-rect -> oval -> superellipse + pillow + corner seams -> **hide the real leg, snug oval/barrel shell + skin filler** (current).
- Last verified in Studio: snug-oval version (shaft +3%/+2% over leg, body +8% over foot). Barrel profile coded and linted, **not yet photographed** (Studio connection dropped).
- Skill `spherical-volumetric-grid-system` written (author Nugraha Andriawan); principles updated (section 7).

## Next
- Photograph barrel version; run `FitAudit.Sweep` on run/jump; check other colours and female variants; rebuild `.rbxlx`.
