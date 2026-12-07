-- ================================================================
--  HUNTED BY THE AI - PART 1  (SINGLE DOWNLOAD FILE)
-- ================================================================
--  This ONE file contains TWO scripts. Do NOT paste the whole
--  file into one place. Copy each section separately:
--
--  SECTION A (below) -> Script       in ServerScriptService
--  SECTION B (further down) -> LocalScript in
--                              StarterPlayer > StarterPlayerScripts
--
--  Full steps are at the top of each section.
-- ================================================================

-- ================================================================
--  SECTION A : SERVER SCRIPT
--  1. Select everything BETWEEN the SECTION A start/end lines
--  2. In Studio: ServerScriptService -> + -> Script
--  3. Delete the default line, paste
-- ================================================================
-- SECTION A START
-- ============================================================
-- HUNTED BY THE AI - PART 1 (SERVER)
-- Put this in: ServerScriptService (as a Script)
-- Builds: Lobby + sealed Facility zone, game states, pads.
-- Game states: Lobby -> Countdown -> InFacility -> Return
-- ============================================================

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

-- ---------- Synced game state ----------
local stateFolder = ReplicatedStorage:FindFirstChild("HuntedState")
if not stateFolder then
	stateFolder = Instance.new("Folder")
	stateFolder.Name = "HuntedState"
	stateFolder.Parent = ReplicatedStorage
end

local function getOrCreate(className, name, parent)
	local v = parent:FindFirstChild(name)
	if not v then
		v = Instance.new(className)
		v.Name = name
		v.Parent = parent
	end
	return v
end

local gameState = getOrCreate("StringValue", "GameState", stateFolder)
gameState.Value = "Lobby"
local countdownVal = getOrCreate("IntValue", "Countdown", stateFolder)
countdownVal.Value = 0
local elapsedVal = getOrCreate("IntValue", "Elapsed", stateFolder)
elapsedVal.Value = 0

local remotes = getOrCreate("Folder", "HuntedRemotes", ReplicatedStorage)
local requestStart = getOrCreate("RemoteEvent", "RequestStart", remotes)
local requestReturn = getOrCreate("RemoteEvent", "RequestReturn", remotes)

-- ---------- Lighting / mood ----------
Lighting.ClockTime = 0.2
Lighting.Brightness = 1.2
Lighting.Ambient = Color3.fromRGB(25, 28, 38)
Lighting.FogColor = Color3.fromRGB(8, 10, 16)
Lighting.FogStart = 40
Lighting.FogEnd = 160

if not Lighting:FindFirstChild("HuntedAtmosphere") then
	local atmo = Instance.new("Atmosphere")
	atmo.Name = "HuntedAtmosphere"
	atmo.Density = 0.45
	atmo.Color = Color3.fromRGB(140, 160, 190)
	atmo.Parent = Lighting
end
if not Lighting:FindFirstChild("HuntedBloom") then
	local bloom = Instance.new("BloomEffect")
	bloom.Name = "HuntedBloom"
	bloom.Intensity = 0.6
	bloom.Size = 24
	bloom.Parent = Lighting
end

-- ---------- Build helpers ----------
local buildRoot = Workspace:FindFirstChild("HuntedBuild")
if buildRoot then
	buildRoot:Destroy()
end
buildRoot = Instance.new("Folder")
buildRoot.Name = "HuntedBuild"
buildRoot.Parent = Workspace

local function part(parent, name, size, cframe, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Parent = parent
	return p
end

local function sign(parent, name, pos, lookAt, size, text, textColor)
	local post = part(parent, name, size, CFrame.lookAt(pos, lookAt),
		Color3.fromRGB(16, 18, 26), Enum.Material.SmoothPlastic)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.Parent = post
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(0.94, 0.94)
	label.Position = UDim2.fromScale(0.03, 0.03)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = textColor
	label.Text = text
	label.Parent = gui
	return post
end

local DARK = Color3.fromRGB(38, 40, 50)
local FLOOR = Color3.fromRGB(52, 54, 66)
local TEAL = Color3.fromRGB(0, 255, 190)
local RED = Color3.fromRGB(255, 70, 70)

-- ---------- LOBBY (at world origin) ----------
local lobby = Instance.new("Folder")
lobby.Name = "Lobby"
lobby.Parent = buildRoot

part(lobby, "LobbyFloor", Vector3.new(90, 1, 90), CFrame.new(0, -0.5, 0), FLOOR, Enum.Material.Concrete)

local spawn = Instance.new("SpawnLocation")
spawn.Name = "LobbySpawn"
spawn.Anchored = true
spawn.Size = Vector3.new(8, 1, 8)
spawn.CFrame = CFrame.new(0, 0.5, 12)
spawn.Color = Color3.fromRGB(30, 90, 60)
spawn.Material = Enum.Material.Neon
spawn.Neutral = true
spawn.Parent = lobby

sign(lobby, "TitleSign", Vector3.new(0, 11, -20), Vector3.new(0, 11, 0),
	Vector3.new(34, 10, 1), "HUNTED BY THE AI\nThe game remembers how you run.", TEAL)

sign(lobby, "InfoSignLeft", Vector3.new(-22, 5, -12), Vector3.new(0, 5, 0),
	Vector3.new(16, 7, 1), "HOW TO PLAY\nStep on the green pad.\nExplore the facility.\nFind a way out...", Color3.fromRGB(220, 225, 235))

sign(lobby, "InfoSignRight", Vector3.new(22, 5, -12), Vector3.new(0, 5, 0),
	Vector3.new(16, 7, 1), "WARNING\nSomeone died here.\nEveryone blames a man.\nEveryone is wrong.", RED)

local playPad = part(lobby, "PlayPad", Vector3.new(10, 1, 10), CFrame.new(0, 0.5, -6),
	Color3.fromRGB(20, 200, 120), Enum.Material.Neon)
local playLight = Instance.new("PointLight")
playLight.Color = Color3.fromRGB(20, 255, 150)
playLight.Range = 18
playLight.Parent = playPad

-- benches + pillars + light strips
for _, x in ipairs({ -18, 18 }) do
	for _, z in ipairs({ 2, 16 }) do
		part(lobby, "Bench", Vector3.new(8, 1, 2), CFrame.new(x, 0.5, z), DARK, Enum.Material.Metal)
		part(lobby, "BenchLeg", Vector3.new(7, 1, 1), CFrame.new(x, -0, z) * CFrame.new(0, 0, 0), DARK, Enum.Material.Metal)
	end
	local pillar = part(lobby, "Pillar", Vector3.new(2, 18, 2), CFrame.new(x, 9, -18), DARK, Enum.Material.Metal)
	local strip = part(lobby, "LightStrip", Vector3.new(0.4, 14, 0.4), CFrame.new(x, 9, -16.8), TEAL, Enum.Material.Neon)
	strip.CanCollide = false
	local pl = Instance.new("PointLight")
	pl.Color = TEAL
	pl.Range = 22
	pl.Parent = pillar
end

-- ---------- FACILITY (sealed preview zone, x = 300) ----------
local FX = 300
local facility = Instance.new("Folder")
facility.Name = "Facility"
facility.Parent = buildRoot

part(facility, "FacilityFloor", Vector3.new(24, 1, 100), CFrame.new(FX, -0.5, -10), FLOOR, Enum.Material.Concrete)
part(facility, "WallLeft", Vector3.new(1, 12, 100), CFrame.new(FX - 12, 6, -10), DARK, Enum.Material.Concrete)
part(facility, "WallRight", Vector3.new(1, 12, 100), CFrame.new(FX + 12, 6, -10), DARK, Enum.Material.Concrete)
part(facility, "Ceiling", Vector3.new(24, 1, 100), CFrame.new(FX, 12.5, -10), DARK, Enum.Material.Concrete)

-- holding cells (left wall)
for i = 0, 3 do
	local z = 18 - i * 18
	part(facility, "CellDoor", Vector3.new(0.6, 8, 6), CFrame.new(FX - 11.4, 4, z),
		Color3.fromRGB(70, 74, 88), Enum.Material.Metal)
	sign(facility, "CellSign" .. i, Vector3.new(FX - 10.8, 8.5, z), Vector3.new(FX, 8.5, z),
		Vector3.new(6, 2, 0.3), "CELL " .. (i + 1), Color3.fromRGB(200, 205, 220))
end

local facilitySpawn = part(facility, "FacilitySpawn", Vector3.new(8, 1, 8), CFrame.new(FX, 0.5, 32),
	Color3.fromRGB(30, 90, 60), Enum.Material.Neon)

local returnPad = part(facility, "ReturnPad", Vector3.new(8, 1, 8), CFrame.new(FX, 0.5, 22),
	Color3.fromRGB(200, 60, 60), Enum.Material.Neon)

-- sealed lab door at the far end
part(facility, "LabDoor", Vector3.new(14, 11, 1), CFrame.new(FX, 5.5, -58),
	Color3.fromRGB(80, 30, 34), Enum.Material.Metal)
sign(facility, "LabSign", Vector3.new(FX, 9, -56.5), Vector3.new(FX, 9, 0),
	Vector3.new(14, 3, 0.3), "SEALED LAB - PART 2 OPENS THIS", RED)

sign(facility, "FacilitySign", Vector3.new(FX, 7, 40), Vector3.new(FX, 7, 0),
	Vector3.new(20, 6, 1), "ORION FACILITY\nYou were never supposed to leave.", Color3.fromRGB(220, 225, 235))

-- flickering facility lamp
local lamp = part(facility, "FlickerLamp", Vector3.new(6, 0.4, 2), CFrame.new(FX, 11.8, 0),
	Color3.fromRGB(255, 240, 200), Enum.Material.Neon)
lamp.CanCollide = false
local lampLight = Instance.new("PointLight")
lampLight.Color = Color3.fromRGB(255, 240, 200)
lampLight.Range = 30
lampLight.Brightness = 2
lampLight.Parent = lamp

task.spawn(function()
	while lampLight.Parent do
		lampLight.Enabled = math.random() > 0.25
		lamp.Transparency = lampLight.Enabled and 0 or 0.7
		task.wait(0.08 + math.random() * 0.35)
	end
end)

-- ---------- Game flow ----------
local starting = false

local function teleportAll(targetCFrame)
	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root then
			root.CFrame = targetCFrame + Vector3.new(0, 3, 0)
		end
	end
end

local function startRun()
	if starting or gameState.Value ~= "Lobby" then
		return
	end
	starting = true
	gameState.Value = "Countdown"
	for t = 5, 1, -1 do
		countdownVal.Value = t
		task.wait(1)
	end
	countdownVal.Value = 0
	elapsedVal.Value = 0
	gameState.Value = "InFacility"
	teleportAll(facilitySpawn.CFrame)
	for _, player in ipairs(Players:GetPlayers()) do
		local stats = player:FindFirstChild("leaderstats")
		local runs = stats and stats:FindFirstChild("Runs")
		if runs then
			runs.Value = runs.Value + 1
		end
	end
	starting = false
	task.spawn(function()
		while gameState.Value == "InFacility" do
			task.wait(1)
			if gameState.Value == "InFacility" then
				elapsedVal.Value = elapsedVal.Value + 1
			end
		end
	end)
	print("[Part1] Run started")
end

local function returnToLobby()
	if gameState.Value == "Lobby" then
		return
	end
	gameState.Value = "Lobby"
	countdownVal.Value = 0
	elapsedVal.Value = 0
	teleportAll(spawn.CFrame)
	print("[Part1] Returned to lobby")
end

requestStart.OnServerEvent:Connect(startRun)
requestReturn.OnServerEvent:Connect(returnToLobby)

local padDebounce = false
playPad.Touched:Connect(function(hit)
	if padDebounce then
		return
	end
	if hit.Parent and hit.Parent:FindFirstChild("Humanoid") then
		padDebounce = true
		startRun()
		task.wait(2)
		padDebounce = false
	end
end)

returnPad.Touched:Connect(function(hit)
	if hit.Parent and hit.Parent:FindFirstChild("Humanoid") then
		returnToLobby()
	end
end)

-- ---------- leaderstats ----------
Players.PlayerAdded:Connect(function(player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local runs = Instance.new("IntValue")
	runs.Name = "Runs"
	runs.Value = 0
	runs.Parent = stats
	local escapes = Instance.new("IntValue")
	escapes.Name = "Escapes"
	escapes.Value = 0
	escapes.Parent = stats
	stats.Parent = player
end)

print("[Part1] Hunted By The AI - Part 1 loaded. State = Lobby")
-- SECTION A END

-- ================================================================
--  SECTION B : CLIENT / UI SCRIPT
--  1. Select everything BETWEEN the SECTION B start/end lines
--  2. In Studio: StarterPlayer -> StarterPlayerScripts
--     -> + -> LocalScript   (must be LocalScript!)
--  3. Delete the default line, paste
-- ================================================================
-- SECTION B START
-- ============================================================
-- HUNTED BY THE AI - PART 1 (CLIENT / UI)
-- Put this in: StarterPlayer -> StarterPlayerScripts
--   (as a LocalScript)
-- Builds all UI in code: title, state, countdown, timer,
-- operator subtitle, PLAY / RETURN buttons.
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local stateFolder = ReplicatedStorage:WaitForChild("HuntedState")
local gameState = stateFolder:WaitForChild("GameState")
local countdownVal = stateFolder:WaitForChild("Countdown")
local elapsedVal = stateFolder:WaitForChild("Elapsed")
local remotes = ReplicatedStorage:WaitForChild("HuntedRemotes")
local requestStart = remotes:WaitForChild("RequestStart")
local requestReturn = remotes:WaitForChild("RequestReturn")

-- ---------- UI build ----------
local gui = Instance.new("ScreenGui")
gui.Name = "HuntedUI"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local function label(parent, name, size, pos, textSize, color)
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.Size = size
	l.Position = pos
	l.Font = Enum.Font.GothamBold
	l.TextSize = textSize
	l.TextColor3 = color
	l.TextStrokeTransparency = 0.5
	l.Parent = parent
	return l
end

local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.BackgroundColor3 = Color3.fromRGB(10, 12, 20)
topBar.BackgroundTransparency = 0.35
topBar.BorderSizePixel = 0
topBar.Size = UDim2.new(1, 0, 0, 64)
topBar.Parent = gui

local titleLabel = label(topBar, "Title", UDim2.new(0.6, 0, 0, 34), UDim2.new(0.02, 0, 0, 2), 26, Color3.fromRGB(0, 255, 190))
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Text = "HUNTED BY THE AI"

local stateLabel = label(topBar, "State", UDim2.new(0.6, 0, 0, 24), UDim2.new(0.02, 0, 0, 36), 16, Color3.fromRGB(220, 225, 235))
stateLabel.TextXAlignment = Enum.TextXAlignment.Left
stateLabel.Text = "LOBBY"

local timerLabel = label(topBar, "Timer", UDim2.new(0.35, 0, 0, 40), UDim2.new(0.63, 0, 0, 12), 24, Color3.fromRGB(255, 255, 255))
timerLabel.TextXAlignment = Enum.TextXAlignment.Right
timerLabel.Text = "LOBBY"

local countdownLabel = label(gui, "Countdown", UDim2.new(0.6, 0, 0, 120), UDim2.new(0.2, 0, 0.35, 0), 96, Color3.fromRGB(0, 255, 190))
countdownLabel.Text = ""

local subtitle = label(gui, "Subtitle", UDim2.new(0.9, 0, 0, 40), UDim2.new(0.05, 0, 0.78, 0), 20, Color3.fromRGB(160, 255, 225))
subtitle.Text = "OPERATOR: Welcome, subject. Step on the green pad when ready."

local function makeButton(name, text, pos, color)
	local b = Instance.new("TextButton")
	b.Name = name
	b.Size = UDim2.new(0, 220, 0, 56)
	b.Position = pos
	b.BackgroundColor3 = color
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBold
	b.TextSize = 22
	b.TextColor3 = Color3.fromRGB(8, 10, 14)
	b.Text = text
	b.Parent = gui
	return b
end

local playButton = makeButton("PlayButton", "ENTER FACILITY", UDim2.new(0.5, -110, 0.86, 0), Color3.fromRGB(20, 220, 130))
local returnButton = makeButton("ReturnButton", "RETURN TO LOBBY", UDim2.new(0.5, -110, 0.86, 0), Color3.fromRGB(255, 90, 90))

playButton.MouseButton1Click:Connect(function()
	requestStart:FireServer()
end)
returnButton.MouseButton1Click:Connect(function()
	requestReturn:FireServer()
end)

-- ---------- UI updates ----------
local function fmtTime(sec)
	local m = math.floor(sec / 60)
	local s = sec % 60
	return string.format("%02d:%02d", m, s)
end

local function refresh()
	local state = gameState.Value
	stateLabel.Text = string.upper(state)
	if state == "Lobby" then
		timerLabel.Text = "LOBBY"
		subtitle.Text = "OPERATOR: Welcome, subject. Step on the green pad when ready."
		playButton.Visible = true
		returnButton.Visible = false
	elseif state == "Countdown" then
		timerLabel.Text = "STARTING..."
		subtitle.Text = "OPERATOR: Good. Walk into the light. Do not run. Yet."
		playButton.Visible = false
		returnButton.Visible = false
	else
		timerLabel.Text = "TIME " .. fmtTime(elapsedVal.Value)
		subtitle.Text = "OPERATOR: Explore. Learn. I will be watching."
		playButton.Visible = false
		returnButton.Visible = true
	end
	if countdownVal.Value > 0 then
		countdownLabel.Text = tostring(countdownVal.Value)
	else
		countdownLabel.Text = ""
	end
end

gameState.Changed:Connect(refresh)
countdownVal.Changed:Connect(refresh)
elapsedVal.Changed:Connect(refresh)
refresh()

print("[Part1] Hunted UI loaded")
-- SECTION B END
