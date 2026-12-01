--!nocheck
-- Chop a Rock potions, shapes after the icons in assets/Icons/Potions/Clean. Seed picks the potion:
-- 1 Luck (round flask), 2 Strength (square jug), 3 Hatch (egg bottle), 4 Speed (slim winged
-- bottle), 5 Focus (cone flask), 6 Double (six-sided gem-cut bottle, Animal mode's Hatch). The emblems are drawn textures (Decals on a label part in Studio),
-- not geometry. Body = liquid, stopper and wings; part "Glass" = the shell, see-through in Studio.
-- ~3 to 3.5 tall, plain (no studs: round glass). Base on Y = 0, front -Z.

return function(em, lib, Shapes, part)
	local V3, CF, C3 = lib.Vector3, lib.CFrame, lib.Color3
	local rad = math.rad
	local kind = lib.seed or 1
	local S = Shapes.new(em, lib)
	local glassMesh = part("Glass")
	local G = Shapes.new(glassMesh, lib)

	local glass = C3.fromRGB(175, 220, 255)
	local white = C3.fromRGB(255, 255, 255)
	local cork = C3.fromRGB(195, 110, 50)
	local liquids = {
		C3.fromRGB(60, 220, 40),
		C3.fromRGB(235, 30, 30),
		C3.fromRGB(255, 200, 0),
		C3.fromRGB(0, 140, 255),
		C3.fromRGB(170, 40, 255),
		C3.fromRGB(255, 190, 0),
	}
	local liquid = liquids[kind]

	local function round(cy, r, rings)
		local profile = {}
		for i = 0, rings do
			local a = -math.pi / 2 + math.pi * i / rings
			table.insert(profile, { math.cos(a) * r, cy + math.sin(a) * r })
		end
		profile[1][1], profile[#profile][1] = 0, 0
		return profile
	end
	local function scaled(profile, k, lift)
		local out = {}
		for _, p in profile do
			table.insert(out, { p[1] * k, p[2] * k + (lift or 0) })
		end
		return out
	end
	local function neck(y0, y1, r, capColor, capR)
		G:lathe(CF.new(), { { 0, y0 }, { r, y0 }, { r, y1 - 0.15 }, { r + 0.12, y1 - 0.15 }, { r + 0.12, y1 }, { 0, y1 } }, 12, glass)
		S:lathe(CF.new(), { { 0, y1 - 0.1 }, { capR, y1 - 0.1 }, { capR * 1.05, y1 + 0.45 }, { 0, y1 + 0.45 } }, 10, capColor)
	end

	if kind == 1 then
		local r, cy = 1.15, 1.15
		G:lathe(CF.new(), round(cy, r, 10), 14, glass)
		S:lathe(CF.new(), scaled(round(cy, r, 10), 0.9, cy * 0.1), 14, liquid)
		neck(cy + r - 0.15, cy + r + 0.55, 0.42, cork, 0.46)
	elseif kind == 2 then
		G:bevelBox(CF.new(0, 1.0, 0), V3.new(2.1, 2.0, 1.7), glass, 0)
		G:bevelBox(CF.new(0, 2.15, 0), V3.new(1.4, 0.3, 1.2), glass, 0)
		S:bevelBox(CF.new(0, 0.95, 0), V3.new(1.9, 1.7, 1.5), liquid, 0)
		neck(2.25, 2.85, 0.4, C3.fromRGB(150, 20, 20), 0.44)
	elseif kind == 3 then
		local profile = {}
		for i = 0, 10 do
			local a = -math.pi / 2 + math.pi * i / 10
			local s = math.sin(a)
			local rr = math.cos(a) * (if s > 0 then 0.95 else 1.1)
			table.insert(profile, { rr, 1.2 + s * (if s > 0 then 1.45 else 1.2) })
		end
		profile[1][1], profile[#profile][1] = 0, 0
		G:lathe(CF.new(), profile, 14, glass)
		S:lathe(CF.new(), scaled(profile, 0.9, 0.12), 14, liquid)
		neck(2.45, 3.0, 0.36, cork, 0.4)
	elseif kind == 4 then
		local p = { { 0, 0 }, { 0.95, 0 }, { 0.95, 0.15 }, { 0.5, 2.3 }, { 0.36, 2.45 }, { 0, 2.45 } }
		G:lathe(CF.new(), p, 12, glass)
		S:lathe(CF.new(), { { 0, 0.12 }, { 0.82, 0.12 }, { 0.82, 0.25 }, { 0.58, 1.6 }, { 0, 1.6 } }, 12, liquid)
		neck(2.4, 2.95, 0.36, liquid, 0.42)
		for _, sx in { -1, 1 } do
			for i = 0, 2 do
				local len = 1.35 - i * 0.3
				local cf = CF.new(sx * 0.7, 1.75 - i * 0.22, 0.15)
					* CF.Angles(0, 0, rad(sx * (28 - i * 16)))
					* CF.new(sx * len / 2, 0, 0)
				S:bevelBox(cf, V3.new(len, 0.34, 0.14), if i == 1 then glass else white, 0)
			end
		end
	elseif kind == 6 then
		local function hexRings(profile)
			local rings = {}
			for _, p in profile do
				local ring = {}
				for k = 0, 5 do
					local a = rad(60 * k)
					table.insert(ring, V3.new(math.cos(a) * p[1], p[2], math.sin(a) * p[1]))
				end
				table.insert(rings, ring)
			end
			return rings
		end
		G:loft(hexRings({ { 0.85, 0 }, { 1.2, 0.35 }, { 1.3, 1.35 }, { 0.95, 2.05 }, { 0.42, 2.35 } }), { color = glass })
		S:loft(hexRings({ { 0.74, 0.1 }, { 1.06, 0.42 }, { 1.15, 1.35 }, { 0.92, 1.85 } }), { color = liquid })
		G:lathe(CF.new(), { { 0, 2.3 }, { 0.4, 2.3 }, { 0.4, 2.6 }, { 0.5, 2.6 }, { 0.5, 2.75 }, { 0, 2.75 } }, 12, glass)
		S:loft(hexRings({ { 0.5, 2.7 }, { 0.62, 2.82 }, { 0.62, 3.1 }, { 0.48, 3.25 } }), { color = C3.fromRGB(255, 160, 0) })
	else
		local p = { { 0, 0 }, { 1.2, 0 }, { 1.2, 0.2 }, { 0.42, 2.05 }, { 0.36, 2.2 }, { 0, 2.2 } }
		G:lathe(CF.new(), p, 12, glass)
		S:lathe(CF.new(), { { 0, 0.12 }, { 1.05, 0.12 }, { 1.05, 0.28 }, { 0.62, 1.3 }, { 0, 1.3 } }, 12, liquid)
		neck(2.15, 2.75, 0.36, C3.fromRGB(90, 15, 160), 0.42)
	end

	for _, mesh in { em, glassMesh } do
		local flat = mesh:AddUV(lib.Vector2.new(0.03, 0.03))
		for _, f in mesh:GetFaces() do
			mesh:SetFaceUVs(f, { flat, flat, flat })
		end
	end
end
