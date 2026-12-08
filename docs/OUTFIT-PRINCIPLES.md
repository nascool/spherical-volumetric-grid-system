# Outfit principles (ReefCast) - every model must follow these

Origin: the claw glove (`glove-claw-rod-REFERENCE.md`) was approved by the user ("pass") on 2026-12-07 and became the standard.
Rule from the user: ANY outfit (military glove, pink pattern glove, hat, jacket, boots...) must follow the same principles as the passed glove. A variant changes the LOOK, never the principles.

## 0. Process (how to work)
1. Analyze first, propose second, build third. Never guess a shape/direction; the user stopped every guess so far.
2. Reference images: RIGHT = shape only; WRONG = scale + position are right (adapt inside that footprint). Measure references on a grid (ratios of one named width W), not by eye.
3. Numbers before pictures, pictures before claims: measure (vertices, envelope, deviation), then screenshot, then report. Send screenshots to the user (SendUserFile); say honestly what is not verified.
4. One decision at a time; decisions that change game feel (e.g. Cast) are the user's call - ask, don't slip them in.

## 1. Fit
- Build in the limb's OBB frame (mesh oriented bounding box, `getMeshOBB`), scale by that limb's half-extents / the default R15 half-extents. Never hard-code one avatar's size (hands/feet differ a lot between bodies).
- Weld rigidly (WeldConstraint) to the real limb: pieces that bend (forearm band/cuff) to the limb they wrap, the rest to the part they sit on. Size a cuff from the WRAPPED limb's OBB (`armHalf * 1.05`, `rrect` corner radius `0.16 * min` so 45 deg corners > `armHalf` without looking boxy), keep it slim (`-0.14..+0.18`, `SmoothPlastic`, `Reflectance = 0`), and centre it on the wrapped limb's own axis at the forearm bottom (`math.min(wristInArm.Y, -armHalf.Y + 0.06)`).
- Footprint stays inside the WRONG box (limb box * 1.06) except where a held object forces otherwise - then report the overshoot in numbers.
- The real body part under an item that fully replaces it is hidden while worn and restored on removal (`GloveHandT`); no skin may show, no part may be left hidden after unequip.

## 2. Geometry
- No penetration of held/touching objects: 0 vertices inside the rod cylinder (radius + 1 cm clearance); carve grooves, don't hide intersections.
- Parts that belong together are attached (roots buried in the parent block). No floating rings, thin stems, or gaps between parts that touch in the reference. Without a held object, keep full palm thickness inside the WRONG box (`f = 0.86`) so thumb/fingers root into the palm with 0 gap; keep loft rings strictly monotonic in Y (never emit rings below `PB` when switching modes); near the wrist (`y >= -0.17`), blend back-slab `f -> 1.0` and stop the body at `y = 0.00` (`k = 0.68`) so 0 pixels poke above/outside the cuff on all 4 sides and 0 forearm underside shows.
- Fingers/straps that sit side by side: pitch = bar width (touching). Only anatomically separate parts (thumb) are apart.
- Smooth, readable silhouette: corner radii not boxy, dense rings where a groove/curve passes, parallel-transport frames for tubes (no twisting).
- Builders keep their EditableMesh referenced (`alive`); tools that capture builders must destroy captured meshes (EditableMesh budget).

## 3. Motion
- The item follows the limb and the held object in EVERY animation. Test: Idle, Hold, Reel, Bite, Cast, pulls LEFT/RIGHT/DOWN/UP, jerk (fast changes), walk, jump, and the no-item state.
- Held objects keep a fixed pose in the limb frame where possible (Option A: the wrist follows the rod angle; rod fixed at (0, 0.707, -0.707) in the hand frame). Measure deviation (target <= 0.5 deg) per state.
- Known exception to resolve with the user: Cast exceeds the wrist clamp (40 deg off).
- Removing the item restores the original look and behaviour (no leftovers).

## 4. Look (the ONLY thing a variant may change)
- Colour, material, pattern/motif, band/cuff styling, bar thickness within +-15%, corner radius, small decorations (stitching, pads, logos of our own game).
- Keep contrast between sleeve/cuff and body (cuff darker than glove in the reference).
- Patterns/motifs: original designs only. Do NOT copy a real brand's logo, monogram or trademarked motif (e.g. Prada); an "in the style of luxury / high-fashion" pattern in our own motif is fine. Texture method for patterns (EditableImage -> SurfaceAppearance ColorMap vs vertex colours) must be proposed to the user before building.
- Military / tactical / luxury variants keep the same construction and acceptance numbers; only silhouette details differ (e.g. knuckle guards add volume OUTSIDE the clearance cylinder and inside the WRONG box).

## 5. Acceptance checklist (run before showing the user)
1. Vertices inside the held object: 0.
2. Envelope vs WRONG box: numbers reported (overshoot per axis).
3. Same-camera pair: grid + transparent vs solid (side view of the limb OBB frame, FOV 5, dist 30) and end-on view with circles for round objects.
4. Motion matrix (section 3) with deviation numbers; screenshots of at least Hold, Reel+pull, Bite/Cast.
5. No-item state test (item removed -> original limb back, held object still follows).
6. Real arm visible check (not only transparent harness views): the item must look right in the normal game view.
7. Snapshot the approved files in `_snapshots/<name>-<date>/` and update/point the reference doc.

## 6. Tooling notes
- Studio harness `FitHarness` (Studio-only ModuleScript, not in repo): camera + grid + red WRONG box locked to the limb OBB frame every RenderStepped; `H.view(dir, hand, dist, fov)`, `H.grid(axis, hand)`, `H.state`, `H.pull`. Hide the OTHER side's item or it looks like an offset bug. Passing a nonexistent hand name to `H.view` disables its camera so you can drive your own.
- Studio sync: either `rojo build -o build/ReefCast-dev.rbxlx default.project.json` when Studio is closed, or live MCP `robloxstudio` (`@chrrxs/robloxstudio-mcp@3.5.0`) via `eval_client_runtime` / `solo_playtest` / `capture_screenshot`. Keep `windows-mcp` off after setup.
- Playtest eval calls time out at 25 s: run long tests in `task.spawn`, store results in `_G`, read them afterwards.

## 7. Footwear / boots (lessons 2026-12-08, Deck brown boot)
- Snug beats padded: a shell over a box-cornered R15 limb can't be both round and snug (superellipse needs k >= inset * 2^(1/n) to cover corners: n=3 -> 1.17, n=6 -> 1.04). Fix by the section-1 rule: HIDE the covered limb (`BootFootT`, `BootLegT`, restored in `ClearAll`) and build a true oval on the limb's own half-extents (k ~ 1.0-1.05); add a skin-colour cylinder for the limb stretch above the cuff.
- Convex, not boxy: side profile must bulge (barrel, widest at mid-height, +4-6%), never waist inward; no flat panels, no corner "poles". Rolled/flared cuff on top.
- Proportion numbers to report: shaft vs limb (target <= +5% per axis), body vs foot (<= +8%), sole stack <= ~20% of boot height.
- Clipping audit (`shared/Modeling/FitAudit.luau`): spherical camera views (`SphereViews`/`Orbit`), adaptive quadtree sampling (`Adaptive`) of the limb surface, raycast coverage by item parts (`Run`, with `yMax`), pose sweep (`Sweep`: run/jump). Exposed cells must be 0 before the hide-limb fallback is used. Test: `tests/FitAudit.check.luau`.
- Studio capture gotchas: set `Lighting.ClockTime = 14` (night = black frame); drive the camera from a RenderStepped binding (Custom camera overrides one-off sets); remove default pants/shirt before judging fit.
