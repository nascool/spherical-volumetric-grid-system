--!strict
-- FitAudit: the 3 checks that used to be manual (OUTFIT-PRINCIPLES §5). Pure math core (Lune-testable) + thin Studio wrapper.
--   1. SphereViews  - camera positions evenly spread on a sphere around the limb (Fibonacci sphere), replaces the 4 fixed sides.
--   2. Adaptive     - quadtree over one face of the limb box: coarse grid, subdivided only where covered/exposed flips (edges, heel, ankle).
--   3. Wrapper      - Audit() samples the limb box surface, counts exposed (= skin poking out of the item), Sweep() repeats per pose.
local FitAudit = {}

export type Pt = { number }

-- n camera positions on a sphere of `radius` (golden-angle spiral: even coverage, no pole clumping).
function FitAudit.SphereViews(n: number, radius: number): { Pt }
	local out: { Pt } = {}
	local golden = math.pi * (3 - math.sqrt(5))
	for i = 0, n - 1 do
		local y = 1 - 2 * (i + 0.5) / n
		local r = math.sqrt(1 - y * y)
		local t = golden * i
		table.insert(out, { math.cos(t) * r * radius, y * radius, math.sin(t) * r * radius })
	end
	return out
end

export type Result = { Samples: number, Exposed: number, ExposedPts: { Pt } }

-- Adaptive sampling of rectangle [u0,u1]x[v0,v1]. exposed(u,v) -> true when skin is NOT covered.
-- A cell is split when its 4 corners + centre disagree; it stops at `minStep`. All-equal cells keep ONE verdict (cheap),
-- baseDepth forces a minimum split so a small hole can't hide inside a coarse all-covered cell.
function FitAudit.Adaptive(exposed: (number, number) -> boolean, u0: number, u1: number, v0: number, v1: number, minStep: number, baseDepth: number, res: Result?, depth: number?)
	local r: Result = res or { Samples = 0, Exposed = 0, ExposedPts = {} }
	local d = depth or 0
	local um, vm = (u0 + u1) / 2, (v0 + v1) / 2
	local pts = { { u0, v0 }, { u1, v0 }, { u0, v1 }, { u1, v1 }, { um, vm } }
	local flags: { boolean } = {}
	local anyE, anyC = false, false
	for i, p in ipairs(pts) do
		local e = exposed(p[1], p[2])
		flags[i] = e
		r.Samples += 1
		if e then
			anyE = true
		else
			anyC = true
		end
	end
	local small = (u1 - u0) <= minStep and (v1 - v0) <= minStep
	if small or (d >= baseDepth and not (anyE and anyC)) then
		if anyE then
			r.Exposed += 1
			if #r.ExposedPts < 200 then
				table.insert(r.ExposedPts, { um, vm })
			end
		end
		return r
	end
	FitAudit.Adaptive(exposed, u0, um, v0, vm, minStep, baseDepth, r, d + 1)
	FitAudit.Adaptive(exposed, um, u1, v0, vm, minStep, baseDepth, r, d + 1)
	FitAudit.Adaptive(exposed, u0, um, vm, v1, minStep, baseDepth, r, d + 1)
	FitAudit.Adaptive(exposed, um, u1, vm, v1, minStep, baseDepth, r, d + 1)
	return r
end

-- The 6 faces of a box (half-extents hx,hy,hz): name + map (u,v in -1..1) -> local point on that face.
function FitAudit.BoxFaces(hx: number, hy: number, hz: number): { { Name: string, At: (number, number) -> Pt } }
	return {
		{ Name = "+X", At = function(u, v) return { hx, u * hy, v * hz } end },
		{ Name = "-X", At = function(u, v) return { -hx, u * hy, v * hz } end },
		{ Name = "+Y", At = function(u, v) return { u * hx, hy, v * hz } end },
		{ Name = "-Y", At = function(u, v) return { u * hx, -hy, v * hz } end },
		{ Name = "+Z", At = function(u, v) return { u * hx, v * hy, hz } end },
		{ Name = "-Z", At = function(u, v) return { u * hx, v * hy, -hz } end },
	}
end

-- Audit a limb box: exposedAt(localPoint) -> bool. Returns total exposed cells and per-face counts.
function FitAudit.AuditBox(hx: number, hy: number, hz: number, exposedAt: (Pt) -> boolean, minStep: number?): (number, { [string]: Result })
	local total = 0
	local perFace: { [string]: Result } = {}
	for _, f in ipairs(FitAudit.BoxFaces(hx, hy, hz)) do
		local r = FitAudit.Adaptive(function(u, v)
			return exposedAt(f.At(u, v))
		end, -1, 1, -1, 1, minStep or 0.03, 3)
		perFace[f.Name] = r
		total += r.Exposed
	end
	return total, perFace
end

-- ---------------------------------------------------------------- Studio wrapper (client/Studio only; not covered by Lune)
-- ponytail: coverage = raycast from just outside the limb surface back at it, against item parts only. Verify on the real
-- MeshPart bodies in Studio (EditableMesh collision fidelity); upgrade to per-triangle test if it under-reports.
-- yMax: limb-local Y above which skin is allowed to show (a boot ends mid-calf; the foot of a boot is hidden so don't audit it).
function FitAudit.Run(character: Model, limbName: string, itemFolder: Instance, inset: number?, minStep: number?, yMax: number?): (number, { [string]: Result })
	local limb = character:FindFirstChild(limbName) :: BasePart
	local hs = limb.Size / 2
	local k = inset or 0.97 -- real R15 limbs are rounded: sample slightly inside the OBB so corners don't read as skin
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { itemFolder }
	local forced: { BasePart } = {}
	for _, d in itemFolder:GetDescendants() do
		if d:IsA("BasePart") and not d.CanQuery then
			d.CanQuery = true
			table.insert(forced, d)
		end
	end
	local function exposedAt(p: Pt): boolean
		if yMax and p[2] > yMax then
			return false
		end
		local local3 = Vector3.new(p[1] * k, p[2] * k, p[3] * k)
		local world = limb.CFrame * local3
		local out = limb.CFrame:VectorToWorldSpace(local3.Unit) * 0.4
		return workspace:Raycast(world + out, -out, params) == nil
	end
	local total, per = FitAudit.AuditBox(hs.X, hs.Y, hs.Z, exposedAt, minStep)
	for _, d in forced do
		d.CanQuery = false
	end
	return total, per
end

-- Repeat Run for each pose: poses[name] = { [motorName] = CFrame } applied to Motor6D.Transform (stop the Animate script first, see GripSim).
function FitAudit.Sweep(character: Model, limbName: string, itemFolder: Instance, poses: { [string]: { [string]: CFrame } }): { [string]: number }
	local out: { [string]: number } = {}
	for name, motors in poses do
		for mName, cf in motors do
			for _, m in character:GetDescendants() do
				if m:IsA("Motor6D") and m.Name == mName then
					m.Transform = cf
				end
			end
		end
		task.wait() -- let physics/welds settle one frame
		out[name] = (FitAudit.Run(character, limbName, itemFolder))
	end
	return out
end

-- Move the camera to orbit view i of n around the limb.
function FitAudit.Orbit(camera: Camera, limb: BasePart, i: number, n: number, radius: number)
	local p = FitAudit.SphereViews(n, radius)[i]
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.lookAt(limb.Position + Vector3.new(p[1], p[2], p[3]), limb.Position)
end

return FitAudit
