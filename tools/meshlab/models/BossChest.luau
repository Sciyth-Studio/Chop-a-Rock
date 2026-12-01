--!nocheck
-- Chop a Rock Boss Chest: hollow purple chest (four walls and a dark floor), gold base band, top rim,
-- corner posts, straps and lock with a red gem; stepped lid with gold trim, straps and a crown.
-- The lid is its own part ("Lid", closed, hinge on the back top edge) so the reveal can swing it
-- open. No two boxes share a face plane where they overlap (no z-fighting): every outset differs.
-- ~7 wide, ~6.4 tall. Base on Y = 0, front -Z.

return function(em, lib, Shapes, part)
	local V3, CF, C3 = lib.Vector3, lib.CFrame, lib.Color3
	local rad = math.rad
	local pitch = Shapes.PITCH
	Shapes.PITCH = 1.0
	local S = Shapes.new(em, lib)
	local lidMesh = part("Lid")
	local L = Shapes.new(lidMesh, lib)

	local function plain(mesh, fn)
		local before = {}
		for _, f in mesh:GetFaces() do
			before[f] = true
		end
		fn()
		local flat = mesh:AddUV(lib.Vector2.new(0.03, 0.03))
		for _, f in mesh:GetFaces() do
			if not before[f] then
				mesh:SetFaceUVs(f, { flat, flat, flat })
			end
		end
	end
	local function span(builder, x0, x1, y0, y1, z0, z1, color)
		builder:bevelBox(
			CF.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2),
			V3.new(x1 - x0, y1 - y0, z1 - z0),
			color,
			0
		)
	end

	local purple, purpleDark, inside = C3.fromRGB(120, 40, 215), C3.fromRGB(90, 25, 170), C3.fromRGB(45, 12, 85)
	local gold, goldDark = C3.fromRGB(255, 200, 25), C3.fromRGB(235, 145, 10)
	local gem, gemDark = C3.fromRGB(255, 30, 60), C3.fromRGB(190, 10, 40)

	local hw, hd, h, t = 3.2, 2.2, 3.6, 0.55

	span(S, -hw, hw, 0.03, h, -hd, -hd + t, purple)
	span(S, -hw, hw, 0.03, h, hd - t, hd, purple)
	span(S, -hw, -hw + t, 0.03, h, -hd + t, hd - t, purple)
	span(S, hw - t, hw, 0.03, h, -hd + t, hd - t, purple)
	span(S, -hw + t, hw - t, 0.03, 0.7, -hd + t, hd - t, inside)

	span(S, -hw - 0.12, hw + 0.12, 0, 0.55, -hd - 0.12, hd + 0.12, goldDark)
	span(S, -hw - 0.1, hw + 0.1, h - 0.4, h + 0.06, -hd - 0.1, -hd + t + 0.1, gold)
	span(S, -hw - 0.1, hw + 0.1, h - 0.4, h + 0.06, hd - t - 0.1, hd + 0.1, gold)
	span(S, -hw - 0.1, -hw + t + 0.1, h - 0.4, h + 0.06, -hd + t + 0.1, hd - t - 0.1, gold)
	span(S, hw - t - 0.1, hw + 0.1, h - 0.4, h + 0.06, -hd + t + 0.1, hd - t - 0.1, gold)

	local post = 0.65
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			local ox, oz = sx * (hw + 0.18), sz * (hd + 0.18)
			span(S, math.min(ox, ox - sx * post), math.max(ox, ox - sx * post), 0, h - 0.02, math.min(oz, oz - sz * post), math.max(oz, oz - sz * post), gold)
		end
	end
	for _, sx in { -1, 1 } do
		span(S, sx * 1.8 - 0.3, sx * 1.8 + 0.3, 0.5, h - 0.35, -hd - 0.06, -hd + 0.2, gold)
		span(S, sx * 1.8 - 0.3, sx * 1.8 + 0.3, 0.5, h - 0.35, hd - 0.2, hd + 0.06, gold)
	end
	span(S, -0.65, 0.65, h - 1.9, h - 0.45, -hd - 0.16, -hd + 0.15, gold)
	span(S, -0.22, 0.22, h - 1.75, h - 1.2, -hd - 0.24, -hd - 0.1, goldDark)
	plain(em, function()
		S:lathe(CF.new(0, h - 0.82, -hd - 0.15) * CF.Angles(rad(-90), 0, 0), {
			{ 0, 0 },
			{ 0.4, 0 },
			{ 0.4, 0.1 },
			{ 0.28, 0.24 },
			{ 0, 0.28 },
		}, 8, gem)
	end)

	local base = h + 0.06
	local lx, lz = hw + 0.1, hd + 0.1
	span(L, -lx, lx, base, base + 0.7, -lz, lz, purpleDark)
	span(L, -lx + 0.6, lx - 0.6, base + 0.7, base + 1.2, -lz + 0.6, lz - 0.6, purple)
	span(L, -lx + 1.2, lx - 1.2, base + 1.2, base + 1.6, -lz + 1.1, lz - 1.1, purple)
	span(L, -lx - 0.06, lx + 0.06, base + 0.04, base + 0.3, -lz - 0.06, lz + 0.06, gold)
	for _, sx in { -1, 1 } do
		local x = sx * 1.8
		span(L, x - 0.31, x + 0.31, base + 0.02, base + 0.76, -lz - 0.1, lz + 0.1, gold)
		span(L, x - 0.28, x + 0.28, base + 0.7, base + 1.26, -lz + 0.52, lz - 0.52, gold)
		span(L, x - 0.25, x + 0.25, base + 1.2, base + 1.66, -lz + 1.02, lz - 1.02, gold)
	end
	span(L, -0.45, 0.45, base - 0.2, base + 0.6, -lz - 0.3, -lz + 0.05, gold)
	span(L, -0.15, 0.15, base - 0.15, base + 0.25, -lz - 0.38, -lz - 0.22, goldDark)

	local crownY = base + 1.6
	span(L, -1.0, 1.0, crownY - 0.02, crownY + 0.38, -0.6, 0.6, gold)
	for i, x in { -0.72, 0, 0.72 } do
		local tall = if i == 2 then 0.95 else 0.7
		local y0 = crownY + 0.34
		L:loft({
			{ V3.new(x - 0.27, y0, -0.48), V3.new(x + 0.27, y0, -0.48), V3.new(x + 0.27, y0, 0.48), V3.new(x - 0.27, y0, 0.48) },
			{ V3.new(x - 0.03, y0 + tall, -0.07), V3.new(x + 0.03, y0 + tall, -0.07), V3.new(x + 0.03, y0 + tall, 0.07), V3.new(x - 0.03, y0 + tall, 0.07) },
		}, { color = goldDark })
	end
	plain(lidMesh, function()
		L:lathe(CF.new(0, crownY + 0.18, -0.6) * CF.Angles(rad(-90), 0, 0), {
			{ 0, 0 },
			{ 0.2, 0 },
			{ 0.2, 0.06 },
			{ 0, 0.14 },
		}, 8, gemDark)
	end)

	Shapes.PITCH = pitch
end
