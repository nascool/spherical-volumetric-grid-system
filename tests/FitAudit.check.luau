--!nocheck
-- Run: lune run tests/FitAudit.check.luau   (standalone, pure math of shared/Modeling/FitAudit)
local FitAudit = require("../shared/Modeling/FitAudit")

-- 1. sphere views: all on the sphere, spread over both hemispheres
local v = FitAudit.SphereViews(24, 5)
local up, down = 0, 0
for _, p in ipairs(v) do
	local r = math.sqrt(p[1] ^ 2 + p[2] ^ 2 + p[3] ^ 2)
	assert(math.abs(r - 5) < 1e-6, "view not on sphere")
	if p[2] > 0 then up += 1 else down += 1 end
end
assert(up == 12 and down == 12, "uneven hemispheres")

-- 2. limb box 0.36 x 0.41 x 0.62; item = a box 4% bigger -> 0 exposed
local hx, hy, hz = 0.36, 0.41, 0.62
local function coveredBy(k: number, cutZ: number?)
	return function(p: { number }): boolean
		local inside = math.abs(p[1]) <= hx * k and math.abs(p[2]) <= hy * k and math.abs(p[3]) <= hz * k
		if cutZ and p[3] > cutZ then
			inside = false -- item stops short at the heel
		end
		return not inside
	end
end
local ok = FitAudit.AuditBox(hx, hy, hz, coveredBy(1.04))
assert(ok == 0, "fitted item reported exposed: " .. ok)

-- 3. item too small (0.9x) -> every face pokes out
local small = FitAudit.AuditBox(hx, hy, hz, coveredBy(0.9))
assert(small > 0, "undersized item not detected")

-- 4. item missing the heel (z > 0.5): only that region exposed, found by the adaptive grid
local bad, per = FitAudit.AuditBox(hx, hy, hz, coveredBy(1.04, 0.5))
assert(bad > 0 and per["+Z"].Exposed > 0, "heel gap not detected")

-- 5. adaptive cost follows the boundary, not the area: clean face << uniform grid, gap face still cheaper than uniform
local _, perOk = FitAudit.AuditBox(hx, hy, hz, coveredBy(1.04))
local uniform = (2 / 0.03) ^ 2
local r = per["+X"]
assert(perOk["+X"].Samples < uniform / 8, "clean face not cheap: " .. perOk["+X"].Samples)
assert(r.Samples < uniform * 0.8, "gap face not cheaper than uniform: " .. r.Samples)

print("FitAudit OK  fitted=" .. ok .. " small=" .. small .. " heelGap=" .. bad .. " samples clean/gap(+X)=" .. perOk["+X"].Samples .. "/" .. r.Samples .. " uniform=" .. math.floor(uniform))
