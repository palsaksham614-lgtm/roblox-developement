-- CityBuilder: the world around the cafes.
-- A real city: road grid, detailed buildings with lit windows and
-- storefronts, a park with fountain, a central ESPORTS ARENA where
-- competitions run, street props, and a ring of snow mountains.
local CityBuilder = {}

local function part(parent, name, size, cf, color, material, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end

local function neon(parent, name, size, cf, color)
	local p = part(parent, name, size, cf, color, Enum.Material.Neon)
	p.CanCollide = false
	return p
end

local function sign(parent, name, pos, lookAt, size, text, color, textSize)
	local post = part(parent, name, size, CFrame.lookAt(pos, lookAt), Color3.fromRGB(13, 15, 22), Enum.Material.SmoothPlastic)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.PixelsPerStud = 50
	gui.Parent = post
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(0.94, 0.9)
	l.Position = UDim2.fromScale(0.03, 0.05)
	l.Font = Enum.Font.GothamBold
	l.TextScaled = false
	l.TextSize = textSize or 36
	l.TextWrapped = true
	l.TextColor3 = textColor
	l.Text = text
	l.Parent = gui
	return post
end

local DARK = Color3.fromRGB(26, 28, 38)
local TEAL = Color3.fromRGB(0, 255, 200)
local ROAD = Color3.fromRGB(23, 24, 31)

local SHOP_NAMES = { "NOODLE BAR", "PC PARTS", "BUBBLE TEA", "ARCADE X", "SNEAKER CO", "BOOKS+", "RAMEN 24H", "TECH FIX", "PIZZA BYTE", "GAME SHOP" }
local BUILDING_COLORS = {
	Color3.fromRGB(74, 78, 96), Color3.fromRGB(96, 82, 70), Color3.fromRGB(64, 84, 96),
	Color3.fromRGB(88, 70, 88), Color3.fromRGB(70, 92, 78), Color3.fromRGB(100, 92, 76),
}

local function buildBuilding(parent, x, z, w, d, h, seedText)
	local g = Instance.new("Folder")
	g.Name = "Building"
	g.Parent = parent
	local color = BUILDING_COLORS[math.random(1, #BUILDING_COLORS)]
	part(g, "Tower", Vector3.new(w, h, d), CFrame.new(x, h / 2, z), color, Enum.Material.Concrete)
	part(g, "RoofTrim", Vector3.new(w + 1, 0.8, d + 1), CFrame.new(x, h + 0.4, z), DARK, Enum.Material.Metal)
	-- lit window grid (one emissive plate + mullion lines = cheap detail)
	local floors = math.max(2, math.floor(h / 4))
	for f = 1, floors do
		local wy = 2.5 + (f - 1) * 4
		if wy > h - 1.5 then break end
		local win = neon(g, "Windows", Vector3.new(w * 0.82, 1.7, 0.15), CFrame.new(x, wy, z + d / 2 + 0.1),
			math.random() < 0.75 and Color3.fromRGB(255, 224, 150) or Color3.fromRGB(150, 210, 255))
		win.Transparency = 0.25
		local win2 = neon(g, "WindowsB", Vector3.new(w * 0.82, 1.7, 0.15), CFrame.new(x, wy, z - d / 2 - 0.1),
			Color3.fromRGB(255, 224, 150))
		win2.Transparency = 0.4
	end
	-- storefront at street level
	part(g, "Storefront", Vector3.new(w * 0.9, 3.4, 0.4), CFrame.new(x, 1.7, z + d / 2 + 0.15), Color3.fromRGB(18, 20, 28), Enum.Material.Metal)
	local shopName = SHOP_NAMES[math.random(1, #SHOP_NAMES)]
	sign(g, "ShopSign", Vector3.new(x, 4.6, z + d / 2 + 0.4), Vector3.new(x, 4.6, z + d / 2 + 10),
		Vector3.new(math.min(w * 0.9, 16), 2, 0.3), shopName, Color3.fromHSV(math.random(), 0.65, 1), 34)
	-- AC boxes + antenna on the roof
	part(g, "ACBox", Vector3.new(3, 1.6, 3), CFrame.new(x + w / 4, h + 1.2, z), Color3.fromRGB(120, 125, 135), Enum.Material.Metal)
	if math.random() < 0.5 then
		part(g, "Antenna", Vector3.new(0.3, 7, 0.3), CFrame.new(x - w / 4, h + 3.5, z), DARK, Enum.Material.Metal)
		neon(g, "AntennaLight", Vector3.new(0.5, 0.5, 0.5), CFrame.new(x - w / 4, h + 7, z), Color3.fromRGB(255, 60, 60))
	end
	return g
end

function CityBuilder.BuildCity(workspace)
	local city = Instance.new("Folder")
	city.Name = "City"
	city.Parent = workspace
	math.randomseed(42)

	-- ===== ground & roads =====
	part(city, "CityGround", Vector3.new(960, 1, 700), CFrame.new(0, -0.6, -40), Color3.fromRGB(44, 47, 58), Enum.Material.Concrete)
	-- main avenues (E-W) and streets (N-S)
	for _, z in ipairs({ -96, -236 }) do
		part(city, "Avenue", Vector3.new(940, 0.25, 20), CFrame.new(0, 0.02, z), ROAD, Enum.Material.Asphalt)
		for x = -420, 420, 30 do
			neon(city, "Dash", Vector3.new(10, 0.06, 0.6), CFrame.new(x, 0.18, z), Color3.fromRGB(255, 225, 130)).Transparency = 0.35
		end
	end
	for _, x in ipairs({ -432, -288, -144, 144, 288, 432 }) do
		part(city, "Street", Vector3.new(16, 0.25, 640), CFrame.new(x, 0.02, -60), ROAD, Enum.Material.Asphalt)
	end
	-- sidewalks along avenues
	for _, z in ipairs({ -110, -82, -250, -222 }) do
		part(city, "Sidewalk", Vector3.new(940, 0.35, 5), CFrame.new(0, 0.05, z), Color3.fromRGB(88, 90, 102), Enum.Material.Concrete)
	end

	-- street lamps + traffic lights
	for x = -400, 400, 80 do
		for _, z in ipairs({ 30, -82, -222 }) do
			part(city, "LampPost", Vector3.new(0.5, 13, 0.5), CFrame.new(x, 6.5, z), DARK, Enum.Material.Metal)
			local bulb = neon(city, "Lamp", Vector3.new(1.4, 0.5, 1.4), CFrame.new(x, 13.2, z), Color3.fromRGB(255, 238, 195))
			local pl = Instance.new("PointLight")
			pl.Color = Color3.fromRGB(255, 238, 195); pl.Range = 40; pl.Brightness = 1.3; pl.Parent = bulb
		end
	end
	for _, x in ipairs({ -144, 144 }) do
		part(city, "TrafficPole", Vector3.new(0.4, 10, 0.4), CFrame.new(x, 5, 30), DARK, Enum.Material.Metal)
		neon(city, "TrafficRed", Vector3.new(0.7, 0.7, 0.4), CFrame.new(x, 9.4, 29.6), Color3.fromRGB(255, 60, 60))
		neon(city, "TrafficGreen", Vector3.new(0.7, 0.7, 0.4), CFrame.new(x, 7.6, 29.6), Color3.fromRGB(60, 255, 120))
	end

	-- parked cars (simple but complete: body, cabin, wheels, lights)
	local CAR_COLORS = { Color3.fromRGB(200, 60, 60), Color3.fromRGB(60, 120, 220), Color3.fromRGB(240, 200, 60), Color3.fromRGB(230, 230, 235), Color3.fromRGB(60, 200, 140) }
	for i = 1, 10 do
		local cx = -380 + i * 76 + math.random(-8, 8)
		local cz = (i % 2 == 0) and -90 or -104
		local car = Instance.new("Folder")
		car.Name = "Car"
		car.Parent = city
		local cc = CAR_COLORS[math.random(1, #CAR_COLORS)]
		part(car, "CarBody", Vector3.new(9, 1.8, 4.2), CFrame.new(cx, 1.5, cz), cc, Enum.Material.Metal)
		part(car, "CarCabin", Vector3.new(5, 1.6, 3.8), CFrame.new(cx - 0.3, 3, cz), Color3.fromRGB(30, 40, 55), Enum.Material.Glass)
		for _, dx in ipairs({ -3, 3 }) do
			for _, dz in ipairs({ -2, 2 }) do
				local wheel = part(car, "Wheel", Vector3.new(1.4, 1.4, 0.6), CFrame.new(cx + dx, 0.7, cz + dz), Color3.fromRGB(15, 15, 18), Enum.Material.Rubber, Enum.PartType.Cylinder)
				wheel.CFrame = wheel.CFrame * CFrame.Angles(math.rad(90), 0, 0)
			end
		end
		neon(car, "Headlight", Vector3.new(0.3, 0.5, 3.4), CFrame.new(cx + 4.6, 1.7, cz), Color3.fromRGB(255, 245, 200))
	end

	-- ===== buildings behind the two cafe rows & around the edges =====
	for i = 0, 11 do
		local bx = -330 + i * 60 + math.random(-6, 6)
		if math.abs(bx) > 70 then buildBuilding(city, bx, 152, math.random(22, 30), 18, math.random(16, 44)) end
		buildBuilding(city, bx + 28, -292, math.random(22, 30), 18, math.random(16, 48))
	end
	for i = 0, 5 do
		buildBuilding(city, -448, -200 + i * 62, 20, 24, math.random(18, 40))
		buildBuilding(city, 448, -200 + i * 62, 20, 24, math.random(18, 40))
	end

	-- ===== park (between avenues) =====
	local park = Instance.new("Folder")
	park.Name = "Park"
	park.Parent = city
	part(park, "Grass", Vector3.new(180, 0.4, 44), CFrame.new(0, 0.05, -158), Color3.fromRGB(42, 96, 48), Enum.Material.Grass)
	local fountain = part(park, "FountainBase", Vector3.new(14, 1.4, 14), CFrame.new(0, 0.8, -158), Color3.fromRGB(150, 155, 165), Enum.Material.Marble, Enum.PartType.Cylinder)
	local water = neon(park, "FountainWater", Vector3.new(11, 0.4, 11), CFrame.new(0, 1.6, -158), Color3.fromRGB(90, 190, 255))
	water.Transparency = 0.3
	part(park, "FountainSpire", Vector3.new(1, 5, 1), CFrame.new(0, 3.5, -158), Color3.fromRGB(150, 155, 165), Enum.Material.Marble)
	for i = 1, 12 do
		local tx = -80 + (i - 1) * 15 + math.random(-3, 3)
		local tz = -170 + (i % 3) * 12
		part(park, "TreeTrunk", Vector3.new(1, 4, 1), CFrame.new(tx, 2.2, tz), Color3.fromRGB(96, 64, 38), Enum.Material.Wood)
		local leaves = part(park, "TreeTop", Vector3.new(5.5, 5.5, 5.5), CFrame.new(tx, 6.5, tz), Color3.fromRGB(34, 110, 45), Enum.Material.Grass, Enum.PartType.Ball)
		leaves.CanCollide = false
	end
	for i = 1, 6 do
		part(park, "Bench", Vector3.new(6, 0.5, 1.8), CFrame.new(-60 + i * 20, 1, -146), Color3.fromRGB(110, 76, 44), Enum.Material.WoodPlanks)
	end
	sign(park, "ParkSign", Vector3.new(0, 4, -140), Vector3.new(0, 4, -100), Vector3.new(20, 3.4, 0.4), "PIXEL PARK", Color3.fromRGB(120, 255, 150), 40)

	-- ===== SPAWN PLAZA (players arrive here) =====
	part(city, "SpawnPlaza", Vector3.new(120, 0.4, 30), CFrame.new(0, 0.02, 58), Color3.fromRGB(58, 62, 78), Enum.Material.Concrete)
	sign(city, "PlazaSign", Vector3.new(0, 5, 70), Vector3.new(0, 5, 30), Vector3.new(34, 4.4, 0.4), "SPAWN PLAZA", TEAL, 44)
	sign(city, "PlazaTip", Vector3.new(-34, 3.4, 66), Vector3.new(-20, 3.4, 40), Vector3.new(24, 3, 0.4), "your cafe is on CAFE ROW (north)", Color3.fromRGB(255, 220, 140), 24)

	-- ===== CENTRAL ESPORTS ARENA (competitions happen here) =====
	local arena = Instance.new("Folder")
	arena.Name = "CompetitionArena"
	arena.Parent = city
	local AC = Vector3.new(0, 0, 104)
	part(arena, "ArenaFloor", Vector3.new(84, 1, 56), CFrame.new(AC.X, 0, AC.Z), Color3.fromRGB(30, 32, 44), Enum.Material.Metal)
	local ring = part(arena, "ArenaRing", Vector3.new(46, 0.5, 34), CFrame.new(AC.X, 0.6, AC.Z), TEAL, Enum.Material.Neon)
	ring.Transparency = 0.55
	ring.CanCollide = false
	part(arena, "ArenaScreen", Vector3.new(52, 18, 1), CFrame.new(AC.X, 12, AC.Z + 27), Color3.fromRGB(14, 16, 24), Enum.Material.Metal)
	sign(arena, "ArenaTitle", Vector3.new(AC.X, 14, AC.Z + 26.2), Vector3.new(AC.X, 14, AC.Z), Vector3.new(44, 9, 0.4), "ESPORTS ARENA", TEAL, 60)
	local compSign = sign(arena, "CompSign", Vector3.new(AC.X, 6.5, AC.Z + 26.2), Vector3.new(AC.X, 6.5, AC.Z), Vector3.new(44, 5.5, 0.4), "COMPETITION STARTS SOON", Color3.fromRGB(255, 210, 90), 40)
	for side = -1, 1, 2 do
		for row = 0, 2 do
			part(arena, "Bleacher", Vector3.new(60 - row * 6, 1.2, 3), CFrame.new(AC.X, 1.5 + row * 1.6, AC.Z + side * (22 - row * 2)), Color3.fromRGB(80, 44, 100), Enum.Material.SmoothPlastic)
		end
		for s = 1, 6 do
			part(arena, "Seat", Vector3.new(2, 1, 1.6), CFrame.new(AC.X - 26 + s * 8, 2.6, AC.Z + side * 21), Color3.fromRGB(200, 60, 90), Enum.Material.SmoothPlastic)
		end
	end
	for _, dx in ipairs({ -38, 38 }) do
		part(arena, "ArenaPillar", Vector3.new(2, 22, 2), CFrame.new(AC.X + dx, 11, AC.Z + 24), DARK, Enum.Material.Metal)
		local beam = neon(arena, "ArenaBeam", Vector3.new(1, 1, 1), CFrame.new(AC.X + dx, 21, AC.Z + 10), Color3.fromRGB(255, 220, 150), Enum.PartType.Ball)
		local pl = Instance.new("PointLight")
		pl.Color = Color3.fromRGB(255, 220, 150); pl.Range = 60; pl.Brightness = 1.6; pl.Parent = beam
	end
	local orbFolder = Instance.new("Folder")
	orbFolder.Name = "CompOrbs"
	orbFolder.Parent = arena

	-- ===== mountain ring =====
	local mountains = Instance.new("Folder")
	mountains.Name = "Mountains"
	mountains.Parent = city
	local function mountain(x, z, w, h, ry)
		local m = Instance.new("WedgePart")
		m.Name = "Mountain"
		m.Anchored = true
		m.Size = Vector3.new(w, h, w)
		m.CFrame = CFrame.new(x, h / 2 - 2, z) * CFrame.Angles(0, ry, 0)
		m.Color = Color3.fromRGB(86, 90, 104)
		m.Material = Enum.Material.Rock
		m.Parent = mountains
		local snow = Instance.new("WedgePart")
		snow.Name = "SnowCap"
		snow.Anchored = true
		snow.Size = Vector3.new(w * 0.42, h * 0.3, w * 0.42)
		snow.CFrame = CFrame.new(x, h - h * 0.15 - 2, z) * CFrame.Angles(0, ry, 0)
		snow.Color = Color3.fromRGB(240, 245, 250)
		snow.Material = Enum.Material.Snow
		snow.Parent = mountains
	end
	for x = -440, 440, 62 do
		mountain(x, 228, math.random(70, 105), math.random(55, 95), math.rad(45))
		mountain(x + 28, -330, math.random(70, 105), math.random(60, 100), math.rad(45))
	end
	for z = -280, 160, 62 do
		mountain(-452, z, math.random(70, 100), math.random(55, 90), math.rad(45))
		mountain(452, z, math.random(70, 100), math.random(55, 90), math.rad(45))
	end
	-- a few background peaks
	for i = 1, 8 do
		mountain(-420 + i * 105, -395, 120, math.random(100, 140), math.rad(45))
	end

	return { folder = city, arenaCenter = AC, orbFolder = orbFolder, compSign = compSign }
end

return CityBuilder
