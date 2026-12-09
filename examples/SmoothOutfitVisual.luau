--!strict
-- R15 attach layer for SmoothFishingApparel (owner's Gemini+DeepSeek package, 2026-12-07).
-- Named SmoothOutfitVisual to avoid confusion with shared/OutfitVisual.luau (voxel v4, wired to OutfitClient).
-- Imported glTF meshes come in Z-flipped, hence RotationDeg Y=180 on every spec (tuned on an R15 dummy, 2026-12-07).
-- Prefers pre-baked templates in ReplicatedStorage.BakedFishingApparel (Clone, no EditableMesh quota); else builds procedurally.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AssetService = game:GetService("AssetService")
local SmoothFishingApparel = require(script.Parent.Samples.SmoothFishingApparel)
local ApparelData = require(script.Parent.SmoothApparelData)
local PatternTexture = require(script.Parent.PatternTexture)

local OutfitVisual = {}

export type EquipSlot = "Headgear" | "Torso" | "LeftArm" | "RightArm" | "LeftGlove" | "RightGlove" | "LeftBoot" | "RightBoot" | "Footwear" | "Pants" | "Charm"

export type AttachmentSpec = {
	Slot: EquipSlot,
	TemplateName: string,
	LimbName: string,
	ScaleRatio: Vector3,
	OffsetRatio: Vector3,
	RotationDeg: Vector3,
	MirrorX: boolean?,
	RefLimb: string?, -- size ratios/offset use this limb's size (boots: LowerLeg, gloves: LowerArm): foot/hand sizes vary a lot between avatar bodies
	Uniform: string?, -- "X" | "Z" | "XZ": see fitAndWeldToLimb
	Align: string?, -- "Bottom" | "Top": pin that edge of the fitted item to the same edge of `limb`
	GloveFit: boolean?, -- fit to the hand/forearm MESH oriented bounding boxes (see getMeshOBB) instead of the part boxes; BuilderFn gets the hand half-extents
	HatFit: boolean?, -- fit directly in Head OBB frame (origin = Head center, y = +half.Y = top of head)
	OBBFit: boolean?, -- generic OBB-fit (Torso/Jacket/Boot); shares equipOBBFit with HatFit
	FootPairFit: boolean?, -- 1-EM footwear cloned & scaled to LeftFoot + RightFoot (+ optional 0-EM LowerLeg boot collar)
	PantsFit: boolean?, -- 1-EM articulated pants cloned & scaled to UpperLeg (+ LowerLeg) + 0-EM LowerTorso pelvis/belt
	CharmFit: boolean?, -- 0-EM wrist charm / watch fitted in LeftLowerArm OBB frame
	ShaftBuilderFn: ((parent: Instance, origin: CFrame, legHalf: Vector3?) -> Instance)?, -- Deck boot calf shaft, built in LowerLeg space
	SleeveBuilderFn: ((parent: Instance, origin: CFrame, armHalf: Vector3?) -> Instance)?, -- optional 1-EM sleeve cloned & scaled onto all 4 arm segments
	SleeveTrimColor: Color3?,
	JacketShape: string?,
	JacketAccentColor: Color3?,
	ShoeShape: string?,
	ShoeGender: string?,
	ShoeAccentColor: Color3?,
	ShoeDetail: string?,
	PantsShape: string?,
	PantsGender: string?,
	PantsAccentColor: Color3?,
	PantsDetail: string?,
	BuilderFn: (parent: Instance, origin: CFrame, handHalf: Vector3?, grip: Vector2?, rod: { Origin: Vector3, Dir: Vector3 }?, armHalf: Vector3?) -> Instance,
}

local ITEM_SPECS: { [string]: AttachmentSpec } = {
	SmoothBoonieHat = {
		Slot = "Headgear",
		TemplateName = "SmoothBoonieHat",
		LimbName = "Head",
		ScaleRatio = Vector3.new(1.85, 1, 1),
		OffsetRatio = Vector3.new(0, 0.84, 0),
		RotationDeg = Vector3.new(0, 180, 0),
		Uniform = "X",
		BuilderFn = SmoothFishingApparel.BuildSmoothBoonieHat,
	},
	-- 6 OBB-fitted Hat variants (3 Male Boonie + 3 Female Sun Hat matching glove themes)
	SmoothHatBlueCamo = { Slot = "Headgear", TemplateName = "SmoothHatBlueCamo", LimbName = "Head", ScaleRatio = Vector3.one, OffsetRatio = Vector3.zero, RotationDeg = Vector3.zero, HatFit = true, BuilderFn = (SmoothFishingApparel :: any).BuildSmoothHatBlueCamo },
	SmoothHatTanKnit = { Slot = "Headgear", TemplateName = "SmoothHatTanKnit", LimbName = "Head", ScaleRatio = Vector3.one, OffsetRatio = Vector3.zero, RotationDeg = Vector3.zero, HatFit = true, BuilderFn = (SmoothFishingApparel :: any).BuildSmoothHatTanKnit },
	SmoothHatBrownLeather = { Slot = "Headgear", TemplateName = "SmoothHatBrownLeather", LimbName = "Head", ScaleRatio = Vector3.one, OffsetRatio = Vector3.zero, RotationDeg = Vector3.zero, HatFit = true, BuilderFn = (SmoothFishingApparel :: any).BuildSmoothHatBrownLeather },
	SmoothHatPinkPolka = { Slot = "Headgear", TemplateName = "SmoothHatPinkPolka", LimbName = "Head", ScaleRatio = Vector3.one, OffsetRatio = Vector3.zero, RotationDeg = Vector3.zero, HatFit = true, BuilderFn = (SmoothFishingApparel :: any).BuildSmoothHatPinkPolka },
	SmoothHatCoralMermaid = { Slot = "Headgear", TemplateName = "SmoothHatCoralMermaid", LimbName = "Head", ScaleRatio = Vector3.one, OffsetRatio = Vector3.zero, RotationDeg = Vector3.zero, HatFit = true, BuilderFn = (SmoothFishingApparel :: any).BuildSmoothHatCoralMermaid },
	SmoothHatLavenderQuilt = { Slot = "Headgear", TemplateName = "SmoothHatLavenderQuilt", LimbName = "Head", ScaleRatio = Vector3.one, OffsetRatio = Vector3.zero, RotationDeg = Vector3.zero, HatFit = true, BuilderFn = (SmoothFishingApparel :: any).BuildSmoothHatLavenderQuilt },
	-- Baseball Cap / Dad Hat (Male & Female)
	SmoothHatCapBlueCamo = { Slot = "Headgear", TemplateName = "SmoothHatCapBlueCamo", LimbName = "Head", ScaleRatio = Vector3.one, OffsetRatio = Vector3.zero, RotationDeg = Vector3.zero, HatFit = true, BuilderFn = (SmoothFishingApparel :: any).BuildSmoothHatCapBlueCamo },
	SmoothHatCapBrownLeather = { Slot = "Headgear", TemplateName = "SmoothHatCapBrownLeather", LimbName = "Head", ScaleRatio = Vector3.one, OffsetRatio = Vector3.zero, RotationDeg = Vector3.zero, HatFit = true, BuilderFn = (SmoothFishingApparel :: any).BuildSmoothHatCapBrownLeather },
	SmoothHatCapPinkPolka = { Slot = "Headgear", TemplateName = "SmoothHatCapPinkPolka", LimbName = "Head", ScaleRatio = Vector3.one, OffsetRatio = Vector3.zero, RotationDeg = Vector3.zero, HatFit = true, BuilderFn = (SmoothFishingApparel :: any).BuildSmoothHatCapPinkPolka },
	SmoothHatCapLavenderQuilt = { Slot = "Headgear", TemplateName = "SmoothHatCapLavenderQuilt", LimbName = "Head", ScaleRatio = Vector3.one, OffsetRatio = Vector3.zero, RotationDeg = Vector3.zero, HatFit = true, BuilderFn = (SmoothFishingApparel :: any).BuildSmoothHatCapLavenderQuilt },
	-- Fisherman Beanie / Short Beanie (Male & Female)
	SmoothHatBeanieTanKnit = { Slot = "Headgear", TemplateName = "SmoothHatBeanieTanKnit", LimbName = "Head", ScaleRatio = Vector3.one, OffsetRatio = Vector3.zero, RotationDeg = Vector3.zero, HatFit = true, BuilderFn = (SmoothFishingApparel :: any).BuildSmoothHatBeanieTanKnit },
	SmoothHatBeanieBlueCamo = { Slot = "Headgear", TemplateName = "SmoothHatBeanieBlueCamo", LimbName = "Head", ScaleRatio = Vector3.one, OffsetRatio = Vector3.zero, RotationDeg = Vector3.zero, HatFit = true, BuilderFn = (SmoothFishingApparel :: any).BuildSmoothHatBeanieBlueCamo },
	SmoothHatBeanieCoralMermaid = { Slot = "Headgear", TemplateName = "SmoothHatBeanieCoralMermaid", LimbName = "Head", ScaleRatio = Vector3.one, OffsetRatio = Vector3.zero, RotationDeg = Vector3.zero, HatFit = true, BuilderFn = (SmoothFishingApparel :: any).BuildSmoothHatBeanieCoralMermaid },
	SmoothHatBeaniePinkPolka = { Slot = "Headgear", TemplateName = "SmoothHatBeaniePinkPolka", LimbName = "Head", ScaleRatio = Vector3.one, OffsetRatio = Vector3.zero, RotationDeg = Vector3.zero, HatFit = true, BuilderFn = (SmoothFishingApparel :: any).BuildSmoothHatBeaniePinkPolka },
	SmoothTackleVest = {
		Slot = "Torso",
		TemplateName = "SmoothTackleVest",
		LimbName = "UpperTorso",
		ScaleRatio = Vector3.new(1.3, 1.05, 1),
		OffsetRatio = Vector3.new(0, 0, 0),
		RotationDeg = Vector3.new(0, 180, 0),
		Uniform = "XZ",
		Align = "Bottom",
		BuilderFn = SmoothFishingApparel.BuildSmoothTackleVest,
	},
	SmoothPufferTorso = {
		Slot = "Torso",
		TemplateName = "SmoothPufferTorso",
		LimbName = "UpperTorso",
		ScaleRatio = Vector3.new(1.3, 1.05, 1),
		OffsetRatio = Vector3.new(0, 0, 0),
		RotationDeg = Vector3.new(0, 180, 0),
		Uniform = "XZ",
		Align = "Bottom",
		BuilderFn = SmoothFishingApparel.BuildSmoothPufferTorso,
	},
	SmoothPufferSleeve_L = {
		Slot = "LeftArm",
		TemplateName = "SmoothPufferSleeve",
		LimbName = "LeftUpperArm",
		ScaleRatio = Vector3.new(1.15, 1.05, 1),
		OffsetRatio = Vector3.new(0, 0, 0),
		RotationDeg = Vector3.new(0, 180, 0),
		Uniform = "XZ",
		Align = "Top",
		BuilderFn = SmoothFishingApparel.BuildSmoothPufferSleeve,
	},
	SmoothPufferSleeve_R = {
		Slot = "RightArm",
		TemplateName = "SmoothPufferSleeve",
		LimbName = "RightUpperArm",
		ScaleRatio = Vector3.new(1.15, 1.05, 1),
		OffsetRatio = Vector3.new(0, 0, 0),
		RotationDeg = Vector3.new(0, 180, 0),
		Uniform = "XZ",
		Align = "Top",
		BuilderFn = SmoothFishingApparel.BuildSmoothPufferSleeve,
	},
	SmoothGlove_R = {
		Slot = "RightGlove",
		TemplateName = "SmoothFishingGlove",
		LimbName = "RightHand",
		ScaleRatio = Vector3.new(1.15, 1, 1),
		OffsetRatio = Vector3.new(0, 0, 0),
		RotationDeg = Vector3.new(180, 180, 0),
		RefLimb = "LowerArm",
		Uniform = "X",
		Align = "Top",
		BuilderFn = SmoothFishingApparel.BuildSmoothGlove,
	},
	SmoothGlove_L = {
		Slot = "LeftGlove",
		TemplateName = "SmoothFishingGlove",
		LimbName = "LeftHand",
		ScaleRatio = Vector3.new(1.15, 1, 1),
		OffsetRatio = Vector3.new(0, 0, 0),
		RotationDeg = Vector3.new(180, 180, 0),
		RefLimb = "LowerArm",
		Uniform = "X",
		Align = "Top",
		MirrorX = true,
		BuilderFn = SmoothFishingApparel.BuildSmoothGlove,
	},
	-- 5-finger glove: procedural (no uploaded mesh), built per hand because the thumb sits on the palm side (right = -X, left = +X).
	SmoothGlove5_R = {
		Slot = "RightGlove",
		TemplateName = "SmoothGlove5R",
		LimbName = "RightHand",
		ScaleRatio = Vector3.new(1.129, 1.269, 1.126),
		OffsetRatio = Vector3.new(0, 0.135, 0),
		RotationDeg = Vector3.new(0, 0, 0),
		Align = "Top",
		GloveFit = true,
		BuilderFn = SmoothFishingApparel.BuildSmoothGloveR,
	},
	SmoothGlove5_L = {
		Slot = "LeftGlove",
		TemplateName = "SmoothGlove5L",
		LimbName = "LeftHand",
		ScaleRatio = Vector3.new(1.129, 1.269, 1.126),
		OffsetRatio = Vector3.new(0, 0.135, 0),
		RotationDeg = Vector3.new(0, 0, 0),
		Align = "Top",
		GloveFit = true,
		BuilderFn = SmoothFishingApparel.BuildSmoothGloveL,
	},
	-- Pink tufted-leather + gold rosette variant of the approved claw glove (same fit/geometry, look only; see _references/OUTFIT-PRINCIPLES.md)
	SmoothGlove5Pink_R = {
		Slot = "RightGlove",
		TemplateName = "SmoothGlove5PinkR",
		LimbName = "RightHand",
		ScaleRatio = Vector3.new(1.129, 1.269, 1.126),
		OffsetRatio = Vector3.new(0, 0.135, 0),
		RotationDeg = Vector3.new(0, 0, 0),
		Align = "Top",
		GloveFit = true,
		BuilderFn = SmoothFishingApparel.BuildSmoothGlovePinkR,
	},
	SmoothGlove5Pink_L = {
		Slot = "LeftGlove",
		TemplateName = "SmoothGlove5PinkL",
		LimbName = "LeftHand",
		ScaleRatio = Vector3.new(1.129, 1.269, 1.126),
		OffsetRatio = Vector3.new(0, 0.135, 0),
		RotationDeg = Vector3.new(0, 0, 0),
		Align = "Top",
		GloveFit = true,
		BuilderFn = SmoothFishingApparel.BuildSmoothGlovePinkL,
	},
	-- 3 fishing glove variants from owner's reference (BlueCamo, TanKnit full-finger, BrownLeather tactical)
	SmoothGlove5BlueCamo_R = {
		Slot = "RightGlove",
		TemplateName = "SmoothGlove5BlueCamoR",
		LimbName = "RightHand",
		ScaleRatio = Vector3.new(1.129, 1.269, 1.126),
		OffsetRatio = Vector3.new(0, 0.135, 0),
		RotationDeg = Vector3.new(0, 0, 0),
		Align = "Top",
		GloveFit = true,
		BuilderFn = SmoothFishingApparel.BuildSmoothGloveBlueCamoR,
	},
	SmoothGlove5BlueCamo_L = {
		Slot = "LeftGlove",
		TemplateName = "SmoothGlove5BlueCamoL",
		LimbName = "LeftHand",
		ScaleRatio = Vector3.new(1.129, 1.269, 1.126),
		OffsetRatio = Vector3.new(0, 0.135, 0),
		RotationDeg = Vector3.new(0, 0, 0),
		Align = "Top",
		GloveFit = true,
		BuilderFn = SmoothFishingApparel.BuildSmoothGloveBlueCamoL,
	},
	SmoothGlove5TanKnit_R = {
		Slot = "RightGlove",
		TemplateName = "SmoothGlove5TanKnitR",
		LimbName = "RightHand",
		ScaleRatio = Vector3.new(1.129, 1.269, 1.126),
		OffsetRatio = Vector3.new(0, 0.135, 0),
		RotationDeg = Vector3.new(0, 0, 0),
		Align = "Top",
		GloveFit = true,
		BuilderFn = SmoothFishingApparel.BuildSmoothGloveTanKnitR,
	},
	SmoothGlove5TanKnit_L = {
		Slot = "LeftGlove",
		TemplateName = "SmoothGlove5TanKnitL",
		LimbName = "LeftHand",
		ScaleRatio = Vector3.new(1.129, 1.269, 1.126),
		OffsetRatio = Vector3.new(0, 0.135, 0),
		RotationDeg = Vector3.new(0, 0, 0),
		Align = "Top",
		GloveFit = true,
		BuilderFn = SmoothFishingApparel.BuildSmoothGloveTanKnitL,
	},
	SmoothGlove5BrownLeather_R = {
		Slot = "RightGlove",
		TemplateName = "SmoothGlove5BrownLeatherR",
		LimbName = "RightHand",
		ScaleRatio = Vector3.new(1.129, 1.269, 1.126),
		OffsetRatio = Vector3.new(0, 0.135, 0),
		RotationDeg = Vector3.new(0, 0, 0),
		Align = "Top",
		GloveFit = true,
		BuilderFn = SmoothFishingApparel.BuildSmoothGloveBrownLeatherR,
	},
	SmoothGlove5BrownLeather_L = {
		Slot = "LeftGlove",
		TemplateName = "SmoothGlove5BrownLeatherL",
		LimbName = "LeftHand",
		ScaleRatio = Vector3.new(1.129, 1.269, 1.126),
		OffsetRatio = Vector3.new(0, 0.135, 0),
		RotationDeg = Vector3.new(0, 0, 0),
		Align = "Top",
		GloveFit = true,
		BuilderFn = SmoothFishingApparel.BuildSmoothGloveBrownLeatherL,
	},
	-- 3 female fishing glove variants (PinkPolka, CoralMermaid full-finger, LavenderQuilt)
	SmoothGlove5PinkPolka_R = {
		Slot = "RightGlove",
		TemplateName = "SmoothGlove5PinkPolkaR",
		LimbName = "RightHand",
		ScaleRatio = Vector3.new(1.129, 1.269, 1.126),
		OffsetRatio = Vector3.new(0, 0.135, 0),
		RotationDeg = Vector3.new(0, 0, 0),
		Align = "Top",
		GloveFit = true,
		BuilderFn = SmoothFishingApparel.BuildSmoothGlovePinkPolkaR,
	},
	SmoothGlove5PinkPolka_L = {
		Slot = "LeftGlove",
		TemplateName = "SmoothGlove5PinkPolkaL",
		LimbName = "LeftHand",
		ScaleRatio = Vector3.new(1.129, 1.269, 1.126),
		OffsetRatio = Vector3.new(0, 0.135, 0),
		RotationDeg = Vector3.new(0, 0, 0),
		Align = "Top",
		GloveFit = true,
		BuilderFn = SmoothFishingApparel.BuildSmoothGlovePinkPolkaL,
	},
	SmoothGlove5CoralMermaid_R = {
		Slot = "RightGlove",
		TemplateName = "SmoothGlove5CoralMermaidR",
		LimbName = "RightHand",
		ScaleRatio = Vector3.new(1.129, 1.269, 1.126),
		OffsetRatio = Vector3.new(0, 0.135, 0),
		RotationDeg = Vector3.new(0, 0, 0),
		Align = "Top",
		GloveFit = true,
		BuilderFn = SmoothFishingApparel.BuildSmoothGloveCoralMermaidR,
	},
	SmoothGlove5CoralMermaid_L = {
		Slot = "LeftGlove",
		TemplateName = "SmoothGlove5CoralMermaidL",
		LimbName = "LeftHand",
		ScaleRatio = Vector3.new(1.129, 1.269, 1.126),
		OffsetRatio = Vector3.new(0, 0.135, 0),
		RotationDeg = Vector3.new(0, 0, 0),
		Align = "Top",
		GloveFit = true,
		BuilderFn = SmoothFishingApparel.BuildSmoothGloveCoralMermaidL,
	},
	SmoothGlove5LavenderQuilt_R = {
		Slot = "RightGlove",
		TemplateName = "SmoothGlove5LavenderQuiltR",
		LimbName = "RightHand",
		ScaleRatio = Vector3.new(1.129, 1.269, 1.126),
		OffsetRatio = Vector3.new(0, 0.135, 0),
		RotationDeg = Vector3.new(0, 0, 0),
		Align = "Top",
		GloveFit = true,
		BuilderFn = SmoothFishingApparel.BuildSmoothGloveLavenderQuiltR,
	},
	SmoothGlove5LavenderQuilt_L = {
		Slot = "LeftGlove",
		TemplateName = "SmoothGlove5LavenderQuiltL",
		LimbName = "LeftHand",
		ScaleRatio = Vector3.new(1.129, 1.269, 1.126),
		OffsetRatio = Vector3.new(0, 0.135, 0),
		RotationDeg = Vector3.new(0, 0, 0),
		Align = "Top",
		GloveFit = true,
		BuilderFn = SmoothFishingApparel.BuildSmoothGloveLavenderQuiltL,
	},
	SmoothAnglerBoot_R = {
		Slot = "RightBoot",
		TemplateName = "SmoothAnglerBoot",
		LimbName = "RightFoot",
		ScaleRatio = Vector3.new(1, 1, 1.3),
		OffsetRatio = Vector3.new(0, 0, 0),
		RotationDeg = Vector3.new(0, 180, 0),
		Uniform = "Z",
		Align = "Bottom",
		BuilderFn = SmoothFishingApparel.BuildSmoothAnglerBoot,
	},
	SmoothAnglerBoot_L = {
		Slot = "LeftBoot",
		TemplateName = "SmoothAnglerBoot",
		LimbName = "LeftFoot",
		ScaleRatio = Vector3.new(1, 1, 1.3),
		OffsetRatio = Vector3.new(0, 0, 0),
		RotationDeg = Vector3.new(0, 180, 0),
		Uniform = "Z",
		Align = "Bottom",
		MirrorX = true,
		BuilderFn = SmoothFishingApparel.BuildSmoothAnglerBoot,
	},
}

-- Register all 30 OBB-fitted Slot 2 Jackets (5 models x 6 Male/Female themes; Vest = 1 EM, sleeved = 2 EM)
local jacketStyles = (SmoothFishingApparel :: any).JacketStyles
if jacketStyles then
	for fullKey, st in pairs(jacketStyles) do
		local itemKey = "SmoothJacket" .. fullKey
		local sleeveFn = if st.Shape ~= "Vest" then (SmoothFishingApparel :: any)["BuildSmoothJacketSleeve" .. fullKey] else nil
		ITEM_SPECS[itemKey] = {
			Slot = "Torso",
			TemplateName = itemKey,
			LimbName = "UpperTorso",
			ScaleRatio = Vector3.one,
			OffsetRatio = Vector3.zero,
			RotationDeg = Vector3.zero,
			OBBFit = true,
			SleeveBuilderFn = sleeveFn,
			SleeveTrimColor = st.TrimColor,
			JacketShape = st.Shape,
			JacketAccentColor = st.AccentColor,
			BuilderFn = (SmoothFishingApparel :: any)["BuildSmoothJacket" .. fullKey],
		}
	end
end

-- Register all 24 OBB-fitted Slot 3 Footwear (4 models x 6 Male/Female themes; 1 EM per pair cloned L/R)
local shoeStyles = (SmoothFishingApparel :: any).ShoeStyles
if shoeStyles then
	for fullKey, st in pairs(shoeStyles) do
		local itemKey = "SmoothShoe" .. fullKey
		ITEM_SPECS[itemKey] = {
			Slot = "Footwear",
			TemplateName = itemKey,
			LimbName = "RightFoot",
			ScaleRatio = Vector3.one,
			OffsetRatio = Vector3.zero,
			RotationDeg = Vector3.zero,
			FootPairFit = true,
			SleeveTrimColor = st.TrimColor,
			ShoeAccentColor = st.AccentColor,
			ShoeShape = st.Shape,
			ShoeGender = st.Gender,
			ShoeDetail = st.Detail,
			BuilderFn = (SmoothFishingApparel :: any)["BuildSmoothShoe" .. fullKey],
			ShaftBuilderFn = (SmoothFishingApparel :: any)["BuildSmoothShoeShaft" .. fullKey], -- Deck only: rounded-rect calf shaft (1 EM)
		}
	end
end

-- Register all 24 OBB-fitted Slot 4 Pants / Waders (4 models x 6 Male/Female themes; 1 EM per pants -> Full 5-Slot Set = 8/8 EM!)
local pantsStyles = (SmoothFishingApparel :: any).PantsStyles
if pantsStyles then
	for fullKey, st in pairs(pantsStyles) do
		local itemKey = "SmoothPants" .. fullKey
		ITEM_SPECS[itemKey] = {
			Slot = "Pants",
			TemplateName = itemKey,
			LimbName = "LowerTorso",
			ScaleRatio = Vector3.one,
			OffsetRatio = Vector3.zero,
			RotationDeg = Vector3.zero,
			PantsFit = true,
			SleeveTrimColor = st.TrimColor,
			PantsAccentColor = st.AccentColor,
			PantsShape = st.Shape,
			PantsGender = st.Gender,
			PantsDetail = st.Detail,
			BuilderFn = (SmoothFishingApparel :: any)["BuildSmoothPants" .. fullKey],
		}
	end
end

-- Register all 24 OBB-fitted Slot 6 Wrist Charms & Watches (4 models x 6 Male/Female themes; 0 EditableMeshes!)
local charmStyles = (SmoothFishingApparel :: any).CharmStyles
if charmStyles then
	for fullKey in pairs(charmStyles) do
		local itemKey = "SmoothCharm" .. fullKey
		ITEM_SPECS[itemKey] = {
			Slot = "Charm",
			TemplateName = itemKey,
			LimbName = "LeftLowerArm",
			ScaleRatio = Vector3.one,
			OffsetRatio = Vector3.zero,
			RotationDeg = Vector3.zero,
			CharmFit = true,
			BuilderFn = (SmoothFishingApparel :: any)["BuildSmoothCharm" .. fullKey],
		}
	end
end

OutfitVisual.Specs = ITEM_SPECS -- exposed so fit values can be tuned live in Play (mutate, re-Equip)

local function getBounds(inst: Instance): (CFrame, Vector3)
	if inst:IsA("BasePart") then
		return inst.CFrame, inst.Size
	elseif inst:IsA("Model") then
		return inst:GetBoundingBox()
	end
	return CFrame.new(), Vector3.one
end

local function fitAndWeldToLimb(inst: Instance, limb: BasePart, spec: AttachmentSpec)
	local boxCF, boxSize = getBounds(inst)
	if boxSize.X <= 0 or boxSize.Y <= 0 or boxSize.Z <= 0 then
		return
	end

	local ref = limb
	if spec.RefLimb then
		local r = limb.Parent and limb.Parent:FindFirstChild(spec.RefLimb)
		if r and r:IsA("BasePart") then
			ref = r
		end
	end
	local targetSize = Vector3.new(
		ref.Size.X * spec.ScaleRatio.X,
		ref.Size.Y * spec.ScaleRatio.Y,
		ref.Size.Z * spec.ScaleRatio.Z
	)
	local scaleVec = Vector3.new(
		targetSize.X / boxSize.X,
		targetSize.Y / boxSize.Y,
		targetSize.Z / boxSize.Z
	)
	-- Uniform: "X"/"Z" = every axis follows that driver (keeps the mesh's own proportions); "XZ" = X and Z follow X, Y stays free.
	if spec.Uniform == "X" then
		scaleVec = Vector3.one * scaleVec.X
	elseif spec.Uniform == "Z" then
		scaleVec = Vector3.one * scaleVec.Z
	elseif spec.Uniform == "XZ" then
		scaleVec = Vector3.new(scaleVec.X, scaleVec.Y, scaleVec.X)
	end
	local finalY = boxSize.Y * scaleVec.Y

	local rotCF = CFrame.Angles(
		math.rad(spec.RotationDeg.X),
		math.rad(spec.RotationDeg.Y),
		math.rad(spec.RotationDeg.Z)
	)
	local offsetWorld = Vector3.new(
		ref.Size.X * spec.OffsetRatio.X,
		ref.Size.Y * spec.OffsetRatio.Y,
		ref.Size.Z * spec.OffsetRatio.Z
	)
	if spec.Align == "Bottom" then
		offsetWorld += Vector3.new(0, (finalY - limb.Size.Y) / 2, 0)
	elseif spec.Align == "Top" then
		offsetWorld += Vector3.new(0, (limb.Size.Y - finalY) / 2, 0)
	end
	local targetCF = limb.CFrame * CFrame.new(offsetWorld) * rotCF
	local xSign = if spec.MirrorX then -1 else 1

	local function attachPart(part: BasePart)
		local relPos = boxCF:PointToObjectSpace(part.Position)
		local scaledPos = Vector3.new(relPos.X * scaleVec.X * xSign, relPos.Y * scaleVec.Y, relPos.Z * scaleVec.Z)
		local relRot = boxCF.Rotation:Inverse() * part.CFrame.Rotation

		part.Size = part.Size * scaleVec
		part.CFrame = targetCF * CFrame.new(scaledPos) * relRot
		part.Anchored = false
		part.CanCollide = false
		part.Massless = true

		local weld = Instance.new("WeldConstraint")
		weld.Part0 = limb
		weld.Part1 = part
		weld.Parent = part
	end

	if inst:IsA("BasePart") then
		attachPart(inst)
	elseif inst:IsA("Model") then
		for _, desc in ipairs(inst:GetDescendants()) do
			if desc:IsA("BasePart") then
				attachPart(desc)
			end
		end
	end
end

-- Template from the uploaded mesh assets (SmoothApparelData). Built once per template name, then Cloned (no EditableMesh quota).
local templates: { [string]: Model } = {}
local function templateFromData(name: string): Model?
	local cached = templates[name]
	if cached then
		return cached
	end
	local parts = ApparelData[name]
	if not parts then
		return nil
	end
	local model = Instance.new("Model")
	model.Name = name
	for _, p in ipairs(parts) do
		local ok, mp = pcall(AssetService.CreateMeshPartAsync, AssetService, Content.fromUri("rbxassetid://" .. p.Id))
		if not ok then
			warn(`[OutfitVisual] mesh {p.Id} ({name}/{p.Name}) failed: {mp}`)
			model:Destroy()
			return nil
		end
		local part = mp :: MeshPart
		part.Name = p.Name
		part.Color = p.Color
		part.Material = p.Material
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.CFrame = CFrame.new(p.Center)
		part.Parent = model
	end
	templates[name] = model
	return model
end

local builtCache: { [string]: Instance } = {}

-- Order: pre-baked folder (Studio only) -> uploaded meshes -> procedural EditableMesh (hits the ~8 mesh client limit).
local function acquireVisualInstance(spec: AttachmentSpec, parent: Instance, origin: CFrame): Instance
	local assetsFolder = ReplicatedStorage:FindFirstChild("BakedFishingApparel")
	local template: Instance? = if assetsFolder then assetsFolder:FindFirstChild(spec.TemplateName) else nil
	if template == nil then
		template = templateFromData(spec.TemplateName)
	end
	if template then
		local cloned = template:Clone()
		cloned.Parent = parent
		return cloned
	end
	-- Procedural fallback: build once per template, then Clone (a Clone shares the mesh; rebuilding per equip leaks EditableMesh quota).
	local built = builtCache[spec.TemplateName]
	if built == nil then
		built = spec.BuilderFn(Instance.new("Folder"), CFrame.new())
		builtCache[spec.TemplateName] = built
	end
	local cloned = built:Clone()
	cloned.Parent = parent
	return cloned
end

-- Oriented bounding box of a limb's MESH in part-local space. Some avatars have limb meshes that are rotated/curled inside their (upright)
-- part box, so fitting to part.Size leaves the item stiff and misaligned. The covariance of a box is isotropic, so PCA cannot find the
-- rotation; instead search, one axis at a time, the rotation that minimises the bounding-box volume (a few rounds is enough).
-- Falls back to the plain part box when the mesh cannot be read.
type MeshOBB = { CF: CFrame, Size: Vector3 }
local obbCache: { [string]: MeshOBB } = {}

local function boxOf(pts: { Vector3 }, rot: CFrame): (Vector3, Vector3)
	local mn, mx = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, p in ipairs(pts) do
		local q = rot * p
		mn = Vector3.new(math.min(mn.X, q.X), math.min(mn.Y, q.Y), math.min(mn.Z, q.Z))
		mx = Vector3.new(math.max(mx.X, q.X), math.max(mx.Y, q.Y), math.max(mx.Z, q.Z))
	end
	return mn, mx
end

local function getMeshOBB(part: BasePart): MeshOBB
	local key = if part:IsA("MeshPart") then part.MeshId else ""
	local cached = obbCache[key]
	if cached and key ~= "" then
		return cached
	end
	local result: MeshOBB = { CF = CFrame.new(), Size = part.Size }
	if part:IsA("MeshPart") and key ~= "" then
		local ok, em = pcall(function()
			return AssetService:CreateEditableMeshAsync(Content.fromUri(key))
		end)
		if ok and em then
			local pts: { Vector3 } = {}
			for _, v in ipairs(em:GetVertices()) do
				table.insert(pts, em:GetPosition(v))
			end
			em:Destroy()
			if #pts > 8 then
				local R = CFrame.new()
				local axes = { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis }
				for _ = 1, 3 do
					for _, axis in ipairs(axes) do
						local bestDeg, bestVol = 0, math.huge
						for pass = 1, 2 do
							local from, to, step = -45, 45, 3
							if pass == 2 then
								from, to, step = bestDeg - 3, bestDeg + 3, 0.5
							end
							local d = from
							while d <= to do
								local mn, mx = boxOf(pts, CFrame.fromAxisAngle(axis, math.rad(d)) * R)
								local s = mx - mn
								local vol = s.X * s.Y * s.Z
								if vol < bestVol - 1e-9 then
									bestVol, bestDeg = vol, d
								end
								d += step
							end
						end
						R = CFrame.fromAxisAngle(axis, math.rad(bestDeg)) * R
					end
				end
				local mn, mx = boxOf(pts, R)
				local inv = R:Inverse()
				result = { CF = CFrame.new(inv * ((mn + mx) / 2)) * inv, Size = mx - mn }
			end
		end
	end
	if key ~= "" then
		obbCache[key] = result
	end
	return result
end

-- Gloves: body welded to the hand following the hand mesh's own orientation; cuff welded to the forearm following the forearm mesh's axis,
-- centred on the wrist (top centre of the hand OBB) so it follows the real arm direction instead of staying upright.
-- Mirror of Hub/RodVisual: rod pivot on the hand and the pitch it is mostly held at (Hold 40 / Reel 58 / Idle 45).
local ROD_PIVOT = Vector3.new(0, -0.3, 0)
local ROD_PITCH = 45 -- rod axis = RodRoot -Z, pitched about hand X: (0, sin p, -cos p)

-- The glove carries a rod channel only while the game rod is attached (RodRootWeld exists), so rebuild the gloves when it appears/goes.
local watchedChars: { [Model]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local function watchRod(character: Model)
	if watchedChars[character] then
		return
	end
	watchedChars[character] = true
	local function refresh()
		task.defer(function()
			local folder = character:FindFirstChild("EquippedSmoothOutfit")
			if not folder then
				return
			end
			local keys = {}
			for _, c in ipairs(folder:GetChildren()) do
				local k = c:GetAttribute("ItemKey")
				if k and ITEM_SPECS[k] and ITEM_SPECS[k].GloveFit then
					table.insert(keys, k)
				end
			end
			for _, k in ipairs(keys) do
				OutfitVisual.EquipItem(character, k)
			end
		end)
	end
	character.DescendantAdded:Connect(function(d)
		if d.Name == "RodRootWeld" then
			refresh()
		end
	end)
	character.DescendantRemoving:Connect(function(d)
		if d.Name == "RodRootWeld" then
			refresh()
		end
	end)
end

local function equipGlove(character: Model, spec: AttachmentSpec, hand: BasePart, parent: Instance): Instance?
	local side = (string.gsub(hand.Name, "Hand$", ""))
	local arm = character:FindFirstChild(side .. "LowerArm")
	local handObb = getMeshOBB(hand)
	if character:GetAttribute("GloveAlign") == "part" then -- grip-aligned: fist axis = hand part axes (= tool grip / rod axis)
		handObb = { CF = CFrame.new(), Size = hand.Size }
	end
	local armObb = if arm and arm:IsA("BasePart") then getMeshOBB(arm) else nil
	local half = handObb.Size / 2

	-- grip-aligned mode: the tool grip (x, z in the hand frame) is where the glove opens a channel for the rod
	local gripAtt = hand:FindFirstChild(side .. "GripAttachment")
	local grip: Vector2? = nil
	if character:GetAttribute("GloveGripHole") and gripAtt and gripAtt:IsA("Attachment") then -- thin tool-grip channel (GripSim only)
		local g = handObb.CF:PointToObjectSpace(gripAtt.CFrame.Position) -- grip point in the glove (OBB) frame
		grip = Vector2.new(g.X, g.Z)
	end

	-- the game rod (Hub/RodVisual: pivot on the right hand, pitched ROD_PITCH from hand -Z) passes through the fist: collars mark where
	local rod: { Origin: Vector3, Dir: Vector3 }? = nil
	if side == "Right" then
		watchRod(character)
		if character:FindFirstChild("RodRootWeld", true) then
			local pitch = math.rad(ROD_PITCH)
			rod = { Origin = handObb.CF:PointToObjectSpace(ROD_PIVOT), Dir = handObb.CF:VectorToObjectSpace(Vector3.new(0, math.sin(pitch), -math.cos(pitch))) }
		end
	end

	local armHalf = if armObb then armObb.Size / 2 elseif arm and arm:IsA("BasePart") then arm.Size / 2 else nil

	local key = string.format(
		"%s|%.2f,%.2f,%.2f|%s|%s|%s",
		spec.TemplateName,
		half.X,
		half.Y,
		half.Z,
		if grip then string.format("%.3f,%.3f", grip.X, grip.Y) else "-",
		if rod then "rod" else "-",
		if armHalf then string.format("%.2f,%.2f", armHalf.X, armHalf.Z) else "-"
	)
	local built = builtCache[key]
	if built == nil then
		built = spec.BuilderFn(Instance.new("Folder"), CFrame.new(), half, grip, rod, armHalf)
		builtCache[key] = built
	end
	local model = built:Clone()
	model.Parent = parent

	-- the glove replaces the hand visually (the rod channel and finger grooves would otherwise show the skin beneath); ClearAll restores it
	if hand.Transparency < 1 then
		hand:SetAttribute("GloveHandT", hand.Transparency)
		hand.Transparency = 1
	end

	local bodyCF = hand.CFrame * handObb.CF
	local wrist = bodyCF * Vector3.new(0, half.Y, 0)
	local partMode = character:GetAttribute("GloveAlign") == "part"
	local armCF = if arm and arm:IsA("BasePart") and armObb and not partMode then arm.CFrame * armObb.CF elseif arm and arm:IsA("BasePart") then arm.CFrame else bodyCF
	-- Centre the cuff on the forearm's own axis right at the wrist/forearm bottom so no white forearm underside peeks out.
	local wristInArm = armCF:PointToObjectSpace(wrist)
	local cuffY = if armHalf then math.min(wristInArm.Y, -armHalf.Y + 0.06) else wristInArm.Y
	local cuffCF = armCF * CFrame.new(0, cuffY, 0)
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") then
			local isCuff = string.find(desc.Name, "Cuff", 1, true) ~= nil
			-- Preserve any local offset of accent Parts (built around origin = CFrame.new())
			desc.CFrame = (if isCuff then cuffCF else bodyCF) * desc.CFrame
			desc.Anchored = false
			desc.CanCollide = false
			desc.Massless = true
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = if isCuff and arm then arm :: BasePart else hand
			weld.Part1 = desc
			weld.Parent = desc
		end
	end
	return model
end

-- Recommended tool grip for this avatar's hand, as a hand-space CFrame (same convention as RightGripAttachment: Z = tool axis, which is
-- the hand's long axis). The default attachment keeps the tool parallel to the forearm; this one is tilted to the hand MESH axis (the glove
-- fist's axis), like a real rod crossing the palm at an angle. Use it as the Tool grip / rod weld offset.
function OutfitVisual.GetGripCFrame(character: Model, handName: string): CFrame?
	local hand = character:FindFirstChild(handName)
	if not (hand and hand:IsA("BasePart")) then
		return nil
	end
	local att = hand:FindFirstChild((string.gsub(handName, "Hand$", "")) .. "GripAttachment")
	if not (att and att:IsA("Attachment")) then
		return nil
	end
	local obb = getMeshOBB(hand)
	return CFrame.new(att.CFrame.Position) * obb.CF.Rotation * att.CFrame.Rotation
end

-- Frame the glove body is built in (hand part * mesh OBB) and the OBB size: the envelope any glove must be measured against.
function OutfitVisual.GetHandFrame(character: Model, handName: string): (CFrame?, Vector3?)
	local hand = character:FindFirstChild(handName)
	if not (hand and hand:IsA("BasePart")) then
		return nil, nil
	end
	local obb = getMeshOBB(hand)
	return hand.CFrame * obb.CF, obb.Size
end

-- Generic OBB-fitted equip helper (shared by HatFit, Jacket/Vest OBBFit, future BootFit): builds in limb OBB space, caches per limb half-size, welds rigidly.
local function equipOBBFit(character: Model, spec: AttachmentSpec, limb: BasePart, parent: Instance): Instance?
	local obb = getMeshOBB(limb)
	local half = obb.Size / 2
	local key = string.format("%s|%.2f,%.2f,%.2f", spec.TemplateName, half.X, half.Y, half.Z)
	local built = builtCache[key]
	if built == nil then
		built = spec.BuilderFn(Instance.new("Folder"), CFrame.new(), half)
		builtCache[key] = built
	end
	local model = built:Clone()
	model.Parent = parent

	local limbCF = limb.CFrame * obb.CF
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.CFrame = limbCF * desc.CFrame
			desc.Anchored = false
			desc.CanCollide = false
			desc.Massless = true
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = limb
			weld.Part1 = desc
			weld.Parent = desc
		end
	end

	-- Optional 1-EM sleeve cloned & scaled onto UpperArm + LowerArm (elbows bend cleanly, total <= 2 EM per jacket)
	if spec.SleeveBuilderFn then
		local armDefault: Vector3 = (SmoothFishingApparel :: any).ArmDefaultHalf or Vector3.new(0.50, 0.58, 0.50)
		local sleeveKey = spec.TemplateName .. "|Sleeve"
		local sleeveTemplate = builtCache[sleeveKey]
		if sleeveTemplate == nil then
			sleeveTemplate = spec.SleeveBuilderFn(Instance.new("Folder"), CFrame.new(), armDefault)
			builtCache[sleeveKey] = sleeveTemplate
		end
		for _, armName in ipairs({ "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm" }) do
			local arm = character:FindFirstChild(armName)
			if arm and arm:IsA("BasePart") then
				local armObb = getMeshOBB(arm)
				local armHalf = armObb.Size / 2
				local scaleVec = Vector3.new(armHalf.X / armDefault.X, armHalf.Y / armDefault.Y, armHalf.Z / armDefault.Z)
				local armCF = arm.CFrame * armObb.CF
				local sleeveClone = sleeveTemplate:Clone()
				sleeveClone.Name = armName .. "Sleeve"
				sleeveClone.Parent = model
				for _, desc in ipairs(sleeveClone:GetDescendants()) do
					if desc:IsA("BasePart") then
						local p = desc.CFrame.Position
						local rot = desc.CFrame.Rotation
						desc.Size = desc.Size * scaleVec
						desc.CFrame = armCF * CFrame.new(p.X * scaleVec.X, p.Y * scaleVec.Y, p.Z * scaleVec.Z) * rot
						desc.Anchored = false
						desc.CanCollide = false
						desc.Massless = true
						local weld = Instance.new("WeldConstraint")
						weld.Part0 = arm
						weld.Part1 = desc
						weld.Parent = desc
					end
				end
				-- 0-EM contrast storm cuff on LowerArm & reinforced elbow/shoulder band on Wading UpperArm
				if spec.SleeveTrimColor then
					if string.find(armName, "LowerArm", 1, true) then
						local cuff = Instance.new("Part")
						cuff.Name = armName .. "StormCuff"
						cuff.Size = Vector3.new(armHalf.X * 2.14, armHalf.Y * 0.24, armHalf.Z * 2.14)
						cuff.Color = spec.SleeveTrimColor
						cuff.Material = Enum.Material.SmoothPlastic
						cuff.Reflectance = 0
						cuff.Anchored = false
						cuff.CanCollide = false
						cuff.CanQuery = false
						cuff.CanTouch = false
						cuff.Massless = true
						cuff.CFrame = armCF * CFrame.new(0, -armHalf.Y * 0.72, 0)
						local csm = Instance.new("SpecialMesh")
						csm.MeshType = Enum.MeshType.Cylinder
						csm.Parent = cuff
						cuff.Parent = sleeveClone
						local weld = Instance.new("WeldConstraint")
						weld.Part0 = arm
						weld.Part1 = cuff
						weld.Parent = cuff
					elseif spec.JacketShape == "Wading" and string.find(armName, "UpperArm", 1, true) then
						local pad = Instance.new("Part")
						pad.Name = armName .. "Reinforce"
						pad.Size = Vector3.new(armHalf.X * 2.16, armHalf.Y * 0.34, armHalf.Z * 2.16)
						pad.Color = spec.SleeveTrimColor
						pad.Material = Enum.Material.SmoothPlastic
						pad.Reflectance = 0
						pad.Anchored = false
						pad.CanCollide = false
						pad.CanQuery = false
						pad.CanTouch = false
						pad.Massless = true
						pad.CFrame = armCF * CFrame.new(0, armHalf.Y * 0.62, 0)
						pad.Parent = sleeveClone
						local weld = Instance.new("WeldConstraint")
						weld.Part0 = arm
						weld.Part1 = pad
						weld.Parent = pad
					end
				end
			end
		end
	end
	-- Articulated LowerTorso hip/waist wrap (0 EM) welded to LowerTorso so hips/butt stay 100% covered during Walk/Run/Jump Waist flex!
	if spec.Slot == "Torso" then
		local lt = character:FindFirstChild("LowerTorso")
		if lt and lt:IsA("BasePart") then
			local hipWrap = Instance.new("Part")
			hipWrap.Name = "LowerTorsoHipWrap"
			hipWrap.Size = Vector3.new(lt.Size.X * 1.12, lt.Size.Y * 1.24, lt.Size.Z * 1.14)
			hipWrap.Color = spec.JacketAccentColor or spec.SleeveTrimColor or Color3.fromHex("#3a4a58")
			hipWrap.Material = Enum.Material.SmoothPlastic
			hipWrap.Reflectance = 0
			hipWrap.Anchored = false
			hipWrap.CanCollide = false
			hipWrap.CanQuery = false
			hipWrap.CanTouch = false
			hipWrap.Massless = true
			hipWrap.CFrame = lt.CFrame * CFrame.new(0, 0.04 * lt.Size.Y, 0.01 * lt.Size.Z)
			local sm = Instance.new("SpecialMesh")
			sm.MeshType = Enum.MeshType.Sphere
			sm.Parent = hipWrap
			hipWrap.Parent = model
			local hw = Instance.new("WeldConstraint")
			hw.Part0 = lt
			hw.Part1 = hipWrap
			hw.Parent = hipWrap
		end
	end
	return model
end

local function badgeKindForShoe(detail: string?): string
	if detail == "BlueCamo" then
		return "Fish"
	elseif detail == "TanKnit" then
		return "Compass"
	elseif detail == "BrownLeather" then
		return "OliveLabel"
	elseif detail == "PinkPolka" then
		return "Octopus"
	elseif detail == "CoralMermaid" then
		return "Mermaid"
	end
	return "GoldPlate"
end

-- 1-EM OBB-fitted footwear pair: built once at FOOT_DEFAULT_HS, cloned & scaled to LeftFoot + RightFoot.
-- For high boots (Deck / Wading), the calf shaft welds rigidly to LowerLeg (0 EM) so Ankle flex during Run/Jump never clips or hides boot parts!
local function equipFootPair(character: Model, spec: AttachmentSpec, parent: Instance): Instance?
	local footDefault: Vector3 = (SmoothFishingApparel :: any).FootDefaultHalf or Vector3.new(0.3605, 0.410, 0.6215)
	local cacheKey = spec.TemplateName .. "|Foot"
	local template = builtCache[cacheKey]
	if template == nil then
		template = spec.BuilderFn(Instance.new("Folder"), CFrame.new(), footDefault)
		builtCache[cacheKey] = template
	end

	local pairModel = Instance.new("Model")
	pairModel.Name = spec.TemplateName
	pairModel.Parent = parent

	local hideFoot = spec.ShoeShape ~= "Swallow"
	local isHighBoot = (spec.ShoeShape == "Deck" or spec.ShoeShape == "Wading")
	local isFemale = spec.ShoeGender == "Female"
	local badgeKind = badgeKindForShoe(spec.ShoeDetail)
	local isWideBadge = (badgeKind == "GoldPlate" or badgeKind == "OliveLabel" or badgeKind == "Fish")

	for _, side in ipairs({ "Left", "Right" }) do
		local foot = character:FindFirstChild(side .. "Foot")
		if foot and foot:IsA("BasePart") then
			if hideFoot then
				if foot.Transparency < 1 then
					foot:SetAttribute("BootFootT", foot.Transparency)
					foot.Transparency = 1
				end
			else
				local prevT = foot:GetAttribute("BootFootT")
				if prevT ~= nil then
					foot.Transparency = prevT
					foot:SetAttribute("BootFootT", nil)
				end
			end

			local footHalf = foot.Size / 2
			local scaleVec = Vector3.new(footHalf.X / footDefault.X, footHalf.Y / footDefault.Y, footHalf.Z / footDefault.Z)
			local footCF = foot.CFrame

			local clone = template:Clone()
			clone.Name = side .. "Shoe"
			clone.Parent = pairModel
			for _, desc in ipairs(clone:GetDescendants()) do
				if desc:IsA("BasePart") then
					local p = desc.CFrame.Position
					local rot = desc.CFrame.Rotation
					desc.Size = desc.Size * scaleVec
					desc.CFrame = footCF * CFrame.new(p.X * scaleVec.X, p.Y * scaleVec.Y, p.Z * scaleVec.Z) * rot
					desc.Anchored = false
					desc.CanCollide = false
					desc.Massless = true
					local weld = Instance.new("WeldConstraint")
					weld.Part0 = foot
					weld.Part1 = desc
					weld.Parent = desc
				end
			end
		end

		-- Articulated LowerLeg calf shaft for Deck & Wading boots (welded to LowerLeg so Run/Jump ankle bend never swallows the boot!)
		if isHighBoot then
			local leg = character:FindFirstChild(side .. "LowerLeg")
			if leg and leg:IsA("BasePart") then
				local lw, lh, ld = leg.Size.X, leg.Size.Y, leg.Size.Z
				local shaftH = lh * (if spec.ShoeShape == "Wading" then 0.72 else 0.68)
				local shaftY = -lh * 0.50 + shaftH * 0.50 - 0.08 * lh
				local brown = spec.ShoeDetail == "BrownLeather"
				-- brown shaft = mean colour of the BrownLeather foot tile (#734626) so shaft and upper read as one boot
				local shaftCol = if brown then Color3.fromHex("#8a5530") else spec.ShoeAccentColor or spec.SleeveTrimColor or Color3.fromHex("#5c381f")
				local trimCol = spec.SleeveTrimColor or Color3.fromHex("#3e2413")
				local metalCol = if isFemale then Color3.fromHex("#d4b464") else Color3.fromHex("#3a4046")

				local shaftModel = Instance.new("Model")
				shaftModel.Name = side .. "ShoeShaft"
				shaftModel.Parent = pairModel

				local function legPart(pName: string, size: Vector3, localCF: CFrame, col: Color3, mat: Enum.Material?, rounded: boolean?, cyl: boolean?): Part
					local p = Instance.new("Part")
					p.Name = pName
					p.Size = size
					if cyl then
						-- round oval shaft: a box read as a "clown" block next to the organic foot mesh. Part cylinders run along X -> spin 90 deg about Z
						p.Shape = Enum.PartType.Cylinder
						p.Size = Vector3.new(size.Y, size.X, size.Z)
						localCF = localCF * CFrame.Angles(0, 0, math.pi / 2)
					end
					p.Color = col
					p.Material = mat or Enum.Material.SmoothPlastic
					p.Reflectance = 0
					p.Anchored = false
					p.CanCollide = false
					p.CanQuery = false
					p.CanTouch = false
					p.Massless = true
					p.CFrame = leg.CFrame * localCF
					if rounded then
						local sm = Instance.new("SpecialMesh")
						sm.MeshType = Enum.MeshType.Sphere
						sm.Parent = p
					end
					p.Parent = shaftModel
					local w = Instance.new("WeldConstraint")
					w.Part0 = leg
					w.Part1 = p
					w.Parent = p
					return p
				end

				-- Main calf shaft wrapping LowerLeg with 0 poke-through on all 4 sides
				-- Deck shaft hugs the leg (1.06x; the 1.14x block was +14% = "kebesaran"); Wading keeps 1.14 for its laces/collar
				local shaftK = if spec.ShaftBuilderFn then 1.06 elseif spec.ShoeShape == "Deck" then 1.10 else 1.14
				local meshShaft = false
				if spec.ShaftBuilderFn then
					-- rounded-rect loft (1 EM, built once in LowerLeg space, cloned & scaled to each leg)
					local legDefault: Vector3 = (SmoothFishingApparel :: any).LowerLegDefaultHalf
					local sKey = spec.TemplateName .. "|Shaft"
					local sTemplate = builtCache[sKey]
					if sTemplate == nil then
						sTemplate = spec.ShaftBuilderFn(Instance.new("Folder"), CFrame.new(), legDefault)
						builtCache[sKey] = sTemplate
					end
					local sc = Vector3.new(lw / 2 / legDefault.X, lh / 2 / legDefault.Y, ld / 2 / legDefault.Z)
					local clone = sTemplate:Clone()
					clone.Name = "CalfShaft"
					clone.Parent = shaftModel
					for _, desc in ipairs(clone:GetDescendants()) do
						if desc:IsA("BasePart") then
							local p = desc.CFrame.Position
							local rot = desc.CFrame.Rotation
							desc.Size = desc.Size * sc
							desc.CFrame = leg.CFrame * CFrame.new(p.X * sc.X, p.Y * sc.Y, p.Z * sc.Z) * rot
							desc.Anchored = false
							desc.CanCollide = false
							desc.CanQuery = false
							desc.Massless = true
							local w = Instance.new("WeldConstraint")
							w.Part0 = leg
							w.Part1 = desc
							w.Parent = desc
						end
					end
					meshShaft = true
					-- Real LowerLeg is box-cornered and would poke through a snug round shell: hide it (restored in ClearAll) like the Foot.
					if leg.Transparency < 1 then
						leg:SetAttribute("BootLegT", leg.Transparency)
						leg.Transparency = 1
					end
					local skinTop = shaftY + shaftH * 0.5
					legPart("SkinCalf", Vector3.new(lw * 0.99, lh / 2 - skinTop, ld * 0.99), CFrame.new(0, (skinTop + lh / 2) / 2, 0), leg.Color, Enum.Material.SmoothPlastic, false, true)
				else
					local prevLegT = leg:GetAttribute("BootLegT")
					if prevLegT ~= nil then
						leg.Transparency = prevLegT
						leg:SetAttribute("BootLegT", nil)
					end
					legPart("CalfShaft", Vector3.new(lw * shaftK, shaftH, ld * shaftK), CFrame.new(0, shaftY, 0), shaftCol, nil, false, false)
				end
				local topY = shaftY + shaftH * 0.50

				if spec.ShoeShape == "Deck" then
					if isFemale then
						for i = 0, 11 do
							local t = (i / 12) * math.pi * 2
							legPart(
								"Ruffle" .. i,
								Vector3.new(lw * 0.16, lw * 0.12, lw * 0.16),
								CFrame.new(math.cos(t) * lw * 0.58, topY - 0.02, math.sin(t) * ld * 0.58),
								trimCol,
								Enum.Material.SmoothPlastic,
								true
							)
						end
					else
						if not meshShaft then
							legPart("DeckRim", Vector3.new(lw * 1.10, lh * 0.09, ld * 1.10), CFrame.new(0, topY, 0), trimCol, nil, false, true)
						else
							legPart("DeckRim", Vector3.new(lw * 1.0, lh * 0.06, ld * 1.0), CFrame.new(0, topY, 0), shaftCol:Lerp(Color3.new(0, 0, 0), 0.25), Enum.Material.SmoothPlastic, false, true)
						end
						legPart("PullTab", Vector3.new(lw * 0.16, lh * 0.18, ld * 0.10), CFrame.new(0, topY + 0.02, ld * 0.60), trimCol, Enum.Material.SmoothPlastic, true)
					end
				else
					-- Wading boot: padded oval top collar + back pull-tab + 5 criss-cross X-laces & 10 metallic eyelets on front (-Z)
					local collarCol = if isFemale then Color3.fromHex("#6e523c") else Color3.fromHex("#2c2420")
					local laceCol = if isFemale then Color3.fromHex("#9a80b0") else Color3.fromHex("#28201a")
					legPart("PaddedCollar", Vector3.new(lw * (if meshShaft then 1.04 else 1.24), lh * (if meshShaft then 0.09 else 0.14), ld * (if meshShaft then 1.04 else 1.24)), CFrame.new(0, topY, 0), collarCol, Enum.Material.SmoothPlastic, true)
					legPart("WadingPullTab", Vector3.new(lw * 0.15, lh * 0.16, ld * 0.10), CFrame.new(0, topY + 0.02, ld * (if meshShaft then 0.57 else 0.62)), collarCol, Enum.Material.SmoothPlastic, true)
					for i = 0, 4 do
						local f = i / 4
						local ly = (shaftY - shaftH * 0.36) + f * (shaftH * 0.72)
						local lz = -ld * (if meshShaft then 0.535 else 0.59)
						legPart("LaceA" .. i, Vector3.new(lw * 0.48, lh * 0.04, ld * 0.06), CFrame.new(0, ly, lz) * CFrame.Angles(0, 0, math.rad(14)), laceCol, Enum.Material.SmoothPlastic, true)
						legPart("LaceB" .. i, Vector3.new(lw * 0.48, lh * 0.04, ld * 0.06), CFrame.new(0, ly, lz) * CFrame.Angles(0, 0, math.rad(-14)), laceCol, Enum.Material.SmoothPlastic, true)
						for _, s in ipairs({ -1, 1 }) do
							legPart("Eyelet" .. i .. "_" .. s, Vector3.new(lw * 0.09, lw * 0.09, lw * 0.08), CFrame.new(s * lw * 0.26, ly, lz), metalCol, Enum.Material.Metal, true)
						end
					end
				end

				-- Embroidered pixel-art badge on the outer side of each calf shaft (0 EM)
				local xOut = if side == "Left" then -1 else 1
				local bw = (if isWideBadge then 0.36 elseif badgeKind == "Mermaid" then 0.40 else 0.30) * lw * 1.4
				local bh = (if isWideBadge then 0.20 elseif badgeKind == "Mermaid" then 0.40 else 0.30) * lw * 1.4
				local bPart = legPart("ShaftBadge", Vector3.new(0.01, bh, bw), CFrame.new(xOut * (lw * 0.5 * shaftK + 0.01), shaftY + shaftH * 0.08, 0), Color3.new(1, 1, 1))
				bPart.Transparency = 1
				PatternTexture.ApplyBadge(bPart, if xOut > 0 then Enum.NormalId.Right else Enum.NormalId.Left, badgeKind)
			end
		end
	end

	return pairModel
end

-- 1-EM OBB-fitted articulated pants: 1 leg tube built once at LEG_DEFAULT_HS, cloned & scaled onto UpperLeg (+ LowerLeg for long pants),
-- plus 0-EM LowerTorso pelvis/belt/buckle wrap & limb-welded pockets/knee pads/suspenders/badges (0 skin/butt poke-through during Run & Jump!).
local function equipPants(character: Model, spec: AttachmentSpec, parent: Instance): Instance?
	local legDefault: Vector3 = (SmoothFishingApparel :: any).LegDefaultHalf or Vector3.new(0.36, 0.63, 0.43)
	local cacheKey = spec.TemplateName .. "|Leg"
	local template = builtCache[cacheKey]
	if template == nil then
		template = spec.BuilderFn(Instance.new("Folder"), CFrame.new(), legDefault)
		builtCache[cacheKey] = template
	end

	local pantsModel = Instance.new("Model")
	pantsModel.Name = spec.TemplateName
	pantsModel.Parent = parent

	local shape = spec.PantsShape or "Cargo"
	local isFemale = spec.PantsGender == "Female"
	local isShorts = shape == "Shorts"
	local mainCol = spec.PantsAccentColor or Color3.fromHex("#3a5368")
	local trimCol = spec.SleeveTrimColor or Color3.fromHex("#253340")
	local metalCol = if isFemale then Color3.fromHex("#d4b464") else Color3.fromHex("#3a4046")
	local badgeKind = badgeKindForShoe(spec.PantsDetail)
	local isWideBadge = (badgeKind == "GoldPlate" or badgeKind == "OliveLabel" or badgeKind == "Fish")

	local function weldPart(targetLimb: BasePart, pName: string, size: Vector3, localCF: CFrame, col: Color3, mat: Enum.Material?, rounded: boolean?): Part
		local p = Instance.new("Part")
		p.Name = pName
		p.Size = size
		p.Color = col
		p.Material = mat or Enum.Material.SmoothPlastic
		p.Reflectance = 0
		p.Anchored = false
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.CFrame = targetLimb.CFrame * localCF
		if rounded then
			local sm = Instance.new("SpecialMesh")
			sm.MeshType = Enum.MeshType.Sphere
			sm.Parent = p
		end
		p.Parent = pantsModel
		local w = Instance.new("WeldConstraint")
		w.Part0 = targetLimb
		w.Part1 = p
		w.Parent = p
		return p
	end

	-- 1. LowerTorso textured superellipse pelvis wrap (cloned from 1-EM template -> 0 extra EM, matching pattern texture, 0% corner poke-through!)
	local lt = character:FindFirstChild("LowerTorso")
	if lt and lt:IsA("BasePart") then
		local tw, th, td = lt.Size.X, lt.Size.Y, lt.Size.Z
		local ltHalf = lt.Size / 2
		local ltScale = Vector3.new((ltHalf.X * 1.03) / legDefault.X, (ltHalf.Y * 1.06) / legDefault.Y, (ltHalf.Z * 1.04) / legDefault.Z)
		local pelvisClone = template:Clone()
		pelvisClone.Name = "PelvisWrap"
		pelvisClone.Parent = pantsModel
		for _, desc in ipairs(pelvisClone:GetDescendants()) do
			if desc:IsA("BasePart") then
				local p = desc.CFrame.Position
				local rot = desc.CFrame.Rotation
				desc.Size = desc.Size * ltScale
				desc.CFrame = lt.CFrame * CFrame.new(p.X * ltScale.X, p.Y * ltScale.Y, p.Z * ltScale.Z) * rot
				desc.Anchored = false
				desc.CanCollide = false
				desc.Massless = true
				local w = Instance.new("WeldConstraint")
				w.Part0 = lt
				w.Part1 = desc
				w.Parent = desc
			end
		end
		weldPart(lt, "WaistBelt", Vector3.new(tw * 1.18, th * 0.28, td * 1.20), CFrame.new(0, th * 0.36, 0), trimCol)
		weldPart(lt, "BeltBuckle", Vector3.new(tw * 0.16, th * 0.34, td * 0.12), CFrame.new(0, th * 0.36, -td * 0.62), metalCol, Enum.Material.Metal, true)
		if isShorts and isFemale then
			weldPart(lt, "ShortsBowL", Vector3.new(tw * 0.16, th * 0.22, td * 0.10), CFrame.new(-tw * 0.10, th * 0.36, -td * 0.64) * CFrame.Angles(0, 0, math.rad(16)), trimCol, Enum.Material.SmoothPlastic, true)
			weldPart(lt, "ShortsBowR", Vector3.new(tw * 0.16, th * 0.22, td * 0.10), CFrame.new(tw * 0.10, th * 0.36, -td * 0.64) * CFrame.Angles(0, 0, math.rad(-16)), trimCol, Enum.Material.SmoothPlastic, true)
		elseif shape == "Waders" then
			-- Front wading suspender clips on waist belt
			for _, s in ipairs({ -1, 1 }) do
				weldPart(lt, "WaderClip" .. s, Vector3.new(tw * 0.12, th * 0.30, td * 0.10), CFrame.new(s * tw * 0.28, th * 0.42, -td * 0.61), metalCol, Enum.Material.Metal, true)
			end
		end
	end

	-- 2. Clone & scale the 1-EM leg tube onto UpperLeg (+ LowerLeg unless Shorts)
	local legNames = if isShorts
		then { "LeftUpperLeg", "RightUpperLeg" }
		else { "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg" }

	for _, legName in ipairs(legNames) do
		local leg = character:FindFirstChild(legName)
		if leg and leg:IsA("BasePart") then
			local legHalf = leg.Size / 2
			local scaleVec = Vector3.new(legHalf.X / legDefault.X, legHalf.Y / legDefault.Y, legHalf.Z / legDefault.Z)
			local clone = template:Clone()
			clone.Name = legName .. "Pants"
			clone.Parent = pantsModel
			for _, desc in ipairs(clone:GetDescendants()) do
				if desc:IsA("BasePart") then
					local p = desc.CFrame.Position
					local rot = desc.CFrame.Rotation
					desc.Size = desc.Size * scaleVec
					desc.CFrame = leg.CFrame * CFrame.new(p.X * scaleVec.X, p.Y * scaleVec.Y, p.Z * scaleVec.Z) * rot
					desc.Anchored = false
					desc.CanCollide = false
					desc.Massless = true
					local w = Instance.new("WeldConstraint")
					w.Part0 = leg
					w.Part1 = desc
					w.Parent = desc
				end
			end

			local lw, lh, ld = leg.Size.X, leg.Size.Y, leg.Size.Z
			local isLeft = string.sub(legName, 1, 4) == "Left"
			local xOut = if isLeft then -1 else 1
			local isUpper = string.find(legName, "UpperLeg", 1, true) ~= nil

			if isUpper then
				-- Side thigh cargo/utility pockets + flaps + embroidered thigh badge (0 EM)
				if shape == "Cargo" or shape == "Shorts" then
					weldPart(leg, legName .. "Pocket", Vector3.new(lw * 0.18, lh * 0.46, ld * 0.62), CFrame.new(xOut * lw * 0.56, -lh * 0.04, 0), mainCol, Enum.Material.SmoothPlastic, isFemale)
					weldPart(leg, legName .. "Flap", Vector3.new(lw * 0.20, lh * 0.14, ld * 0.64), CFrame.new(xOut * lw * 0.57, lh * 0.16, 0), trimCol, Enum.Material.SmoothPlastic, isFemale)
				elseif shape == "Overpants" then
					weldPart(leg, legName .. "Zip", Vector3.new(lw * 0.08, lh * 0.42, ld * 0.08), CFrame.new(xOut * lw * 0.56, 0, -ld * 0.24), metalCol, Enum.Material.Metal)
				end
				if isShorts then
					weldPart(leg, legName .. "ShortsCuff", Vector3.new(lw * 1.18, lh * 0.14, ld * 1.18), CFrame.new(0, -lh * 0.42, 0), trimCol)
				end
				-- Embroidered pixel-art badge on outer thigh
				local bw = (if isWideBadge then 0.38 else 0.30) * lw * 1.3
				local bh = (if isWideBadge then 0.20 else 0.30) * lw * 1.3
				local bPart = weldPart(leg, legName .. "ThighBadge", Vector3.new(0.01, bh, bw), CFrame.new(xOut * (lw * 0.57 + 0.02), lh * 0.30, -ld * 0.10), Color3.new(1, 1, 1))
				bPart.Transparency = 1
				PatternTexture.ApplyBadge(bPart, if xOut > 0 then Enum.NormalId.Right else Enum.NormalId.Left, badgeKind)
			else
				-- LowerLeg: knee pads (Cargo / Waders) + ankle storm cuffs / scalloped trim (0 EM)
				if shape == "Cargo" or shape == "Waders" then
					local padCol = if isFemale then trimCol else Color3.fromHex("#282d33")
					weldPart(leg, legName .. "KneePad", Vector3.new(lw * 0.72, lh * 0.34, ld * 0.18), CFrame.new(0, lh * 0.32, -ld * 0.54), padCol, Enum.Material.SmoothPlastic, true)
				end
				if shape == "Waders" and isFemale then
					for i = 0, 7 do
						local t = (i / 8) * math.pi * 2
						weldPart(leg, legName .. "AnkleLace" .. i, Vector3.new(lw * 0.18, lw * 0.14, lw * 0.18), CFrame.new(math.cos(t) * lw * 0.54, -lh * 0.42, math.sin(t) * ld * 0.54), trimCol, Enum.Material.SmoothPlastic, true)
					end
				else
					weldPart(leg, legName .. "AnkleCuff", Vector3.new(lw * 1.18, lh * 0.14, ld * 1.18), CFrame.new(0, -lh * 0.42, 0), trimCol)
				end
			end
		end
	end

	return pantsModel
end

-- 0-EM OBB-fitted wrist charm / watch: uses getMeshOBB(LeftLowerArm) and expands radially when a sleeved jacket is worn so the charm ALWAYS sits ON TOP OF the jacket sleeve!
local function hasSleevedJacket(character: Model): boolean
	local folder = character:FindFirstChild("EquippedSmoothOutfit")
	if not folder then
		return false
	end
	return folder:FindFirstChild("LeftLowerArmSleeve", true) ~= nil
end

local function equipCharm(character: Model, spec: AttachmentSpec, limb: BasePart, parent: Instance): Instance?
	local armObb = getMeshOBB(limb)
	local armCF = limb.CFrame * armObb.CF
	local rawHalf = armObb.Size / 2
	-- If wearing a sleeved jacket, expand X/Z to hug cleanly OUTSIDE the oval sleeve & storm cuff (0% corner poke-through, 0% side overhang!)
	local onJacket = hasSleevedJacket(character)
	local sleeveMul = if onJacket then 1.22 else 1.0
	local armHalf = Vector3.new(rawHalf.X * sleeveMul, rawHalf.Y, rawHalf.Z * sleeveMul)
	local originCF = if onJacket then armCF * CFrame.new(0, -0.06 * rawHalf.Y, 0) else armCF
	local model = spec.BuilderFn(parent, originCF, armHalf)
	if model == nil then
		return nil
	end
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.Anchored = false
			desc.CanCollide = false
			desc.Massless = true
			local w = Instance.new("WeldConstraint")
			w.Part0 = limb
			w.Part1 = desc
			w.Parent = desc
		end
	end
	return model
end

function OutfitVisual.EquipItem(character: Model, itemKey: string): Instance?
	local spec = ITEM_SPECS[itemKey]
	if not spec then
		warn(`[OutfitVisual] Item not in ITEM_SPECS: {itemKey}`)
		return nil
	end

	local limb = character:FindFirstChild(spec.LimbName)
	if not limb or not limb:IsA("BasePart") then
		return nil
	end

	local visualFolder = character:FindFirstChild("EquippedSmoothOutfit")
	if not visualFolder then
		local folder = Instance.new("Folder")
		folder.Name = "EquippedSmoothOutfit"
		folder.Parent = character
		visualFolder = folder
	end

	for _, child in ipairs((visualFolder :: Folder):GetChildren()) do
		if child:GetAttribute("EquipSlot") == spec.Slot then
			child:Destroy()
		end
	end

	local built: Instance?
	if spec.GloveFit then
		built = equipGlove(character, spec, limb, visualFolder :: Folder)
	elseif spec.FootPairFit then
		built = equipFootPair(character, spec, visualFolder :: Folder)
	elseif spec.PantsFit then
		built = equipPants(character, spec, visualFolder :: Folder)
	elseif spec.CharmFit then
		built = equipCharm(character, spec, limb, visualFolder :: Folder)
	elseif spec.HatFit or spec.OBBFit then
		built = equipOBBFit(character, spec, limb, visualFolder :: Folder)
	else
		built = acquireVisualInstance(spec, visualFolder :: Folder, limb.CFrame)
	end
	if built == nil then
		return nil
	end
	built:SetAttribute("EquipSlot", spec.Slot)
	built:SetAttribute("ItemKey", itemKey)

	if not spec.GloveFit and not spec.HatFit and not spec.OBBFit and not spec.FootPairFit and not spec.PantsFit and not spec.CharmFit then
		fitAndWeldToLimb(built, limb, spec)
	end
	-- If a Torso jacket was just equipped/changed, automatically re-fit any worn Charm so it sits ON TOP of sleeves!
	if spec.Slot == "Torso" then
		for _, child in ipairs((visualFolder :: Folder):GetChildren()) do
			if child:GetAttribute("EquipSlot") == "Charm" then
				local charmKey = child:GetAttribute("ItemKey")
				if type(charmKey) == "string" then
					OutfitVisual.EquipItem(character, charmKey)
				end
				break
			end
		end
	end
	return built
end

function OutfitVisual.EquipFullSet(character: Model, itemKeys: { string })
	OutfitVisual.ClearAll(character)
	for _, key in ipairs(itemKeys) do
		OutfitVisual.EquipItem(character, key)
	end
end

function OutfitVisual.ClearAll(character: Model)
	local visualFolder = character:FindFirstChild("EquippedSmoothOutfit")
	if visualFolder then
		visualFolder:Destroy()
	end
	for _, hand in ipairs({ character:FindFirstChild("RightHand"), character:FindFirstChild("LeftHand") }) do
		local t = hand and hand:GetAttribute("GloveHandT")
		if t then
			(hand :: BasePart).Transparency = t
			hand:SetAttribute("GloveHandT", nil)
		end
	end
	for _, leg in ipairs({ character:FindFirstChild("RightLowerLeg"), character:FindFirstChild("LeftLowerLeg") }) do
		local t = leg and leg:GetAttribute("BootLegT")
		if t then
			(leg :: BasePart).Transparency = t
			leg:SetAttribute("BootLegT", nil)
		end
	end
	for _, foot in ipairs({ character:FindFirstChild("RightFoot"), character:FindFirstChild("LeftFoot") }) do
		local t = foot and foot:GetAttribute("BootFootT")
		if t then
			(foot :: BasePart).Transparency = t
			foot:SetAttribute("BootFootT", nil)
		end
	end
end

return OutfitVisual
