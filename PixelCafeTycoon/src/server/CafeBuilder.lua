-- CafeBuilder: builds the street, one furnished cafe per player plot,
-- detailed gaming stations, and simple articulated people (NPC rigs).
local CafeBuilder = {}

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
	l.TextColor3 = color
	l.Text = text
	l.Parent = gui
	return post
end

local FLOOR = Color3.fromRGB(46, 49, 62)
local WALLC = Color3.fromRGB(58, 62, 78)
local DARK = Color3.fromRGB(26, 28, 38)
local TEAL = Color3.fromRGB(0, 255, 200)
local GOLD = Color3.fromRGB(212, 175, 55)
local TIER_COLORS = {
	Color3.fromRGB(90, 200, 255), Color3.fromRGB(0, 255, 200), Color3.fromRGB(160, 90, 255),
	Color3.fromRGB(255, 120, 220), Color3.fromRGB(255, 190, 60), Color3.fromRGB(255, 80, 80),
	Color3.fromRGB(255, 255, 255),
}

-- ============ GLOBAL STREET ============
function CafeBuilder.BuildStreet(workspace)
	local root = Instance.new("Folder")
	root.Name = "CafeStreet"
	root.Parent = workspace

	part(root, "Ground", Vector3.new(760, 1, 200), CFrame.new(0, -0.5, 10), Color3.fromRGB(38, 40, 50), Enum.Material.Concrete)
	part(root, "Road", Vector3.new(760, 0.2, 16), CFrame.new(0, 0.05, 34), Color3.fromRGB(24, 25, 32), Enum.Material.Asphalt)
	for x = -350, 350, 25 do
		local dash = neon(root, "RoadDash", Vector3.new(8, 0.06, 0.5), CFrame.new(x, 0.18, 34), Color3.fromRGB(255, 220, 120))
		dash.Transparency = 0.3
	end
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "StreetSpawn"
	spawn.Anchored = true
	spawn.Size = Vector3.new(10, 1, 10)
	spawn.CFrame = CFrame.new(0, 0.5, 52)
	spawn.Color = Color3.fromRGB(0, 120, 90)
	spawn.Material = Enum.Material.Neon
	spawn.Neutral = true
	spawn.Parent = root

	-- lamp posts
	for x = -330, 330, 60 do
		part(root, "LampPost", Vector3.new(0.5, 12, 0.5), CFrame.new(x, 6, 24), DARK, Enum.Material.Metal)
		local bulb = neon(root, "LampBulb", Vector3.new(1.2, 0.5, 1.2), CFrame.new(x, 12.2, 24), Color3.fromRGB(255, 235, 190))
		local pl = Instance.new("PointLight")
		pl.Color = Color3.fromRGB(255, 235, 190)
		pl.Range = 34
		pl.Brightness = 1.2
		pl.Parent = bulb
	end

	-- central esports arena (decorative landmark)
	local arena = Instance.new("Folder")
	arena.Name = "EsportsArena"
	arena.Parent = root
	part(arena, "ArenaBase", Vector3.new(60, 2, 30), CFrame.new(0, 1, 78), DARK, Enum.Material.Metal)
	part(arena, "ArenaScreenBack", Vector3.new(44, 16, 1), CFrame.new(0, 10, 92), Color3.fromRGB(16, 18, 28), Enum.Material.Metal)
	sign(arena, "ArenaSign", Vector3.new(0, 12, 91.2), Vector3.new(0, 12, 0), Vector3.new(38, 10, 0.4), "ESPORTS ARENA\nTOURNAMENTS SOON", TEAL, 44)
	for i = -2, 2 do
		part(arena, "ArenaSeat", Vector3.new(8, 1.5, 3), CFrame.new(i * 11, 2.5, 72), Color3.fromRGB(70, 40, 90), Enum.Material.SmoothPlastic)
	end
	return root
end

-- ============ ONE CAFE ============
-- origin: Vector3 plot centre. Cafe opens toward +Z (the street).
function CafeBuilder.BuildCafe(parent, ownerName, origin)
	local cafe = Instance.new("Folder")
	cafe.Name = "Cafe"
	cafe.Parent = parent
	local ox, oz = origin.X, origin.Z
	local refs = { folder = cafe, stations = {} }

	part(cafe, "CafeFloor", Vector3.new(48, 1, 38), CFrame.new(ox, 0, oz), FLOOR, Enum.Material.Concrete)
	part(cafe, "FloorGlow", Vector3.new(48, 0.08, 0.5), CFrame.new(ox, 0.55, oz + 18.5), TEAL, Enum.Material.Neon).CanCollide = false
	-- walls: back + sides (front open)
	part(cafe, "WallBack", Vector3.new(48, 11, 1), CFrame.new(ox, 5.5, oz - 19), WALLC, Enum.Material.Concrete)
	part(cafe, "WallLeft", Vector3.new(1, 11, 38), CFrame.new(ox - 24, 5.5, oz), WALLC, Enum.Material.Concrete)
	part(cafe, "WallRight", Vector3.new(1, 11, 38), CFrame.new(ox + 24, 5.5, oz), WALLC, Enum.Material.Concrete)
	part(cafe, "Roof", Vector3.new(48, 1, 38), CFrame.new(ox, 11.5, oz), DARK, Enum.Material.Concrete)
	-- storefront glass + sign
	local glass = part(cafe, "GlassFront", Vector3.new(46, 7, 0.4), CFrame.new(ox, 7.5, oz + 19), Color3.fromRGB(140, 210, 235), Enum.Material.Glass)
	glass.Transparency = 0.45
	sign(cafe, "CafeSign", Vector3.new(ox, 9.6, oz + 19.6), Vector3.new(ox, 9.6, oz + 40), Vector3.new(30, 3.6, 0.5),
		ownerName .. "'s GAMING CAFE", TEAL, 44)
	-- ceiling light panels
	for ix = -1, 1 do
		for iz = -1, 1 do
			local panel = neon(cafe, "CeilLight", Vector3.new(9, 0.3, 2.4), CFrame.new(ox + ix * 14, 10.8, oz + iz * 10), Color3.fromRGB(210, 238, 255))
			local pl = Instance.new("PointLight")
			pl.Color = Color3.fromRGB(220, 240, 255)
			pl.Range = 30
			pl.Brightness = 1.4
			pl.Parent = panel
		end
	end
	-- reception counter + register
	part(cafe, "Counter", Vector3.new(14, 2.4, 3), CFrame.new(ox - 14, 1.2, oz + 14), DARK, Enum.Material.Metal)
	part(cafe, "CounterTop", Vector3.new(15, 0.35, 4), CFrame.new(ox - 14, 2.6, oz + 14), GOLD, Enum.Material.Metal)
	local register = part(cafe, "Register", Vector3.new(2.4, 1.6, 1.6), CFrame.new(ox - 14, 3.6, oz + 14), Color3.fromRGB(30, 34, 44), Enum.Material.Metal)
	neon(cafe, "RegisterScreen", Vector3.new(1.8, 0.9, 0.15), CFrame.new(ox - 14, 3.9, oz + 14.9), TEAL)
	refs.registerPos = Vector3.new(ox - 14, 1, oz + 10)
	-- lounge: sofa + rug + plant corners
	part(cafe, "Rug", Vector3.new(16, 0.1, 8), CFrame.new(ox + 14, 0.56, oz + 12), Color3.fromRGB(90, 40, 90), Enum.Material.SmoothPlastic)
	part(cafe, "Sofa", Vector3.new(9, 1.6, 3), CFrame.new(ox + 14, 1.3, oz + 13.5), Color3.fromRGB(100, 60, 120), Enum.Material.SmoothPlastic)
	part(cafe, "SofaBack", Vector3.new(9, 3.2, 0.9), CFrame.new(ox + 14, 2.1, oz + 15), Color3.fromRGB(85, 50, 105), Enum.Material.SmoothPlastic)
	for _, dx in ipairs({ -21, 21 }) do
		part(cafe, "PlantPot", Vector3.new(2, 1.8, 2), CFrame.new(ox + dx, 0.9, oz + 16), Color3.fromRGB(90, 60, 40), Enum.Material.Metal)
		local leaf = part(cafe, "Plant", Vector3.new(2.6, 2.6, 2.6), CFrame.new(ox + dx, 3, oz + 16), Color3.fromRGB(35, 100, 50), Enum.Material.Grass, Enum.PartType.Ball)
		leaf.CanCollide = false
	end
	-- wall posters (fun gaming art as text plates)
	sign(cafe, "Poster1", Vector3.new(ox - 12, 6.5, oz - 18.4), Vector3.new(ox - 12, 6.5, oz), Vector3.new(10, 5, 0.3), "GG\nNO RE", Color3.fromRGB(255, 190, 80), 54)
	sign(cafe, "Poster2", Vector3.new(ox + 2, 6.5, oz - 18.4), Vector3.new(ox + 2, 6.5, oz), Vector3.new(10, 5, 0.3), "PLAY\nMORE", TEAL, 54)
	sign(cafe, "Poster3", Vector3.new(ox + 16, 6.5, oz - 18.4), Vector3.new(ox + 16, 6.5, oz), Vector3.new(10, 5, 0.3), "LVL\nUP!", Color3.fromRGB(255, 110, 180), 54)
	-- snack bar (visual always, income active after purchase)
	local snack = Instance.new("Folder")
	snack.Name = "SnackBar"
	snack.Parent = cafe
	part(snack, "SnackCounter", Vector3.new(12, 2.6, 3), CFrame.new(ox + 16, 1.3, oz - 14), Color3.fromRGB(120, 60, 40), Enum.Material.Wood)
	part(snack, "SnackShelf", Vector3.new(12, 0.4, 2), CFrame.new(ox + 16, 4.4, oz - 15), DARK, Enum.Material.Metal)
	for i = 1, 6 do
		part(snack, "SnackItem", Vector3.new(1, 1.2, 1), CFrame.new(ox + 11 + i * 1.7, 5.2, oz - 15),
			Color3.fromHSV(i / 6, 0.7, 0.9), Enum.Material.SmoothPlastic)
	end
	local vend = part(snack, "VendingMachine", Vector3.new(3.4, 7, 2), CFrame.new(ox + 8.5, 3.5, oz - 16.5), Color3.fromRGB(30, 90, 140), Enum.Material.Metal)
	neon(snack, "VendGlow", Vector3.new(2.4, 4.4, 0.2), CFrame.new(ox + 8.5, 3.8, oz - 15.4), Color3.fromRGB(120, 220, 255))
	refs.snackFolder = snack

	-- purchase pads near entrance
	local function pad(name, dx, color, label)
		local p = part(cafe, name, Vector3.new(6, 0.7, 6), CFrame.new(ox + dx, 0.85, oz + 8), color, Enum.Material.Neon)
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "Prompt"
		prompt.ActionText = label
		prompt.ObjectText = name
		prompt.HoldDuration = 0.4
		prompt.Parent = p
		return p
	end
	refs.buyPad = pad("BuyStationPad", 6, Color3.fromRGB(20, 200, 120), "Buy Station")
	refs.collectPad = pad("CollectPad", 14, Color3.fromRGB(255, 200, 60), "Collect Register")
	return refs
end

-- station local grid position (3 rows x 6)
function CafeBuilder.StationPosition(origin, index)
	local col = (index - 1) % 6
	local row = math.floor((index - 1) / 6)
	return Vector3.new(origin.X - 17.5 + col * 7, 0.5, origin.Z - 12 + row * 7)
end

function CafeBuilder.BuildStation(cafeFolder, index, pos, tier)
	local g = Instance.new("Folder")
	g.Name = "Station" .. index
	g.Parent = cafeFolder
	local glow = TIER_COLORS[math.min(#TIER_COLORS, tier)]
	-- desk
	local desk = part(g, "Desk", Vector3.new(5.6, 0.35, 2.2), CFrame.new(pos + Vector3.new(0, 2.1, -0.9)), DARK, Enum.Material.Metal)
	part(g, "DeskLegL", Vector3.new(0.3, 2, 1.8), CFrame.new(pos + Vector3.new(-2.5, 1, -0.9)), DARK, Enum.Material.Metal)
	part(g, "DeskLegR", Vector3.new(0.3, 2, 1.8), CFrame.new(pos + Vector3.new(2.5, 1, -0.9)), DARK, Enum.Material.Metal)
	-- dual monitors with glowing screens
	for _, dx in ipairs({ -1.25, 1.25 }) do
		part(g, "Monitor", Vector3.new(2.2, 1.4, 0.16), CFrame.new(pos + Vector3.new(dx, 3.3, -1.6)), Color3.fromRGB(12, 13, 18), Enum.Material.Metal)
		neon(g, "Screen", Vector3.new(2, 1.15, 0.08), CFrame.new(pos + Vector3.new(dx, 3.3, -1.5)), glow)
	end
	part(g, "Keyboard", Vector3.new(2.4, 0.14, 0.8), CFrame.new(pos + Vector3.new(0, 2.35, -0.5)), Color3.fromRGB(20, 22, 30), Enum.Material.SmoothPlastic)
	neon(g, "KeyboardGlow", Vector3.new(2.3, 0.06, 0.7), CFrame.new(pos + Vector3.new(0, 2.44, -0.5)), glow)
	-- PC tower with RGB strip
	part(g, "PCTower", Vector3.new(1.1, 2.4, 2.2), CFrame.new(pos + Vector3.new(3.1, 1.7, -0.9)), Color3.fromRGB(16, 18, 24), Enum.Material.Metal)
	neon(g, "TowerGlow", Vector3.new(0.14, 2, 1.8), CFrame.new(pos + Vector3.new(3.68, 1.7, -0.9)), glow)
	-- gaming chair (the sit target marker)
	local chair = Instance.new("Seat")
	chair.Name = "Chair"
	chair.Anchored = true
	chair.Size = Vector3.new(2.2, 0.5, 2)
	chair.CFrame = CFrame.new(pos + Vector3.new(0, 1.1, 0.9))
	chair.Color = Color3.fromRGB(120, 30, 60)
	chair.Material = Enum.Material.SmoothPlastic
	chair.Parent = g
	part(g, "ChairBack", Vector3.new(2.2, 2.6, 0.4), CFrame.new(pos + Vector3.new(0, 2.4, 1.85)), Color3.fromRGB(120, 30, 60), Enum.Material.SmoothPlastic)
	neon(g, "ChairGlow", Vector3.new(1.8, 0.18, 0.1), CFrame.new(pos + Vector3.new(0, 3.4, 1.62)), glow)
	-- status light (green free / red broken / yellow busy handled by server)
	local status = neon(g, "StatusLight", Vector3.new(0.5, 0.5, 0.5), CFrame.new(pos + Vector3.new(-3, 4.4, -0.9)), Color3.fromRGB(60, 255, 120))
	local pl = Instance.new("PointLight")
	pl.Color = glow
	pl.Range = 7
	pl.Brightness = 0.7
	pl.Parent = status
	-- repair prompt (enabled only when broken)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "RepairPrompt"
	prompt.ActionText = "Repair"
	prompt.ObjectText = "Station " .. index
	prompt.Enabled = false
	prompt.Parent = g
	prompt.Adornee = g:FindFirstChild("Desk")
	return { folder = g, chair = chair, status = status, glowColor = glow, pos = pos, repairPrompt = prompt }
end

-- ============ PEOPLE (articulated part rig, animated by server) ============
local SKIN = { Color3.fromRGB(232, 190, 155), Color3.fromRGB(190, 140, 105), Color3.fromRGB(140, 95, 65), Color3.fromRGB(250, 215, 180) }
local SHIRT = { Color3.fromRGB(230, 80, 80), Color3.fromRGB(70, 140, 255), Color3.fromRGB(80, 210, 130), Color3.fromRGB(255, 190, 60), Color3.fromRGB(170, 90, 255), Color3.fromRGB(255, 120, 180) }

function CafeBuilder.BuildPerson(parent, name, isStaff)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	local skin = SKIN[math.random(1, #SKIN)]
	local shirt = isStaff and Color3.fromRGB(0, 170, 140) or SHIRT[math.random(1, #SHIRT)]
	local pants = Color3.fromRGB(math.random(30, 70), math.random(30, 70), math.random(45, 90))
	local function pp(n, size, color)
		local p = part(model, n, size, CFrame.new(), color, Enum.Material.SmoothPlastic)
		p.CanCollide = false
		return p
	end
	local rig = {}
	rig.Torso = pp("Torso", Vector3.new(2.05, 2.3, 1.05), shirt)
	rig.Head = pp("Head", Vector3.new(1.45, 1.45, 1.35), skin)
	rig.Hair = pp("Hair", Vector3.new(1.55, 0.45, 1.45), Color3.fromRGB(math.random(25, 80), math.random(18, 55), math.random(10, 35)))
	rig.ArmL = pp("ArmL", Vector3.new(0.62, 2.1, 0.7), shirt)
	rig.ArmR = pp("ArmR", Vector3.new(0.62, 2.1, 0.7), shirt)
	rig.LegL = pp("LegL", Vector3.new(0.78, 2.1, 0.85), pants)
	rig.LegR = pp("LegR", Vector3.new(0.78, 2.1, 0.85), pants)
	if isStaff then
		rig.Cap = pp("Cap", Vector3.new(1.6, 0.3, 1.6), Color3.fromRGB(0, 120, 100))
	end
	-- floating name
	local gui = Instance.new("BillboardGui")
	gui.Name = "NameGui"
	gui.Size = UDim2.fromOffset(180, 44)
	gui.StudsOffset = Vector3.new(0, 3.6, 0)
	gui.LightInfluence = 0
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.Font = Enum.Font.GothamBold
	l.TextSize = 20
	l.TextColor3 = Color3.fromRGB(255, 255, 255)
	l.TextStrokeTransparency = 0.4
	l.Text = name
	l.Parent = gui
	gui.Parent = rig.Head
	return { model = model, rig = rig, cap = rig.Cap }
end

-- Pose the rig. cf = torso CFrame. phase = walk swing phase.
-- sitting: legs bent forward, torso lower handled by caller cf.
function CafeBuilder.Pose(person, cf, phase, sitting)
	local rig = person.rig
	rig.Torso.CFrame = cf
	rig.Head.CFrame = cf * CFrame.new(0, 1.95, 0)
	rig.Hair.CFrame = cf * CFrame.new(0, 2.72, 0)
	if rig.Cap then rig.Cap.CFrame = cf * CFrame.new(0, 2.62, 0) end
	local swing = math.sin(phase) * 0.55
	if sitting then swing = 0 end
	-- arms swing from shoulders
	rig.ArmL.CFrame = cf * CFrame.new(-1.35, 0.95, 0) * CFrame.Angles(swing, 0, 0) * CFrame.new(0, -1.05, 0)
	rig.ArmR.CFrame = cf * CFrame.new(1.35, 0.95, 0) * CFrame.Angles(-swing, 0, 0) * CFrame.new(0, -1.05, 0)
	if sitting then
		rig.LegL.CFrame = cf * CFrame.new(-0.52, -1.1, 0) * CFrame.Angles(math.rad(-85), 0, 0) * CFrame.new(0, -0.95, 0)
		rig.LegR.CFrame = cf * CFrame.new(0.52, -1.1, 0) * CFrame.Angles(math.rad(-85), 0, 0) * CFrame.new(0, -0.95, 0)
	else
		rig.LegL.CFrame = cf * CFrame.new(-0.52, -1.1, 0) * CFrame.Angles(-swing, 0, 0) * CFrame.new(0, -1.05, 0)
		rig.LegR.CFrame = cf * CFrame.new(0.52, -1.1, 0) * CFrame.Angles(swing, 0, 0) * CFrame.new(0, -1.05, 0)
	end
end

return CafeBuilder
