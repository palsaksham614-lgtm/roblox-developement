-- PeopleBuilder: articulated part-based people (customers & staff)
-- with accessories. The server animation loop poses them every frame:
-- walk swing, bob, sitting pose. No Humanoid needed.
local PeopleBuilder = {}

local function part(parent, name, size, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = CFrame.new()
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.CanCollide = false
	p.Parent = parent
	return p
end

local SKIN = { Color3.fromRGB(232, 190, 155), Color3.fromRGB(190, 140, 105), Color3.fromRGB(140, 95, 65), Color3.fromRGB(250, 215, 180) }
local SHIRT = { Color3.fromRGB(230, 80, 80), Color3.fromRGB(70, 140, 255), Color3.fromRGB(80, 210, 130), Color3.fromRGB(255, 190, 60), Color3.fromRGB(170, 90, 255), Color3.fromRGB(255, 120, 180), Color3.fromRGB(40, 200, 210) }
local HAIR_STYLE = { "Flat", "Spiky", "Bun", "Cap", "Mohawk" }

function PeopleBuilder.BuildPerson(parent, name, isStaff)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	local skin = SKIN[math.random(1, #SKIN)]
	local shirt = isStaff and Color3.fromRGB(0, 170, 140) or SHIRT[math.random(1, #SHIRT)]
	local pants = Color3.fromRGB(math.random(30, 70), math.random(30, 70), math.random(45, 95))
	local hairColor = Color3.fromRGB(math.random(20, 90), math.random(15, 60), math.random(8, 40))
	local rig = {}
	rig.Torso = part(model, "Torso", Vector3.new(2.05, 2.3, 1.05), shirt)
	-- shirt pocket stripe so torsos do not read as plain blocks
	rig.Stripe = part(model, "Stripe", Vector3.new(2.1, 0.35, 1.1), Color3.fromRGB(255, 255, 255))
	rig.Head = part(model, "Head", Vector3.new(1.45, 1.45, 1.35), skin)
	rig.EyeL = part(model, "EyeL", Vector3.new(0.16, 0.22, 0.08), Color3.fromRGB(15, 15, 18))
	rig.EyeR = part(model, "EyeR", Vector3.new(0.16, 0.22, 0.08), Color3.fromRGB(15, 15, 18))
	rig.Smile = part(model, "Smile", Vector3.new(0.55, 0.09, 0.08), Color3.fromRGB(120, 60, 50))
	rig.ArmL = part(model, "ArmL", Vector3.new(0.62, 2.1, 0.7), shirt)
	rig.ArmR = part(model, "ArmR", Vector3.new(0.62, 2.1, 0.7), shirt)
	rig.HandL = part(model, "HandL", Vector3.new(0.58, 0.55, 0.62), skin)
	rig.HandR = part(model, "HandR", Vector3.new(0.58, 0.55, 0.62), skin)
	rig.LegL = part(model, "LegL", Vector3.new(0.78, 2.1, 0.85), pants)
	rig.LegR = part(model, "LegR", Vector3.new(0.78, 2.1, 0.85), pants)
	rig.ShoeL = part(model, "ShoeL", Vector3.new(0.84, 0.35, 1.15), Color3.fromRGB(25, 26, 34))
	rig.ShoeR = part(model, "ShoeR", Vector3.new(0.84, 0.35, 1.15), Color3.fromRGB(25, 26, 34))

	local style = isStaff and "Cap" or HAIR_STYLE[math.random(1, #HAIR_STYLE)]
	if style == "Flat" then
		rig.Hair = part(model, "Hair", Vector3.new(1.55, 0.45, 1.45), hairColor)
	elseif style == "Spiky" then
		rig.Hair = part(model, "Hair", Vector3.new(1.5, 0.7, 1.4), hairColor)
		rig.Spike = part(model, "Spike", Vector3.new(0.5, 0.55, 1.2), hairColor)
	elseif style == "Bun" then
		rig.Hair = part(model, "Hair", Vector3.new(1.55, 0.4, 1.45), hairColor)
		rig.Bun = part(model, "Bun", Vector3.new(0.62, 0.62, 0.62), hairColor, Enum.Material.SmoothPlastic)
		rig.Bun.Shape = Enum.PartType.Ball
	elseif style == "Mohawk" then
		rig.Hair = part(model, "Hair", Vector3.new(0.45, 0.8, 1.45), Color3.fromRGB(255, 70, 160))
	else -- Cap
		rig.Hair = part(model, "Hair", Vector3.new(1.58, 0.28, 1.5), isStaff and Color3.fromRGB(0, 120, 100) or hairColor)
		rig.CapBrim = part(model, "CapBrim", Vector3.new(1.5, 0.14, 0.8), rig.Hair.Color)
	end
	if isStaff then
		rig.Badge = part(model, "Badge", Vector3.new(0.4, 0.5, 0.1), Color3.fromRGB(255, 220, 90), Enum.Material.Neon)
	end

	local gui = Instance.new("BillboardGui")
	gui.Name = "NameGui"
	gui.Size = UDim2.fromOffset(190, 46)
	gui.StudsOffset = Vector3.new(0, 3.8, 0)
	gui.LightInfluence = 0
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.Font = Enum.Font.GothamBold
	l.TextSize = 20
	l.TextColor3 = Color3.fromRGB(255, 255, 255)
	l.TextStrokeTransparency = 0.35
	l.Text = (isStaff and "⭐ " or "") .. name
	l.Parent = gui
	gui.Parent = rig.Head
	return { model = model, rig = rig }
end

function PeopleBuilder.Pose(person, cf, phase, sitting)
	local rig = person.rig
	local swing = sitting and 0 or math.sin(phase) * 0.55
	rig.Torso.CFrame = cf
	rig.Stripe.CFrame = cf * CFrame.new(0, 0.55, 0)
	rig.Head.CFrame = cf * CFrame.new(0, 1.95, 0)
	rig.EyeL.CFrame = cf * CFrame.new(-0.32, 2.02, -0.69)
	rig.EyeR.CFrame = cf * CFrame.new(0.32, 2.02, -0.69)
	rig.Smile.CFrame = cf * CFrame.new(0, 1.68, -0.69)
	if rig.Hair then
		local hy = rig.Hair.Name == "Hair" and 2.78 or 2.78
		rig.Hair.CFrame = cf * CFrame.new(0, hy, 0)
	end
	if rig.Spike then rig.Spike.CFrame = cf * CFrame.new(0, 3.35, 0) end
	if rig.Bun then rig.Bun.CFrame = cf * CFrame.new(0, 3.15, 0.45) end
	if rig.CapBrim then rig.CapBrim.CFrame = cf * CFrame.new(0, 2.78, -0.95) end
	if rig.Badge then rig.Badge.CFrame = cf * CFrame.new(0.6, 0.35, -0.56) end
	-- arms from shoulders, hands follow
	rig.ArmL.CFrame = cf * CFrame.new(-1.35, 0.95, 0) * CFrame.Angles(swing, 0, 0) * CFrame.new(0, -1.05, 0)
	rig.ArmR.CFrame = cf * CFrame.new(1.35, 0.95, 0) * CFrame.Angles(-swing, 0, 0) * CFrame.new(0, -1.05, 0)
	rig.HandL.CFrame = cf * CFrame.new(-1.35, 0.95, 0) * CFrame.Angles(swing, 0, 0) * CFrame.new(0, -2.3, 0)
	rig.HandR.CFrame = cf * CFrame.new(1.35, 0.95, 0) * CFrame.Angles(-swing, 0, 0) * CFrame.new(0, -2.3, 0)
	if sitting then
		rig.LegL.CFrame = cf * CFrame.new(-0.52, -1.1, 0) * CFrame.Angles(math.rad(-85), 0, 0) * CFrame.new(0, -0.95, 0)
		rig.LegR.CFrame = cf * CFrame.new(0.52, -1.1, 0) * CFrame.Angles(math.rad(-85), 0, 0) * CFrame.new(0, -0.95, 0)
		rig.ShoeL.CFrame = cf * CFrame.new(-0.52, -1.55, -1.75)
		rig.ShoeR.CFrame = cf * CFrame.new(0.52, -1.55, -1.75)
		-- hands rest toward the keyboard
		rig.HandL.CFrame = cf * CFrame.new(-0.8, -0.5, -1.15)
		rig.HandR.CFrame = cf * CFrame.new(0.8, -0.5, -1.15)
	else
		rig.LegL.CFrame = cf * CFrame.new(-0.52, -1.1, 0) * CFrame.Angles(-swing, 0, 0) * CFrame.new(0, -1.05, 0)
		rig.LegR.CFrame = cf * CFrame.new(0.52, -1.1, 0) * CFrame.Angles(swing, 0, 0) * CFrame.new(0, -1.05, 0)
		rig.ShoeL.CFrame = cf * CFrame.new(-0.52, -1.1, 0) * CFrame.Angles(-swing, 0, 0) * CFrame.new(0, -2.25, -0.12)
		rig.ShoeR.CFrame = cf * CFrame.new(0.52, -1.1, 0) * CFrame.Angles(swing, 0, 0) * CFrame.new(0, -2.25, -0.12)
	end
end

return PeopleBuilder
