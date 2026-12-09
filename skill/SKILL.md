---
name: spherical-volumetric-grid-system
description: Spherical Volumetric Grid System (SVGS) - a general method to model, inspect, fit and verify any 3D item built from code for Roblox or similar engines (outfits, boots, gloves, fishing rods, reels, props, vehicles, characters). Combines spherical multi-angle cameras, an adaptive volumetric grid, transparent inspection, automatic clipping/gap detection, motion/pose sweeps and local correction. Use when an item must fit a body or another object snugly, look organic (convex, not boxy), and never clip.
author: Nugraha Andriawan
---

# Spherical Volumetric Grid System (author: Nugraha Andriawan)

Applies to ANY item that must sit on, wrap or attach to another object: wearables, held tools (rod, reel), props, add-ons. Outfit specifics live in `shared/Modeling/_references/OUTFIT-PRINCIPLES.md`.

## Pipeline
1. **Reference** - 3-5 real traits (shape, proportion, 2 signature details), match the reference STYLE (voxel / low-poly / smooth).
2. **Local frame** - build in the host's oriented bounding box; scale by host half-extents / default half-extents; weld rigidly. Never hard-code one avatar's or object's size.
3. **Spherical views** - cameras on a Fibonacci sphere around the item (front/back/left/right/top + diagonals), same distance and FOV every time (`FitAudit.SphereViews`, `Orbit`).
   3b. **Multi-view silhouette carving (optional, for items built from reference images)** - turn each reference view into a binary mask, carve a voxel grid (keep a voxel only if it lies inside the mask in all axis views and most diagonal views). The visual hull is an UPPER BOUND (cannot carve concavities) used as a sanity check of silhouette/slopes, not as geometry. Label every reference (photo / blueprint / AI render); AI renders are not geometrically consistent, so never take exact numbers from them. Normalize hull and model identically before comparing. See case-studies/ae86.
4. **Volumetric adaptive grid** - XYZ grid over the host; coarse cells where the surface is smooth, split (quadtree/octree) only where coverage changes or curvature is high (`FitAudit.Adaptive`, `BoxFaces`).
5. **Transparent inspection** - make the host/item semi-transparent, compare grid + sphere views against the solid view; read proportions as numbers (item vs host % per axis).
6. **Automatic clipping/gap audit** - raycast the host surface (and the item vs held objects): exposed cells = gaps, vertices inside = clipping; target 0 (`FitAudit.Run`, with `yMax` cutoff).
7. **Motion/pose sweep** - idle, walk, run, jump, held/animation states; re-run the audit per pose (`FitAudit.Sweep`).
8. **Local correction** - fix only the failing region (ring scale, seam, filler part), then re-run 3-7. Report numbers, not impressions.

## Shape rules
- **Snug + round = replace the host part.** If the host is box-cornered (R15 limbs), a round shell covering its corners needs k >= inset * 2^(1/n) (n=3: 1.17, n=6: 1.04) = oversized. Hide the host part while worn (keep original value in an attribute, restore on removal) and build a true oval (k ~1.0-1.05) plus a skin-colour filler.
- **Convex, not boxy:** barrel profile (+4-6% at mid-height, never a waist), superellipse n ~2.3, rolled/flared cuffs, no flat panels or corner poles.
- Report: item vs host <= +5% per axis, body vs foot <= +8%, exposed cells 0, vertices inside held object 0.

## Studio hygiene
ClockTime 14 for screenshots; drive the camera from a RenderStepped binding; remove default pants/shirt before judging fit; never Destroy a live EditableMesh; <= 8 live EMs per client; long tests in `task.spawn`.

Code: `shared/Modeling/FitAudit.luau`, `FitDebug.luau`; check: `tests/FitAudit.check.luau`.
