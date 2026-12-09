--!strict
-- Smooth+sharp hybrid fishing apparel (owner's Gemini+DeepSeek package, 2026-12-07).

local SmoothMeshBuilder = require(script.Parent.Parent.SmoothMeshBuilder)
local PatternTexture = require(script.Parent.Parent.PatternTexture)
local PinkRosetteTile = require(script.Parent.Parent.Patterns.PinkRosetteTile)

-- Look-only parameters of the OBB-fitted fishing hat (Boonie / SunHat / BaseballCap / Beanie).
export type HatStyle = {
	Gender: "Male" | "Female",
	Shape: ("Boonie" | "SunHat" | "BaseballCap" | "Beanie")?,
	BandColor: Color3,
	Tile: PatternTexture.TileSpec,
	TileStuds: number?,
	Detail: "BlueCamo" | "TanKnit" | "BrownLeather" | "PinkPolka" | "CoralMermaid" | "LavenderQuilt",
}
export type PantsShape = "Cargo" | "Waders" | "Shorts" | "Overpants"
export type PantsStyle = {
	Gender: "Male" | "Female",
	Shape: PantsShape,
	TrimColor: Color3,
	AccentColor: Color3,
	Tile: PatternTexture.TileSpec,
	TileStuds: number?,
	Detail: "BlueCamo" | "TanKnit" | "BrownLeather" | "PinkPolka" | "CoralMermaid" | "LavenderQuilt",
}
export type JacketShape = "Vest" | "Rain" | "Wading" | "Anorak" | "Insulated"
export type JacketStyle = {
	Gender: "Male" | "Female",
	Shape: JacketShape,
	TrimColor: Color3,
	AccentColor: Color3,
	Tile: PatternTexture.TileSpec,
	TileStuds: number?,
	Detail: "BlueCamo" | "TanKnit" | "BrownLeather" | "PinkPolka" | "CoralMermaid" | "LavenderQuilt",
}
export type PantsShape = "Cargo" | "Waders" | "Shorts" | "Overpants"
export type PantsStyle = {
	Gender: "Male" | "Female",
	Shape: PantsShape,
	TrimColor: Color3,
	AccentColor: Color3,
	Tile: PatternTexture.TileSpec,
	TileStuds: number?,
	Detail: "BlueCamo" | "TanKnit" | "BrownLeather" | "PinkPolka" | "CoralMermaid" | "LavenderQuilt",
}
export type ShoeShape = "Swallow" | "Deck" | "Wading" | "Boat"
export type ShoeStyle = {
	Gender: "Male" | "Female",
	Shape: ShoeShape,
	TrimColor: Color3,
	AccentColor: Color3,
	Tile: PatternTexture.TileSpec,
	TileStuds: number?,
	Detail: "BlueCamo" | "TanKnit" | "BrownLeather" | "PinkPolka" | "CoralMermaid" | "LavenderQuilt",
}
export type PantsShape = "Cargo" | "Waders" | "Shorts" | "Overpants"
export type PantsStyle = {
	Gender: "Male" | "Female",
	Shape: PantsShape,
	TrimColor: Color3,
	AccentColor: Color3,
	Tile: PatternTexture.TileSpec,
	TileStuds: number?,
	Detail: "BlueCamo" | "TanKnit" | "BrownLeather" | "PinkPolka" | "CoralMermaid" | "LavenderQuilt",
}
export type CharmShape = "Watch" | "Band" | "Paracord" | "Beaded"
export type CharmStyle = {
	Gender: "Male" | "Female",
	Shape: CharmShape,
	TrimColor: Color3,
	AccentColor: Color3,
	Detail: "BlueCamo" | "TanKnit" | "BrownLeather" | "PinkPolka" | "CoralMermaid" | "LavenderQuilt",
}
export type GloveStyle = {
	BodyColor: Color3?,
	CuffColor: Color3?,
	Tile: PatternTexture.TileSpec?,
	TileStuds: number?,
	Detail: ("BlueCamo" | "TanKnit" | "BrownLeather" | "PinkPolka" | "CoralMermaid" | "LavenderQuilt")?,
}

local SmoothFishingApparel = {}

-- Strong refs to every builder (and so its EditableMesh): if the EditableMesh is collected/destroyed the MeshPart loses its geometry
-- and shows as a checkered box (verified 2026-12-07, see MeshKit2). Never drop these.
local alive: { any } = {}

local function makeEllipseRing(center: Vector3, rx: number, rz: number, segs: number, frontPinch: number?): { Vector3 }
	local pts: { Vector3 } = {}
	local pinch = frontPinch or 0
	for i = 0, segs - 1 do
		local theta = (i / segs) * math.pi * 2
		local cosT = math.cos(theta)
		local sinT = math.sin(theta)
		local zScale = if sinT < 0 then (rz * (1 - pinch)) else rz
		table.insert(pts, center + Vector3.new(cosT * rx, 0, sinT * zScale))
	end
	return pts
end

-- 1. BOONIE HAT
function SmoothFishingApparel.BuildSmoothBoonieHat(parent: Instance, origin: CFrame): Model
	local model = Instance.new("Model")
	model.Name = "SmoothBoonieHat"

	local hatMesh = SmoothMeshBuilder.new("HatBody", Color3.fromHex("#6C754A"), Enum.Material.SmoothPlastic)
	hatMesh:LoftRings({
		makeEllipseRing(Vector3.new(0, 0.00, 0), 1.18, 1.25, 40),
		makeEllipseRing(Vector3.new(0, 0.04, 0), 1.16, 1.23, 40),
		makeEllipseRing(Vector3.new(0, 0.14, 0), 0.72, 0.78, 40),
		makeEllipseRing(Vector3.new(0, 0.16, 0), 0.65, 0.71, 40),
		makeEllipseRing(Vector3.new(0, 0.56, 0), 0.62, 0.68, 40),
		makeEllipseRing(Vector3.new(0, 0.64, 0), 0.54, 0.60, 40),
		makeEllipseRing(Vector3.new(0, 0.66, 0), 0.42, 0.47, 40),
	}, false, true, { [2] = true, [4] = true, [6] = true })
	hatMesh:Build(model, origin)

	local bandMesh = SmoothMeshBuilder.new("HatWebbingBand", Color3.fromHex("#42492C"), Enum.Material.SmoothPlastic)
	bandMesh:LoftRings({
		makeEllipseRing(Vector3.new(0, 0.17, 0), 0.665, 0.725, 40),
		makeEllipseRing(Vector3.new(0, 0.27, 0), 0.665, 0.725, 40),
	}, true, true)
	for deg = 0, 330, 30 do
		local rad = math.rad(deg)
		local lx = math.cos(rad) * 0.675
		local lz = math.sin(rad) * 0.735
		bandMesh:AddSharpBevelBox(Vector3.new(lx, 0.22, lz), Vector3.new(0.03, 0.11, 0.03), 0.005)
	end
	bandMesh:Build(model, origin)

	local eyeletMesh = SmoothMeshBuilder.new("HatEyelets", Color3.fromHex("#363B3E"), Enum.Material.Metal)
	for _, side in ipairs({ -1, 1 }) do
		for _, zOff in ipairs({ -0.14, 0.14 }) do
			eyeletMesh:AddSharpBevelBox(Vector3.new(side * 0.635, 0.44, zOff), Vector3.new(0.03, 0.07, 0.07), 0.015)
		end
	end
	eyeletMesh:Build(model, origin)

	local cordMesh = SmoothMeshBuilder.new("HatLineCoil", Color3.fromHex("#B8A57E"), Enum.Material.SmoothPlastic)
	local coilPts: { Vector3 } = {}
	for i = 0, 24 do
		local a = (i / 24) * math.pi * 4
		table.insert(coilPts, Vector3.new(0.66 + (i * 0.001), 0.26 + math.sin(a) * 0.09, -0.05 + math.cos(a) * 0.09))
	end
	cordMesh:AddTubePath(coilPts, 0.015, 10)
	cordMesh:Build(model, origin)

	local bobberRed = SmoothMeshBuilder.new("BobberRed", Color3.fromHex("#C94A38"), Enum.Material.SmoothPlastic)
	bobberRed:AddSharpBevelBox(Vector3.new(0.69, 0.20, -0.22), Vector3.new(0.11, 0.13, 0.11), 0.035)
	bobberRed:Build(model, origin)

	local bobberWhite = SmoothMeshBuilder.new("BobberWhite", Color3.fromHex("#EAE6DF"), Enum.Material.SmoothPlastic)
	bobberWhite:AddSharpBevelBox(Vector3.new(0.69, 0.31, -0.22), Vector3.new(0.11, 0.11, 0.11), 0.035)
	bobberWhite:Build(model, origin)

	model.Parent = parent
	return model
end

-- 2. TACKLE UTILITY VEST
function SmoothFishingApparel.BuildSmoothTackleVest(parent: Instance, origin: CFrame): Model
	local model = Instance.new("Model")
	model.Name = "SmoothTackleVest"

	local bodyMesh = SmoothMeshBuilder.new("VestBody", Color3.fromHex("#6C754A"), Enum.Material.SmoothPlastic)
	bodyMesh:LoftRings({
		makeEllipseRing(Vector3.new(0, 0.00, 0), 0.94, 0.56, 36, 0.04),
		makeEllipseRing(Vector3.new(0, 0.05, 0), 0.96, 0.58, 36, 0.04),
		makeEllipseRing(Vector3.new(0, 1.25, 0), 0.98, 0.60, 36, 0.10),
		makeEllipseRing(Vector3.new(0, 1.92, 0), 0.80, 0.48, 36, 0.14),
		makeEllipseRing(Vector3.new(0, 1.98, 0), 0.72, 0.44, 36, 0.14),
	}, true, true, { [2] = true, [4] = true })
	bodyMesh:AddSharpBevelBox(Vector3.new(-0.34, 1.72, -0.44), Vector3.new(0.18, 0.48, 0.08), 0.02)
	bodyMesh:AddSharpBevelBox(Vector3.new(0.34, 1.72, -0.44), Vector3.new(0.18, 0.48, 0.08), 0.02)
	bodyMesh:Build(model, origin)

	local pocketMesh = SmoothMeshBuilder.new("VestPockets", Color3.fromHex("#B8A57E"), Enum.Material.SmoothPlastic)
	for _, px in ipairs({ -0.64, -0.27, 0.27, 0.64 }) do
		pocketMesh:AddSharpBevelBox(Vector3.new(px, 0.32, -0.57), Vector3.new(0.28, 0.44, 0.13), 0.015)
	end
	pocketMesh:AddSharpBevelBox(Vector3.new(-0.48, 1.05, -0.57), Vector3.new(0.42, 0.52, 0.14), 0.015)
	pocketMesh:AddSharpBevelBox(Vector3.new(0.48, 1.05, -0.57), Vector3.new(0.42, 0.52, 0.14), 0.015)
	pocketMesh:Build(model, origin)

	local flapMesh = SmoothMeshBuilder.new("VestPocketFlaps", Color3.fromHex("#4D5434"), Enum.Material.SmoothPlastic)
	for _, px in ipairs({ -0.64, -0.27, 0.27, 0.64 }) do
		flapMesh:AddSharpBevelBox(Vector3.new(px, 0.49, -0.61), Vector3.new(0.30, 0.14, 0.08), 0.01)
	end
	flapMesh:AddSharpBevelBox(Vector3.new(-0.48, 1.25, -0.61), Vector3.new(0.44, 0.16, 0.09), 0.01)
	flapMesh:AddSharpBevelBox(Vector3.new(0.48, 1.25, -0.61), Vector3.new(0.44, 0.16, 0.09), 0.01)
	flapMesh:Build(model, origin)

	local metalMesh = SmoothMeshBuilder.new("VestHardware", Color3.fromHex("#2B2F32"), Enum.Material.Metal)
	for _, gy in ipairs({ 0.44, 0.96 }) do
		metalMesh:AddSharpBevelBox(Vector3.new(-0.14, gy, -0.60), Vector3.new(0.14, 0.08, 0.04), 0.005)
		metalMesh:AddSharpBevelBox(Vector3.new(0.14, gy, -0.60), Vector3.new(0.14, 0.08, 0.04), 0.005)
		metalMesh:AddSharpBevelBox(Vector3.new(0, gy, -0.62), Vector3.new(0.16, 0.13, 0.06), 0.01)
	end
	for _, px in ipairs({ -0.64, -0.27, 0.27, 0.64 }) do
		metalMesh:AddSharpBevelBox(Vector3.new(px, 0.45, -0.65), Vector3.new(0.04, 0.04, 0.02), 0.008)
	end
	metalMesh:AddSharpBevelBox(Vector3.new(-0.48, 1.21, -0.66), Vector3.new(0.05, 0.05, 0.02), 0.01)
	metalMesh:AddSharpBevelBox(Vector3.new(0.48, 1.21, -0.66), Vector3.new(0.05, 0.05, 0.02), 0.01)
	metalMesh:Build(model, origin)

	local badgeFrame = SmoothMeshBuilder.new("BadgeFrame", Color3.fromHex("#1F1D1B"), Enum.Material.SmoothPlastic)
	badgeFrame:AddSharpBevelBox(Vector3.new(0.46, 1.56, -0.54), Vector3.new(0.32, 0.22, 0.04), 0.008)
	badgeFrame:Build(model, origin)

	local badgeFish = SmoothMeshBuilder.new("BadgeFish", Color3.fromHex("#4B8B9E"), Enum.Material.SmoothPlastic)
	badgeFish:AddSharpBevelBox(Vector3.new(0.46, 1.56, -0.56), Vector3.new(0.20, 0.10, 0.03), 0.01)
	badgeFish:Build(model, origin)

	model.Parent = parent
	return model
end

-- 3A. COBALT PUFFER TORSO (R15 UpperTorso, sleeves separate so arms do not clip)
function SmoothFishingApparel.BuildSmoothPufferTorso(parent: Instance, origin: CFrame): Model
	local model = Instance.new("Model")
	model.Name = "SmoothPufferTorso"

	local jacketMesh = SmoothMeshBuilder.new("PufferBody", Color3.fromHex("#25659E"), Enum.Material.SmoothPlastic)
	local slices: { { Vector3 } } = {}
	local sharpMarks: { [number]: boolean } = {}

	local baffles = 5
	local ringIndex = 1
	for b = 0, baffles - 1 do
		local y0 = 0.12 + b * 0.38
		local yMid = y0 + 0.19
		local y1 = y0 + 0.38
		local taper0 = if y0 > 1.5 then (y0 - 1.5) * 0.35 else 0
		local taperMid = if yMid > 1.5 then (yMid - 1.5) * 0.35 else 0

		table.insert(slices, makeEllipseRing(Vector3.new(0, y0, 0), 0.88 - taper0, 0.50, 36))
		sharpMarks[ringIndex] = true
		ringIndex += 1

		table.insert(slices, makeEllipseRing(Vector3.new(0, yMid, 0), 0.99 - taperMid, 0.62, 36))
		ringIndex += 1

		if b == baffles - 1 then
			table.insert(slices, makeEllipseRing(Vector3.new(0, y1, 0), 0.76, 0.46, 36))
			sharpMarks[ringIndex] = true
		end
	end
	jacketMesh:LoftRings(slices, true, true, sharpMarks)

	-- Collar / hood
	jacketMesh:LoftRings({
		makeEllipseRing(Vector3.new(0, 2.00, 0.04), 0.48, 0.48, 32),
		makeEllipseRing(Vector3.new(0, 2.32, 0.08), 0.62, 0.64, 32),
		makeEllipseRing(Vector3.new(0, 2.64, 0.06), 0.46, 0.48, 32),
	}, false, true, { [1] = true, [3] = true })
	jacketMesh:Build(model, origin)

	local cuffMesh = SmoothMeshBuilder.new("PufferWaistRib", Color3.fromHex("#194873"), Enum.Material.SmoothPlastic)
	cuffMesh:LoftRings({
		makeEllipseRing(Vector3.new(0, 0.00, 0), 0.88, 0.50, 36),
		makeEllipseRing(Vector3.new(0, 0.12, 0), 0.88, 0.50, 36),
	}, true, true)
	cuffMesh:Build(model, origin)

	local zipMesh = SmoothMeshBuilder.new("PufferZipper", Color3.fromHex("#D9A74A"), Enum.Material.Metal)
	zipMesh:AddSharpBevelBox(Vector3.new(0, 1.02, -0.62), Vector3.new(0.06, 1.98, 0.04), 0.008)
	zipMesh:AddSharpBevelBox(Vector3.new(0, 1.88, -0.65), Vector3.new(0.04, 0.11, 0.03), 0.005)
	zipMesh:AddSharpBevelBox(Vector3.new(0.36, 1.38, -0.61), Vector3.new(0.04, 0.38, 0.04), 0.005)
	zipMesh:AddSharpBevelBox(Vector3.new(-0.56, 0.56, -0.58), Vector3.new(0.04, 0.42, 0.04), 0.005)
	zipMesh:AddSharpBevelBox(Vector3.new(0.56, 0.56, -0.58), Vector3.new(0.04, 0.42, 0.04), 0.005)
	zipMesh:Build(model, origin)

	local cordMesh = SmoothMeshBuilder.new("HoodieCords", Color3.fromHex("#EAE6DF"), Enum.Material.SmoothPlastic)
	for _, side in ipairs({ -1, 1 }) do
		cordMesh:AddTubePath({
			Vector3.new(side * 0.16, 2.04, -0.48),
			Vector3.new(side * 0.18, 1.80, -0.62),
			Vector3.new(side * 0.17, 1.54, -0.63),
		}, 0.022, 12)
	end
	cordMesh:Build(model, origin)

	model.Parent = parent
	return model
end

-- 3B. COBALT PUFFER SLEEVE (R15 Left/Right UpperArm)
function SmoothFishingApparel.BuildSmoothPufferSleeve(parent: Instance, origin: CFrame): Model
	local model = Instance.new("Model")
	model.Name = "SmoothPufferSleeve"

	local sleeveMesh = SmoothMeshBuilder.new("SleeveBody", Color3.fromHex("#25659E"), Enum.Material.SmoothPlastic)
	local armSlices: { { Vector3 } } = {}
	local armSharp: { [number]: boolean } = {}
	local aIdx = 1

	for b = 0, 3 do
		local t0 = b / 4
		local tMid = (b + 0.5) / 4
		local t1 = (b + 1) / 4
		local y0, yMid, y1 = 0.18 + t0 * 1.52, 0.18 + tMid * 1.52, 0.18 + t1 * 1.52

		table.insert(armSlices, makeEllipseRing(Vector3.new(0, y0, 0), 0.24, 0.24, 24))
		armSharp[aIdx] = true
		aIdx += 1
		table.insert(armSlices, makeEllipseRing(Vector3.new(0, yMid, 0), 0.30, 0.30, 24))
		aIdx += 1
		if b == 3 then
			table.insert(armSlices, makeEllipseRing(Vector3.new(0, y1, 0), 0.25, 0.25, 24))
			armSharp[aIdx] = true
		end
	end
	sleeveMesh:LoftRings(armSlices, true, true, armSharp)
	sleeveMesh:Build(model, origin)

	local cuffMesh = SmoothMeshBuilder.new("SleeveCuff", Color3.fromHex("#194873"), Enum.Material.SmoothPlastic)
	cuffMesh:LoftRings({
		makeEllipseRing(Vector3.new(0, 0.00, 0), 0.20, 0.20, 24),
		makeEllipseRing(Vector3.new(0, 0.18, 0), 0.22, 0.22, 24),
	}, true, true)
	cuffMesh:Build(model, origin)

	model.Parent = parent
	return model
end

-- 3C. WHOLE JACKET (gallery display)
function SmoothFishingApparel.BuildSmoothPufferJacket(parent: Instance, origin: CFrame): Model
	local model = Instance.new("Model")
	model.Name = "SmoothPufferJacket"

	SmoothFishingApparel.BuildSmoothPufferTorso(model, origin)
	SmoothFishingApparel.BuildSmoothPufferSleeve(model, origin * CFrame.new(-1.12, 0.12, 0) * CFrame.Angles(0, 0, math.rad(-8)))
	SmoothFishingApparel.BuildSmoothPufferSleeve(model, origin * CFrame.new(1.12, 0.12, 0) * CFrame.Angles(0, 0, math.rad(8)))

	model.Parent = parent
	return model
end

-- 4. ANGLER ANKLE BOOT (hollow collar so the R15 calf goes inside)
function SmoothFishingApparel.BuildSmoothAnglerBoot(parent: Instance, origin: CFrame): Model
	local model = Instance.new("Model")
	model.Name = "SmoothAnglerBoot"

	local bootMesh = SmoothMeshBuilder.new("BootUpper", Color3.fromHex("#6C754A"), Enum.Material.SmoothPlastic)
	bootMesh:LoftRings({
		makeEllipseRing(Vector3.new(0, 0.14, -0.18), 0.33, 0.62, 32),
		makeEllipseRing(Vector3.new(0, 0.32, -0.12), 0.31, 0.52, 32),
		makeEllipseRing(Vector3.new(0, 0.52, 0.04), 0.27, 0.33, 32),
		makeEllipseRing(Vector3.new(0, 1.08, 0.06), 0.29, 0.33, 32),
		makeEllipseRing(Vector3.new(0, 1.24, 0.06), 0.31, 0.35, 32),
		makeEllipseRing(Vector3.new(0, 1.24, 0.06), 0.24, 0.28, 32),
		makeEllipseRing(Vector3.new(0, 0.90, 0.06), 0.23, 0.27, 32),
	}, true, false, { [1] = true, [4] = true, [5] = true, [6] = true })
	bootMesh:Build(model, origin)

	local tanPanel = SmoothMeshBuilder.new("BootTanPanel", Color3.fromHex("#B8A57E"), Enum.Material.SmoothPlastic)
	tanPanel:AddSharpBevelBox(Vector3.new(0, 0.72, -0.22), Vector3.new(0.24, 0.68, 0.12), 0.015)
	tanPanel:AddSharpBevelBox(Vector3.new(0, 0.65, 0.12), Vector3.new(0.58, 0.58, 0.44), 0.03)
	tanPanel:Build(model, origin)

	local laceMesh = SmoothMeshBuilder.new("BootLaces", Color3.fromHex("#4A3828"), Enum.Material.SmoothPlastic)
	for i = 0, 3 do
		local y = 0.46 + i * 0.15
		local z = -0.34 + i * 0.03
		laceMesh:AddTubePath({
			Vector3.new(-0.15, y, z + 0.04),
			Vector3.new(0.00, y + 0.02, z - 0.02),
			Vector3.new(0.15, y, z + 0.04),
		}, 0.018, 10)
	end
	laceMesh:Build(model, origin)

	local soleMesh = SmoothMeshBuilder.new("BootLuggedSole", Color3.fromHex("#3B2C1E"), Enum.Material.SmoothPlastic)
	soleMesh:AddSharpBevelBox(Vector3.new(0, 0.09, -0.18), Vector3.new(0.70, 0.10, 1.28), 0.015)
	for z = -0.74, 0.38, 0.16 do
		soleMesh:AddSharpBevelBox(Vector3.new(0, 0.025, z), Vector3.new(0.72, 0.05, 0.09), 0.008)
	end
	soleMesh:Build(model, origin)

	model.Parent = parent
	return model
end

-- 5. CAMO GRIP GLOVE
function SmoothFishingApparel.BuildSmoothGlove(parent: Instance, origin: CFrame): Model
	local model = Instance.new("Model")
	model.Name = "SmoothFishingGlove"

	local gloveMesh = SmoothMeshBuilder.new("GloveBody", Color3.fromHex("#264356"), Enum.Material.SmoothPlastic)
	gloveMesh:LoftRings({
		makeEllipseRing(Vector3.new(0, 0.14, 0), 0.32, 0.18, 28),
		makeEllipseRing(Vector3.new(0, 0.45, 0), 0.36, 0.20, 28),
		makeEllipseRing(Vector3.new(0, 0.80, 0), 0.38, 0.18, 28),
	}, true, true, { [1] = true, [3] = true })

	local fingerSpecs = {
		{ x = -0.27, h = 0.48, r = 0.074 },
		{ x = -0.09, h = 0.56, r = 0.078 },
		{ x = 0.09, h = 0.53, r = 0.076 },
		{ x = 0.26, h = 0.42, r = 0.068 },
	}
	for _, f in ipairs(fingerSpecs) do
		gloveMesh:LoftRings({
			makeEllipseRing(Vector3.new(f.x, 0.76, 0), f.r, f.r * 0.88, 20),
			makeEllipseRing(Vector3.new(f.x, 0.76 + f.h * 0.55, -0.02), f.r * 0.90, f.r * 0.82, 20),
			makeEllipseRing(Vector3.new(f.x, 0.76 + f.h, -0.04), f.r * 0.70, f.r * 0.65, 20),
		}, false, true, { [2] = true })
	end

	gloveMesh:LoftRings({
		makeEllipseRing(Vector3.new(0.34, 0.32, -0.04), 0.09, 0.09, 20),
		makeEllipseRing(Vector3.new(0.48, 0.54, -0.08), 0.08, 0.08, 20),
		makeEllipseRing(Vector3.new(0.54, 0.70, -0.10), 0.062, 0.062, 20),
	}, false, true, { [2] = true })
	gloveMesh:Build(model, origin)

	local padMesh = SmoothMeshBuilder.new("GlovePads", Color3.fromHex("#182834"), Enum.Material.SmoothPlastic)
	padMesh:AddSharpBevelBox(Vector3.new(0, 0.07, 0), Vector3.new(0.68, 0.14, 0.40), 0.02)
	padMesh:AddSharpBevelBox(Vector3.new(0, 0.68, -0.19), Vector3.new(0.68, 0.14, 0.06), 0.015)
	padMesh:AddSharpBevelBox(Vector3.new(0, 0.48, 0.20), Vector3.new(0.56, 0.34, 0.05), 0.015)
	padMesh:Build(model, origin)

	model.Parent = parent
	return model
end

-- 6. GLOVE (5 fingers), modelled in REAL STUDS around the hand's ORIENTED bounding box (see OutfitVisual getMeshOBB), not the part box:
-- some avatars have limb meshes that are rotated inside their part box (curled/relaxed hands), so the glove must follow the mesh.
-- `hs` = half-extents of the hand OBB (default: the standard R15 hand block 0.753 x 0.891 x 0.773). The glove is ~6% larger than that box.
-- Body frame: ORIGIN = centre of the hand OBB, y=+hs.Y is the WRIST (top of the hand), fingers hang along -Y; the palm faces the torso
-- (right hand -X, left +X), thumb on the palm side of the front edge (-Z), fingers line up along Z (index -Z .. pinky +Z).
-- Cuff frame: ORIGIN = the wrist (centre of the cuff band), so the cuff can be welded to the FOREARM and follow its axis.
-- The palm/fingers keep the full hand thickness (no skin beside the fingers); only grooves/tips are shaped. palmSide mirrors the thumb.
local GLOVE_DEFAULT_HS = Vector3.new(0.3766, 0.4453, 0.3865) -- default R15 hand half-extents
local ROD_R = 0.155 -- held rod radius (rod mesh is ~0.28-0.33 thick); the palm groove and finger loops keep clear of it
-- 6B. SVGS v2 GLOVE (Proportional anatomical palm + arched knuckles + tapered 4 fingers & thumb + snug true-oval cuff + tailored stitching)
-- Still strictly 1 EditableMesh per glove (2 EM per pair) + 0-EM true-oval SpecialMesh.Cylinder cuff & precision seams.
local function buildGlove(parent: Instance, origin: CFrame, palmSide: number, name: string, handHalf: Vector3?, _grip: Vector2?, rod: { Origin: Vector3, Dir: Vector3 }?, style: GloveStyle?, armHalf: Vector3?): Model
	local model = Instance.new("Model")
	model.Name = name

	local hs = handHalf or GLOVE_DEFAULT_HS
	local sx, sy, sz = hs.X / GLOVE_DEFAULT_HS.X, hs.Y / GLOVE_DEFAULT_HS.Y, hs.Z / GLOVE_DEFAULT_HS.Z
	local function P(pts: { Vector3 }): { Vector3 }
		local out: { Vector3 } = {}
		for i, p in pts do
			out[i] = Vector3.new(p.X * sx, (p.Y + GLOVE_DEFAULT_HS.Y) * sy, p.Z * sz)
		end
		return out
	end

	-- Soft organic rounded-oval cross-section with gentle dorsal crown (back of hand) and ergonomic palm contour
	local function organicPalmRing(y: number, hx: number, hz: number, cornerFrac: number, dorsalCrown: number): { Vector3 }
		local pts: { Vector3 } = {}
		local segs = 48
		local rx = hx * cornerFrac
		local rz = hz * cornerFrac
		local ix = math.max(0.005, hx - rx)
		local iz = math.max(0.005, hz - rz)
		for i = 0, segs - 1 do
			local t = (i / segs) * math.pi * 2
			local ct, st = math.cos(t), math.sin(t)
			local bx = math.sign(ct) * math.min(math.abs(ct) * 1.45, 1) * ix + ct * rx
			local bz = math.sign(st) * math.min(math.abs(st) * 1.45, 1) * iz + st * rz
			-- Subtle convex crown on the back of the hand (-palmSide), tapering smoothly to 0 at edges
			local u = bx * palmSide
			if u < 0 and dorsalCrown > 0 then
				local zFactor = math.max(0, 1 - (bz / math.max(hz, 0.01)) ^ 2)
				bx = bx - palmSide * dorsalCrown * zFactor
			end
			table.insert(pts, Vector3.new(bx, y, bz))
		end
		return pts
	end

	-- Skin-tight / ngepress athletic fit (slimmer than chunky R15 hand block; real Hand is hidden while gloved)
	local px, pz = GLOVE_DEFAULT_HS.X * 0.82, GLOVE_DEFAULT_HS.Z * 0.88
	local body = SmoothMeshBuilder.new(name .. "Body", (style and style.BodyColor) or Color3.fromHex("#3b6e94"), Enum.Material.SmoothPlastic)
	if style and style.Tile then
		body.UVTile = style.TileStuds or 0.4
	end

	-- Exact rod-channel half-pipe groove: 0 vertices ever enter the rod cylinder (ROD_R + 0.012)
	local function channel(pts: { Vector3 }): { Vector3 }
		if not rod then
			return pts
		end
		local D, O = rod.Dir :: Vector3, rod.Origin :: Vector3
		local hyp = math.sqrt(D.Y * D.Y + D.Z * D.Z)
		local uA, rc = O.X * palmSide, ROD_R + 0.012
		for i, q in pts do
			local dist = math.abs((q.Y - O.Y) * D.Z - (q.Z - O.Z) * D.Y) / hyp
			if dist < rc then
				local uMax = uA - math.sqrt(rc * rc - dist * dist)
				if q.X * palmSide > uMax then
					pts[i] = Vector3.new(palmSide * uMax, q.Y, q.Z)
				end
			end
		end
		return pts
	end

	local function ringAt(y: number, kx: number, kz: number, crown: number): { Vector3 }
		local pts = P(organicPalmRing(y, px * kx, pz * kz, 0.46, crown))
		local baseF = if rod then (px - 0.03) / (2 * px) else 0.90
		local wristBlend = math.clamp((y + 0.24) / 0.20, 0, 1)
		local f = baseF + (1.0 - baseF) * wristBlend
		for i, q in pts do
			local u = q.X * palmSide
			pts[i] = Vector3.new(palmSide * (-px * sx + (u + px * sx) * f), q.Y, q.Z)
		end
		return channel(pts)
	end

	-- Sleek anatomical palm loft: slim from wrist to knuckles (0 clown-glove bloat!)
	local PB = if rod then -0.50 else -0.46
	local rings: { { Vector3 } } = {
		ringAt(PB, 0.76, 0.86, 0.005),
		ringAt(PB + 0.025, 0.90, 0.95, 0.008),
		ringAt(PB + 0.06, 0.95, 0.98, 0.010),
	}
	for _, ry in { -0.37, -0.31, -0.25, -0.19, -0.13 } do
		if ry > PB + 0.065 then
			local archW = if ry <= -0.28 then 0.96 elseif ry <= -0.19 then 0.90 else 0.83
			local crown = if ry <= -0.25 then 0.010 else 0.006
			table.insert(rings, ringAt(ry, archW, archW, crown))
		end
	end
	-- Tight athletic wrist taper tucked cleanly inside the slim oval cuff
	table.insert(rings, ringAt(-0.08, 0.78, 0.82, 0.003))
	table.insert(rings, ringAt(-0.03, 0.72, 0.76, 0.001))
	table.insert(rings, ringAt(0.01, 0.66, 0.70, 0.0))
	body:LoftRings(rings, true, true)

	local uC, yC, alpha = 0, -0.62, 0
	local pivot: Vector3 = P({ Vector3.new(palmSide * uC, yC, 0) })[1]
	if rod then
		local d = (rod.Dir :: Vector3).Unit
		if d.Z < 0 then
			d = -d
		end
		alpha = math.atan2(-d.Y, d.Z)
		pivot = rod.Origin :: Vector3
		uC = pivot.X * palmSide / sx
		yC = pivot.Y / sy - GLOVE_DEFAULT_HS.Y
	end
	local function smooth01(t: number): number
		t = math.clamp(t, 0, 1)
		return t * t * (3 - 2 * t)
	end

	-- Tapered anatomical finger/thumb builder with smooth phalanx contour and rounded fingertip
	local function limbTapered(points: { Vector3 }, baseRadius: number, side: Vector3?, profileFn: ((number) -> number)?)
		local slices: { { Vector3 } } = {}
		local prevUp = side or Vector3.yAxis
		local function ringAtPt(pt: Vector3, tangent: Vector3, r: number): { Vector3 }
			local up = prevUp - tangent * prevUp:Dot(tangent)
			if up.Magnitude < 1e-3 then
				up = tangent:Cross(Vector3.xAxis)
			end
			up = up.Unit
			prevUp = up
			local right = tangent:Cross(up).Unit
			local ring: { Vector3 } = {}
			for k = 0, 15 do
				local a = (k / 16) * math.pi * 2
				local c, sn = math.cos(a), math.sin(a)
				local e = 2 / 2.6 -- soft oval-squircle anatomical finger cross-section
				table.insert(ring, pt + (right * (math.sign(c) * math.abs(c) ^ e) + up * (math.sign(sn) * math.abs(sn) ^ e)) * r)
			end
			return ring
		end
		local nPts = #points
		local endR = baseRadius
		for i, pt in points do
			local t = if i == 1 then points[2] - pt elseif i == nPts then pt - points[i - 1] else points[i + 1] - points[i - 1]
			local frac = if nPts > 1 then (i - 1) / (nPts - 1) else 0
			local r = baseRadius * (if profileFn then profileFn(frac) else 1)
			endR = r
			table.insert(slices, ringAtPt(pt, t.Unit, r))
		end
		local last, tan = points[nPts], (points[nPts] - points[nPts - 1]).Unit
		for _, deg in { 24, 48, 68, 82 } do
			table.insert(slices, ringAtPt(last + tan * endR * math.sin(math.rad(deg)), tan, endR * math.cos(math.rad(deg))))
		end
		body:LoftRings(slices, true, true)
	end

	local function fingerProfile(t: number): number
		-- Slightly fuller at knuckle base, subtle PIP joint contour around t=0.52, tapered rounded fingertip
		local joint = 0.04 * math.exp(-((t - 0.52) / 0.14) ^ 2)
		return (1.06 - 0.24 * t) + joint
	end

	local function claw(p: Vector3, s: number): Vector3
		local rel = P({ p })[1] - pivot
		local a = alpha * s
		local c, sn = math.cos(a), math.sin(a)
		return pivot + Vector3.new(rel.X, rel.Y * c - rel.Z * sn, rel.Y * sn + rel.Z * c)
	end

	local TUBE = (sx + sz) / 2
	local BAR = (if rod then 0.062 else 0.058) * TUBE
	local RLX = if rod then (ROD_R + 0.013 + BAR) / sx else 0.155
	local RLY = if rod then (ROD_R + 0.013 + BAR) / sy else 0.155
	-- Natural proportional finger spacing, thickness, and knuckle arch (Index, Middle, Ring, Pinky)
	local zList = if rod then { -0.265, -0.120, 0.025, 0.160 } else { -0.206, -0.069, 0.068, 0.198 }
	local fingerRMul = { 0.96, 1.03, 0.95, 0.80 }
	local fingerLenMul = { 0.96, 1.05, 0.97, 0.80 }
	local knuckleArchY = { -0.40, -0.43, -0.41, -0.37 }
	local fingerGuardAnchors: { { Pos: Vector3, Dir: Vector3, Out: Vector3 } } = {}

	for i, zc in zList do
		local rMul = fingerRMul[i]
		local lMul = fingerLenMul[i]
		local ky = knuckleArchY[i]
		if rod then
			local zs = zc * 0.78
			local pts = {
				claw(Vector3.new(palmSide * (uC - RLX), ky + 0.10, zs), 0),
				claw(Vector3.new(palmSide * (uC - RLX), yC + 0.03, zs), 0),
			}
			for k = 0, 9 do
				local ang = math.rad(180 + 21.5 * k)
				table.insert(pts, claw(Vector3.new(palmSide * (uC + RLX * math.cos(ang)), yC + RLY * math.sin(ang), zc), smooth01((k + 1) / 4)))
			end
			limbTapered(pts, rMul * BAR, Vector3.new(0, -math.sin(alpha), math.cos(alpha)), fingerProfile)
			local pA, pB = pts[3], pts[5]
			table.insert(fingerGuardAnchors, { Pos = pA:Lerp(pB, 0.5), Dir = (pB - pA).Unit, Out = Vector3.new(-palmSide, -0.20, 0).Unit })
		else
			-- Proportional open hand: natural arched knuckle origin + graceful anatomical finger curl
			local pts = P({
				Vector3.new(palmSide * -0.15, ky + 0.08, zc),
				Vector3.new(palmSide * -0.15, ky - 0.08 * lMul, zc),
				Vector3.new(palmSide * -0.12, ky - 0.19 * lMul, zc),
				Vector3.new(palmSide * -0.04, ky - 0.28 * lMul, zc),
				Vector3.new(palmSide * 0.08, ky - 0.32 * lMul, zc),
				Vector3.new(palmSide * 0.19, ky - 0.29 * lMul, zc),
				Vector3.new(palmSide * 0.23, ky - 0.20 * lMul, zc),
			})
			limbTapered(pts, rMul * BAR, Vector3.zAxis, fingerProfile)
			local pA, pB = pts[2], pts[4]
			table.insert(fingerGuardAnchors, { Pos = pA:Lerp(pB, 0.5), Dir = (pB - pA).Unit, Out = Vector3.new(-palmSide, -0.15, 0).Unit })
		end
	end

	-- Anatomical tapered thumb
	local function thumbProfile(t: number): number
		return 1.12 - 0.28 * t
	end
	if rod then
		local d = (rod.Dir :: Vector3).Unit
		local nUp = (Vector3.yAxis - d * d.Y).Unit
		local ex = Vector3.new(palmSide, 0, 0)
		local base = (rod.Origin :: Vector3) + d * 0.29
		local tr = 0.112 * TUBE
		local h = ROD_R + tr + 0.014
		local function tp(u: number, hh: number): Vector3
			return base + ex * u + nUp * hh
		end
		limbTapered({ tp(-0.22, h + 0.03), tp(-0.07, h), tp(0.08, h), tp(0.20, h - 0.025), tp(0.27, h - 0.085), tp(0.29, h - 0.14) }, tr, nil, thumbProfile)
	else
		limbTapered(
			P({
				Vector3.new(palmSide * 0.02, -0.22, -0.22),
				Vector3.new(palmSide * 0.17, -0.28, -0.27),
				Vector3.new(palmSide * 0.27, -0.37, -0.27),
				Vector3.new(palmSide * 0.31, -0.47, -0.24),
				Vector3.new(palmSide * 0.27, -0.55, -0.19),
			}),
			0.094 * TUBE,
			nil,
			thumbProfile
		)
	end

	local bodyPart = body:Build(model, origin)
	if style and style.Tile then
		PatternTexture.Apply(bodyPart, style.Tile)
	end
	do
		local mn, mx = Vector3.one * math.huge, Vector3.one * -math.huge
		for _, v in body.Editable:GetVertices() do
			local p = body.Editable:GetPosition(v)
			mn, mx = Vector3.new(math.min(mn.X, p.X), math.min(mn.Y, p.Y), math.min(mn.Z, p.Z)), Vector3.new(math.max(mx.X, p.X), math.max(mx.Y, p.Y), math.max(mx.Z, p.Z))
		end
		model:SetAttribute("EnvMin", mn)
		model:SetAttribute("EnvMax", mx)
	end
	table.insert(alive, body)

	-- Shared 0-EM primitive helpers (true-oval SpecialMesh.Cylinder + smooth Sphere + thin tailored seams)
	local detailKey = style and style.Detail or nil
	local stitchColor = if detailKey == "BrownLeather"
		then Color3.fromHex("#d4b483")
		elseif detailKey == "BlueCamo" then Color3.fromHex("#88b0c8")
		elseif detailKey == "TanKnit" then Color3.fromHex("#5c4a32")
		elseif detailKey == "PinkPolka" then Color3.fromHex("#fff0e8")
		elseif detailKey == "CoralMermaid" then Color3.fromHex("#ffe6d6")
		elseif detailKey == "LavenderQuilt" then Color3.fromHex("#e8d4f4")
		elseif style and style.Tile == PinkRosetteTile then Color3.fromHex("#e8c88c")
		else Color3.fromHex("#9ec4dc")

	local cuffColor = (style and style.CuffColor) or Color3.fromHex("#1a2733")
	local backFace = if palmSide == -1 then Enum.NormalId.Right else Enum.NormalId.Left

	local function makePart(partName: string, size: Vector3, localCF: CFrame, color: Color3, mat: Enum.Material?, meshType: Enum.MeshType?): Part
		local p = Instance.new("Part")
		p.Name = partName
		p.Size = size
		p.Color = color
		p.Material = mat or Enum.Material.SmoothPlastic
		p.Reflectance = 0
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CFrame = origin * localCF
		if meshType then
			local sm = Instance.new("SpecialMesh")
			sm.MeshType = meshType
			sm.Parent = p
		end
		p.Parent = model
		return p
	end

	local function badgePart(partName: string, size: Vector3, localCF: CFrame, badgeKind: string)
		local p = makePart(partName, size, localCF, Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, nil)
		p.Transparency = 1
		PatternTexture.ApplyBadge(p, backFace, badgeKind)
	end

	-- 1. SKIN-TIGHT TRUE-OVAL WRIST CUFF (0-EM SpecialMesh.Cylinder rotated 90 deg Z so cylinder axis = Y forearm axis!)
	-- Sized tight to the tapered lower wrist so it never flares like a saucer/clown cuff.
	local cuffRx = if armHalf then armHalf.X * 0.97 else 0.36 * sx
	local cuffRz = if armHalf then armHalf.Z * 0.95 else 0.37 * sz
	local cuffH = (sx + sz) / 2
	local cylRot = CFrame.Angles(0, 0, math.rad(90))
	makePart(name .. "Cuff", Vector3.new(0.18 * cuffH, cuffRx * 2, cuffRz * 2), CFrame.new(0, 0.03 * cuffH, 0) * cylRot, cuffColor, Enum.Material.SmoothPlastic, Enum.MeshType.Cylinder)
	-- Razor-flush top & bottom cuff piping rings (aligned along Y forearm axis)
	makePart(name .. "CuffTrimTop", Vector3.new(0.018 * cuffH, cuffRx * 2.02, cuffRz * 2.02), CFrame.new(0, 0.115 * cuffH, 0) * cylRot, stitchColor, Enum.Material.SmoothPlastic, Enum.MeshType.Cylinder)
	makePart(name .. "CuffTrimBot", Vector3.new(0.016 * cuffH, cuffRx * 2.02, cuffRz * 2.02), CFrame.new(0, -0.055 * cuffH, 0) * cylRot, stitchColor, Enum.Material.SmoothPlastic, Enum.MeshType.Cylinder)

	-- Curved Velcro wrist strap + metal clasp hugging the outer back of the slim oval cuff
	local cuffBackX = -palmSide * (cuffRx + 0.003)
	local strapColor = if detailKey == "PinkPolka"
		then Color3.fromHex("#82b0a0")
		elseif detailKey == "TanKnit" then Color3.fromHex("#705c40")
		elseif detailKey == "BrownLeather" then Color3.fromHex("#3a2212")
		elseif detailKey == "CoralMermaid" then Color3.fromHex("#c87262")
		elseif detailKey == "LavenderQuilt" then Color3.fromHex("#8f74a0")
		else Color3.fromHex("#25303a")
	makePart(name .. "CuffStrap", Vector3.new(0.018, 0.075 * cuffH, cuffRz * 1.02), CFrame.new(cuffBackX, 0.03 * cuffH, 0), strapColor, Enum.Material.SmoothPlastic, Enum.MeshType.Sphere)
	makePart(name .. "CuffClasp", Vector3.new(0.016, 0.062 * cuffH, 0.040 * sz), CFrame.new(cuffBackX - palmSide * 0.005, 0.03 * cuffH, -cuffRz * 0.36), Color3.fromHex("#c9a968"), Enum.Material.Metal, nil)

	-- 2. EXACT-SURFACE TAILORED BACK-OF-HAND STITCHING & CONTOUR SEAMS (0-EM, flush +0.002 on slimmed palm loft!)
	local function dorsalSurfaceX(yDesign: number, zDesign: number): number
		local archW = if yDesign <= -0.28 then 0.96 elseif yDesign <= -0.19 then 0.90 elseif yDesign <= -0.13 then 0.83 else 0.78
		local crown = if yDesign <= -0.25 then 0.010 elseif yDesign <= -0.13 then 0.006 else 0.003
		local hx = px * archW
		local hz = pz * archW
		local rx = hx * 0.46
		local ix = math.max(0.005, hx - rx)
		local zFrac = math.clamp(math.abs(zDesign) / math.max(hz, 0.01), 0, 0.96)
		local ct = math.sqrt(math.max(0.04, 1 - zFrac * zFrac))
		local rawX = math.min(ct * 1.45, 1) * ix + ct * rx
		local backXDesign = rawX + crown * math.max(0, 1 - zFrac * zFrac)
		local baseF = if rod then (px - 0.03) / (2 * px) else 0.90
		local wristBlend = math.clamp((yDesign + 0.24) / 0.20, 0, 1)
		local f = baseF + (1.0 - baseF) * wristBlend
		local uBack = -backXDesign * sx
		local mappedU = -px * sx + (uBack + px * sx) * f
		return palmSide * mappedU - palmSide * 0.002
	end

	-- 3 classic tailored dorsal pintuck / tendon stitch lines (multi-segment so they hug the slim back with 0 gap!)
	for idx, zPair in { { -0.15, -0.09 }, { 0.0, 0.0 }, { 0.15, 0.09 } } do
		local ySteps = { -0.15, -0.22, -0.30, -0.37 }
		for s = 1, #ySteps - 1 do
			local fA, fB = (s - 1) / (#ySteps - 1), s / (#ySteps - 1)
			local yA, yB = ySteps[s], ySteps[s + 1]
			local zA = zPair[2] + (zPair[1] - zPair[2]) * fA
			local zB = zPair[2] + (zPair[1] - zPair[2]) * fB
			local pA = Vector3.new(dorsalSurfaceX(yA, zA), (yA + GLOVE_DEFAULT_HS.Y) * sy, zA * sz)
			local pB = Vector3.new(dorsalSurfaceX(yB, zB), (yB + GLOVE_DEFAULT_HS.Y) * sy, zB * sz)
			makePart(name .. "DorsalStitch" .. idx .. "_" .. s, Vector3.new(0.006, 0.006, (pB - pA).Magnitude + 0.004), CFrame.lookAt(pA:Lerp(pB, 0.5), pB), stitchColor, Enum.Material.SmoothPlastic, nil)
		end
	end

	-- Arched knuckle crease stitch following the exact curved 4-finger knuckle line
	local knuckPts = {
		Vector3.new(dorsalSurfaceX(-0.38, -0.19), (-0.38 + GLOVE_DEFAULT_HS.Y) * sy, -0.19 * sz),
		Vector3.new(dorsalSurfaceX(-0.41, -0.06), (-0.41 + GLOVE_DEFAULT_HS.Y) * sy, -0.06 * sz),
		Vector3.new(dorsalSurfaceX(-0.40, 0.07), (-0.40 + GLOVE_DEFAULT_HS.Y) * sy, 0.07 * sz),
		Vector3.new(dorsalSurfaceX(-0.36, 0.18), (-0.36 + GLOVE_DEFAULT_HS.Y) * sy, 0.18 * sz),
	}
	for i = 1, #knuckPts - 1 do
		local a, b = knuckPts[i], knuckPts[i + 1]
		makePart(name .. "KnuckleStitch" .. i, Vector3.new(0.008, 0.008, (b - a).Magnitude + 0.005), CFrame.lookAt(a:Lerp(b, 0.5), b), stitchColor, Enum.Material.SmoothPlastic, nil)
	end

	-- Subtle ergonomic palm grip reinforcement pad (open hand only, so rod channel stays 100% clear)
	if not rod then
		local palmX = palmSide * (px * sx * 0.86 + 0.002)
		makePart(name .. "PalmGripPad", Vector3.new(0.014, 0.20 * sy, pz * sz * 1.10), CFrame.new(palmX, (-0.31 + GLOVE_DEFAULT_HS.Y) * sy, 0), strapColor, Enum.Material.SmoothPlastic, Enum.MeshType.Sphere)
	end

	-- 3. STYLE-SPECIFIC REFINED DETAILS (Sleek flush contoured knuckle bridge + crisp embroidered badges; NO blobby dots!)
	local function addSleekKnuckleBridge(bridgeColor: Color3)
		for i = 1, #knuckPts - 1 do
			local a, b = knuckPts[i], knuckPts[i + 1]
			local shift = Vector3.new(-palmSide * 0.004, 0.026 * sy, 0)
			local pA, pB = a + shift, b + shift
			makePart(name .. "KnuckleBridge" .. i, Vector3.new(0.022, 0.036 * sy, (pB - pA).Magnitude * 1.06), CFrame.lookAt(pA:Lerp(pB, 0.5), pB), bridgeColor, Enum.Material.SmoothPlastic, Enum.MeshType.Sphere)
		end
	end

	local function addSlimFingerGuards(guardColor: Color3)
		for idx, a in ipairs(fingerGuardAnchors) do
			local right = a.Dir:Cross(a.Out)
			if right.Magnitude < 1e-3 then
				right = Vector3.zAxis
			else
				right = right.Unit
			end
			local up = a.Out:Cross(right).Unit
			local cf = CFrame.fromMatrix(a.Pos + a.Out * (BAR * 0.34), a.Out, up, right)
			makePart(name .. "FingerGuard" .. idx, Vector3.new(BAR * 0.55, BAR * 1.45, BAR * 1.08), cf, guardColor, Enum.Material.SmoothPlastic, Enum.MeshType.Sphere)
		end
	end

	local backX = dorsalSurfaceX(-0.26, 0)
	if detailKey == "BlueCamo" then
		addSleekKnuckleBridge(Color3.fromHex("#1f2d38"))
		addSlimFingerGuards(Color3.fromHex("#25333f"))
		badgePart(name .. "CuffFishBadge", Vector3.new(0.01, 0.085 * cuffH, 0.19 * sz), CFrame.new(cuffBackX - palmSide * 0.013, 0.03 * cuffH, 0.02 * sz), "Fish")
	elseif detailKey == "TanKnit" then
		badgePart(name .. "CompassBadge", Vector3.new(0.01, 0.23 * sy, 0.23 * sz), CFrame.new(backX - palmSide * 0.006, (-0.26 + GLOVE_DEFAULT_HS.Y) * sy, 0), "Compass")
	elseif detailKey == "BrownLeather" then
		addSleekKnuckleBridge(Color3.fromHex("#3c2210"))
		addSlimFingerGuards(Color3.fromHex("#4a2c17"))
		badgePart(name .. "CuffOliveBadge", Vector3.new(0.01, 0.085 * cuffH, 0.22 * sz), CFrame.new(cuffBackX - palmSide * 0.013, 0.03 * cuffH, 0.02 * sz), "OliveLabel")
	elseif detailKey == "PinkPolka" then
		badgePart(name .. "OctopusBadge", Vector3.new(0.01, 0.23 * sy, 0.23 * sz), CFrame.new(backX - palmSide * 0.006, (-0.26 + GLOVE_DEFAULT_HS.Y) * sy, 0), "Octopus")
	elseif detailKey == "CoralMermaid" then
		badgePart(name .. "MermaidBadge", Vector3.new(0.01, 0.24 * sy, 0.23 * sz), CFrame.new(backX - palmSide * 0.006, (-0.26 + GLOVE_DEFAULT_HS.Y) * sy, 0), "Mermaid")
		-- Delicate cream scalloped lace hugging the slim oval cuff bottom edge
		for k = -4, 4 do
			local ang = (k / 4.5) * (math.pi * 0.45)
			local lx = -palmSide * math.cos(ang) * (cuffRx + 0.006)
			local lz = math.sin(ang) * (cuffRz + 0.006)
			makePart(name .. "CuffLace" .. (k + 5), Vector3.new(0.024, 0.034 * cuffH, 0.050 * sz), CFrame.new(lx, -0.058 * cuffH, lz), Color3.fromHex("#f5e3d8"), Enum.Material.SmoothPlastic, Enum.MeshType.Sphere)
		end
	elseif detailKey == "LavenderQuilt" then
		addSleekKnuckleBridge(Color3.fromHex("#9b7eaa"))
		addSlimFingerGuards(Color3.fromHex("#a68bb5"))
		badgePart(name .. "CuffGoldBadge", Vector3.new(0.01, 0.085 * cuffH, 0.22 * sz), CFrame.new(cuffBackX - palmSide * 0.013, 0.03 * cuffH, 0.02 * sz), "GoldPlate")
	end

	model.Parent = parent
	return model
end

function SmoothFishingApparel.BuildSmoothGloveR(parent: Instance, origin: CFrame, handHalf: Vector3?, grip: Vector2?, rod: { Origin: Vector3, Dir: Vector3 }?, armHalf: Vector3?): Model
	return buildGlove(parent, origin, -1, "SmoothGloveR5", handHalf, grip, rod, nil, armHalf)
end

function SmoothFishingApparel.BuildSmoothGloveL(parent: Instance, origin: CFrame, handHalf: Vector3?, grip: Vector2?, rod: { Origin: Vector3, Dir: Vector3 }?, armHalf: Vector3?): Model
	return buildGlove(parent, origin, 1, "SmoothGloveL5", handHalf, grip, rod, nil, armHalf)
end

-- Pink tufted leather with gold rosettes (motif cut from the user's image). Same construction as the approved glove; only look differs.
local PINK_STYLE: GloveStyle = { BodyColor = Color3.fromRGB(255, 255, 255), CuffColor = Color3.fromHex("#5a1f3a"), Tile = PinkRosetteTile, TileStuds = 0.4 }

function SmoothFishingApparel.BuildSmoothGlovePinkR(parent: Instance, origin: CFrame, handHalf: Vector3?, grip: Vector2?, rod: { Origin: Vector3, Dir: Vector3 }?, armHalf: Vector3?): Model
	return buildGlove(parent, origin, -1, "SmoothGloveR5", handHalf, grip, rod, PINK_STYLE, armHalf)
end

function SmoothFishingApparel.BuildSmoothGlovePinkL(parent: Instance, origin: CFrame, handHalf: Vector3?, grip: Vector2?, rod: { Origin: Vector3, Dir: Vector3 }?, armHalf: Vector3?): Model
	return buildGlove(parent, origin, 1, "SmoothGloveL5", handHalf, grip, rod, PINK_STYLE, armHalf)
end

-- 3 fishing glove variants from owner's reference (BlueCamo, TanKnit full-finger, BrownLeather tactical)
local BLUE_CAMO_STYLE: GloveStyle = {
	BodyColor = Color3.fromRGB(255, 255, 255),
	CuffColor = Color3.fromHex("#3a4147"),
	Tile = { Size = 64, Kind = "BlueCamo" },
	TileStuds = 0.55,
	Detail = "BlueCamo",
}
local TAN_KNIT_STYLE: GloveStyle = {
	BodyColor = Color3.fromRGB(255, 255, 255),
	CuffColor = Color3.fromHex("#948464"),
	Tile = { Size = 64, Kind = "TanKnit" },
	TileStuds = 0.35,
	Detail = "TanKnit",
}
local BROWN_LEATHER_STYLE: GloveStyle = {
	BodyColor = Color3.fromRGB(255, 255, 255),
	CuffColor = Color3.fromHex("#442a18"),
	Tile = { Size = 64, Kind = "BrownLeather" },
	TileStuds = 0.45,
	Detail = "BrownLeather",
}

function SmoothFishingApparel.BuildSmoothGloveBlueCamoR(parent: Instance, origin: CFrame, handHalf: Vector3?, grip: Vector2?, rod: { Origin: Vector3, Dir: Vector3 }?, armHalf: Vector3?): Model
	return buildGlove(parent, origin, -1, "SmoothGloveR5", handHalf, grip, rod, BLUE_CAMO_STYLE, armHalf)
end
function SmoothFishingApparel.BuildSmoothGloveBlueCamoL(parent: Instance, origin: CFrame, handHalf: Vector3?, grip: Vector2?, rod: { Origin: Vector3, Dir: Vector3 }?, armHalf: Vector3?): Model
	return buildGlove(parent, origin, 1, "SmoothGloveL5", handHalf, grip, rod, BLUE_CAMO_STYLE, armHalf)
end

function SmoothFishingApparel.BuildSmoothGloveTanKnitR(parent: Instance, origin: CFrame, handHalf: Vector3?, grip: Vector2?, rod: { Origin: Vector3, Dir: Vector3 }?, armHalf: Vector3?): Model
	return buildGlove(parent, origin, -1, "SmoothGloveR5", handHalf, grip, rod, TAN_KNIT_STYLE, armHalf)
end
function SmoothFishingApparel.BuildSmoothGloveTanKnitL(parent: Instance, origin: CFrame, handHalf: Vector3?, grip: Vector2?, rod: { Origin: Vector3, Dir: Vector3 }?, armHalf: Vector3?): Model
	return buildGlove(parent, origin, 1, "SmoothGloveL5", handHalf, grip, rod, TAN_KNIT_STYLE, armHalf)
end

function SmoothFishingApparel.BuildSmoothGloveBrownLeatherR(parent: Instance, origin: CFrame, handHalf: Vector3?, grip: Vector2?, rod: { Origin: Vector3, Dir: Vector3 }?, armHalf: Vector3?): Model
	return buildGlove(parent, origin, -1, "SmoothGloveR5", handHalf, grip, rod, BROWN_LEATHER_STYLE, armHalf)
end
function SmoothFishingApparel.BuildSmoothGloveBrownLeatherL(parent: Instance, origin: CFrame, handHalf: Vector3?, grip: Vector2?, rod: { Origin: Vector3, Dir: Vector3 }?, armHalf: Vector3?): Model
	return buildGlove(parent, origin, 1, "SmoothGloveL5", handHalf, grip, rod, BROWN_LEATHER_STYLE, armHalf)
end

-- 3 female fishing glove variants from owner's reference (PinkPolka, CoralMermaid full-finger, LavenderQuilt)
local PINK_POLKA_STYLE: GloveStyle = {
	BodyColor = Color3.fromRGB(255, 255, 255),
	CuffColor = Color3.fromHex("#9fc4b6"),
	Tile = { Size = 64, Kind = "PinkPolka" },
	TileStuds = 0.42,
	Detail = "PinkPolka",
}
local CORAL_MERMAID_STYLE: GloveStyle = {
	BodyColor = Color3.fromRGB(255, 255, 255),
	CuffColor = Color3.fromHex("#e08b78"),
	Tile = { Size = 64, Kind = "CoralMermaid" },
	TileStuds = 0.34,
	Detail = "CoralMermaid",
}
local LAVENDER_QUILT_STYLE: GloveStyle = {
	BodyColor = Color3.fromRGB(255, 255, 255),
	CuffColor = Color3.fromHex("#a48cae"),
	Tile = { Size = 64, Kind = "LavenderQuilt" },
	TileStuds = 0.45,
	Detail = "LavenderQuilt",
}

function SmoothFishingApparel.BuildSmoothGlovePinkPolkaR(parent: Instance, origin: CFrame, handHalf: Vector3?, grip: Vector2?, rod: { Origin: Vector3, Dir: Vector3 }?, armHalf: Vector3?): Model
	return buildGlove(parent, origin, -1, "SmoothGloveR5", handHalf, grip, rod, PINK_POLKA_STYLE, armHalf)
end
function SmoothFishingApparel.BuildSmoothGlovePinkPolkaL(parent: Instance, origin: CFrame, handHalf: Vector3?, grip: Vector2?, rod: { Origin: Vector3, Dir: Vector3 }?, armHalf: Vector3?): Model
	return buildGlove(parent, origin, 1, "SmoothGloveL5", handHalf, grip, rod, PINK_POLKA_STYLE, armHalf)
end

function SmoothFishingApparel.BuildSmoothGloveCoralMermaidR(parent: Instance, origin: CFrame, handHalf: Vector3?, grip: Vector2?, rod: { Origin: Vector3, Dir: Vector3 }?, armHalf: Vector3?): Model
	return buildGlove(parent, origin, -1, "SmoothGloveR5", handHalf, grip, rod, CORAL_MERMAID_STYLE, armHalf)
end
function SmoothFishingApparel.BuildSmoothGloveCoralMermaidL(parent: Instance, origin: CFrame, handHalf: Vector3?, grip: Vector2?, rod: { Origin: Vector3, Dir: Vector3 }?, armHalf: Vector3?): Model
	return buildGlove(parent, origin, 1, "SmoothGloveL5", handHalf, grip, rod, CORAL_MERMAID_STYLE, armHalf)
end

function SmoothFishingApparel.BuildSmoothGloveLavenderQuiltR(parent: Instance, origin: CFrame, handHalf: Vector3?, grip: Vector2?, rod: { Origin: Vector3, Dir: Vector3 }?, armHalf: Vector3?): Model
	return buildGlove(parent, origin, -1, "SmoothGloveR5", handHalf, grip, rod, LAVENDER_QUILT_STYLE, armHalf)
end
function SmoothFishingApparel.BuildSmoothGloveLavenderQuiltL(parent: Instance, origin: CFrame, handHalf: Vector3?, grip: Vector2?, rod: { Origin: Vector3, Dir: Vector3 }?, armHalf: Vector3?): Model
	return buildGlove(parent, origin, 1, "SmoothGloveL5", handHalf, grip, rod, LAVENDER_QUILT_STYLE, armHalf)
end

-- 7. OBB-FITTED FISHING HATS (Male = structured tactical boonie/bucket; Female = soft domed wavy sun hat).
-- Built in Head OBB frame (origin = Head center, y = +hs.Y = top of head, -Z = front face). 1 EditableMesh per hat.
local HEAD_DEFAULT_HS = Vector3.new(0.58, 0.58, 0.58)
local function buildHat(parent: Instance, origin: CFrame, name: string, style: HatStyle, headHalf: Vector3?): Model
	local model = Instance.new("Model")
	model.Name = name

	local hs = headHalf or HEAD_DEFAULT_HS
	local sx, sy, sz = hs.X / HEAD_DEFAULT_HS.X, hs.Y / HEAD_DEFAULT_HS.Y, hs.Z / HEAD_DEFAULT_HS.Z
	local isFemale = style.Gender == "Female"

	local function hatRing(y: number, rx: number, rz: number, waveAmp: number?): { Vector3 }
		local pts: { Vector3 } = {}
		local segs = 36
		local amp = waveAmp or 0
		for i = 0, segs - 1 do
			local t = (i / segs) * math.pi * 2
			local dy = if amp > 0 then amp * math.sin(t * 3 + 0.4) else 0
			table.insert(pts, Vector3.new(math.cos(t) * rx * sx, (y + dy) * sy, math.sin(t) * rz * sz))
		end
		return pts
	end

	local body = SmoothMeshBuilder.new(name .. "Body", Color3.new(1, 1, 1), Enum.Material.Fabric)
	body.UVTile = style.TileStuds or 0.55

	local hatShape = style.Shape or (if isFemale then "SunHat" else "Boonie")

	-- Measured on 0.1-stud Head grid: sits cleanly at hairline (y = +0.54..+0.56) and clears R15 hair (+0.64..+1.30).
	if hatShape == "BaseballCap" then
		-- 6-panel rounded dad-hat dome + curved front visor (-Z) merged into 1 EditableMesh
		body:LoftRings({
			hatRing(0.55, 0.74, 0.78, 0), -- inner hug rim
			hatRing(0.57, 0.80, 0.84, 0), -- lower cap band
			hatRing(0.76, 0.79, 0.83, 0), -- mid crown
			hatRing(0.96, 0.73, 0.77, 0), -- upper crown
			hatRing(1.13, 0.57, 0.60, 0), -- dome curve
			hatRing(1.23, 0.32, 0.34, 0), -- cap top
		}, false, true, { [2] = true })
		-- Curved front visor / bill extending along -Z (slightly arched downward at left/right edges)
		local visorSlices: { { Vector3 } } = {}
		for step = 0, 5 do
			local u = step / 5 -- 0 at forehead -> 1 at tip
			local zPos = -(0.72 + u * 0.76) * sz
			local w = (0.76 - u * u * 0.24) * sx
			local yCenter = (0.58 - u * 0.09) * sy
			local thick = (0.055 - u * 0.015) * sy
			local arch = (0.04 + u * 0.07) * sy
			local ring: { Vector3 } = {}
			-- Closed 12-point cross-section around the curved visor strip
			for k = 0, 5 do
				local f = -1 + (k / 5) * 2 -- -1..+1 across X
				local dy = -arch * f * f
				table.insert(ring, Vector3.new(f * w, yCenter + dy + thick * 0.5, zPos))
			end
			for k = 5, 0, -1 do
				local f = -1 + (k / 5) * 2
				local dy = -arch * f * f
				table.insert(ring, Vector3.new(f * w, yCenter + dy - thick * 0.5, zPos))
			end
			table.insert(visorSlices, ring)
		end
		body:LoftRings(visorSlices, true, true, { [1] = true, [6] = true })
		-- Raised 3D stitched front panel seam over the dome
		body:AddTubePath({
			Vector3.new(0, 0.62 * sy, -0.83 * sz),
			Vector3.new(0, 0.92 * sy, -0.76 * sz),
			Vector3.new(0, 1.18 * sy, -0.45 * sz),
			Vector3.new(0, 1.24 * sy, 0),
		}, 0.016 * (sx + sz) / 2, 8)
	elseif hatShape == "Beanie" then
		-- Fisherman / Short Beanie: thick rolled ribbed cuff fold + snug short dome
		body:LoftRings({
			hatRing(0.54, 0.75, 0.79, 0), -- inner rim
			hatRing(0.55, 0.86, 0.90, 0), -- bottom edge of thick rolled cuff
			hatRing(0.70, 0.88, 0.92, 0), -- mid rolled cuff bulge
			hatRing(0.81, 0.85, 0.89, 0), -- top edge of rolled cuff
			hatRing(0.80, 0.79, 0.83, 0), -- tuck crease into upper crown
			hatRing(0.98, 0.74, 0.78, 0), -- short crown mid
			hatRing(1.13, 0.58, 0.61, 0), -- upper dome
			hatRing(1.22, 0.30, 0.32, 0), -- top closure
		}, false, true, { [2] = true, [4] = true, [5] = true })
		-- Raised 3D ribbed vertical stitch lines on the rolled cuff
		for i = 0, 11 do
			local t = (i / 12) * math.pi * 2
			local cx, cz = math.cos(t), math.sin(t)
			body:AddTubePath({
				Vector3.new(cx * 0.87 * sx, 0.57 * sy, cz * 0.91 * sz),
				Vector3.new(cx * 0.88 * sx, 0.69 * sy, cz * 0.92 * sz),
				Vector3.new(cx * 0.86 * sx, 0.80 * sy, cz * 0.90 * sz),
			}, 0.012 * (sx + sz) / 2, 6)
		end
	elseif hatShape == "SunHat" then
		-- Female soft wavy sun hat: gentle undulating brim + smooth domed cloche crown
		body:LoftRings({
			hatRing(0.54, 0.72, 0.76, 0), -- inner head/hair-hug rim
			hatRing(0.56, 1.32, 1.36, 0.065), -- underside wavy brim outer edge
			hatRing(0.60, 1.34, 1.38, 0.065), -- top wavy brim outer edge
			hatRing(0.66, 0.80, 0.84, 0), -- brim-to-crown base
			hatRing(0.84, 0.78, 0.82, 0), -- lower crown
			hatRing(1.02, 0.72, 0.76, 0), -- mid dome
			hatRing(1.18, 0.56, 0.59, 0), -- upper dome
			hatRing(1.28, 0.32, 0.34, 0), -- rounded top
		}, false, true, { [2] = true, [3] = true, [4] = true })
	else
		-- Male tactical boonie/bucket: firm slightly sloped brim + structured flat-top crown
		body:LoftRings({
			hatRing(0.56, 0.72, 0.76, 0), -- inner head/hair-hug rim
			hatRing(0.55, 1.20, 1.26, 0), -- underside brim outer edge
			hatRing(0.60, 1.22, 1.28, 0), -- top brim outer edge
			hatRing(0.68, 0.79, 0.83, 0), -- brim-to-crown crease
			hatRing(0.94, 0.75, 0.79, 0), -- structured mid wall
			hatRing(1.18, 0.69, 0.73, 0), -- crisp upper crown edge
			hatRing(1.24, 0.56, 0.59, 0), -- flat beveled top
		}, false, true, { [2] = true, [3] = true, [4] = true, [6] = true })
	end

	-- Raised 3D stitched brim seam piping for Boonie/SunHat (merged into body, 0 extra EditableMesh)
	if hatShape == "Boonie" or hatShape == "SunHat" then
		local seamPts: { Vector3 } = {}
		for i = 0, 28 do
			local t = (i / 28) * math.pi * 2
			table.insert(seamPts, Vector3.new(math.cos(t) * 0.81 * sx, 0.68 * sy, math.sin(t) * 0.85 * sz))
		end
		body:AddTubePath(seamPts, 0.020 * (sx + sz) / 2, 8)
	end

	local bodyPart = body:Build(model, origin)
	PatternTexture.Apply(bodyPart, style.Tile)
	table.insert(alive, body)

	-- Accent Parts (hatband, cap button/strap, beanie pom-pom, ribbon bow, lace, embroidered pixel-art badge — 0 EditableMesh cost)
	local function hatAccent(partName: string, size: Vector3, localCF: CFrame, color: Color3, mat: Enum.Material?, shape: Enum.PartType?, rounded: boolean?): Part
		local p = Instance.new("Part")
		p.Name = partName
		p.Size = size
		p.Color = color
		p.Material = mat or Enum.Material.SmoothPlastic
		p.Reflectance = 0
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		if shape then
			p.Shape = shape
		end
		p.CFrame = origin * localCF
		if rounded then
			local sm = Instance.new("SpecialMesh")
			sm.MeshType = Enum.MeshType.Sphere
			sm.Parent = p
		end
		p.Parent = model
		return p
	end

	-- Hatband / ribbon cylinder (for Boonie & SunHat only)
	if hatShape == "Boonie" or hatShape == "SunHat" then
		hatAccent(
			name .. "Band",
			Vector3.new(0.16 * sy, 1.62 * sx, 1.68 * sz),
			CFrame.new(0, 0.76 * sy, 0) * CFrame.Angles(0, 0, math.rad(90)),
			style.BandColor,
			Enum.Material.SmoothPlastic,
			Enum.PartType.Cylinder
		)
	elseif hatShape == "BaseballCap" then
		-- Top cap button + back adjustable strap & brass buckle
		hatAccent(name .. "CapButton", Vector3.new(0.14 * sx, 0.07 * sy, 0.14 * sz), CFrame.new(0, 1.25 * sy, 0), style.BandColor, Enum.Material.SmoothPlastic, nil, true)
		hatAccent(name .. "BackStrap", Vector3.new(0.42 * sx, 0.10 * sy, 0.05 * sz), CFrame.new(0, 0.64 * sy, 0.84 * sz), style.BandColor)
		hatAccent(name .. "BackBuckle", Vector3.new(0.10 * sx, 0.12 * sy, 0.06 * sz), CFrame.new(0, 0.64 * sy, 0.85 * sz), Color3.fromHex("#c2a264"), Enum.Material.Metal)
	elseif hatShape == "Beanie" and isFemale then
		-- Cute soft pom-pom on top of female short beanie
		local pomColor = if style.Detail == "CoralMermaid" then Color3.fromHex("#f5e3d8") else Color3.fromHex("#9fc4b6")
		hatAccent(name .. "Pom", Vector3.new(0.32 * sx, 0.30 * sy, 0.32 * sz), CFrame.new(0, 1.32 * sy, 0), pomColor, Enum.Material.SmoothPlastic, nil, true)
	end

	-- Front embroidered pixel-art badge (-Z face)
	local badgeKind = if style.Detail == "BlueCamo"
		then "Fish"
		elseif style.Detail == "TanKnit" then "Compass"
		elseif style.Detail == "BrownLeather" then "OliveLabel"
		elseif style.Detail == "PinkPolka" then "Octopus"
		elseif style.Detail == "CoralMermaid" then "Mermaid"
		else "GoldPlate"
	local isWideBadge = (badgeKind == "GoldPlate" or badgeKind == "OliveLabel" or badgeKind == "Fish")
	local badgeW = if isWideBadge then 0.42 * sx else 0.40 * sx
	local badgeH = if isWideBadge then 0.21 * sy else 0.40 * sy
	local badgeY = if hatShape == "Beanie"
		then 0.68 * sy
		elseif hatShape == "BaseballCap" then 0.86 * sy
		elseif isWideBadge then 0.77 * sy
		else 0.90 * sy
	local badgeZ = if hatShape == "Beanie" then -0.93 * sz elseif hatShape == "BaseballCap" then -0.82 * sz else -0.85 * sz
	local badgeCarrier = hatAccent(name .. "Badge", Vector3.new(badgeW, badgeH, 0.01), CFrame.new(0, badgeY, badgeZ), Color3.new(1, 1, 1))
	badgeCarrier.Transparency = 1
	PatternTexture.ApplyBadge(badgeCarrier, Enum.NormalId.Front, badgeKind)

	if hatShape == "Boonie" and (style.Detail == "BlueCamo" or style.Detail == "BrownLeather") then
		-- Tactical webbing loops around male boonie hatband
		local loopColor = if style.Detail == "BlueCamo" then Color3.fromHex("#1e252b") else Color3.fromHex("#361f10")
		for deg = 30, 330, 45 do
			local rad = math.rad(deg)
			local lx, lz = math.sin(rad) * 0.82 * sx, -math.cos(rad) * 0.86 * sz
			hatAccent(name .. "Loop" .. deg, Vector3.new(0.045, 0.17 * sy, 0.045), CFrame.new(lx, 0.76 * sy, lz) * CFrame.Angles(0, -rad, 0), loopColor)
		end
	elseif hatShape == "SunHat" and style.Detail == "PinkPolka" then
		-- Cute mint ribbon bow on the right side of the female sun hat + brass hook
		hatAccent(name .. "BowL", Vector3.new(0.09, 0.16 * sy, 0.20 * sz), CFrame.new(0.84 * sx, 0.77 * sy, -0.11 * sz) * CFrame.Angles(math.rad(18), 0, 0), Color3.fromHex("#84b3a2"), Enum.Material.SmoothPlastic, nil, true)
		hatAccent(name .. "BowR", Vector3.new(0.09, 0.16 * sy, 0.20 * sz), CFrame.new(0.84 * sx, 0.77 * sy, 0.11 * sz) * CFrame.Angles(math.rad(-18), 0, 0), Color3.fromHex("#84b3a2"), Enum.Material.SmoothPlastic, nil, true)
		hatAccent(name .. "BowKnot", Vector3.new(0.10, 0.11 * sy, 0.11 * sz), CFrame.new(0.85 * sx, 0.77 * sy, 0), Color3.fromHex("#c2a264"), Enum.Material.Metal, nil, true)
	elseif hatShape == "SunHat" and style.Detail == "CoralMermaid" then
		-- Scalloped cream lace beads around the wavy sun hat brim
		for i = 0, 15 do
			local t = (i / 16) * math.pi * 2
			local dy = 0.065 * math.sin(t * 3 + 0.4)
			hatAccent(
				name .. "BrimLace" .. i,
				Vector3.new(0.12 * sx, 0.075 * sy, 0.12 * sz),
				CFrame.new(math.cos(t) * 1.33 * sx, (0.57 + dy) * sy, math.sin(t) * 1.37 * sz),
				Color3.fromHex("#f5e3d8"),
				Enum.Material.SmoothPlastic,
				nil,
				true
			)
		end
	end

	model.Parent = parent
	return model
end

local HAT_STYLES: { [string]: HatStyle } = {
	-- Boonie (Male) & SunHat (Female)
	BlueCamo = { Gender = "Male", Shape = "Boonie", BandColor = Color3.fromHex("#2e363e"), Tile = BLUE_CAMO_STYLE.Tile :: PatternTexture.TileSpec, TileStuds = 0.75, Detail = "BlueCamo" },
	TanKnit = { Gender = "Male", Shape = "Boonie", BandColor = Color3.fromHex("#7d7054"), Tile = TAN_KNIT_STYLE.Tile :: PatternTexture.TileSpec, TileStuds = 0.45, Detail = "TanKnit" },
	BrownLeather = { Gender = "Male", Shape = "Boonie", BandColor = Color3.fromHex("#462915"), Tile = BROWN_LEATHER_STYLE.Tile :: PatternTexture.TileSpec, TileStuds = 0.65, Detail = "BrownLeather" },
	PinkPolka = { Gender = "Female", Shape = "SunHat", BandColor = Color3.fromHex("#9fc4b6"), Tile = PINK_POLKA_STYLE.Tile :: PatternTexture.TileSpec, TileStuds = 0.55, Detail = "PinkPolka" },
	CoralMermaid = { Gender = "Female", Shape = "SunHat", BandColor = Color3.fromHex("#e08b78"), Tile = CORAL_MERMAID_STYLE.Tile :: PatternTexture.TileSpec, TileStuds = 0.42, Detail = "CoralMermaid" },
	LavenderQuilt = { Gender = "Female", Shape = "SunHat", BandColor = Color3.fromHex("#a48cae"), Tile = LAVENDER_QUILT_STYLE.Tile :: PatternTexture.TileSpec, TileStuds = 0.55, Detail = "LavenderQuilt" },
	-- Baseball Cap / Dad Hat (Male & Female)
	CapBlueCamo = { Gender = "Male", Shape = "BaseballCap", BandColor = Color3.fromHex("#2e363e"), Tile = BLUE_CAMO_STYLE.Tile :: PatternTexture.TileSpec, TileStuds = 0.65, Detail = "BlueCamo" },
	CapBrownLeather = { Gender = "Male", Shape = "BaseballCap", BandColor = Color3.fromHex("#462915"), Tile = BROWN_LEATHER_STYLE.Tile :: PatternTexture.TileSpec, TileStuds = 0.55, Detail = "BrownLeather" },
	CapPinkPolka = { Gender = "Female", Shape = "BaseballCap", BandColor = Color3.fromHex("#9fc4b6"), Tile = PINK_POLKA_STYLE.Tile :: PatternTexture.TileSpec, TileStuds = 0.48, Detail = "PinkPolka" },
	CapLavenderQuilt = { Gender = "Female", Shape = "BaseballCap", BandColor = Color3.fromHex("#a48cae"), Tile = LAVENDER_QUILT_STYLE.Tile :: PatternTexture.TileSpec, TileStuds = 0.50, Detail = "LavenderQuilt" },
	-- Fisherman Beanie / Short Beanie (Male & Female)
	BeanieTanKnit = { Gender = "Male", Shape = "Beanie", BandColor = Color3.fromHex("#7d7054"), Tile = TAN_KNIT_STYLE.Tile :: PatternTexture.TileSpec, TileStuds = 0.40, Detail = "TanKnit" },
	BeanieBlueCamo = { Gender = "Male", Shape = "Beanie", BandColor = Color3.fromHex("#2e363e"), Tile = BLUE_CAMO_STYLE.Tile :: PatternTexture.TileSpec, TileStuds = 0.60, Detail = "BlueCamo" },
	BeanieCoralMermaid = { Gender = "Female", Shape = "Beanie", BandColor = Color3.fromHex("#e08b78"), Tile = CORAL_MERMAID_STYLE.Tile :: PatternTexture.TileSpec, TileStuds = 0.36, Detail = "CoralMermaid" },
	BeaniePinkPolka = { Gender = "Female", Shape = "Beanie", BandColor = Color3.fromHex("#9fc4b6"), Tile = PINK_POLKA_STYLE.Tile :: PatternTexture.TileSpec, TileStuds = 0.46, Detail = "PinkPolka" },
}

for key, st in pairs(HAT_STYLES) do
	(SmoothFishingApparel :: any)["BuildSmoothHat" .. key] = function(parent: Instance, origin: CFrame, headHalf: Vector3?): Model
		return buildHat(parent, origin, "SmoothHat" .. key, st, headHalf)
	end
end

-- 8. OBB-FITTED FISHING VESTS & JACKETS (Slot 2: Vest, Rain, Wading, Anorak, Insulated; Male vs Female cuts).
-- Built in UpperTorso OBB frame (origin = UpperTorso center, -Z = front chest, +Y = up).
-- Budget: Vest = 1 EditableMesh (torso only); sleeved jackets = 2 EditableMeshes (1 torso + 1 sleeve cloned to all 4 arm segments).
local TORSO_DEFAULT_HS = Vector3.new(1.0, 0.80, 0.50)
local ARM_DEFAULT_HS = Vector3.new(0.50, 0.58, 0.50)
SmoothFishingApparel.ArmDefaultHalf = ARM_DEFAULT_HS

local function rrectRing(y: number, hx: number, hz: number, cornerFrac: number, segs: number, zShift: number?): { Vector3 }
	local pts: { Vector3 } = {}
	local r = math.min(hx, hz) * math.clamp(cornerFrac, 0.05, 0.49)
	local ix, iz = hx - r, hz - r
	local zs = zShift or 0
	for i = 0, segs - 1 do
		local t = (i / segs) * math.pi * 2
		local cx, cz = math.cos(t), math.sin(t)
		local sx = if cx >= 0 then 1 else -1
		local sz = if cz >= 0 then 1 else -1
		-- Superellipse-guided rounded-rectangle corner so 45 deg corners clear blocky R15 torsos with 0 poke-through
		local px = sx * (ix + r * math.abs(cx) ^ 0.78)
		local pz = sz * (iz + r * math.abs(cz) ^ 0.78) + zs
		table.insert(pts, Vector3.new(px, y, pz))
	end
	return pts
end

local function makeAccentPart(
	model: Model,
	origin: CFrame,
	partName: string,
	size: Vector3,
	localCF: CFrame,
	color: Color3,
	mat: Enum.Material?,
	shape: Enum.PartType?,
	rounded: boolean?
): Part
	local p = Instance.new("Part")
	p.Name = partName
	p.Size = size
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	p.Reflectance = 0
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	if shape then
		p.Shape = shape
	end
	p.CFrame = origin * localCF
	if rounded then
		local sm = Instance.new("SpecialMesh")
		sm.MeshType = Enum.MeshType.Sphere
		sm.Parent = p
	end
	p.Parent = model
	return p
end

local function badgeKindForDetail(detail: string): string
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

local function buildJacketTorso(parent: Instance, origin: CFrame, name: string, style: JacketStyle, torsoHalf: Vector3?): Model
	local model = Instance.new("Model")
	model.Name = name

	local hs = torsoHalf or TORSO_DEFAULT_HS
	local isFemale = style.Gender == "Female"
	local shape = style.Shape
	-- SVGS convex rule: high superellipse cornerFrac (0.46-0.48) removes boxy 45-deg corners on torso!
	local corner = if isFemale then 0.48 else 0.46
	local segs = 36

	local body = SmoothMeshBuilder.new(name .. "Body", Color3.new(1, 1, 1), Enum.Material.Fabric)
	body.UVTile = style.TileStuds or 0.75

	-- All rings strictly monotonic in Y. Barrel-convex profile (+4-6% mid-chest) with 0 skin poke-through.
	local frontZ = 1.18 * hs.Z
	local hemY = -1.16 * hs.Y

	if shape == "Vest" then
		hemY = (if isFemale then -1.04 else -1.16) * hs.Y
		local waistX = if isFemale then 1.05 else 1.10
		local waistZ = if isFemale then 1.15 else 1.18
		local hipX = if isFemale then 1.11 else 1.11
		body:LoftRings({
			rrectRing(hemY, hipX * hs.X, 1.16 * hs.Z, corner, segs),
			rrectRing(hemY + 0.10 * hs.Y, (hipX + 0.02) * hs.X, 1.19 * hs.Z, corner, segs),
			rrectRing(-0.18 * hs.Y, waistX * hs.X, waistZ * hs.Z, corner, segs),
			rrectRing(0.42 * hs.Y, 1.12 * hs.X, 1.21 * hs.Z, corner, segs),
			rrectRing(0.96 * hs.Y, 1.08 * hs.X, 1.15 * hs.Z, corner, segs),
			rrectRing(1.06 * hs.Y, 0.96 * hs.X, 1.02 * hs.Z, 0.48, segs),
		}, true, true)
		frontZ = 1.21 * hs.Z
	elseif shape == "Rain" then
		hemY = -1.42 * hs.Y
		local flareX = if isFemale then 1.20 else 1.13
		local flareZ = if isFemale then 1.25 else 1.20
		local waistX = if isFemale then 1.06 else 1.11
		body:LoftRings({
			rrectRing(hemY, flareX * hs.X, flareZ * hs.Z, corner, segs),
			rrectRing(-1.08 * hs.Y, (flareX - 0.03) * hs.X, (flareZ - 0.02) * hs.Z, corner, segs),
			rrectRing(-0.22 * hs.Y, waistX * hs.X, 1.19 * hs.Z, corner, segs),
			rrectRing(0.46 * hs.Y, 1.13 * hs.X, 1.22 * hs.Z, corner, segs),
			rrectRing(0.98 * hs.Y, 1.06 * hs.X, 1.14 * hs.Z, corner, segs),
			rrectRing(1.08 * hs.Y, 0.68 * hs.X, 0.84 * hs.Z, 0.48, segs, 0.02 * hs.Z),
			rrectRing(1.32 * hs.Y, 0.64 * hs.X, 0.80 * hs.Z, 0.48, segs, 0.02 * hs.Z),
		}, true, true)
		frontZ = 1.22 * hs.Z
	elseif shape == "Wading" then
		hemY = (if isFemale then -0.92 else -0.95) * hs.Y
		local waistX = if isFemale then 1.05 else 1.10
		body:LoftRings({
			rrectRing(hemY, waistX * hs.X, 1.15 * hs.Z, corner, segs),
			rrectRing(hemY + 0.14 * hs.Y, (waistX + 0.04) * hs.X, 1.20 * hs.Z, corner, segs),
			rrectRing(0.18 * hs.Y, 1.13 * hs.X, 1.22 * hs.Z, corner, segs),
			rrectRing(0.68 * hs.Y, 1.12 * hs.X, 1.21 * hs.Z, corner, segs),
			rrectRing(1.00 * hs.Y, 1.05 * hs.X, 1.14 * hs.Z, corner, segs),
			rrectRing(1.26 * hs.Y, 0.66 * hs.X, 0.82 * hs.Z, 0.48, segs, 0.02 * hs.Z),
		}, true, true)
		frontZ = 1.22 * hs.Z
	elseif shape == "Anorak" then
		hemY = (if isFemale then -1.12 else -1.18) * hs.Y
		local waistX = if isFemale then 1.07 else 1.11
		body:LoftRings({
			rrectRing(hemY, (waistX + 0.03) * hs.X, 1.18 * hs.Z, corner, segs),
			rrectRing(hemY + 0.14 * hs.Y, (waistX + 0.05) * hs.X, 1.21 * hs.Z, corner, segs),
			rrectRing(-0.18 * hs.Y, waistX * hs.X, 1.21 * hs.Z, corner, segs),
			rrectRing(0.48 * hs.Y, 1.13 * hs.X, 1.23 * hs.Z, corner, segs),
			rrectRing(1.00 * hs.Y, 1.06 * hs.X, 1.15 * hs.Z, corner, segs),
			rrectRing(1.28 * hs.Y, 0.66 * hs.X, 0.82 * hs.Z, 0.48, segs, 0.02 * hs.Z),
		}, true, true)
		frontZ = 1.23 * hs.Z
	else
		-- Insulated: 5 plush smooth pillowy horizontal puffer baffles (no sharp boxy steps!)
		hemY = -1.16 * hs.Y
		local slices: { { Vector3 } } = {}
		local baffles = 5
		local yStart, ySpan = -1.12, 2.12
		table.insert(slices, rrectRing(hemY, 1.08 * hs.X, 1.14 * hs.Z, corner, segs))
		for b = 0, baffles - 1 do
			local f0 = b / baffles
			local fMid = (b + 0.5) / baffles
			local f1 = (b + 1) / baffles
			local y0 = (yStart + f0 * ySpan) * hs.Y
			local yMid = (yStart + fMid * ySpan) * hs.Y
			local y1 = (yStart + f1 * ySpan) * hs.Y
			local cinch0 = if isFemale then (1 - 0.04 * math.sin(f0 * math.pi)) else 1
			local cinchMid = if isFemale then (1 - 0.04 * math.sin(fMid * math.pi)) else 1
			local topTaper = if b == baffles - 1 then 0.96 else 1
			table.insert(slices, rrectRing(y0, 1.11 * cinch0 * hs.X, 1.17 * hs.Z, corner, segs))
			table.insert(slices, rrectRing(yMid, 1.17 * cinchMid * topTaper * hs.X, 1.26 * hs.Z, 0.47, segs))
			if b == baffles - 1 then
				table.insert(slices, rrectRing(y1, 1.05 * hs.X, 1.12 * hs.Z, 0.47, segs))
			end
		end
		table.insert(slices, rrectRing(1.06 * hs.Y, 0.68 * hs.X, 0.84 * hs.Z, 0.48, segs, 0.02 * hs.Z))
		table.insert(slices, rrectRing(1.26 * hs.Y, 0.72 * hs.X, 0.88 * hs.Z, 0.48, segs, 0.02 * hs.Z))
		table.insert(slices, rrectRing(1.34 * hs.Y, 0.64 * hs.X, 0.80 * hs.Z, 0.48, segs, 0.02 * hs.Z))
		body:LoftRings(slices, true, true)
		frontZ = 1.26 * hs.Z
	end

	-- Raised 3D shoulder seam piping (merged into Torso EditableMesh -> 0 extra EM)
	local seamR = 0.020 * math.min(hs.X, hs.Z) * 2
	for _, side in ipairs({ -1, 1 }) do
		body:AddTubePath({
			Vector3.new(side * 0.72 * hs.X, 1.01 * hs.Y, -0.58 * hs.Z),
			Vector3.new(side * 0.74 * hs.X, 1.04 * hs.Y, 0),
			Vector3.new(side * 0.72 * hs.X, 1.01 * hs.Y, 0.58 * hs.Z),
		}, seamR, 6)
	end

	local bodyPart = body:Build(model, origin)
	if not PatternTexture.Apply(bodyPart, style.Tile) then
		bodyPart.Color = style.AccentColor
		bodyPart.Material = Enum.Material.SmoothPlastic
	end
	table.insert(alive, body)

	-- 0-EM Tailored Style Accents, Contrast 3D Stitching (Jahitan), Oval Hem Ribs, and Crisp Emblem Patch
	local trim = style.TrimColor
	local acc = style.AccentColor
	local stitchCol = if isFemale then Color3.fromHex("#fff6ee") else Color3.fromHex("#d8caa8")
	local metalColor = if isFemale then Color3.fromHex("#e0c26e") else Color3.fromHex("#626b75")
	local brassColor = Color3.fromHex("#d2ad54")
	local fz = -frontZ

	-- Helper: true-oval hem/collar rib using SpecialMesh.Cylinder (0 boxy corners!)
	local function makeOvalTorsoBand(pName: string, wX: number, hY: number, dZ: number, yPos: number, col: Color3, zOff: number?): Part
		local p = makeAccentPart(model, origin, pName, Vector3.new(hY, wX, dZ), CFrame.new(0, yPos, zOff or 0) * CFrame.Angles(0, 0, math.rad(90)), col)
		local sm = Instance.new("SpecialMesh")
		sm.MeshType = Enum.MeshType.Cylinder
		sm.Parent = p
		return p
	end

	-- Visible 3D contrast top-stitching along front placket (left & right of center zip/flap)
	local placketTop = if shape == "Vest" then 0.94 else 1.02
	local placketH = (placketTop - hemY / hs.Y) * hs.Y
	local placketMidY = (placketTop * hs.Y + hemY) * 0.5
	local stitchX = if shape == "Rain" then 0.16 else 0.11
	for _, side in ipairs({ -1, 1 }) do
		if shape ~= "Anorak" then
			makeAccentPart(model, origin, "PlacketStitch" .. side, Vector3.new(0.024 * hs.X, placketH * 0.94, 0.03), CFrame.new(side * stitchX * hs.X, placketMidY, fz - 0.022), stitchCol, Enum.Material.SmoothPlastic, nil, true)
		end
	end
	-- Contrast stitched collar lip (unified neck clearance across Rain, Wading, Anorak, Insulated — 0% head/neck clip!)
	if shape ~= "Vest" then
		local colY = if shape == "Insulated" then 1.32 * hs.Y elseif shape == "Rain" then 1.30 * hs.Y else 1.25 * hs.Y
		local colW = 1.34 * hs.X
		local colD = 1.66 * hs.Z
		makeOvalTorsoBand("CollarRim", colW, 0.06 * hs.Y, colD, colY, trim, 0.02 * hs.Z)
		makeOvalTorsoBand("CollarStitch", colW * 1.02, 0.022 * hs.Y, colD * 1.02, colY - 0.03 * hs.Y, stitchCol, 0.02 * hs.Z)
	end

	if shape == "Vest" then
		-- V-neck contrast trim + center zipper placket + metallic teeth + 3D pockets with stitch lines & snaps
		makeAccentPart(model, origin, "ZipTrack", Vector3.new(0.11 * hs.X, placketH, 0.05), CFrame.new(0, placketMidY, fz - 0.015), trim)
		makeAccentPart(model, origin, "ZipTeeth", Vector3.new(0.036 * hs.X, placketH * 0.96, 0.06), CFrame.new(0, placketMidY, fz - 0.024), metalColor, Enum.Material.Metal)
		makeAccentPart(model, origin, "ZipPull", Vector3.new(0.07 * hs.X, 0.13 * hs.Y, 0.07), CFrame.new(0, 0.84 * hs.Y, fz - 0.055), brassColor, Enum.Material.Metal, nil, true)
		makeOvalTorsoBand("VestHem", 2.24 * hs.X, 0.11 * hs.Y, 2.38 * hs.Z, hemY + 0.05 * hs.Y, trim)
		-- Signature Vest back: large utility back pouch with top flap + upper back yoke seam
		makeAccentPart(model, origin, "VestBackSeam", Vector3.new(2.00 * hs.X, 0.032 * hs.Y, 0.045), CFrame.new(0, 0.62 * hs.Y, 1.20 * hs.Z), trim, Enum.Material.SmoothPlastic, nil, true)
		makeAccentPart(model, origin, "VestBackPouch", Vector3.new(1.18 * hs.X, 0.56 * hs.Y, 0.22 * hs.Z), CFrame.new(0, -0.52 * hs.Y, 1.24 * hs.Z), acc, Enum.Material.SmoothPlastic, nil, true)
		makeAccentPart(model, origin, "VestBackFlap", Vector3.new(1.14 * hs.X, 0.18 * hs.Y, 0.20 * hs.Z), CFrame.new(0, -0.26 * hs.Y, 1.27 * hs.Z), trim, Enum.Material.SmoothPlastic, nil, true)
		if isFemale then
			for _, side in ipairs({ -1, 1 }) do
				makeAccentPart(model, origin, "LowPocket" .. side, Vector3.new(0.56 * hs.X, 0.46 * hs.Y, 0.15 * hs.Z), CFrame.new(side * 0.52 * hs.X, -0.52 * hs.Y, fz - 0.04), acc, Enum.Material.SmoothPlastic, nil, true)
				makeAccentPart(model, origin, "LowFlap" .. side, Vector3.new(0.54 * hs.X, 0.14 * hs.Y, 0.15 * hs.Z), CFrame.new(side * 0.52 * hs.X, -0.32 * hs.Y, fz - 0.06), trim, Enum.Material.SmoothPlastic, nil, true)
				makeAccentPart(model, origin, "LowSnap" .. side, Vector3.new(0.065 * hs.X, 0.065 * hs.Y, 0.05), CFrame.new(side * 0.52 * hs.X, -0.34 * hs.Y, fz - 0.11), brassColor, Enum.Material.Metal, nil, true)
				makeAccentPart(model, origin, "ChestPocket" .. side, Vector3.new(0.42 * hs.X, 0.36 * hs.Y, 0.13 * hs.Z), CFrame.new(side * 0.50 * hs.X, 0.20 * hs.Y, fz - 0.03), acc, Enum.Material.SmoothPlastic, nil, true)
			end
			makeAccentPart(model, origin, "BowL", Vector3.new(0.18 * hs.X, 0.12 * hs.Y, 0.08), CFrame.new(-0.10 * hs.X, 0.84 * hs.Y, fz - 0.04) * CFrame.Angles(0, 0, math.rad(14)), trim, Enum.Material.SmoothPlastic, nil, true)
			makeAccentPart(model, origin, "BowR", Vector3.new(0.18 * hs.X, 0.12 * hs.Y, 0.08), CFrame.new(0.10 * hs.X, 0.84 * hs.Y, fz - 0.04) * CFrame.Angles(0, 0, math.rad(-14)), trim, Enum.Material.SmoothPlastic, nil, true)
			makeAccentPart(model, origin, "BowKnot", Vector3.new(0.09 * hs.X, 0.09 * hs.Y, 0.09), CFrame.new(0, 0.84 * hs.Y, fz - 0.05), brassColor, Enum.Material.Metal, nil, true)
		else
			for _, px in ipairs({ -0.68, -0.32, 0.32, 0.68 }) do
				makeAccentPart(model, origin, "LowPocket" .. px, Vector3.new(0.28 * hs.X, 0.50 * hs.Y, 0.16 * hs.Z), CFrame.new(px * hs.X, -0.58 * hs.Y, fz - 0.04), acc, Enum.Material.SmoothPlastic, nil, true)
				makeAccentPart(model, origin, "LowFlap" .. px, Vector3.new(0.30 * hs.X, 0.15 * hs.Y, 0.18 * hs.Z), CFrame.new(px * hs.X, -0.34 * hs.Y, fz - 0.055), trim, Enum.Material.SmoothPlastic, nil, true)
				makeAccentPart(model, origin, "LowSnap" .. px, Vector3.new(0.055 * hs.X, 0.055 * hs.Y, 0.05), CFrame.new(px * hs.X, -0.36 * hs.Y, fz - 0.11), brassColor, Enum.Material.Metal, nil, true)
			end
			for _, side in ipairs({ -1, 1 }) do
				makeAccentPart(model, origin, "ChestPocket" .. side, Vector3.new(0.46 * hs.X, 0.42 * hs.Y, 0.15 * hs.Z), CFrame.new(side * 0.52 * hs.X, 0.14 * hs.Y, fz - 0.04), acc, Enum.Material.SmoothPlastic, nil, true)
				makeAccentPart(model, origin, "ChestFlap" .. side, Vector3.new(0.48 * hs.X, 0.14 * hs.Y, 0.17 * hs.Z), CFrame.new(side * 0.52 * hs.X, 0.32 * hs.Y, fz - 0.055), trim, Enum.Material.SmoothPlastic, nil, true)
				makeAccentPart(model, origin, "ChestSnap" .. side, Vector3.new(0.06 * hs.X, 0.06 * hs.Y, 0.05), CFrame.new(side * 0.52 * hs.X, 0.30 * hs.Y, fz - 0.11), brassColor, Enum.Material.Metal, nil, true)
			end
			for _, by in ipairs({ -0.26, 0.24 }) do
				makeAccentPart(model, origin, "Buckle" .. by, Vector3.new(0.22 * hs.X, 0.13 * hs.Y, 0.08), CFrame.new(0, by * hs.Y, fz - 0.055), metalColor, Enum.Material.Metal)
			end
			makeAccentPart(model, origin, "DRing", Vector3.new(0.11 * hs.X, 0.11 * hs.Y, 0.05), CFrame.new(-0.54 * hs.X, 0.62 * hs.Y, fz - 0.05), brassColor, Enum.Material.Metal)
		end
	elseif shape == "Rain" then
		-- Storm-flap placket + 5 metallic snaps + 2-layer folded back hood + slanted stitched pocket flaps + oval hem trim
		makeAccentPart(model, origin, "StormFlap", Vector3.new(0.26 * hs.X, placketH, 0.08), CFrame.new(0, placketMidY, fz - 0.03), trim)
		for i = 0, 4 do
			local sy = (0.76 - i * 0.48) * hs.Y
			makeAccentPart(model, origin, "Snap" .. i, Vector3.new(0.085 * hs.X, 0.085 * hs.Y, 0.06), CFrame.new(0.04 * hs.X, sy, fz - 0.068), brassColor, Enum.Material.Metal, nil, true)
		end
		makeAccentPart(model, origin, "BackHood", Vector3.new(1.22 * hs.X, 0.54 * hs.Y, 0.50 * hs.Z), CFrame.new(0, 0.92 * hs.Y, hs.Z * 1.20) * CFrame.Angles(math.rad(-16), 0, 0), trim, Enum.Material.SmoothPlastic, nil, true)
		makeAccentPart(model, origin, "HoodLining", Vector3.new(0.96 * hs.X, 0.34 * hs.Y, 0.32 * hs.Z), CFrame.new(0, 0.98 * hs.Y, hs.Z * 1.24) * CFrame.Angles(math.rad(-16), 0, 0), stitchCol, Enum.Material.SmoothPlastic, nil, true)
		makeOvalTorsoBand("RainHem", (if isFemale then 2.42 else 2.28) * hs.X, 0.10 * hs.Y, (if isFemale then 2.52 else 2.42) * hs.Z, hemY + 0.05 * hs.Y, trim)
		-- Signature Rain back: bright silver reflective safety bar across upper back
		makeAccentPart(model, origin, "RainReflectiveBack", Vector3.new(2.04 * hs.X, 0.10 * hs.Y, 0.055), CFrame.new(0, 0.44 * hs.Y, 1.22 * hs.Z), Color3.fromHex("#dce2e8"), Enum.Material.SmoothPlastic, nil, true)
		for _, side in ipairs({ -1, 1 }) do
			makeAccentPart(model, origin, "RainFlap" .. side, Vector3.new(0.50 * hs.X, 0.15 * hs.Y, 0.12), CFrame.new(side * 0.56 * hs.X, -0.58 * hs.Y, fz - 0.04) * CFrame.Angles(0, 0, math.rad(side * -10)), trim, Enum.Material.SmoothPlastic, nil, true)
			makeAccentPart(model, origin, "RainSnap" .. side, Vector3.new(0.065 * hs.X, 0.065 * hs.Y, 0.05), CFrame.new(side * 0.56 * hs.X, -0.60 * hs.Y, fz - 0.085), brassColor, Enum.Material.Metal, nil, true)
		end
	elseif shape == "Wading" then
		-- Full-width contrast shoulder yoke (front + back, 0 center-only ellipse dashes!) + twin high chest fly-box pockets with waterproof zips & pulls + oval neoprene waist hem
		makeAccentPart(model, origin, "YokeBack", Vector3.new(2.02 * hs.X, 0.30 * hs.Y, 0.09), CFrame.new(0, 0.78 * hs.Y, 1.19 * hs.Z), trim, Enum.Material.SmoothPlastic, nil, true)
		makeAccentPart(model, origin, "YokeSeamB", Vector3.new(2.02 * hs.X, 0.026 * hs.Y, 0.045), CFrame.new(0, 0.62 * hs.Y, 1.21 * hs.Z), stitchCol, Enum.Material.SmoothPlastic, nil, true)
		makeAccentPart(model, origin, "YokeSeamF", Vector3.new(2.02 * hs.X, 0.026 * hs.Y, 0.045), CFrame.new(0, 0.72 * hs.Y, fz - 0.015), stitchCol, Enum.Material.SmoothPlastic, nil, true)
		makeAccentPart(model, origin, "ZipCenter", Vector3.new(0.07 * hs.X, placketH, 0.06), CFrame.new(0, placketMidY, fz - 0.025), metalColor, Enum.Material.Metal)
		local pw = if isFemale then 0.48 else 0.54
		for _, side in ipairs({ -1, 1 }) do
			makeAccentPart(model, origin, "FlyBox" .. side, Vector3.new(pw * hs.X, 0.60 * hs.Y, 0.18 * hs.Z), CFrame.new(side * 0.52 * hs.X, 0.12 * hs.Y, fz - 0.05), acc, Enum.Material.SmoothPlastic, nil, true)
			makeAccentPart(model, origin, "FlyZip" .. side, Vector3.new(0.05 * hs.X, 0.48 * hs.Y, 0.06), CFrame.new(side * 0.34 * hs.X, 0.12 * hs.Y, fz - 0.115), metalColor, Enum.Material.Metal)
			makeAccentPart(model, origin, "FlyPull" .. side, Vector3.new(0.07 * hs.X, 0.09 * hs.Y, 0.07), CFrame.new(side * 0.34 * hs.X, 0.34 * hs.Y, fz - 0.13), brassColor, Enum.Material.Metal, nil, true)
		end
		makeOvalTorsoBand("WaistBand", 2.20 * hs.X, 0.16 * hs.Y, 2.36 * hs.Z, hemY + 0.06 * hs.Y, trim)
		makeAccentPart(model, origin, "WadingDRing", Vector3.new(0.11 * hs.X, 0.11 * hs.Y, 0.06), CFrame.new(-0.54 * hs.X, 0.62 * hs.Y, fz - 0.05), brassColor, Enum.Material.Metal)
		-- Signature Wading back: brass landing-net D-ring centered right below the rear shoulder yoke!
		makeAccentPart(model, origin, "RearNetLoop", Vector3.new(0.12 * hs.X, 0.12 * hs.Y, 0.08), CFrame.new(0, 0.60 * hs.Y, 1.23 * hs.Z), trim)
		makeAccentPart(model, origin, "RearNetDRing", Vector3.new(0.18 * hs.X, 0.16 * hs.Y, 0.06), CFrame.new(0, 0.52 * hs.Y, 1.25 * hs.Z), brassColor, Enum.Material.Metal, nil, true)
	elseif shape == "Anorak" then
		-- Half-zip chest placket + stitched kangaroo pouch & dual snaps + back hood + twin drawstrings with metallic aglets + oval hem
		makeAccentPart(model, origin, "HalfZipPlacket", Vector3.new(0.20 * hs.X, 0.86 * hs.Y, 0.08), CFrame.new(0, 0.58 * hs.Y, fz - 0.03), trim)
		makeAccentPart(model, origin, "HalfZip", Vector3.new(0.045 * hs.X, 0.78 * hs.Y, 0.09), CFrame.new(0, 0.58 * hs.Y, fz - 0.045), metalColor, Enum.Material.Metal)
		makeAccentPart(model, origin, "HalfZipPull", Vector3.new(0.07 * hs.X, 0.12 * hs.Y, 0.08), CFrame.new(0, 0.24 * hs.Y, fz - 0.075), brassColor, Enum.Material.Metal, nil, true)
		makeAccentPart(model, origin, "KangarooPouch", Vector3.new(1.28 * hs.X, 0.62 * hs.Y, 0.20 * hs.Z), CFrame.new(0, -0.52 * hs.Y, fz - 0.05), acc, Enum.Material.SmoothPlastic, nil, true)
		makeAccentPart(model, origin, "ChestFlap", Vector3.new(1.18 * hs.X, 0.22 * hs.Y, 0.14 * hs.Z), CFrame.new(0, -0.14 * hs.Y, fz - 0.075), trim, Enum.Material.SmoothPlastic, nil, true)
		for _, side in ipairs({ -1, 1 }) do
			makeAccentPart(model, origin, "PouchSnap" .. side, Vector3.new(0.07 * hs.X, 0.07 * hs.Y, 0.06), CFrame.new(side * 0.40 * hs.X, -0.16 * hs.Y, fz - 0.13), brassColor, Enum.Material.Metal, nil, true)
			makeAccentPart(model, origin, "Cord" .. side, Vector3.new(0.035 * hs.X, 0.52 * hs.Y, 0.035), CFrame.new(side * 0.20 * hs.X, 0.78 * hs.Y, fz - 0.055), stitchCol)
			makeAccentPart(model, origin, "Aglet" .. side, Vector3.new(0.07 * hs.X, 0.09 * hs.Y, 0.07), CFrame.new(side * 0.20 * hs.X, 0.50 * hs.Y, fz - 0.055), brassColor, Enum.Material.Metal, nil, true)
		end
		makeAccentPart(model, origin, "AnorakHood", Vector3.new(1.22 * hs.X, 0.56 * hs.Y, 0.50 * hs.Z), CFrame.new(0, 0.94 * hs.Y, hs.Z * 1.20) * CFrame.Angles(math.rad(-14), 0, 0), trim, Enum.Material.SmoothPlastic, nil, true)
		makeOvalTorsoBand("AnorakHem", 2.26 * hs.X, 0.12 * hs.Y, 2.40 * hs.Z, hemY + 0.05 * hs.Y, trim)
		makeAccentPart(model, origin, "AnorakBackSeam", Vector3.new(2.04 * hs.X, 0.036 * hs.Y, 0.05), CFrame.new(0, 0.48 * hs.Y, 1.22 * hs.Z), trim, Enum.Material.SmoothPlastic, nil, true)
	else
		-- Insulated puffer: clean full-width recessed quilt seam lines (front + back, no center-only dashes!) + contrast zipper placket & pull + welt hand-warmer pockets + oval waist rib
		for b = 1, 4 do
			local ySeam = (-1.12 + (b / 5) * 2.12) * hs.Y
			makeAccentPart(model, origin, "QuiltSeamF_" .. b, Vector3.new(2.06 * hs.X, 0.026 * hs.Y, 0.04), CFrame.new(0, ySeam, -(1.175 * hs.Z)), trim, Enum.Material.SmoothPlastic, nil, true)
			makeAccentPart(model, origin, "QuiltSeamB_" .. b, Vector3.new(2.06 * hs.X, 0.026 * hs.Y, 0.04), CFrame.new(0, ySeam, 1.175 * hs.Z), trim, Enum.Material.SmoothPlastic, nil, true)
		end
		makeAccentPart(model, origin, "PufferPlacket", Vector3.new(0.14 * hs.X, placketH, 0.06), CFrame.new(0, placketMidY, fz - 0.015), trim)
		makeAccentPart(model, origin, "PufferZip", Vector3.new(0.045 * hs.X, placketH * 0.98, 0.07), CFrame.new(0, placketMidY, fz - 0.028), metalColor, Enum.Material.Metal)
		makeAccentPart(model, origin, "ZipPull", Vector3.new(0.075 * hs.X, 0.14 * hs.Y, 0.08), CFrame.new(0, 0.88 * hs.Y, fz - 0.06), brassColor, Enum.Material.Metal, nil, true)
		makeOvalTorsoBand("WaistRib", 2.22 * hs.X, 0.16 * hs.Y, 2.34 * hs.Z, hemY + 0.05 * hs.Y, trim)
		for _, side in ipairs({ -1, 1 }) do
			makeAccentPart(model, origin, "HandWelt" .. side, Vector3.new(0.10 * hs.X, 0.46 * hs.Y, 0.09), CFrame.new(side * 0.62 * hs.X, -0.46 * hs.Y, fz - 0.015) * CFrame.Angles(0, 0, math.rad(side * 14)), trim, Enum.Material.SmoothPlastic, nil, true)
			makeAccentPart(model, origin, "HandZip" .. side, Vector3.new(0.035 * hs.X, 0.40 * hs.Y, 0.08), CFrame.new(side * 0.62 * hs.X, -0.46 * hs.Y, fz - 0.045) * CFrame.Angles(0, 0, math.rad(side * 14)), brassColor, Enum.Material.Metal)
		end
	end

	-- Distinct Signature Emblem per Jacket Model (matching Gemini turnaround sheets: each model has its OWN emblem shape, frame, and placement!)
	local badgeKind = badgeKindForDetail(style.Detail)
	local isWideBadge = (badgeKind == "GoldPlate" or badgeKind == "OliveLabel" or badgeKind == "Fish")
	local badgeX = 0.50 * hs.X
	local badgeY = 0.60 * hs.Y
	local patchZ = fz - 0.042
	local bw = (if isWideBadge then 0.54 else 0.44) * hs.X
	local bh = (if isWideBadge then 0.28 else 0.44) * hs.Y
	local patchBg = if isFemale then Color3.fromHex("#fff8f0") else Color3.fromHex("#1a222c")
	local borderCol = brassColor

	if shape == "Anorak" then
		-- Anorak signature: large circular emblem CENTERED right on the front kangaroo pouch!
		badgeX = 0
		badgeY = -0.52 * hs.Y
		patchZ = fz - 0.155
		bw = 0.46 * hs.X
		bh = 0.46 * hs.Y
		makeAccentPart(model, origin, "EmblemBorder", Vector3.new(0.045, bw * 1.18, bh * 1.18), CFrame.new(badgeX, badgeY, patchZ) * CFrame.Angles(0, math.rad(90), 0), borderCol, Enum.Material.Metal, Enum.PartType.Cylinder)
		makeAccentPart(model, origin, "EmblemBacking", Vector3.new(0.052, bw * 1.04, bh * 1.04), CFrame.new(badgeX, badgeY, patchZ - 0.006) * CFrame.Angles(0, math.rad(90), 0), patchBg, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	elseif shape == "Rain" then
		-- Rain signature: circular rubberized emblem with brushed silver rim on left chest
		bw = 0.42 * hs.X
		bh = 0.42 * hs.Y
		badgeY = 0.56 * hs.Y
		makeAccentPart(model, origin, "EmblemBorder", Vector3.new(0.045, bw * 1.18, bh * 1.18), CFrame.new(badgeX, badgeY, patchZ) * CFrame.Angles(0, math.rad(90), 0), Color3.fromHex("#cfd6de"), Enum.Material.Metal, Enum.PartType.Cylinder)
		makeAccentPart(model, origin, "EmblemBacking", Vector3.new(0.052, bw * 1.04, bh * 1.04), CFrame.new(badgeX, badgeY, patchZ - 0.006) * CFrame.Angles(0, math.rad(90), 0), Color3.fromHex("#222a34"), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	elseif shape == "Wading" then
		-- Wading signature: gold-trimmed shield crest on upper chest right below yoke
		bw = 0.42 * hs.X
		bh = 0.46 * hs.Y
		badgeY = 0.64 * hs.Y
		makeAccentPart(model, origin, "EmblemBorder", Vector3.new(bw * 1.14, bh * 1.12, 0.045), CFrame.new(badgeX, badgeY, patchZ), brassColor, Enum.Material.Metal)
		makeAccentPart(model, origin, "EmblemShieldTip", Vector3.new(bw * 0.72, bh * 0.42, 0.045), CFrame.new(badgeX, badgeY - bh * 0.44, patchZ), brassColor, Enum.Material.Metal, nil, true)
		makeAccentPart(model, origin, "EmblemBacking", Vector3.new(bw * 1.00, bh * 0.98, 0.052), CFrame.new(badgeX, badgeY, patchZ - 0.006), patchBg)
	elseif shape == "Insulated" then
		-- Insulated signature: smooth OVAL gold-rimmed fish patch on left chest
		bw = 0.54 * hs.X
		bh = 0.34 * hs.Y
		badgeY = 0.60 * hs.Y
		makeAccentPart(model, origin, "EmblemBorder", Vector3.new(bw * 1.16, bh * 1.18, 0.048), CFrame.new(badgeX, badgeY, patchZ), brassColor, Enum.Material.Metal, nil, true)
		makeAccentPart(model, origin, "EmblemBacking", Vector3.new(bw * 1.04, bh * 1.04, 0.054), CFrame.new(badgeX, badgeY, patchZ - 0.006), patchBg, Enum.Material.SmoothPlastic, nil, true)
	else
		-- Vest signature: crisp rectangular woven tackle patch on upper left chest
		badgeY = 0.64 * hs.Y
		makeAccentPart(model, origin, "EmblemBorder", Vector3.new(bw * 1.12, bh * 1.14, 0.04), CFrame.new(badgeX, badgeY, patchZ), stitchCol)
		makeAccentPart(model, origin, "EmblemBacking", Vector3.new(bw * 1.02, bh * 1.02, 0.048), CFrame.new(badgeX, badgeY, patchZ - 0.006), patchBg)
	end

	local badgeCarrier = makeAccentPart(model, origin, name .. "Badge", Vector3.new(bw * 0.92, bh * 0.92, 0.01), CFrame.new(badgeX, badgeY, patchZ - 0.036), Color3.new(1, 1, 1))
	badgeCarrier.Transparency = 1
	PatternTexture.ApplyBadge(badgeCarrier, Enum.NormalId.Front, badgeKind)

	model.Parent = parent
	return model
end

-- Shared OBB-fitted sleeve (1 EditableMesh per sleeved jacket, cloned & scaled onto UpperArm + LowerArm in SmoothOutfitVisual)
local function buildJacketSleeve(parent: Instance, origin: CFrame, name: string, style: JacketStyle, armHalf: Vector3?): Model
	local model = Instance.new("Model")
	model.Name = name

	local ah = armHalf or ARM_DEFAULT_HS
	-- SVGS convex rule: smooth oval sleeve (corner = 0.48) removes boxy 45-deg corners so wrist watches/bracelets fit cleanly 360 deg!
	local corner = 0.48
	local segs = 32

	local sleeve = SmoothMeshBuilder.new(name .. "Body", Color3.new(1, 1, 1), Enum.Material.Fabric)
	sleeve.UVTile = style.TileStuds or 0.65

	if style.Shape == "Insulated" then
		-- 3 soft pillowy curved puffer chambers (no sharp boxy steps!)
		local slices: { { Vector3 } } = {}
		local baffles = 3
		table.insert(slices, rrectRing(-1.05 * ah.Y, 0.88 * ah.X, 0.88 * ah.Z, 0.48, segs))
		for b = 0, baffles - 1 do
			local y0 = (-0.92 + (b / baffles) * 1.82) * ah.Y
			local yMid = (-0.92 + ((b + 0.5) / baffles) * 1.82) * ah.Y
			local y1 = (-0.92 + ((b + 1) / baffles) * 1.82) * ah.Y
			table.insert(slices, rrectRing(y0, 1.06 * ah.X, 1.06 * ah.Z, corner, segs))
			table.insert(slices, rrectRing(yMid, 1.13 * ah.X, 1.13 * ah.Z, 0.48, segs))
			if b == baffles - 1 then
				table.insert(slices, rrectRing(y1, 1.04 * ah.X, 1.04 * ah.Z, corner, segs))
			end
		end
		table.insert(slices, rrectRing(1.04 * ah.Y, 0.84 * ah.X, 0.84 * ah.Z, 0.48, segs))
		sleeve:LoftRings(slices, true, true)
	else
		-- Tailored smooth oval sleeve with rounded ball-joint caps at shoulder & elbow
		sleeve:LoftRings({
			rrectRing(-1.06 * ah.Y, 0.86 * ah.X, 0.86 * ah.Z, 0.48, segs),
			rrectRing(-0.92 * ah.Y, 1.06 * ah.X, 1.06 * ah.Z, corner, segs),
			rrectRing(-0.35 * ah.Y, 1.08 * ah.X, 1.08 * ah.Z, corner, segs),
			rrectRing(0.45 * ah.Y, 1.08 * ah.X, 1.08 * ah.Z, corner, segs),
			rrectRing(0.88 * ah.Y, 1.05 * ah.X, 1.05 * ah.Z, 0.48, segs),
			rrectRing(1.05 * ah.Y, 0.84 * ah.X, 0.84 * ah.Z, 0.48, segs),
		}, true, true)
	end

	-- Raised 3D outer sleeve seam piping (merged into sleeve EditableMesh -> 0 extra EM)
	local seamR = 0.015 * (ah.X + ah.Z)
	sleeve:AddTubePath({
		Vector3.new(0, -0.88 * ah.Y, 1.08 * ah.Z),
		Vector3.new(0, 0, 1.10 * ah.Z),
		Vector3.new(0, 0.84 * ah.Y, 1.07 * ah.Z),
	}, seamR, 6)

	local sleevePart = sleeve:Build(model, origin)
	if not PatternTexture.Apply(sleevePart, style.Tile) then
		sleevePart.Color = style.AccentColor
		sleevePart.Material = Enum.Material.SmoothPlastic
	end
	table.insert(alive, sleeve)

	model.Parent = parent
	return model
end

local JACKET_THEME_DEFS: {
	{
		Key: string,
		Gender: "Male" | "Female",
		Detail: "BlueCamo" | "TanKnit" | "BrownLeather" | "PinkPolka" | "CoralMermaid" | "LavenderQuilt",
		TrimColor: Color3,
		AccentColor: Color3,
		Tile: PatternTexture.TileSpec,
		TileStuds: number,
	}
} = {
	{ Key = "BlueCamo", Gender = "Male", Detail = "BlueCamo", TrimColor = Color3.fromHex("#253340"), AccentColor = Color3.fromHex("#3a5368"), Tile = BLUE_CAMO_STYLE.Tile :: PatternTexture.TileSpec, TileStuds = 0.90 },
	{ Key = "TanKnit", Gender = "Male", Detail = "TanKnit", TrimColor = Color3.fromHex("#6f6249"), AccentColor = Color3.fromHex("#9c8a68"), Tile = TAN_KNIT_STYLE.Tile :: PatternTexture.TileSpec, TileStuds = 0.60 },
	{ Key = "BrownLeather", Gender = "Male", Detail = "BrownLeather", TrimColor = Color3.fromHex("#3e2413"), AccentColor = Color3.fromHex("#5c381f"), Tile = BROWN_LEATHER_STYLE.Tile :: PatternTexture.TileSpec, TileStuds = 0.80 },
	{ Key = "PinkPolka", Gender = "Female", Detail = "PinkPolka", TrimColor = Color3.fromHex("#9fc4b6"), AccentColor = Color3.fromHex("#f0ccd0"), Tile = PINK_POLKA_STYLE.Tile :: PatternTexture.TileSpec, TileStuds = 0.70 },
	{ Key = "CoralMermaid", Gender = "Female", Detail = "CoralMermaid", TrimColor = Color3.fromHex("#f5e3d8"), AccentColor = Color3.fromHex("#e08b78"), Tile = CORAL_MERMAID_STYLE.Tile :: PatternTexture.TileSpec, TileStuds = 0.55 },
	{ Key = "LavenderQuilt", Gender = "Female", Detail = "LavenderQuilt", TrimColor = Color3.fromHex("#9c82a8"), AccentColor = Color3.fromHex("#c8b6d2"), Tile = LAVENDER_QUILT_STYLE.Tile :: PatternTexture.TileSpec, TileStuds = 0.70 },
}

local JACKET_SHAPES: { JacketShape } = { "Vest", "Rain", "Wading", "Anorak", "Insulated" }
local JACKET_STYLES: { [string]: JacketStyle } = {}
SmoothFishingApparel.JacketStyles = JACKET_STYLES

for _, shp in ipairs(JACKET_SHAPES) do
	for _, th in ipairs(JACKET_THEME_DEFS) do
		local fullKey = shp .. th.Key
		local st: JacketStyle = {
			Gender = th.Gender,
			Shape = shp,
			TrimColor = th.TrimColor,
			AccentColor = th.AccentColor,
			Tile = th.Tile,
			TileStuds = th.TileStuds,
			Detail = th.Detail,
		}
		JACKET_STYLES[fullKey] = st
		;(SmoothFishingApparel :: any)["BuildSmoothJacket" .. fullKey] = function(parent: Instance, origin: CFrame, torsoHalf: Vector3?): Model
			return buildJacketTorso(parent, origin, "SmoothJacket" .. fullKey, st, torsoHalf)
		end
		if shp ~= "Vest" then
			(SmoothFishingApparel :: any)["BuildSmoothJacketSleeve" .. fullKey] = function(parent: Instance, origin: CFrame, armHalf: Vector3?): Model
				return buildJacketSleeve(parent, origin, "SmoothJacketSleeve" .. fullKey, st, armHalf)
			end
		end
	end
end

-- 9. OBB-FITTED FISHING FOOTWEAR (Slot 3: Sandal Swallow, Deck Boots, Wading Boots, Boat Shoes; Male vs Female cuts).
-- Tailored directly to measured R15 Foot & LowerLeg dimensions (no clown-shoe oversizing, 0 strap/leg penetration, 1 EM per pair cloned L/R).
-- Measured standard R15 RightFoot: X=0.721, Y=0.820, Z=1.243 (toe -0.622..heel +0.622); Ankle H=0.471; LowerLeg X=0.721, Z=0.854 at z=+0.178.
local FOOT_DEFAULT_HS = Vector3.new(0.3605, 0.410, 0.6215)
SmoothFishingApparel.FootDefaultHalf = FOOT_DEFAULT_HS

-- Organic anatomic foot contour ring (wider rounded forefoot, subtle midfoot arch waist, smooth rounded heel — ZERO boxy corners).
local function footContourRing(y: number, rx: number, rz: number, segs: number, zCenter: number): { Vector3 }
	local pts: { Vector3 } = {}
	for i = 0, segs - 1 do
		local t = (i / segs) * math.pi * 2
		local cx, sz = math.cos(t), math.sin(t) -- sz < 0 = toe (-Z), sz > 0 = heel (+Z)
		-- Smooth anatomic width profile: fuller at forefoot, subtle arch curve & rounded heel (0 bare-leg poke-through)
		local archPinch = 1.0 - 0.03 * math.exp(-((sz - 0.16) / 0.34) ^ 2)
		local heelTaper = if sz > 0.35 then (1.0 - 0.03 * ((sz - 0.35) / 0.65) ^ 2) else 1.0
		local toeRound = if sz < -0.25 then (1.0 + 0.04 * math.sin((-sz - 0.25) / 0.75 * math.pi)) else 1.0
		local px = cx * rx * archPinch * heelTaper * toeRound
		local pz = sz * rz + zCenter
		table.insert(pts, Vector3.new(px, y, pz))
	end
	return pts
end

local function buildShoe(parent: Instance, origin: CFrame, name: string, style: ShoeStyle, footHalf: Vector3?): Model
	local model = Instance.new("Model")
	model.Name = name

	local hs = footHalf or FOOT_DEFAULT_HS
	local fx, fy, fz = hs.X, hs.Y, hs.Z
	local floorY = -fy
	local isFemale = style.Gender == "Female"
	local shape = style.Shape
	local segs = 32

	local body = SmoothMeshBuilder.new(name .. "Body", Color3.new(1, 1, 1), Enum.Material.Fabric)
	body.UVTile = style.TileStuds or 0.42

	local trim = style.TrimColor
	local acc = style.AccentColor
	local metalColor = if isFemale then Color3.fromHex("#d4b464") else Color3.fromHex("#3a4046")

	local H = fy * 2
	local function yH(frac: number): number
		return floorY + frac * H
	end

	-- Measured LowerLeg shaft footprint in Foot space: centerZ = +0.286*fz (+0.178), halfDepth = 0.687*fz (0.427), halfWidth = fx (0.3605)
	local legMidZ = 0.286 * fz
	local legHalfZ = 0.687 * fz
	local shaftX = (if isFemale then 1.07 else 1.10) * fx
	local shaftZ = (if isFemale then 1.07 else 1.10) * legHalfZ
	local badgeKind = badgeKindForDetail(style.Detail)
	local isWideBadge = (badgeKind == "GoldPlate" or badgeKind == "OliveLabel" or badgeKind == "Fish")

	-- Smooth rounded oval tread lugs under sole (0 square corners, clearly visible from Bottom / Bawah view, 0 EM)
	local function addSoleTreads(wSpan: number, zCenter: number, zHalf: number, treadCol: Color3, count: number)
		for i = 0, count - 1 do
			local f = -0.74 + (i / math.max(1, count - 1)) * 1.48
			-- Follow curved foot width along Z so treads never poke outside the organic oval sole
			local widthMul = math.sqrt(math.max(0.25, 1 - (f * 0.85) ^ 2))
			makeAccentPart(
				model,
				origin,
				"Tread" .. i,
				Vector3.new(wSpan * 0.82 * widthMul, 0.032 * H, (zHalf * 2 / count) * 0.46),
				CFrame.new(0, floorY, zCenter + f * zHalf),
				treadCol,
				Enum.Material.SmoothPlastic,
				nil,
				true
			)
		end
	end

	-- Smooth rounded oval sole pad (SpecialMesh Sphere flattened -> 100% curved, 0 boxy corners, 0 EM)
	local function addCurvedSolePad(pName: string, w: number, h: number, l: number, yPos: number, zPos: number, col: Color3)
		makeAccentPart(model, origin, pName, Vector3.new(w, h, l), CFrame.new(0, yPos, zPos), col, Enum.Material.SmoothPlastic, nil, true)
	end

	if shape == "Swallow" then
		-- Organic curved Sandal Swallow: hugs real Foot closely (1.01-1.03x width, 1.02-1.04x length, 0 boxy corners)
		local swX = (if isFemale then 1.01 else 1.03) * fx
		local swZ = (if isFemale then 1.02 else 1.04) * fz
		local soleH = (if isFemale then 0.12 else 0.14) * H
		local midZ = -0.01 * fz
		local toeZ = midZ - swZ

		body:LoftRings({
			footContourRing(floorY, swX * 0.96, swZ * 0.97, segs, midZ),
			footContourRing(floorY + soleH * 0.55, swX, swZ, segs, midZ),
			footContourRing(floorY + soleH, swX * 0.98, swZ * 0.98, segs, midZ),
		}, true, true, { [2] = true })

		-- Smooth Y-strap strictly OUTSIDE real Foot dorsum (+0.045 stud clearance)
		local strapR = (if isFemale then 0.072 else 0.090) * fx
		local postZ = toeZ + 0.04 * fz
		local peakZ = -0.66 * fz
		local peakY = yH(0.64)
		local sideZ = -0.04 * fz
		body:AddTubePath({
			Vector3.new(0, floorY + soleH * 0.75, postZ),
			Vector3.new(0, yH(0.42), postZ + 0.04 * fz),
			Vector3.new(0, peakY, peakZ),
		}, strapR * 0.80, 8)
		for _, side in ipairs({ -1, 1 }) do
			body:AddTubePath({
				Vector3.new(0, peakY, peakZ),
				Vector3.new(side * fx * 0.76, yH(0.66), -0.42 * fz),
				Vector3.new(side * fx * 1.11, yH(0.44), -0.22 * fz),
				Vector3.new(side * swX * 0.94, floorY + soleH * 0.75, sideZ),
			}, strapR, 8)
		end

		local bodyPart = body:Build(model, origin)
		PatternTexture.Apply(bodyPart, style.Tile)
		table.insert(alive, body)

		-- Smooth curved oval white midsole + outsole stripe + embossed bottom treads (0 square corners!)
		addCurvedSolePad("SwallowMidsole", swX * 2.02, soleH * 0.62, swZ * 2.00, floorY + soleH * 0.48, midZ, Color3.fromHex("#f4f2ee"))
		addCurvedSolePad("SwallowOutsole", swX * 1.98, soleH * 0.34, swZ * 1.96, floorY + soleH * 0.17, midZ, if isFemale then Color3.fromHex("#e8e4e0") else Color3.fromHex("#25292e"))
		addSoleTreads(swX * 1.80, midZ, swZ * 0.88, if isFemale then Color3.fromHex("#d8d0cc") else Color3.fromHex("#1a1e22"), 6)
		if isFemale then
			makeAccentPart(model, origin, "StrapBowL", Vector3.new(0.28 * fx, 0.14 * fx, 0.18 * fx), CFrame.new(-0.15 * fx, peakY + 0.07 * fx, peakZ) * CFrame.Angles(0, math.rad(16), 0), trim, Enum.Material.SmoothPlastic, nil, true)
			makeAccentPart(model, origin, "StrapBowR", Vector3.new(0.28 * fx, 0.14 * fx, 0.18 * fx), CFrame.new(0.15 * fx, peakY + 0.07 * fx, peakZ) * CFrame.Angles(0, math.rad(-16), 0), trim, Enum.Material.SmoothPlastic, nil, true)
			makeAccentPart(model, origin, "StrapKnot", Vector3.new(0.15 * fx, 0.15 * fx, 0.15 * fx), CFrame.new(0, peakY + 0.08 * fx, peakZ), metalColor, Enum.Material.Metal, nil, true)
		else
			makeAccentPart(model, origin, "SwallowCrest", Vector3.new(0.28 * fx, 0.10 * fx, 0.22 * fx), CFrame.new(0, peakY + 0.05 * fx, peakZ), trim, Enum.Material.SmoothPlastic, nil, true)
		end
		local bw = (if isWideBadge then 0.52 else 0.42) * fx * 2
		local bh = (if isWideBadge then 0.28 else 0.42) * fx * 2
		local heelBadge = makeAccentPart(model, origin, "SwallowBadge", Vector3.new(bw, 0.01, bh), CFrame.new(0, floorY + soleH + 0.008, 0.50 * fz), Color3.new(1, 1, 1))
		heelBadge.Transparency = 1
		PatternTexture.ApplyBadge(heelBadge, Enum.NormalId.Top, badgeKind)
	elseif shape == "Deck" then
		-- Motion-safe Deck Boot: Foot mesh (1 EM) covers Foot + rounded ankle dome ONLY; calf shaft welds to LowerLeg in SmoothOutfitVisual so ankle bends freely during Run/Jump!
		-- measured on the 0.1-stud grid: 1.10/1.07 made the shell +14% wide / +11% long vs the real Foot ("kebesaran"); 1.05/1.04 keeps ~0.02 stud clearance
		local bx = (if isFemale then 1.03 else 1.05) * fx
		local bz = (if isFemale then 1.03 else 1.04) * fz
		local midZ = -0.02 * fz
		-- grid-measured: pad 0.15 + foxing 0.15 stacked to 0.26 stud = 32% of foot height (reference ~20%) -> sole slab read as too tall
		local soleH = 0.15 * H
		local toeH = (if isFemale then 0.50 else 0.54) * H
		local ankleCapH = 0.78 * H

		-- Sub-mesh 1: Smooth curved low toe/foot shell
		body:LoftRings({
			footContourRing(floorY + soleH * 0.40, bx * 1.02, bz * 1.02, segs, midZ),
			footContourRing(floorY + soleH * 0.92, bx * 1.01, bz * 1.01, segs, midZ),
			footContourRing(floorY + soleH + (toeH - soleH) * 0.55, bx * 0.97, bz * 0.96, segs, midZ + 0.03 * fz),
			footContourRing(floorY + toeH, bx * 0.82, bz * 0.80, segs, midZ + 0.12 * fz),
		}, true, true, { [2] = true })

		-- Sub-mesh 2: Rounded ankle joint dome (overlaps smoothly inside LowerLeg shaft during +-45 deg Run/Jump ankle flex!)
		body:LoftRings({
			rrectRing(floorY + soleH * 0.95, shaftX * 0.92, shaftZ * 0.92, 0.42, segs, legMidZ),
			rrectRing(floorY + toeH * 1.08, shaftX * 0.88, shaftZ * 0.88, 0.44, segs, legMidZ),
			rrectRing(floorY + ankleCapH, shaftX * 0.80, shaftZ * 0.80, 0.48, segs, legMidZ),
		}, true, true)

		local foxPts = footContourRing(floorY + soleH + 0.01 * H, bx * 1.02, bz * 1.02, 28, midZ)
		table.insert(foxPts, foxPts[1])
		body:AddTubePath(foxPts, 0.036 * fx, 6)

		local bodyPart = body:Build(model, origin)
		PatternTexture.Apply(bodyPart, style.Tile)
		table.insert(alive, body)

		-- BrownLeather boot: tan sole + white foxing next to brown leather read as a clown shoe -> one dark-brown family (sole/lugs/welt).
		local brown = style.Detail == "BrownLeather"
		local soleCol = if brown then Color3.fromHex("#2b1d14") elseif isFemale then Color3.fromHex("#c8a888") else Color3.fromHex("#b8a07a")
		local lugCol = if brown then Color3.fromHex("#1c130d") elseif isFemale then Color3.fromHex("#a68464") else Color3.fromHex("#8f7754")
		local heelZ = midZ + bz
		local L = bz * 2
		addCurvedSolePad("HeelPad", bx * 1.92, soleH * 1.05, L * 0.42, floorY + soleH * 0.50, heelZ - L * 0.21, soleCol)
		addCurvedSolePad("ForePad", bx * 2.04, soleH * 0.90, L * 0.58, floorY + soleH * 0.45, heelZ - L * 0.71, soleCol)
		addCurvedSolePad("ArchPad", bx * 1.78, soleH * 0.62, L * 0.34, floorY + soleH * 0.66, heelZ - L * 0.44, soleCol)
		addSoleTreads(bx * 1.90, midZ, bz * 0.88, lugCol, 5)
		if not isFemale then
			addCurvedSolePad("LowerFoxing", bx * 2.08, 0.10 * H, L * 1.00, floorY + soleH + 0.04 * H, midZ, if brown then Color3.fromHex("#4f311c") else Color3.fromHex("#eceae4"))
		end
	elseif shape == "Wading" then
		-- Motion-safe Wading Boot: Foot mesh (1 EM) covers Foot + ribbed toe bumper + rounded ankle dome; laced shaft welds to LowerLeg in SmoothOutfitVisual!
		local bx = (if isFemale then 1.03 else 1.09) * fx -- slimmer: 1.09/1.06 read "terlalu tebal, ga cute"
		local bz = (if isFemale then 1.03 else 1.07) * fz
		local midZ = -0.02 * fz
		local heelZ = midZ + bz
		local toeZ = midZ - bz
		local L = bz * 2
		local soleH = (if isFemale then 0.13 else 0.19) * H
		local toeH = (if isFemale then 0.42 else 0.54) * H
		local ankleCapH = (if isFemale then 0.70 else 0.78) * H

		body:LoftRings({
			footContourRing(floorY + soleH * 0.40, bx * 1.02, bz * 1.02, segs, midZ),
			footContourRing(floorY + soleH * 0.92, bx * 1.01, bz * 1.01, segs, midZ),
			footContourRing(floorY + soleH + (toeH - soleH) * 0.54, bx * 0.97, bz * 0.96, segs, midZ + 0.03 * fz),
			footContourRing(floorY + toeH, bx * 0.84, bz * 0.82, segs, midZ + 0.12 * fz),
		}, true, true, { [2] = true })

		body:LoftRings({
			rrectRing(floorY + soleH * 0.95, shaftX * 0.98, shaftZ * 0.98, 0.5, segs, legMidZ),
			rrectRing(floorY + toeH * 1.08, shaftX * 0.95, shaftZ * 0.95, 0.5, segs, legMidZ),
			rrectRing(floorY + ankleCapH, shaftX * 0.86, shaftZ * 0.86, 0.5, segs, legMidZ),
		}, true, true)

		body:AddTubePath({
			Vector3.new(-shaftX * 0.96, floorY + soleH + 0.04 * H, legMidZ),
			Vector3.new(-shaftX * 0.94, floorY + toeH * 0.88, legMidZ + shaftZ * 0.85),
			Vector3.new(0, floorY + toeH * 0.96, legMidZ + shaftZ * 1.04),
			Vector3.new(shaftX * 0.94, floorY + toeH * 0.88, legMidZ + shaftZ * 0.85),
			Vector3.new(shaftX * 0.96, floorY + soleH + 0.04 * H, legMidZ),
		}, 0.038 * fx, 6)

		local bodyPart = body:Build(model, origin)
		PatternTexture.Apply(bodyPart, style.Tile)
		table.insert(alive, body)

		local soleCol = if isFemale then Color3.fromHex("#eae6ec") else Color3.fromHex("#36261c")
		local lugCol = if isFemale then Color3.fromHex("#cfc6d4") else Color3.fromHex("#221812")
		local bumperCol = if isFemale then acc else Color3.fromHex("#463226")
		addCurvedSolePad("HeelPad", bx * 1.90, soleH * 1.05, L * 0.42, floorY + soleH * 0.50, heelZ - L * 0.21, soleCol)
		addCurvedSolePad("ForePad", bx * 1.94, soleH * 0.92, L * 0.58, floorY + soleH * 0.46, heelZ - L * 0.71, soleCol)
		addCurvedSolePad("ArchPad", bx * 1.76, soleH * 0.64, L * 0.34, floorY + soleH * 0.68, heelZ - L * 0.44, soleCol)
		addSoleTreads(bx * 1.84, midZ, bz * 0.88, lugCol, 6)
		if not isFemale then -- the female boot's toe lump + claw-like ribs read ugly ("gundukan di depan"); she gets a clean rounded toe
			makeAccentPart(model, origin, "ToeBumper", Vector3.new(bx * 1.88, toeH * 0.64, 0.40 * fz), CFrame.new(0, floorY + soleH + toeH * 0.22, toeZ + 0.20 * fz), bumperCol, Enum.Material.SmoothPlastic, nil, true)
			for _, rx in ipairs({ -0.32, 0, 0.32 }) do
				makeAccentPart(model, origin, "ToeRib" .. rx, Vector3.new(0.09 * fx, toeH * 0.46, 0.10 * fz), CFrame.new(rx * bx, floorY + soleH + toeH * 0.22, toeZ + 0.03 * fz), lugCol, Enum.Material.SmoothPlastic, nil, true)
			end
		end
	else
		-- Organic curved Boat Shoes: smooth anatomic low-cut deck moccasin + curved white sole + raised 3D moc-toe + 360 laces + heel badge
		local bx = (if isFemale then 1.06 else 1.08) * fx
		local bz = (if isFemale then 1.05 else 1.07) * fz
		local midZ = -0.02 * fz
		local heelZ = midZ + bz
		local toeZ = midZ - bz
		local L = bz * 2
		local soleH = 0.14 * H
		local toeH = (if isFemale then 0.46 else 0.50) * H
		local totH = (if isFemale then 0.62 else 0.68) * H

		body:LoftRings({
			footContourRing(floorY + soleH * 0.55, bx * 1.01, bz * 1.01, segs, midZ),
			footContourRing(floorY + soleH + (toeH - soleH) * 0.55, bx * 0.98, bz * 0.98, segs, midZ + 0.02 * fz),
			footContourRing(floorY + toeH, bx * 0.90, bz * 0.90, segs, midZ + 0.06 * fz),
			rrectRing(floorY + totH, bx * 1.04, legHalfZ * 1.08, 0.38, segs, legMidZ),
		}, true, true)

		-- Iconic raised 3D moc-toe stitched U-apron ridge on top of the toe box
		body:AddTubePath({
			Vector3.new(-bx * 0.72, floorY + toeH + 0.02 * H, midZ - L * 0.06),
			Vector3.new(-bx * 0.70, floorY + toeH - 0.01 * H, toeZ + L * 0.22),
			Vector3.new(-bx * 0.40, floorY + toeH - 0.04 * H, toeZ + L * 0.10),
			Vector3.new(0, floorY + toeH - 0.05 * H, toeZ + L * 0.07),
			Vector3.new(bx * 0.40, floorY + toeH - 0.04 * H, toeZ + L * 0.10),
			Vector3.new(bx * 0.70, floorY + toeH - 0.01 * H, toeZ + L * 0.22),
			Vector3.new(bx * 0.72, floorY + toeH + 0.02 * H, midZ - L * 0.06),
		}, 0.055 * fx, 8)

		local bodyPart = body:Build(model, origin)
		PatternTexture.Apply(bodyPart, style.Tile)
		table.insert(alive, body)

		-- Smooth curved oval white non-marking boat sole + embossed siped bottom grooves + 360 side laces + eyelets + bow
		addCurvedSolePad("BoatSole", bx * 2.08, soleH * 1.10, L * 1.02, floorY + soleH * 0.52, midZ, Color3.fromHex("#f2efe9"))
		addSoleTreads(bx * 1.88, midZ, bz * 0.86, Color3.fromHex("#d9d5ce"), 7)
		local laceCol = if isFemale then Color3.fromHex("#ece4f0") else Color3.fromHex("#c2a87e")
		for _, side in ipairs({ -1, 1 }) do
			makeAccentPart(model, origin, "SideLace" .. side, Vector3.new(0.08 * fx, 0.09 * fx, L * 0.50), CFrame.new(side * bx * 0.96, floorY + toeH * 0.86, heelZ - L * 0.34), laceCol, Enum.Material.SmoothPlastic, nil, true)
			for _, ez in ipairs({ heelZ - L * 0.46, heelZ - L * 0.24 }) do
				makeAccentPart(model, origin, "BoatEyelet" .. side .. "_" .. ez, Vector3.new(0.11 * fx, 0.11 * fx, 0.11 * fx), CFrame.new(side * bx * 0.98, floorY + toeH * 0.86, ez), metalColor, Enum.Material.Metal, nil, true)
			end
		end
		local bowZ = legMidZ - legHalfZ * 1.02
		makeAccentPart(model, origin, "BoatBowL", Vector3.new(0.30 * fx, 0.13 * fx, 0.16 * fx), CFrame.new(-0.16 * fx, floorY + totH + 0.02 * H, bowZ) * CFrame.Angles(0, math.rad(18), 0), laceCol, Enum.Material.SmoothPlastic, nil, true)
		makeAccentPart(model, origin, "BoatBowR", Vector3.new(0.30 * fx, 0.13 * fx, 0.16 * fx), CFrame.new(0.16 * fx, floorY + totH + 0.02 * H, bowZ) * CFrame.Angles(0, math.rad(-18), 0), laceCol, Enum.Material.SmoothPlastic, nil, true)
		makeAccentPart(model, origin, "BoatKnot", Vector3.new(0.16 * fx, 0.16 * fx, 0.16 * fx), CFrame.new(0, floorY + totH + 0.03 * H, bowZ), trim, Enum.Material.SmoothPlastic, nil, true)
		local bw = (if isWideBadge then 0.50 else 0.38) * fx * 1.5
		local bh = (if isWideBadge then 0.26 else 0.38) * fx * 1.5
		local backBadge = makeAccentPart(model, origin, "BoatBackBadge", Vector3.new(bw, bh, 0.01), CFrame.new(0, floorY + toeH * 0.72, heelZ + 0.015), Color3.new(1, 1, 1))
		backBadge.Transparency = 1
		PatternTexture.ApplyBadge(backBadge, Enum.NormalId.Back, badgeKind)
	end

	model.Parent = parent
	return model
end

local SHOE_SHAPES: { ShoeShape } = { "Swallow", "Deck", "Wading", "Boat" }
local SHOE_STYLES: { [string]: ShoeStyle } = {}
SmoothFishingApparel.ShoeStyles = SHOE_STYLES

for _, shp in ipairs(SHOE_SHAPES) do
	for _, th in ipairs(JACKET_THEME_DEFS) do
		local fullKey = shp .. th.Key
		local st: ShoeStyle = {
			Gender = th.Gender,
			Shape = shp,
			TrimColor = th.TrimColor,
			AccentColor = th.AccentColor,
			Tile = th.Tile,
			TileStuds = th.TileStuds * 0.65,
			Detail = th.Detail,
		}
		SHOE_STYLES[fullKey] = st
		;(SmoothFishingApparel :: any)["BuildSmoothShoe" .. fullKey] = function(parent: Instance, origin: CFrame, footHalf: Vector3?): Model
			return buildShoe(parent, origin, "SmoothShoe" .. fullKey, st, footHalf)
		end
	end
end

-- Deck-boot calf shaft as ONE rounded-rectangle loft in LowerLeg space (1 EM, cloned L/R, welded to LowerLeg by SmoothOutfitVisual).
-- Why not a cylinder: an oval shaft leaves the R15 leg's box corners outside it (FitAudit: hundreds of exposed cells, "celana lewat");
-- a rounded rectangle with corner radius <= 0.12 stud keeps the 0.97-inset corner (0.35, 0.41) inside at 1.05x.
local LOWERLEG_DEFAULT_HS = Vector3.new(0.3607, 0.6317, 0.4268)
SmoothFishingApparel.LowerLegDefaultHalf = LOWERLEG_DEFAULT_HS

local function buildDeckShaft(parent: Instance, origin: CFrame, name: string, style: ShoeStyle, legHalf: Vector3?): Model
	local model = Instance.new("Model")
	model.Name = name
	local hs = legHalf or LOWERLEG_DEFAULT_HS
	-- Owner feedback (3 rounds): too big, not snug on the skin, sides "box". A rounded shaft over the box-cornered R15 leg can't be snug
	-- (corners poke out), so SmoothOutfitVisual HIDES the real LowerLeg under this boot (same rule as the hidden Foot) and this shell
	-- is a true oval on the leg's own half-extents: slight ankle waist, flared top cuff.
	local hx, hz = hs.X, hs.Z
	local segs = 40
	local wading = style.Shape == "Wading"
	local n = if wading then 2.0 else 2.3 -- Wading: true ellipse = rounder/cuter (real leg is hidden, so no corners to cover)
	local yBot, yTop = (if wading then -1.06 else -1.16) * hs.Y, (if wading then 0.24 else 0.20) * hs.Y -- bottom sinks into the foot's ankle dome; Wading is ~6% taller
	local function ring(f: number, sx: number, sz: number): { Vector3 }
		local pts: { Vector3 } = {}
		local y = yBot + (yTop - yBot) * f
		for i = 0, segs - 1 do
			local t = (i / segs) * math.pi * 2
			local c, sn = math.cos(t), math.sin(t)
			table.insert(pts, Vector3.new(hx * sx * math.sign(c) * math.abs(c) ^ (2 / n), y, hz * sz * math.sign(sn) * math.abs(sn) ^ (2 / n)))
		end
		return pts
	end
	local mesh = SmoothMeshBuilder.new(name .. "Body", Color3.new(1, 1, 1), Enum.Material.Fabric)
	mesh.UVTile = style.TileStuds or 0.42
	mesh:LoftRings({ ring(0, if wading then 0.93 else 1.0, if wading then 0.93 else 1.0), ring(0.14, if wading then 0.98 else 1.03, if wading then 0.98 else 1.03), ring(0.5, if wading then 1.0 else 1.055, if wading then 1.0 else 1.049), ring(0.84, if wading then 0.98 else 1.04, if wading then 0.98 else 1.035), ring(0.96, 1.04, 1.035), ring(1.0, 0.99, 0.985) }, true, true, { [5] = true })
	local part = mesh:Build(model, origin)
	PatternTexture.Apply(part, style.Tile)
	table.insert(alive, mesh)
	model.Parent = parent
	return model
end

for fullKey, st in pairs(SHOE_STYLES) do
	if st.Shape == "Deck" or st.Shape == "Wading" then
		local api: any = SmoothFishingApparel
		api["BuildSmoothShoeShaft" .. fullKey] = function(parent: Instance, origin: CFrame, legHalf: Vector3?): Model
			return buildDeckShaft(parent, origin, "SmoothShoeShaft" .. fullKey, st, legHalf)
		end
	end
end

-- 10. OBB-FITTED FISHING PANTS & WADERS (Slot 4: Cargo, Waders, Shorts, Overpants; Male vs Female cuts).
-- Built ONCE at LEG_DEFAULT_HS (1 EditableMesh per pants, cloned & scaled to UpperLeg + LowerLeg in SmoothOutfitVisual -> Full 5-Slot Set = 8/8 EM!).
local LEG_DEFAULT_HS = Vector3.new(0.36, 0.63, 0.43)
SmoothFishingApparel.LegDefaultHalf = LEG_DEFAULT_HS

local function buildPantsLeg(parent: Instance, origin: CFrame, name: string, style: PantsStyle, legHalf: Vector3?): Model
	local model = Instance.new("Model")
	model.Name = name

	local lh = legHalf or LEG_DEFAULT_HS
	local isFemale = style.Gender == "Female"
	local corner = if isFemale then 0.34 else 0.30
	local segs = 28

	local leg = SmoothMeshBuilder.new(name .. "Body", Color3.new(1, 1, 1), Enum.Material.Fabric)
	leg.UVTile = style.TileStuds or 0.68

	if style.Shape == "Overpants" then
		-- 3 smooth horizontal insulated baffles + rounded hip/knee caps (0 stiff boxy edges during Run/Jump!)
		local slices: { { Vector3 } } = {}
		local sharp: { [number]: boolean } = {}
		local baffles = 3
		local rIdx = 1
		table.insert(slices, rrectRing(-1.06 * lh.Y, 0.90 * lh.X, 0.90 * lh.Z, 0.46, segs))
		rIdx += 1
		for b = 0, baffles - 1 do
			local y0 = (-0.94 + (b / baffles) * 1.86) * lh.Y
			local yMid = (-0.94 + ((b + 0.5) / baffles) * 1.86) * lh.Y
			local y1 = (-0.94 + ((b + 1) / baffles) * 1.86) * lh.Y
			table.insert(slices, rrectRing(y0, 1.11 * lh.X, 1.11 * lh.Z, corner, segs))
			if b > 0 then
				sharp[rIdx] = true
			end
			rIdx += 1
			table.insert(slices, rrectRing(yMid, 1.18 * lh.X, 1.18 * lh.Z, 0.42, segs))
			rIdx += 1
			if b == baffles - 1 then
				table.insert(slices, rrectRing(y1, 1.10 * lh.X, 1.10 * lh.Z, corner, segs))
				rIdx += 1
			end
		end
		table.insert(slices, rrectRing(1.06 * lh.Y, 0.88 * lh.X, 0.88 * lh.Z, 0.46, segs))
		leg:LoftRings(slices, true, true, sharp)
	else
		-- Tailored organic leg tube with rounded ball-joint caps at Hip & Knee (0% R15 leg corner poke-through!)
		local topW = if isFemale then 1.13 else 1.14
		local botW = if style.Shape == "Shorts" then (if isFemale then 1.14 else 1.15) else (if isFemale then 1.12 else 1.13)
		leg:LoftRings({
			rrectRing(-1.06 * lh.Y, 0.90 * lh.X, 0.90 * lh.Z, 0.46, segs),
			rrectRing(-0.92 * lh.Y, botW * lh.X, botW * lh.Z, corner, segs),
			rrectRing(-0.30 * lh.Y, (botW + topW) * 0.5 * lh.X, (botW + topW) * 0.5 * lh.Z, corner, segs),
			rrectRing(0.45 * lh.Y, topW * lh.X, topW * lh.Z, corner, segs),
			rrectRing(0.92 * lh.Y, (topW - 0.01) * lh.X, (topW - 0.01) * lh.Z, 0.38, segs),
			rrectRing(1.06 * lh.Y, 0.88 * lh.X, 0.88 * lh.Z, 0.46, segs),
		}, true, true)
	end

	-- Raised 3D stitched side seam piping (merged into leg EditableMesh -> 0 extra EM)
	local seamR = 0.016 * (lh.X + lh.Z)
	for _, side in ipairs({ -1, 1 }) do
		leg:AddTubePath({
			Vector3.new(side * 1.13 * lh.X, -0.90 * lh.Y, 0),
			Vector3.new(side * 1.14 * lh.X, 0, 0),
			Vector3.new(side * 1.13 * lh.X, 0.90 * lh.Y, 0),
		}, seamR, 6)
	end

	local legPart = leg:Build(model, origin)
	if not PatternTexture.Apply(legPart, style.Tile) then
		legPart.Color = style.AccentColor
		legPart.Material = Enum.Material.SmoothPlastic
	end
	table.insert(alive, leg)

	model.Parent = parent
	return model
end

local PANTS_SHAPES: { PantsShape } = { "Cargo", "Waders", "Shorts", "Overpants" }
local PANTS_STYLES: { [string]: PantsStyle } = {}
SmoothFishingApparel.PantsStyles = PANTS_STYLES

for _, shp in ipairs(PANTS_SHAPES) do
	for _, th in ipairs(JACKET_THEME_DEFS) do
		local fullKey = shp .. th.Key
		local st: PantsStyle = {
			Gender = th.Gender,
			Shape = shp,
			TrimColor = th.TrimColor,
			AccentColor = th.AccentColor,
			Tile = th.Tile,
			TileStuds = th.TileStuds * 0.85,
			Detail = th.Detail,
		}
		PANTS_STYLES[fullKey] = st
		;(SmoothFishingApparel :: any)["BuildSmoothPants" .. fullKey] = function(parent: Instance, origin: CFrame, legHalf: Vector3?): Model
			return buildPantsLeg(parent, origin, "SmoothPants" .. fullKey, st, legHalf)
		end
	end
end

-- 11. OBB-FITTED WRIST CHARMS & WATCHES (Slot 6: Watch, Band, Paracord, Beaded; Male vs Female themes).
-- Built in LeftLowerArm OBB frame (origin = LowerArm center, wrist at y = -0.56 * ah.Y, -Z = front/outer wrist, -X = outer left side).
-- Budget: 0 EditableMeshes (100% smooth Cylinder + SpecialMesh.Sphere + PatternTexture.ApplyBadge -> never consumes client EM quota!).
local WRIST_DEFAULT_HS = Vector3.new(0.406, 0.5805, 0.451)
SmoothFishingApparel.WristDefaultHalf = WRIST_DEFAULT_HS

local function buildWristCharm(parent: Instance, origin: CFrame, name: string, style: CharmStyle, armHalf: Vector3?): Model
	local model = Instance.new("Model")
	model.Name = name

	local ah = armHalf or WRIST_DEFAULT_HS
	local isFemale = style.Gender == "Female"
	local shape = style.Shape
	local wristY = -0.56 * ah.Y
	local mainCol = style.AccentColor
	local trimCol = style.TrimColor
	local metalCol = if isFemale then Color3.fromHex("#e0c26e") else Color3.fromHex("#7e868e")
	local brassCol = Color3.fromHex("#c8a856")
	local badgeKind = badgeKindForDetail(style.Detail)

	-- True oval wrist helper (SpecialMesh.Cylinder supports independent X & Z scaling -> hugs oval R15 wrist & jacket sleeve with 0% side overhang!)
	local function makeOvalRing(pName: string, wX: number, hY: number, dZ: number, yPos: number, col: Color3, mat: Enum.Material?): Part
		local p = makeAccentPart(model, origin, pName, Vector3.new(hY, wX, dZ), CFrame.new(0, yPos, 0) * CFrame.Angles(0, 0, math.rad(90)), col, mat or Enum.Material.SmoothPlastic)
		local sm = Instance.new("SpecialMesh")
		sm.MeshType = Enum.MeshType.Cylinder
		sm.Parent = p
		return p
	end

	local rx = ah.X * 1.07
	local rz = ah.Z * 1.07

	if shape == "Watch" then
		-- 1. Angler Sport Watch (Jam Pancing): true-oval smooth strap + brushed circular bezel + white dial + 3 hands + crown + clasp
		local strapH = 0.24 * ah.Y
		makeOvalRing("WatchStrapLoop", rx * 2.04, strapH * 1.08, rz * 2.04, wristY, trimCol)
		makeOvalRing("WatchStrapCore", rx * 2.07, strapH * 0.86, rz * 2.07, wristY, mainCol)

		-- Watch case & bezel hugging front (-Z) wrist face
		local caseR = 0.37 * math.min(ah.X, ah.Z) * 2
		local caseZ = -rz * 1.04 - 0.015
		local dialRot = CFrame.Angles(0, math.rad(90), 0)
		makeAccentPart(model, origin, "WatchBezel", Vector3.new(0.11 * ah.Z, caseR, caseR), CFrame.new(0, wristY, caseZ) * dialRot, if isFemale then brassCol else metalCol, Enum.Material.Metal, Enum.PartType.Cylinder)
		makeAccentPart(model, origin, "WatchDial", Vector3.new(0.12 * ah.Z, caseR * 0.80, caseR * 0.80), CFrame.new(0, wristY, caseZ - 0.008) * dialRot, Color3.fromHex("#f5f7fa"), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
		local handZ = caseZ - 0.068 * ah.Z
		local handCol = if isFemale then Color3.fromHex("#e06880") else Color3.fromHex("#18b8e6")
		makeAccentPart(model, origin, "HourHand", Vector3.new(caseR * 0.26, 0.028 * ah.Y, 0.014), CFrame.new(-caseR * 0.07, wristY + caseR * 0.06, handZ) * CFrame.Angles(0, 0, math.rad(-35)), handCol)
		makeAccentPart(model, origin, "MinHand", Vector3.new(caseR * 0.34, 0.024 * ah.Y, 0.014), CFrame.new(caseR * 0.10, wristY + caseR * 0.09, handZ - 0.003) * CFrame.Angles(0, 0, math.rad(42)), handCol)
		makeAccentPart(model, origin, "SecHand", Vector3.new(caseR * 0.34, 0.015 * ah.Y, 0.012), CFrame.new(-caseR * 0.06, wristY - caseR * 0.10, handZ - 0.006) * CFrame.Angles(0, 0, math.rad(55)), Color3.fromHex("#f27a24"))
		makeAccentPart(model, origin, "DialPin", Vector3.new(0.045, 0.045, 0.03), CFrame.new(0, wristY, handZ - 0.008), handCol, Enum.Material.Metal, nil, true)
		makeAccentPart(model, origin, "WatchCrown", Vector3.new(0.08 * ah.X, 0.11 * ah.Y, 0.11 * ah.Y), CFrame.new(-caseR * 0.52, wristY, caseZ), metalCol, Enum.Material.Metal, Enum.PartType.Cylinder)
		makeAccentPart(model, origin, "WatchClasp", Vector3.new(0.24 * ah.X, strapH * 0.88, 0.07 * ah.Z), CFrame.new(0, wristY, rz * 1.05), metalCol, Enum.Material.Metal, nil, true)
	elseif shape == "Band" then
		-- 2. Tactical Leather / Silicone Wristband (Gelang Band): true-oval cuff + twin trim rings + brass emblem plate + 4 rivets
		local bandH = 0.34 * ah.Y
		makeOvalRing("BandBody", rx * 2.04, bandH, rz * 2.04, wristY, mainCol)
		for _, sy in ipairs({ -1, 1 }) do
			makeOvalRing("BandTrim_" .. sy, rx * 2.08, 0.045 * ah.Y, rz * 2.08, wristY + sy * bandH * 0.36, trimCol)
		end
		local plateZ = -rz * 1.05
		makeAccentPart(model, origin, "EmblemPlate", Vector3.new(0.48 * ah.X, bandH * 0.60, 0.055 * ah.Z), CFrame.new(0, wristY, plateZ), brassCol, Enum.Material.Metal)
		for _, sx in ipairs({ -0.32, -0.20, 0.20, 0.32 }) do
			makeAccentPart(model, origin, "Rivet_" .. tostring(sx), Vector3.new(0.052, 0.052, 0.04), CFrame.new(sx * ah.X, wristY, plateZ - 0.025 * ah.Z), metalCol, Enum.Material.Metal, nil, true)
		end
		local bCarrier = makeAccentPart(model, origin, "BandBadge", Vector3.new(0.22 * ah.X, 0.17 * ah.Y, 0.01), CFrame.new(0, wristY, plateZ - 0.036 * ah.Z), Color3.new(1, 1, 1))
		bCarrier.Transparency = 1
		PatternTexture.ApplyBadge(bCarrier, Enum.NormalId.Front, badgeKind)
	elseif shape == "Paracord" then
		-- 3. Braided Paracord & Compass Bracelet (True-Oval Cobra-Weave): recessed core + 26 full-height braided vertical ribs (0 flat plastic band!) + rimmed gold medallion + bronze buckle
		local cordH = 0.32 * ah.Y
		-- Recessed inner cord core (smaller than ribs so it ONLY closes micro-gaps and never protrudes like a flat rail!)
		makeOvalRing("ParacordCore", rx * 1.94, cordH * 0.74, rz * 1.94, wristY, mainCol:Lerp(trimCol, 0.28))
		-- 26 full-height braided vertical cord ribs along the true oval (rx, rz) -> crisp cobra-weave top to bottom!
		local segs = 26
		local perim = math.pi * (3 * (rx + rz) - math.sqrt((3 * rx + rz) * (rx + 3 * rz)))
		local ribW = (perim / segs) * 1.24
		for i = 0, segs - 1 do
			local t = (i / segs) * math.pi * 2
			local px, pz = math.cos(t) * (rx * 1.03), math.sin(t) * (rz * 1.03)
			local tilt = if i % 2 == 0 then math.rad(8) else math.rad(-8)
			makeAccentPart(
				model,
				origin,
				"CordRib" .. i,
				Vector3.new(0.15 * ah.X, cordH * 1.06, ribW),
				CFrame.new(px, wristY, pz) * CFrame.Angles(0, -t, tilt),
				if i % 2 == 0 then mainCol else mainCol:Lerp(trimCol, 0.15),
				Enum.Material.SmoothPlastic,
				nil,
				true
			)
		end
		-- Raised-rim circular brass compass/anchor medallion on front (-Z) + badge
		local medR = 0.36 * math.min(ah.X, ah.Z) * 2
		local medZ = -rz * 1.07 - 0.035
		local dialRot = CFrame.Angles(0, math.rad(90), 0)
		makeAccentPart(model, origin, "ParacordRim", Vector3.new(0.085 * ah.Z, medR, medR), CFrame.new(0, wristY, medZ) * dialRot, brassCol, Enum.Material.Metal, Enum.PartType.Cylinder)
		makeAccentPart(model, origin, "ParacordFace", Vector3.new(0.092 * ah.Z, medR * 0.84, medR * 0.84), CFrame.new(0, wristY, medZ - 0.004) * dialRot, brassCol:Lerp(Color3.fromHex("#7c6228"), 0.28), Enum.Material.Metal, Enum.PartType.Cylinder)
		local bCarrier = makeAccentPart(model, origin, "ParacordBadge", Vector3.new(medR * 0.72, medR * 0.72, 0.01), CFrame.new(0, wristY, medZ - 0.052 * ah.Z), Color3.new(1, 1, 1))
		bCarrier.Transparency = 1
		PatternTexture.ApplyBadge(bCarrier, Enum.NormalId.Front, badgeKind)
		-- Chunky dark bronze quick-release snap buckle on back (+Z)
		makeAccentPart(model, origin, "ParacordBuckle", Vector3.new(0.36 * ah.X, cordH * 1.04, 0.13 * ah.Z), CFrame.new(0, wristY, rz * 1.06), Color3.fromHex("#4a3b28"), Enum.Material.Metal)
	else
		-- 4. Sea-Charm Beaded Bracelet (True-Oval): thin gold inner cord + 18 touching glossy spheres + dangling gold-rimmed charm medallion
		local pearlCol = Color3.fromHex("#f5efe4")
		local perim = math.pi * (3 * (rx + rz) - math.sqrt((3 * rx + rz) * (rx + 3 * rz)))
		local segs = 18
		local beadD = (perim / segs) * 1.12
		makeOvalRing("BeadThread", rx * 2.02, beadD * 0.30, rz * 2.02, wristY, brassCol, Enum.Material.Metal)
		for i = 0, segs - 1 do
			local t = (i / segs) * math.pi * 2
			local px, pz = math.cos(t) * (rx * 1.05), math.sin(t) * (rz * 1.05)
			local col = if i % 3 == 0 then mainCol elseif i % 3 == 1 then trimCol else pearlCol
			makeAccentPart(model, origin, "Bead" .. i, Vector3.new(beadD, beadD, beadD), CFrame.new(px, wristY, pz), col, Enum.Material.SmoothPlastic, nil, true)
		end
		-- Gold jump-ring + dangling circular gold-rimmed ocean charm on front (-Z)
		local charmZ = -rz * 1.05 - beadD * 0.42
		local charmY = wristY - 0.18 * ah.Y
		local charmR = 0.28 * math.min(ah.X, ah.Z) * 2
		makeAccentPart(model, origin, "CharmBail", Vector3.new(0.055, 0.09, 0.055), CFrame.new(0, wristY - 0.05 * ah.Y, charmZ), brassCol, Enum.Material.Metal, nil, true)
		makeAccentPart(model, origin, "CharmRim", Vector3.new(0.06 * ah.Z, charmR, charmR), CFrame.new(0, charmY, charmZ) * CFrame.Angles(0, math.rad(90), 0), brassCol, Enum.Material.Metal, Enum.PartType.Cylinder)
		makeAccentPart(model, origin, "CharmFace", Vector3.new(0.066 * ah.Z, charmR * 0.84, charmR * 0.84), CFrame.new(0, charmY, charmZ - 0.004) * CFrame.Angles(0, math.rad(90), 0), pearlCol, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
		local bCarrier = makeAccentPart(model, origin, "CharmBadge", Vector3.new(charmR * 0.72, charmR * 0.72, 0.01), CFrame.new(0, charmY, charmZ - 0.042 * ah.Z), Color3.new(1, 1, 1))
		bCarrier.Transparency = 1
		PatternTexture.ApplyBadge(bCarrier, Enum.NormalId.Front, badgeKind)
	end

	model.Parent = parent
	return model
end

local CHARM_SHAPES: { CharmShape } = { "Watch", "Band", "Paracord", "Beaded" }
local CHARM_STYLES: { [string]: CharmStyle } = {}
SmoothFishingApparel.CharmStyles = CHARM_STYLES

for _, shp in ipairs(CHARM_SHAPES) do
	for _, th in ipairs(JACKET_THEME_DEFS) do
		local fullKey = shp .. th.Key
		local st: CharmStyle = {
			Gender = th.Gender,
			Shape = shp,
			TrimColor = th.TrimColor,
			AccentColor = th.AccentColor,
			Detail = th.Detail,
		}
		CHARM_STYLES[fullKey] = st
		;(SmoothFishingApparel :: any)["BuildSmoothCharm" .. fullKey] = function(parent: Instance, origin: CFrame, armHalf: Vector3?): Model
			return buildWristCharm(parent, origin, "SmoothCharm" .. fullKey, st, armHalf)
		end
	end
end

-- Gallery preview
function SmoothFishingApparel.SpawnSmoothGallery(parent: Instance, origin: CFrame): Folder
	local folder = Instance.new("Folder")
	folder.Name = "SmoothFishingApparel_Gallery"
	folder.Parent = parent

	SmoothFishingApparel.BuildSmoothBoonieHat(folder, origin * CFrame.new(-6, 0.5, 0))
	SmoothFishingApparel.BuildSmoothTackleVest(folder, origin * CFrame.new(-3, 0.5, 0))
	SmoothFishingApparel.BuildSmoothPufferJacket(folder, origin * CFrame.new(0, 0.5, 0))
	SmoothFishingApparel.BuildSmoothGlove(folder, origin * CFrame.new(3, 0.5, 0))
	SmoothFishingApparel.BuildSmoothAnglerBoot(folder, origin * CFrame.new(6, 0.5, 0))

	return folder
end

return SmoothFishingApparel
