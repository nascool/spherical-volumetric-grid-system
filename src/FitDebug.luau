--!strict
-- Fit debug for outfit items on an R15 hand/limb: translucent items + red outline of the real limb block + a 0.1-stud grid on the
-- limb's centre planes (yellow every 0.5, blue every 0.1; green = top/wrist edge, magenta = bottom edge). Client-side, Studio only.
-- Usage (client): local FitDebug = require(...FitDebug); print(FitDebug.Show(character, "RightHand", "SmoothGlove")); FitDebug.Clear(character)
local FitDebug = {}

local TAG = "FitDebugAdornment"

function FitDebug.Clear(character: Model)
	for _, d in character:GetDescendants() do
		if d:GetAttribute(TAG) then
			d:Destroy()
		elseif d:IsA("BasePart") and d:GetAttribute("FitDebugT") ~= nil then
			d.Transparency = d:GetAttribute("FitDebugT") :: number
			d:SetAttribute("FitDebugT", nil)
		end
	end
end

-- namePrefix: item part names to make translucent (those welded to `limbName`). Returns the limb half-size in studs.
function FitDebug.Show(character: Model, limbName: string, namePrefix: string, gridStep: number?, sliceY: number?): string
	FitDebug.Clear(character)
	local limb = character:FindFirstChild(limbName) :: BasePart
	local count = 0
	for _, d in character:GetDescendants() do
		local weld = d:IsA("BasePart") and d.Name:find(namePrefix) and d:FindFirstChildOfClass("WeldConstraint")
		-- cuffs are welded to the forearm (CuffLimb), so accept the limb's own lower arm too
		local side = (string.gsub(limbName, "Hand$", ""))
		if weld and (weld.Part0 == limb or weld.Part0.Name == side .. "LowerArm") then
			d:SetAttribute("FitDebugT", d.Transparency)
			d.Transparency = 0.55
			count += 1
		end
	end

	local outline = Instance.new("SelectionBox")
	outline.Adornee = limb
	outline.LineThickness = 0.01
	outline.Color3 = Color3.new(1, 0.2, 0.2)
	outline:SetAttribute(TAG, true)
	outline.Parent = limb

	local function bar(cf: CFrame, size: Vector3, color: Color3)
		local a = Instance.new("BoxHandleAdornment")
		a.Adornee = limb
		a.CFrame = cf
		a.Size = size
		a.Color3 = color
		a.Transparency = 0.2
		a.AlwaysOnTop = true
		a:SetAttribute(TAG, true)
		a.Parent = limb
	end
	local t = 0.012
	local step = gridStep or 0.1 -- 0.02 = 5x finer; every 5th line is yellow
	local n = math.floor(0.9 / step + 0.5)
	for i = -n, n do
		local v = i * step
		local color = if i % 5 == 0 then Color3.new(1, 1, 0) else Color3.fromRGB(110, 190, 255)
		bar(CFrame.new(0, v, 0), Vector3.new(t, t, 1.8), color) -- side plane: lines along Z at each y
		bar(CFrame.new(0, 0, v), Vector3.new(t, 1.8, t), color) -- side plane: lines along Y at each z
		bar(CFrame.new(0, v, 0), Vector3.new(1.8, t, t), color) -- front plane (z=0): lines along X at each y
		bar(CFrame.new(v, 0, 0), Vector3.new(t, 1.8, t), color) -- front plane: lines along Y at each x
		if sliceY then -- horizontal slice (XZ plane) at limb-local y=sliceY, for looking down the finger/rod axis
			bar(CFrame.new(0, sliceY, v), Vector3.new(1.8, t, t), color)
			bar(CFrame.new(v, sliceY, 0), Vector3.new(t, t, 1.8), color)
		end
	end
	bar(CFrame.new(0, limb.Size.Y / 2, 0), Vector3.new(1.8, 0.02, 0.02), Color3.new(0, 1, 0))
	bar(CFrame.new(0, -limb.Size.Y / 2, 0), Vector3.new(1.8, 0.02, 0.02), Color3.new(1, 0, 1))

	local s = limb.Size
	return string.format("%s parts=%d | limb half-size (%.3f, %.3f, %.3f). Compare the translucent item against the red box + grid.", limbName, count, s.X / 2, s.Y / 2, s.Z / 2)
end

return FitDebug
