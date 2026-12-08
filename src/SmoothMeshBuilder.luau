--!strict
-- SmoothMeshBuilder: procedural EditableMesh with split vertex normals (horizontal creases via sharpIndices, vertical via sharpSegments).
-- Source: owner's Gemini+DeepSeek package, 2026-12-07.

local AssetService = game:GetService("AssetService")

local SmoothMeshBuilder = {}
SmoothMeshBuilder.__index = SmoothMeshBuilder

type TriRecord = {
	V: { number },
	UV: { Vector2 },
	Slots: { number },
}

function SmoothMeshBuilder.new(name: string, color: Color3, material: Enum.Material)
	local self = setmetatable({}, SmoothMeshBuilder)
	self.Name = name
	self.Color = color
	self.Material = material
	self.Editable = (AssetService :: any):CreateEditableMesh()
	self.Positions = {} :: { [number]: Vector3 }
	self.Triangles = {} :: { TriRecord }
	self.NormalAccum = {} :: { [number]: Vector3 }
	self.NextSlot = 0
	return self
end

function SmoothMeshBuilder:AllocNormalSlot(): number
	self.NextSlot += 1
	self.NormalAccum[self.NextSlot] = Vector3.zero
	return self.NextSlot
end

function SmoothMeshBuilder:AddVertex(pos: Vector3): number
	local vid: number = self.Editable:AddVertex(pos)
	self.Positions[vid] = pos
	return vid
end

function SmoothMeshBuilder:AddTri(
	v1: number,
	v2: number,
	v3: number,
	uv1: Vector2,
	uv2: Vector2,
	uv3: Vector2,
	s1: number,
	s2: number,
	s3: number
)
	local p1, p2, p3 = self.Positions[v1], self.Positions[v2], self.Positions[v3]
	if not p1 or not p2 or not p3 then
		return
	end

	local n = (p2 - p1):Cross(p3 - p1)
	if n.Magnitude < 1e-6 then
		return
	end

	table.insert(self.Triangles, {
		V = { v1, v2, v3 },
		UV = { uv1, uv2, uv3 },
		Slots = { s1, s2, s3 },
	})

	self.NormalAccum[s1] += n
	self.NormalAccum[s2] += n
	self.NormalAccum[s3] += n
end

-- sharpIndices  = { [ringIdx] = true } -> horizontal crease (puffer seams, collar folds)
-- sharpSegments = { [segIdx]  = true } -> vertical crease (box corners, sole ribs)
function SmoothMeshBuilder:LoftRings(
	slices: { { Vector3 } },
	capBottom: boolean?,
	capTop: boolean?,
	sharpIndices: { [number]: boolean }?,
	sharpSegments: { [number]: boolean }?
)
	local ringCount = #slices
	if ringCount < 2 then
		return
	end
	local segCount = #slices[1]
	if segCount < 3 then
		return
	end

	local sr = sharpIndices or {}
	local ss = sharpSegments or {}

	-- Each grid point holds 1 geometric VertexId (watertight) and 4 normal slots: { vid, upL, upR, downL, downR }
	local grid: { [number]: { [number]: { number } } } = {}

	for rIdx, ring in ipairs(slices) do
		grid[rIdx] = {}
		local isRingSharp = (sr[rIdx] == true) and rIdx > 1 and rIdx < ringCount

		for sIdx, pos in ipairs(ring) do
			local vid = self:AddVertex(pos)
			local isSegSharp = ss[sIdx] == true

			local downL = self:AllocNormalSlot()
			local downR = if isSegSharp then self:AllocNormalSlot() else downL
			local upL = if isRingSharp then self:AllocNormalSlot() else downL
			local upR = if isRingSharp
				then (if isSegSharp then self:AllocNormalSlot() else upL)
				else downR

			grid[rIdx][sIdx] = { vid, upL, upR, downL, downR }
		end
	end

	-- Band r..r+1, segment s..s+1 (outward winding for rings clockwise seen from +Y)
	for rIdx = 1, ringCount - 1 do
		local v0 = (rIdx - 1) / (ringCount - 1)
		local v1 = rIdx / (ringCount - 1)

		for sIdx = 1, segCount do
			local nS = (sIdx % segCount) + 1
			local u0 = (sIdx - 1) / segCount
			local u1 = sIdx / segCount

			local cellA = grid[rIdx][sIdx]
			local cellB = grid[rIdx][nS]
			local cellC = grid[rIdx + 1][nS]
			local cellD = grid[rIdx + 1][sIdx]

			local uvA = Vector2.new(u0, v0)
			local uvB = Vector2.new(u1, v0)
			local uvC = Vector2.new(u1, v1)
			local uvD = Vector2.new(u0, v1)

			self:AddTri(cellA[1], cellC[1], cellB[1], uvA, uvC, uvB, cellA[3], cellC[4], cellB[2])
			self:AddTri(cellA[1], cellD[1], cellC[1], uvA, uvD, uvC, cellA[3], cellD[5], cellC[4])
		end
	end

	if capBottom then
		local center = Vector3.zero
		for _, p in ipairs(slices[1]) do
			center += p
		end
		center /= segCount
		local cVid = self:AddVertex(center)
		local capSlot = self:AllocNormalSlot()

		for sIdx = 1, segCount do
			local nS = (sIdx % segCount) + 1
			self:AddTri(
				cVid,
				grid[1][sIdx][1],
				grid[1][nS][1],
				Vector2.new(0.5, 0.5),
				Vector2.new((sIdx - 1) / segCount, 0),
				Vector2.new(sIdx / segCount, 0),
				capSlot,
				capSlot,
				capSlot
			)
		end
	end

	if capTop then
		local topSlice = slices[ringCount]
		local center = Vector3.zero
		for _, p in ipairs(topSlice) do
			center += p
		end
		center /= segCount
		local cVid = self:AddVertex(center)
		local capSlot = self:AllocNormalSlot()

		for sIdx = 1, segCount do
			local nS = (sIdx % segCount) + 1
			self:AddTri(
				cVid,
				grid[ringCount][nS][1],
				grid[ringCount][sIdx][1],
				Vector2.new(0.5, 0.5),
				Vector2.new(sIdx / segCount, 1),
				Vector2.new((sIdx - 1) / segCount, 1),
				capSlot,
				capSlot,
				capSlot
			)
		end
	end
end

-- Chamfered box with 8 sharp vertical and horizontal edges
function SmoothMeshBuilder:AddSharpBevelBox(center: Vector3, size: Vector3, bevel: number)
	local b = math.min(bevel, math.min(size.X, math.min(size.Y, size.Z)) * 0.25)
	local hx = math.max(0.004, size.X * 0.5 - b)
	local hy = math.max(0.004, size.Y * 0.5 - b)
	local hz = math.max(0.004, size.Z * 0.5 - b)

	local function rectRing(yOff: number, inset: number): { Vector3 }
		local x = hx + b - inset
		local z = hz + b - inset
		local c = math.max(0.002, (b - inset) * 0.85)
		return {
			center + Vector3.new(-x + c, yOff, -z),
			center + Vector3.new(x - c, yOff, -z),
			center + Vector3.new(x, yOff, -z + c),
			center + Vector3.new(x, yOff, z - c),
			center + Vector3.new(x - c, yOff, z),
			center + Vector3.new(-x + c, yOff, z),
			center + Vector3.new(-x, yOff, z - c),
			center + Vector3.new(-x, yOff, -z + c),
		}
	end

	local slices = {
		rectRing(-hy - b, b),
		rectRing(-hy, 0),
		rectRing(hy, 0),
		rectRing(hy + b, bevel),
	}

	local sharpSegs = {
		[1] = true,
		[2] = true,
		[3] = true,
		[4] = true,
		[5] = true,
		[6] = true,
		[7] = true,
		[8] = true,
	}
	self:LoftRings(slices, true, true, { [2] = true, [3] = true }, sharpSegs)
end

-- Smooth tube along a 3D path, near-duplicate points removed
function SmoothMeshBuilder:AddTubePath(points: { Vector3 }, radius: number, radialSegs: number?)
	local segs = radialSegs or 12

	local clean: { Vector3 } = {}
	for _, pt in ipairs(points) do
		if #clean == 0 or (pt - clean[#clean]).Magnitude > 1e-4 then
			table.insert(clean, pt)
		end
	end
	if #clean < 2 then
		return
	end

	local slices: { { Vector3 } } = {}
	for i, pt in ipairs(clean) do
		local tangent: Vector3
		if i == 1 then
			tangent = (clean[2] - pt).Unit
		elseif i == #clean then
			tangent = (pt - clean[i - 1]).Unit
		else
			local span = clean[i + 1] - clean[i - 1]
			tangent = if span.Magnitude > 1e-5 then span.Unit else (clean[i + 1] - pt).Unit
		end

		local upRef = if math.abs(tangent.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis
		local right = tangent:Cross(upRef).Unit
		local up = right:Cross(tangent).Unit

		local ring: { Vector3 } = {}
		for s = 0, segs - 1 do
			local a = (s / segs) * math.pi * 2
			table.insert(ring, pt + (right * math.cos(a) + up * math.sin(a)) * radius)
		end
		table.insert(slices, ring)
	end

	self:LoftRings(slices, true, true)
end

function SmoothMeshBuilder:Build(parent: Instance, origin: CFrame): MeshPart
	local normalIds: { [number]: number } = {}
	for slotId, sum in pairs(self.NormalAccum) do
		local unitN = if sum.Magnitude > 1e-6 then sum.Unit else Vector3.yAxis
		normalIds[slotId] = self.Editable:AddNormal(unitN)
	end

	local uvCache: { [string]: number } = {}
	local function getUVId(uv: Vector2): number
		local key = `{math.floor(uv.X * 10000)},{math.floor(uv.Y * 10000)}`
		local existing = uvCache[key]
		if existing then
			return existing
		end
		local id: number = self.Editable:AddUV(uv)
		uvCache[key] = id
		return id
	end

	-- Optional uniform pattern mapping (self.UVTile = studs per texture tile): every triangle is projected along its dominant normal axis,
	-- so a tiled texture keeps the same scale on flat faces, tubes and caps (loft UVs follow ring/segment index and would stretch it).
	local tile: number? = self.UVTile
	local function projectedUVs(tri: TriRecord): { Vector2 }
		local p1, p2, p3 = self.Positions[tri.V[1]], self.Positions[tri.V[2]], self.Positions[tri.V[3]]
		local n = (p2 - p1):Cross(p3 - p1)
		local ax, ay, az = math.abs(n.X), math.abs(n.Y), math.abs(n.Z)
		local function uv(p: Vector3): Vector2
			if ax >= ay and ax >= az then
				return Vector2.new(p.Z, -p.Y) / (tile :: number)
			elseif ay >= az then
				return Vector2.new(p.X, p.Z) / (tile :: number)
			end
			return Vector2.new(p.X, -p.Y) / (tile :: number)
		end
		return { uv(p1), uv(p2), uv(p3) }
	end

	for _, tri in ipairs(self.Triangles) do
		if tile then
			tri.UV = projectedUVs(tri)
		end
		local faceId: number = self.Editable:AddTriangle(tri.V[1], tri.V[2], tri.V[3])
		self.Editable:SetFaceNormals(faceId, {
			normalIds[tri.Slots[1]],
			normalIds[tri.Slots[2]],
			normalIds[tri.Slots[3]],
		})
		self.Editable:SetFaceUVs(faceId, {
			getUVId(tri.UV[1]),
			getUVId(tri.UV[2]),
			getUVId(tri.UV[3]),
		})
	end

	local meshPart: MeshPart = AssetService:CreateMeshPartAsync(Content.fromObject(self.Editable))
	meshPart.Name = self.Name
	meshPart.Color = self.Color
	meshPart.Material = self.Material
	meshPart.Anchored = true
	meshPart.CanCollide = false
	meshPart.CFrame = origin
	meshPart.Parent = parent
	return meshPart
end

return SmoothMeshBuilder
