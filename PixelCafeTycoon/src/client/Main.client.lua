-- ============================================================
-- PIXEL CAFE TYCOON - CLIENT (UI)
-- Top resource bar, action buttons, shop/management panel,
-- toast notifications. All money decisions happen server-side.
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local remotes = ReplicatedStorage:WaitForChild("CafeRemotes")
local actionRemote = remotes:WaitForChild("Action")
local notifyRemote = remotes:WaitForChild("Notify")
local getStateRemote = remotes:WaitForChild("GetState")

local gui = Instance.new("ScreenGui")
gui.Name = "CafeUI"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local function mkLabel(parent, size, pos, textSize, color, bgTransparency)
	local l = Instance.new("TextLabel")
	l.BackgroundColor3 = Color3.fromRGB(10, 12, 20)
	l.BackgroundTransparency = bgTransparency or 0.3
	l.BorderSizePixel = 0
	l.Size = size
	l.Position = pos
	l.Font = Enum.Font.GothamBold
	l.TextSize = textSize
	l.TextWrapped = true
	l.TextColor3 = color
	l.Parent = parent
	return l
end

-- top bar
local topBar = Instance.new("Frame")
topBar.BackgroundColor3 = Color3.fromRGB(10, 12, 20)
topBar.BackgroundTransparency = 0.25
topBar.BorderSizePixel = 0
topBar.Size = UDim2.new(1, 0, 0, 92)
topBar.Parent = gui

local title = mkLabel(topBar, UDim2.new(0.5, 0, 0, 28), UDim2.new(0.015, 0, 0, 4), 22, Color3.fromRGB(0, 255, 200), 1)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "PIXEL CAFE TYCOON"

local cashLabel = mkLabel(topBar, UDim2.new(0.62, 0, 0, 26), UDim2.new(0.015, 0, 0, 32), 20, Color3.fromRGB(255, 220, 100), 1)
cashLabel.TextXAlignment = Enum.TextXAlignment.Left
cashLabel.Text = "Cash: ..."

local infoLabel = mkLabel(topBar, UDim2.new(0.62, 0, 0, 24), UDim2.new(0.015, 0, 0, 58), 15, Color3.fromRGB(210, 220, 235), 1)
infoLabel.TextXAlignment = Enum.TextXAlignment.Left
infoLabel.Text = "Loading cafe..."

-- toast
local toast = mkLabel(gui, UDim2.new(0.8, 0, 0, 44), UDim2.new(0.1, 0, 0.16, 0), 20, Color3.fromRGB(255, 235, 160), 0.25)
toast.Text = ""
toast.Visible = false
local toastToken = 0
local function showToast(text, seconds)
	toastToken = toastToken + 1
	local my = toastToken
	toast.Text = text
	toast.Visible = true
	task.delay(seconds or 4, function()
		if toastToken == my then toast.Visible = false end
	end)
end

-- buttons
local function mkButton(text, pos, color)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 168, 0, 46)
	b.Position = pos
	b.BackgroundColor3 = color
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBold
	b.TextSize = 17
	b.TextWrapped = true
	b.TextColor3 = Color3.fromRGB(8, 10, 14)
	b.Text = text
	b.Parent = gui
	return b
end

local collectBtn = mkButton("COLLECT", UDim2.new(1, -185, 0, 12), Color3.fromRGB(255, 200, 60))
collectBtn.MouseButton1Click:Connect(function() actionRemote:FireServer("Collect") end)

local shopBtn = mkButton("MANAGE CAFE", UDim2.new(1, -185, 0, 66), Color3.fromRGB(0, 255, 200))
local dailyBtn = mkButton("DAILY", UDim2.new(0.5, -184, 1, -58), Color3.fromRGB(255, 150, 90))
dailyBtn.MouseButton1Click:Connect(function() actionRemote:FireServer("Daily") end)
local rebirthBtn = mkButton("REBIRTH", UDim2.new(0.5, -8, 1, -58), Color3.fromRGB(200, 140, 255))
rebirthBtn.MouseButton1Click:Connect(function() actionRemote:FireServer("Rebirth") end)

-- management panel
local panel = Instance.new("Frame")
panel.BackgroundColor3 = Color3.fromRGB(12, 14, 24)
panel.BackgroundTransparency = 0.08
panel.BorderSizePixel = 0
panel.Size = UDim2.new(0, 460, 0, 430)
panel.Position = UDim2.new(1, -476, 0, 168)
panel.Visible = false
panel.Parent = gui

local panelTitle = mkLabel(panel, UDim2.new(0.92, 0, 0, 34), UDim2.new(0.04, 0, 0, 8), 21, Color3.fromRGB(0, 255, 200), 1)
panelTitle.Text = "CAFE MANAGEMENT"

local rowsHolder = Instance.new("Frame")
rowsHolder.BackgroundTransparency = 1
rowsHolder.Size = UDim2.new(0.94, 0, 0, 360)
rowsHolder.Position = UDim2.new(0.03, 0, 0, 48)
rowsHolder.Parent = panel

local currentState = {}
local function actionRow(y, labelText, costText, actionName, ownedText)
	local row = Instance.new("Frame")
	row.BackgroundColor3 = Color3.fromRGB(22, 25, 38)
	row.BackgroundTransparency = 0.2
	row.BorderSizePixel = 0
	row.Size = UDim2.new(1, 0, 0, 52)
	row.Position = UDim2.new(0, 0, 0, y)
	row.Parent = rowsHolder

	local lab = mkLabel(row, UDim2.new(0.66, 0, 0, 24), UDim2.new(0.03, 0, 0, 3), 15, Color3.fromRGB(240, 244, 250), 1)
	lab.TextXAlignment = Enum.TextXAlignment.Left
	lab.Text = labelText
	local cost = mkLabel(row, UDim2.new(0.66, 0, 0, 20), UDim2.new(0.03, 0, 0, 27), 13, Color3.fromRGB(255, 220, 100), 1)
	cost.TextXAlignment = Enum.TextXAlignment.Left
	cost.Text = costText

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.28, 0, 0, 36)
	btn.Position = UDim2.new(0.7, 0, 0, 8)
	btn.BackgroundColor3 = ownedText and Color3.fromRGB(90, 96, 110) or Color3.fromRGB(20, 200, 120)
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 14
	btn.TextColor3 = Color3.fromRGB(8, 10, 14)
	btn.Text = ownedText or "BUY"
	btn.Parent = row
	if not ownedText then
		btn.MouseButton1Click:Connect(function()
			actionRemote:FireServer(actionName)
			task.delay(0.4, function() refreshPanel() end)
		end)
	end
	return row
end

function refreshPanel()
	if not panel.Visible then return end
	for _, c in ipairs(rowsHolder:GetChildren()) do c:Destroy() end
	local s = currentState
	if not s.Cash then return end
	local y = 0
	local function add(label, cost, action, owned)
		actionRow(y, label, cost, action, owned)
		y = y + 58
	end
	add("Buy Gaming Station (" .. tostring(s.stations) .. "/" .. tostring(s.maxStations) .. ")", s.costStation .. " Cash", "BuyStation", nil)
	add("Upgrade All PCs (Tier " .. tostring(s.tier) .. "/7)", s.costUpgrade .. " Cash", "Upgrade", s.tier >= 7 and "MAX" or nil)
	add("Expand Cafe (+6 station slots)", s.costExpand .. " Cash", "Expand", s.maxStations >= 18 and "MAX" or nil)
	add("Snack Bar (income x1.5)", "2.5K Cash", "Snack", s.snack and "OWNED" or nil)
	add("Cleaner (+20% income, tidy cafe)", "5K Cash", "Cleaner", s.cleaner and "HIRED" or nil)
	add("Technician (auto-repair)", "12K Cash", "Tech", s.tech and "HIRED" or nil)
	add("Manager (offline 70%, x1.4)", "30K Cash", "Manager", s.manager and "HIRED" or nil)
end

shopBtn.MouseButton1Click:Connect(function()
	panel.Visible = not panel.Visible
	if panel.Visible then refreshPanel() end
end)

actionRemote.OnClientEvent:Connect(function(msg)
	if msg == "__openShop" then
		panel.Visible = true
		refreshPanel()
	end
end)

notifyRemote.OnClientEvent:Connect(function(text)
	showToast(text, 4.5)
end)

-- state refresh loop
task.spawn(function()
	while true do
		local ok, s = pcall(function()
			return getStateRemote:InvokeServer()
		end)
		if ok and s and s.Cash then
			currentState = s
			cashLabel.Text = "Cash: " .. s.Cash .. "    Register: " .. s.Register .. "/" .. s.RegisterCap
			infoLabel.Text = "Income/min (full): " .. s.IncomePerMin .. "  |  Stations: " .. tostring(s.stations)
				.. "  Tier " .. tostring(s.tier) .. "  |  Lifetime: " .. s.Lifetime
				.. "  |  Rebirth at: " .. s.rebirthReq .. "  |  Franchise: " .. tostring(s.stars) .. " star"
			if panel.Visible then refreshPanel() end
		end
		task.wait(2)
	end
end)

print("[PixelCafe] Client UI loaded")
