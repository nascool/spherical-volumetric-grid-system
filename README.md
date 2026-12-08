# Spherical Volumetric Grid System (SVGS)

**Build Roblox 3D assets from code, no Blender, and prove they fit the avatar with numbers.**
By **Nugraha Andriawan**

![final result](docs/images/07-fullset-male-idle.jpg)

## 30-second summary
- **Problem:** the author's laptop can't run Blender, yet the game needs many outfits and gear pieces that fit an R15 avatar.
- **Solution:** models are built with Luau scripts, then inspected with a **grid, XYZ axes and a camera sphere**, plus an automatic clipping audit.
- **Result in a personal project (ReefCast):** 106 outfit variants (gloves, hats, jackets, pants, footwear) plus fishing rods and reels. Decent, with some fixes still needed ([see limitations](#honest-limitations)).
- **Not:** a replacement for Blender sculpting, retopology, manual UV, or rigging.

**Contents:** [Pipeline](#pipeline) · [The 6-step journey](#the-6-step-journey) · [Shape rules](#shape-rules) · [Results](#results) · [Assets](#generated-assets) · [Repo layout](#repo-layout) · [Limitations](#honest-limitations)

---

## Pipeline
```mermaid
flowchart LR
  A[Script only] --> B[Measure the limb<br/>on a fine grid]
  B --> C[Item made transparent<br/>over the grid]
  C --> D[Grid + XYZ axes]
  D --> E[XYZ + camera sphere<br/>+ adaptive grid]
  E --> F[Automatic clipping audit<br/>+ run/jump sweep]
  F -->|gaps found| C
  F -->|0 gaps| G[Save snapshot]
```

## The 6-step journey
Each step fixes a weakness of the previous one.

### 1. Script only, no grid
Sizes are guessed by eye. Real outcome: boots **1.39x** the foot width, **1.64x** its length, soles sinking into the floor (`FloorGap = -0.233`), boxy "clown shoe" shapes.
**Weakness:** no numbers, so no idea how wrong it is.

![script only](docs/images/00a-script-only-before-grid.jpg)

### 2. Measure the avatar's foot on a fine grid
All outfits removed; a 0.1-stud grid (down to 0.0143) is placed on the real foot. Measured: `RightFoot = 0.721 x 0.820 x 1.243 studs`, heel-to-ankle `0.471`, and instep height per slice.
**Weakness:** the foot size is known, but not how well the boot fits.

![bare foot grid](docs/images/00b-bare-foot-grid7x.jpg)

### 3. Make the boot transparent over the grid
The boot is put back at 0.45 transparency over the foot and grid, so the gap between boot skin and foot is visible. The boot is slimmed accordingly (X `1.17x`, Z `1.10x`, `FloorGap = -0.050`).
**Weakness:** one viewing angle only, and no clear axes.

![transparent boot](docs/images/00c-transparent-shoe-grid7x.jpg)

### 4. Small grid plus a true-size box
A 0.1-stud grid on the limb's centre planes (yellow every 0.5, blue every 0.1) and a **red box = the real limb size**. The item's deviation from the red box can be read directly (`src/FitDebug.luau`).

| No grid | With small grid |
|---|---|
| ![](docs/images/01-no-grid.png) | ![](docs/images/02-small-grid.png) |

### 5. Grid with XYZ axes
**X red, Y green, Z blue**, ticks every 0.5 stud, in the limb's own local frame (not world axes). "Front", "side" and "top" become unambiguous and results are comparable across avatars.

![xyz grid](docs/images/03-xyz-grid.png)

### 6. XYZ grid + camera sphere (full SVGS)
Yellow dots are camera positions spread evenly over a sphere (**Fibonacci sphere**), all looking at the centre with the same distance and FOV, so no angle is missed. Inside that volume an **adaptive grid** (quadtree) uses fine cells only at corners, seams and gaps. Then **raycasts** hit the limb surface: any cell not covered by the item is a gap or poke-through. `Sweep` repeats this in run and jump poses.

![xyz + sphere](docs/images/04-xyz-sphere.png)

Functions in `src/FitAudit.luau`: `SphereViews`, `Adaptive`, `BoxFaces`, `AuditBox`, `Run`, `Sweep`, `Orbit`. Test without Studio: `lune run tests/FitAudit.check.luau`.

---

## Shape rules
1. **Snug + round = replace the original part.** R15 limbs are box-cornered. A round shell that covers their corners is always oversized (a superellipse with n=3 needs k >= 1.17). Fix: hide the original part while the item is worn (store its value in an attribute, restore on removal), build a true oval at the limb's own size (k about 1.0-1.05), and add a skin-colour cylinder above the cuff. Used for the foot (`Foot`), hand (`Hand`) and calf (`LowerLeg`) of high boots.
2. **Convex, not boxy.** Barrel profile (+4-6% at mid-height, never waisted), flared cuffs, rounded ends at elbows and knees.
3. **Follow the joints.** Pieces that bend are welded to the limb that bends; the pelvis is welded to `LowerTorso`.
4. **Numbers before claims.** Item vs limb <= +5% per axis, exposed cells = 0, vertices inside a held object = 0. Full rules: [`docs/OUTFIT-PRINCIPLES.md`](docs/OUTFIT-PRINCIPLES.md).

## Results
Default clothes removed so every skin gap is visible.

| Boot, side | Boot, back |
|---|---|
| ![](docs/images/05-result-side.jpg) | ![](docs/images/06-result-back.jpg) |

| Male set, idle | Male set, running |
|---|---|
| ![](docs/images/07-fullset-male-idle.jpg) | ![](docs/images/08-fullset-midrun.jpg) |

| Shorts `PinkPolka` | Waders `CoralMermaid` | Overpants `LavenderQuilt` |
|---|---|---|
| ![](docs/images/09-female-shorts.jpg) | ![](docs/images/10-female-waders.jpg) | ![](docs/images/11-female-overpants.jpg) |

No skin or hip poke-through is visible in these photos. That is an observation on the photos taken, not a guarantee for every pose.

## Generated assets
All procedural from script, with 6 fabric textures (64x64) and 6 embroidered badges (16x16).

| Slot | Count | Contents |
|---|---|---|
| Gloves | 14 | 7 models x left/right, rod-grip channel |
| Hats | 14 | Boonie, SunHat, Cap, Beanie (male and female) |
| Jackets/vests | 30 | Vest, Rain, Wading, Anorak, Insulated x 6 themes |
| Footwear | 24 | Swallow, Boat, Deck, Wading x 6 themes |
| Pants/waders | 24 | Cargo, Shorts, Waders, Overpants x 6 themes |
| **Total outfits** | **106** | plus rods (tier 1-5), reel, line, hook |

Development history by date: [`HISTORY.md`](HISTORY.md).

## Repo layout
| Path | Contents |
|---|---|
| `src/FitAudit.luau` | camera sphere, adaptive grid, clipping audit, pose sweep |
| `src/FitDebug.luau` | 0.1-stud grid and limb box in Studio |
| `src/SmoothMeshBuilder.luau` | ring loft and tube to `EditableMesh` |
| `tests/FitAudit.check.luau` | pure-math test (Lune) |
| `skill/SKILL.md` | skill for AI agents |
| `examples/` | production code from ReefCast (needs the project's modules, not standalone) |
| `docs/` | outfit principles and 14 photos |

## Honest limitations
- **`EditableMesh` budget:** a Roblox client holds only about 6-8 live meshes. For many players wearing full sets, bake the meshes and upload them as `MeshId` assets. Whether code-built meshes survive publishing is untested.
- **Original parts are hidden** (foot, hand, calf): not suitable if the game uses Layered Clothing on those parts.
- **Raycasts read the collision box** (`CollisionFidelity=Box`), not chamfered corners.
- **Not fully tested:** the barrel-profile boot (code is in, not photographed yet) and the jump-pose `Sweep` for all variants.
- **Originality:** camera spheres, quadtrees and raycast audits are standard techniques. Only their integration for building and checking Roblox wearables from code is new here.

## License
MIT, in the name of **Nugraha Andriawan** ([`LICENSE`](LICENSE)).
