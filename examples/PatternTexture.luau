--!strict
-- Turns an embedded tile module ({ Size, Rgb = base64 RGB }) into a runtime EditableImage (no upload needed) and a SurfaceAppearance.
-- One EditableImage per pattern is shared by every item that uses it (EditableImage budget); keep the module loaded so it stays alive.

local AssetService = game:GetService("AssetService")

local PatternTexture = {}

local images: { [any]: any } = {}

local ALPHABET = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local lookup: { [number]: number } = {}
for i = 1, #ALPHABET do
	lookup[string.byte(ALPHABET, i)] = i - 1
end

-- base64 -> buffer of RGBA (alpha 255)
local function decodeRgbToRgba(b64: string, size: number): buffer
	local out = buffer.create(size * size * 4)
	local o, acc, bits, px, ch = 0, 0, 0, 0, 0
	local rgb = { 0, 0, 0 }
	for i = 1, #b64 do
		local v = lookup[string.byte(b64, i)]
		if v then
			acc = acc * 64 + v
			bits += 6
			if bits >= 8 then
				bits -= 8
				local byte = math.floor(acc / 2 ^ bits) % 256
				acc = acc % 2 ^ bits
				ch += 1
				rgb[ch] = byte
				if ch == 3 then
					-- cloth look: flatten satin highlights, add weave + fibre grain (else it reads as plastic)
					local L = 0.299 * rgb[1] + 0.587 * rgb[2] + 0.114 * rgb[3]
					local k = (150 + (L - 150) * 0.5) / math.max(L, 1)
					local x, y = px % size, px // size
					local weave = ((x % 2) == (y % 2)) and 1.07 or 0.93
					local mul = k * weave * (0.88 + ((x * 73856093 + y * 19349663) % 1000) / 1000 * 0.24)
					buffer.writeu8(out, o, math.min(255, rgb[1] * mul))
					buffer.writeu8(out, o + 1, math.min(255, rgb[2] * mul))
					buffer.writeu8(out, o + 2, math.min(255, rgb[3] * mul))
					buffer.writeu8(out, o + 3, 255)
					o += 4
					ch = 0
					px += 1
				end
			end
		end
	end
	return out
end

export type TileSpec = { Size: number, Rgb: string?, Kind: string? }

-- Deterministic seamless hash in [0, 1) for procedural fabric/leather tiles
local function hash01(x: number, y: number, seed: number): number
	local h = (x * 73856093 + y * 19349663 + seed * 83492791) % 10007
	return math.abs(h) / 10007
end

-- Procedural seamless cloth/leather tile -> RGBA buffer (0 base64 bloat, 1 shared EditableImage per variant)
local function buildProceduralRgba(kind: string, size: number): buffer
	local out = buffer.create(size * size * 4)
	local o = 0
	for y = 0, size - 1 do
		for x = 0, size - 1 do
			local r, g, b = 200, 200, 200
			if kind == "BlueCamo" then
				-- Clustered digital pixel camo (4px & 8px blocks, seamless wrap) + subtle weave
				local bx, by = (x // 4) % (size // 4), (y // 4) % (size // 4)
				local cx, cy = (x // 8) % (size // 8), (y // 8) % (size // 8)
				local v = hash01(bx, by, 11) * 0.45 + hash01(cx, cy, 29) * 0.55
				if v < 0.24 then
					r, g, b = 31, 62, 88 -- deep navy
				elseif v < 0.54 then
					r, g, b = 47, 91, 124 -- ocean blue
				elseif v < 0.78 then
					r, g, b = 74, 120, 153 -- steel blue
				else
					r, g, b = 45, 54, 63 -- charcoal slate
				end
				local weave = if (x % 2) == (y % 2) then 1.05 else 0.95
				local grain = 0.94 + hash01(x, y, 3) * 0.12
				r, g, b = r * weave * grain, g * weave * grain, b * weave * grain
			elseif kind == "TanKnit" then
				-- Diagonal diamond knit/mesh in cream-khaki
				local d1 = (x + y) % 4
				local d2 = (x - y + size) % 4
				if d1 == 0 or d2 == 0 then
					r, g, b = 154, 135, 100 -- knit recess
				elseif d1 == 2 and d2 == 2 then
					r, g, b = 220, 208, 178 -- raised yarn highlight
				else
					r, g, b = 203, 184, 148 -- tan khaki base
				end
				local grain = 0.93 + hash01(x, y, 7) * 0.14
				r, g, b = r * grain, g * grain, b * grain
			elseif kind == "BrownLeather" then
				-- Warm rugged brown leather with organic pebble grain
				local px, py = (x // 2) % (size // 2), (y // 2) % (size // 2)
				local pebble = hash01(px, py, 17)
				local fine = hash01(x, y, 23)
				local m = 0.86 + pebble * 0.18 + fine * 0.10
				r, g, b = 115 * m, 70 * m, 38 * m
				-- Subtle darker seam crease every 32px
				if y % 32 == 0 then
					r, g, b = r * 0.72, g * 0.72, b * 0.72
				elseif y % 32 == 2 and (x % 6) < 3 then
					r, g, b = math.min(255, r * 1.25), math.min(255, g * 1.22), math.min(255, b * 1.15)
				end
			elseif kind == "PinkPolka" then
				-- Soft matte pastel pink cotton with staggered cream polka-dots
				r, g, b = 231, 185, 190
				local row = (y // 16) % 4
				local sx = (x + (if row % 2 == 1 then 8 else 0)) % 16 - 8
				local sy = (y % 16) - 8
				local d2 = sx * sx + sy * sy
				if d2 <= 10 then
					r, g, b = 246, 236, 236 -- soft cream dot
				elseif d2 <= 14 then
					r, g, b = 238, 210, 212 -- anti-aliased edge
				end
				local weave = if (x % 2) == (y % 2) then 1.02 else 0.98
				local grain = 0.96 + hash01(x, y, 31) * 0.08
				r, g, b = r * weave * grain, g * weave * grain, b * weave * grain
			elseif kind == "CoralMermaid" then
				-- Coral/peach fine knit mesh with soft cream lace border feel
				local d1 = (x + y) % 4
				local d2 = (x - y + size) % 4
				if d1 == 0 or d2 == 0 then
					r, g, b = 198, 106, 88 -- deep coral knit pore
				elseif d1 == 2 and d2 == 2 then
					r, g, b = 242, 166, 146 -- highlight peach thread
				else
					r, g, b = 232, 140, 120 -- coral base
				end
				local grain = 0.95 + hash01(x, y, 37) * 0.10
				r, g, b = r * grain, g * grain, b * grain
			elseif kind == "LavenderQuilt" then
				-- Soft pastel lavender leather with PUFFY embossed diamond quilting & thickened stitch seams
				local px, py = (x // 2) % (size // 2), (y // 2) % (size // 2)
				local grain = 0.96 + hash01(px, py, 41) * 0.05 + hash01(x, y, 43) * 0.04
				-- Distance from nearest diamond seam (period 16): creates 3D puffy pillow bulge
				local u = ((x + y) % 16) / 16
				local v = ((x - y + size) % 16) / 16
				local du = math.min(u, 1 - u) * 2 -- 0 at seam, 1 at diamond center
				local dv = math.min(v, 1 - v) * 2
				local d = math.min(du, dv)
				-- Embossed pillow highlight (top-left brighter, seam recessed & thickened)
				local puff = 0.78 + math.sqrt(d) * 0.30 + (0.5 - u) * 0.06
				r, g, b = 196 * puff * grain, 174 * puff * grain, 206 * puff * grain
				-- Thickened stitch bead right next to the recessed valley
				local s1, s2 = (x + y) % 16, (x - y + size) % 16
				if s1 == 0 or s2 == 0 then
					r, g, b = r * 0.68, g * 0.66, b * 0.72 -- deep quilt valley
				elseif (s1 == 1 or s1 == 15 or s2 == 1 or s2 == 15) and ((x + y) % 4 < 2) then
					r, g, b = math.min(255, r * 1.18), math.min(255, g * 1.18), math.min(255, b * 1.20) -- raised stitch thread
				end
			end
			buffer.writeu8(out, o, math.clamp(math.floor(r), 0, 255))
			buffer.writeu8(out, o + 1, math.clamp(math.floor(g), 0, 255))
			buffer.writeu8(out, o + 2, math.clamp(math.floor(b), 0, 255))
			buffer.writeu8(out, o + 3, 255)
			o += 4
		end
	end
	return out
end

function PatternTexture.GetImage(tile: TileSpec): any?
	if images[tile] then
		return images[tile]
	end
	local ok, img = pcall(function()
		return (AssetService :: any):CreateEditableImage({ Size = Vector2.new(tile.Size, tile.Size) })
	end)
	if not ok or not img then
		warn("[PatternTexture] CreateEditableImage failed (budget?)")
		return nil
	end
	local pixels = if tile.Kind then buildProceduralRgba(tile.Kind, tile.Size) else decodeRgbToRgba(tile.Rgb :: string, tile.Size)
	img:WritePixelsBuffer(Vector2.zero, Vector2.new(tile.Size, tile.Size), pixels)
	images[tile] = img
	return img
end

-- Puts the tile on a MeshPart as its texture (white tint so the colours stay true).
function PatternTexture.Apply(part: MeshPart, tile: TileSpec): boolean
	local img = PatternTexture.GetImage(tile)
	if not img then
		return false
	end
	-- SurfaceAppearance.ColorMapContent is plugin-only (verified: "lacking capability Plugin"); MeshPart.TextureContent accepts an EditableImage from scripts.
	part.Color = Color3.new(1, 1, 1)
	part.Material = Enum.Material.Fabric -- matte cloth sheen instead of SmoothPlastic highlights
	part.Reflectance = 0
	;(part :: any).TextureContent = (Content :: any).fromObject(img)
	return true
end

-- Crisp 16x16 embroidered pixel-art sprites (transparent background, stitched outline, 0 EditableMesh cost)
local BADGE_ART: { [string]: { Palette: { [string]: { number } }, Rows: { string } } } = {
	Octopus = {
		Palette = {
			["."] = { 0, 0, 0, 0 },
			K = { 78, 52, 44, 255 }, -- dark stitch outline
			W = { 248, 240, 236, 255 }, -- cream embroidered backing
			H = { 132, 182, 166, 255 }, -- mint hat
			D = { 92, 140, 126, 255 }, -- mint hat shade
			P = { 236, 170, 152, 255 }, -- peach octopus
			S = { 210, 134, 118, 255 }, -- peach shade
			E = { 48, 34, 30, 255 }, -- cute eyes
			B = { 244, 136, 146, 255 }, -- rosy cheeks
		},
		Rows = {
			".....WWWWWW.....",
			"....WKKKKKKW....",
			"...WKHHHHHHKW...",
			"..WKHHDDDDHHKW..",
			"..WKKKKKKKKKKW..",
			"..WKPPPPPPPPKW..",
			".WKPPPPPPPPPPKW.",
			".WKPPPEPPPEPPKW.",
			".WKPPBPPPPBPPKW.",
			".WKPPPPKKPPPPKW.",
			"..WKSSPPPPSSKW..",
			"..WKPKPKPKPKKW..",
			".WKPK.KPKP.KPKW.",
			".WKK..WKKW..KKW.",
			"..WW...WW...WW..",
			"................",
		},
	},
	Mermaid = {
		-- 32x32 (accurate silhouette: hair, face, shell top, scaled tail, split fluke). Drawn from vector shapes, outline + cream halo auto-added.
		Palette = {
			["."] = { 0, 0, 0, 0 },
			K = { 72, 54, 48, 255 }, -- stitch outline
			W = { 246, 232, 222, 255 }, -- cream backing halo
			T = { 104, 182, 168, 255 }, -- teal tail
			D = { 68, 136, 126, 255 }, -- tail scale
			F = { 222, 140, 168, 255 }, -- pink fluke
			P = { 240, 198, 178, 255 }, -- skin
			H = { 232, 166, 112, 255 }, -- golden hair
			E = { 42, 34, 32, 255 }, -- eyes
			S = { 238, 120, 150, 255 }, -- shell top
		},
		Rows = {
			"...........WWWWW................",
			".........WWWKKKWWW..............",
			"........WWKKKHKKKWW.............",
			".......WWKKHHHHHKKWW............",
			".......WKKHHHHHHHKKW............",
			".......WKHHHHHPPPHKW............",
			"......WWKHHHPPPPPPKWW...........",
			"......WKKHHHPPEPEPKKW...........",
			"......WKHHHHPPPPPPHKW...........",
			"......WKHHHHHPPPPHHKW...........",
			"......WKHHHHHHPPHHHKW...........",
			"......WKKHHHHPPPPHKKW...........",
			"......WWKHHHPSSSSPKWW...........",
			"......WKKHHHPSSSSSKW............",
			"......WKHHHHPPPPPPKW......WWWWW.",
			"......WKHHHTPPPPPPKW...WWWWKKKW.",
			"......WKHHHTTPPPPKKW..WWKKKKFKW.",
			"......WKHHHTTTPPTKWW.WWKKFFFFKW.",
			"......WKKHKTTTTTTKW.WWKKFFFFKKW.",
			"......WWKKTTTTTTKKWWWKKFFFFFKWW.",
			".......WWKKTDTTDKWWWKKFFFFFFKW..",
			"........WWKTTTTTKKWKKFFFFFFKKW..",
			".........WKTDTTDTKKKTDFFKKKKKW..",
			".........WKTTTTTTTTTTFFFFFFFKW..",
			".........WKKDTTDTTDTTFFFFFFFKWW.",
			".........WWKKTTTTTTTTKFFFFFFKKW.",
			"..........WWKKTDTTDTKKKFFFFFFKW.",
			"...........WWKKKKKKKKWKKKKFFFKW.",
			"............WWWWWWWWWWWWWKKKKKW.",
			"........................WWWWWWW.",
			"................................",
			"................................",
		},
	},
	Compass = {
		Palette = {
			["."] = { 0, 0, 0, 0 },
			K = { 64, 50, 34, 255 },
			G = { 196, 158, 86, 255 }, -- brass rim / rope
			D = { 142, 108, 52, 255 }, -- brass shade
			C = { 236, 232, 218, 255 }, -- compass face
			T = { 96, 148, 146, 255 }, -- teal compass rose
			R = { 188, 66, 52, 255 }, -- red north needle
		},
		Rows = {
			".........KKKK...",
			"........KGGGGK..",
			"..KKKKKKKGDGGK..",
			".KGGGGGGKKGGK...",
			".KGCCCCCGKDK....",
			".KGCCTCCCGK.....",
			".KGCCTRTCGK.....",
			".KGCTTRTCGK.....",
			".KGCTRTCCGK.....",
			".KGCCTCCCGK.....",
			".KGCCCCCGKGGK...",
			".KGGGGGGKGDGGK..",
			"..KKKKKKKGGGGK..",
			".....KGGGDDDDK..",
			"......KKKKKKK...",
			"................",
		},
	},
	Fish = {
		Palette = {
			["."] = { 0, 0, 0, 0 },
			K = { 28, 36, 42, 255 },
			G = { 126, 178, 112, 255 }, -- fish body green
			Y = { 226, 198, 110, 255 }, -- golden belly/fin
			B = { 74, 126, 152, 255 }, -- blue dorsal
			E = { 244, 244, 240, 255 },
		},
		Rows = {
			"................",
			"................",
			".....KKKKK......",
			"....KBBBBBK.....",
			".KKKBBGGGBBK....",
			"KYYKBGGEGGBBK...",
			"KYYKGGGGGGGBK...",
			"KYYKGGYYYYGGK...",
			".KKKYYYYYYKK....",
			"....KKKKKK......",
			"................",
			"................",
			"................",
			"................",
			"................",
			"................",
		},
	},
	GoldPlate = {
		Palette = {
			["."] = { 0, 0, 0, 0 },
			K = { 96, 78, 36, 255 },
			G = { 208, 182, 98, 255 },
			L = { 234, 214, 138, 255 },
			D = { 142, 118, 56, 255 },
		},
		Rows = {
			"................",
			"................",
			"................",
			".KKKKKKKKKKKKKK.",
			".KLLLLLLLLLLLLK.",
			".KLGDDGDGGDDGLK.",
			".KLGGGGGGGGGGGK.",
			".KLGDGGDDGGDGLK.",
			".KLGGGGGGGGGGGK.",
			".KDDDDDDDDDDDDK.",
			".KKKKKKKKKKKKKK.",
			"................",
			"................",
			"................",
			"................",
			"................",
		},
	},
	OliveLabel = {
		Palette = {
			["."] = { 0, 0, 0, 0 },
			K = { 62, 70, 52, 255 },
			O = { 132, 146, 110, 255 },
			L = { 166, 178, 146, 255 },
			D = { 84, 96, 70, 255 },
		},
		Rows = {
			"................",
			"................",
			"................",
			".KKKKKKKKKKKKKK.",
			".KLLLLLLLLLLLLK.",
			".KLODDODOODDOLK.",
			".KLOOOOOOOOOOOK.",
			".KLODDOODODDOLK.",
			".KLOOOOOOOOOOOK.",
			".KDDDDDDDDDDDDK.",
			".KKKKKKKKKKKKKK.",
			"................",
			"................",
			"................",
			"................",
			"................",
		},
	},
}

local badgeImages: { [string]: any } = {}

function PatternTexture.GetBadgeImage(kind: string): any?
	if badgeImages[kind] then
		return badgeImages[kind]
	end
	local spec = BADGE_ART[kind]
	if not spec then
		return nil
	end
	local size = #spec.Rows -- 16 for classic sprites, 32 for the mermaid
	local ok, img = pcall(function()
		return (AssetService :: any):CreateEditableImage({ Size = Vector2.new(size, size) })
	end)
	if not ok or not img then
		return nil
	end
	local buf = buffer.create(size * size * 4)
	local o = 0
	for y = 1, size do
		local row = spec.Rows[y] or string.rep(".", size)
		for x = 1, size do
			local ch = string.sub(row, x, x)
			local c = spec.Palette[ch] or { 0, 0, 0, 0 }
			-- Subtle embroidery stitch grain on opaque pixels
			local stitch = if c[4] > 0 then (if (x + y) % 2 == 0 then 1.04 else 0.96) else 1
			buffer.writeu8(buf, o, math.clamp(math.floor(c[1] * stitch), 0, 255))
			buffer.writeu8(buf, o + 1, math.clamp(math.floor(c[2] * stitch), 0, 255))
			buffer.writeu8(buf, o + 2, math.clamp(math.floor(c[3] * stitch), 0, 255))
			buffer.writeu8(buf, o + 3, c[4])
			o += 4
		end
	end
	img:WritePixelsBuffer(Vector2.zero, Vector2.new(size, size), buf)
	badgeImages[kind] = img
	return img
end

-- Mounts a transparent pixel-art embroidered badge onto a carrier Part via SurfaceGui (0 EditableMesh cost).
function PatternTexture.ApplyBadge(part: BasePart, face: Enum.NormalId, kind: string): boolean
	local img = PatternTexture.GetBadgeImage(kind)
	if not img then
		return false
	end
	local gui = Instance.new("SurfaceGui")
	gui.Name = "EmbroideredBadge"
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 96
	gui.LightInfluence = 0.85
	gui.AlwaysOnTop = false
	gui.Parent = part

	local label = Instance.new("ImageLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.ResampleMode = Enum.ResamplerMode.Pixelated
	;(label :: any).ImageContent = (Content :: any).fromObject(img)
	label.Parent = gui
	return true
end

return PatternTexture
