-- ============================================================
-- PIXEL CAFE TYCOON v2 - CLIENT
-- Tycoon-style HUD (top currency, side rails, bottom bars) +
-- tabbed panels. All money decisions happen server-side; this
-- script only displays state and forwards button presses.
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("CafeRemotes")
local actionRemote = remotes:WaitForChild("Action")
local notifyRemote = remotes:WaitForChild("Notify")
local getStateRemote = remotes:WaitForChild("GetState")
local adminToggleRemote = remotes:WaitForChild("AdminToggle")
local adminActionRemote = remotes:WaitForChild("AdminAction")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local UIMods = script.Parent:WaitForChild("ui")
local UITheme = require(UIMods:WaitForChild("UITheme"))
local HUD = require(UIMods:WaitForChild("HUD"))
local PanelsModule = require(UIMods:WaitForChild("Panels"))
local Colors = UITheme.Colors

local screen = Instance.new("ScreenGui")
screen.Name = "CafeGui"
screen.ResetOnSpawn = false
screen.DisplayOrder = 10
screen.Parent = player:WaitForChild("PlayerGui")

local h = HUD.Build(screen)
local panels = PanelsModule.Build(screen)

-- ---------------- notice / toast ----------------
local noticeToken = 0
local function showNotice(text)
	h.notice.Text = text
	noticeToken = noticeToken + 1
	local my = noticeToken
	task.delay(4, function()
		if noticeToken == my then h.notice.Text = "" end
	end)
end
notifyRemote.OnClientEvent:Connect(showNotice)

-- ---------------- manage rows ----------------
local function rowsOf(tab)
	return panels.tabPages[tab]:FindFirstChild("Rows")
end
local function makeRow(tab, title)
	local r = PanelsModule.MakeRow(rowsOf(tab), title, "")
	return r
end

local stationInfo = makeRow("Stations", "Your Stations")
stationInfo.btn.Visible = false
local buyStation = makeRow("Stations", "Buy Gaming Station")
local tierUpgrade = makeRow("Stations", "Upgrade ALL PCs")

local snackRow = makeRow("Upgrades", "Snack Bar")
local expandRow = makeRow("Upgrades", "Expand Cafe")

local cleanerRow = makeRow("Staff", "Cleaner")
local techRow = makeRow("Staff", "Technician")
local managerRow = makeRow("Staff", "Manager")

local dailyRow = makeRow("Rewards", "Daily Reward")
local compRow = makeRow("Rewards", "Orb Rush (Arena event)")
compRow.btn.Visible = false
compRow.sub.Text = "auto events at the Esports Arena - grab gold orbs!"

local function fire(action)
	actionRemote:FireServer(action)
end
buyStation.btn.MouseButton1Click:Connect(function() fire("BuyStation") end)
tierUpgrade.btn.MouseButton1Click:Connect(function() fire("Upgrade") end)
snackRow.btn.MouseButton1Click:Connect(function() fire("Snack") end)
expandRow.btn.MouseButton1Click:Connect(function() fire("Expand") end)
cleanerRow.btn.MouseButton1Click:Connect(function() fire("Cleaner") end)
techRow.btn.MouseButton1Click:Connect(function() fire("Tech") end)
managerRow.btn.MouseButton1Click:Connect(function() fire("Manager") end)
dailyRow.btn.MouseButton1Click:Connect(function() fire("Daily") end)
h.collectBtn.MouseButton1Click:Connect(function() fire("Collect") end)

-- ---------------- franchise (rebirth) ----------------
local franchise = UITheme.panel(screen, "FranchisePanel", "Franchise (Rebirth)", "reset your cafe for permanent stars", UDim2.fromOffset(600, 400))
franchise.Position = UDim2.new(0.5, -300, 0.5, -200)
local frRow = PanelsModule.MakeRow(franchise, "Franchise", "")
frRow.frame.Size = UDim2.new(1, -28, 0, 120)
frRow.frame.Position = UDim2.fromOffset(14, 90)
frRow.btn.Text = "FRANCHISE"
frRow.btn.MouseButton1Click:Connect(function() fire("Rebirth") end)
franchise.Close.MouseButton1Click:Connect(function() franchise.Visible = false end)
local fNote = UITheme.label(franchise:FindFirstChild("StatusBar"), "each star = +50% ALL earnings, forever", 16, Colors.Gold, true)
fNote.Position = UDim2.fromOffset(16, 0)
fNote.Size = UDim2.new(1, -32, 1, 0)

-- ---------------- shop (game passes) ----------------
local PASS_INFO = {
	DoubleCash = { title = "2x Cash", sub = "double ALL earnings, forever" },
	AutoCollect = { title = "Auto Collect", sub = "register empties itself into your cash" },
	VIP = { title = "VIP", sub = "+50% earnings and golden cafe glow" },
}
local passRows = {}
for i, key in ipairs({ "DoubleCash", "AutoCollect", "VIP" }) do
	local info = PASS_INFO[key]
	local r = PanelsModule.MakeRow(panels.shopRows, info.title, info.sub)
	r.frame.LayoutOrder = i
	r.btn.Text = "SOON"
	passRows[key] = r
	r.btn.MouseButton1Click:Connect(function()
		local id = Config.PASSES[key]
		if id and id > 0 then
			MarketplaceService:PromptGamePassPurchase(player, id)
		else
			showNotice("Passes launch soon - the owner is setting them up!")
		end
	end)
end

-- ---------------- codes ----------------
local codesPanel = UITheme.panel(screen, "CodesPanel", "Redeem Code", "secret codes = free cash", UDim2.fromOffset(520, 300))
codesPanel.Position = UDim2.new(0.5, -260, 0.5, -150)
local codeBox = Instance.new("TextBox")
codeBox.Name = "CodeBox"
codeBox.PlaceholderText = "type code here..."
codeBox.Text = ""
codeBox.Font = Enum.Font.GothamBold
codeBox.TextSize = 22
codeBox.TextColor3 = Colors.White
codeBox.BackgroundColor3 = Colors.BG
codeBox.Size = UDim2.new(1, -28, 0, 58)
codeBox.Position = UDim2.fromOffset(14, 96)
codeBox.Parent = codesPanel
UITheme.corner(codeBox, 12)
local redeemBtn = Instance.new("TextButton")
redeemBtn.Name = "Redeem"
redeemBtn.Text = "REDEEM"
redeemBtn.Font = Enum.Font.GothamBold
redeemBtn.TextSize = 20
redeemBtn.TextColor3 = Colors.White
redeemBtn.BackgroundColor3 = Colors.Purple
redeemBtn.Size = UDim2.fromOffset(220, 54)
redeemBtn.Position = UDim2.new(0.5, -110, 1, -120)
redeemBtn.Parent = codesPanel
UITheme.corner(redeemBtn, 12)
codesPanel.Close.MouseButton1Click:Connect(function() codesPanel.Visible = false end)
redeemBtn.MouseButton1Click:Connect(function()
	if codeBox.Text ~= "" then
		actionRemote:FireServer("Redeem", codeBox.Text)
		codeBox.Text = ""
	end
end)

-- ---------------- settings ----------------
local touchRow = PanelsModule.MakeRow(panels.settingsBody, "Touch movement keys", "on-screen arrows for phones")
touchRow.btn.Text = "OFF"
local aboutRow = PanelsModule.MakeRow(panels.settingsBody, "PIXEL CAFE TYCOON v2.0", "city - arena events - 12 player cafes")
aboutRow.btn.Visible = false

-- touch D-pad
local pad = Instance.new("Frame")
pad.Name = "TouchPad"
pad.BackgroundTransparency = 1
pad.Size = UDim2.fromOffset(190, 190)
pad.Position = UDim2.new(0, 16, 1, -290)
pad.Visible = false
pad.Parent = screen
local keys = { fwd = false, back = false, left = false, right = false }
local function padKey(name, txt, x, y, key)
	local b = Instance.new("TextButton")
	b.Name = name
	b.Text = txt
	b.Font = Enum.Font.GothamBold
	b.TextSize = 24
	b.TextColor3 = Colors.White
	b.BackgroundColor3 = Colors.Panel
	b.BackgroundTransparency = 0.25
	b.Size = UDim2.fromOffset(58, 58)
	b.Position = UDim2.new(0, x, 0, y)
	b.Parent = pad
	UITheme.corner(b, 12)
	b.MouseButton1Down:Connect(function() keys[key] = true end)
	b.MouseButton1Up:Connect(function() keys[key] = false end)
	b.MouseLeave:Connect(function() keys[key] = false end)
end
padKey("Up", "^", 66, 0, "fwd")
padKey("Left", "<", 0, 66, "left")
padKey("Right", ">", 132, 66, "right")
padKey("Down", "v", 66, 132, "back")
touchRow.btn.MouseButton1Click:Connect(function()
	pad.Visible = not pad.Visible
	touchRow.btn.Text = pad.Visible and "ON" or "OFF"
end)
RunService.RenderStepped:Connect(function()
	if not pad.Visible then return end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local cam = workspace.CurrentCamera
	if not hum or not cam then return end
	local f = cam.CFrame.LookVector
	local r = cam.CFrame.RightVector
	local dir = Vector3.new(0, 0, 0)
	if keys.fwd then dir = dir + f end
	if keys.back then dir = dir - f end
	if keys.right then dir = dir + r end
	if keys.left then dir = dir - r end
	dir = Vector3.new(dir.X, 0, dir.Z)
	if dir.Magnitude > 0 then hum:Move(dir.Unit, false) end
end)

-- ---------------- admin panel (owner only) ----------------
local adminRemote = adminActionRemote
local function adminSection(titleText)
	local sec = Instance.new("Frame")
	sec.Name = "Section"
	sec.BackgroundTransparency = 1
	sec.Size = UDim2.new(1, 0, 0, 56)
	sec.Parent = panels.adminBody
	local header = Instance.new("TextButton")
	header.Name = "Header"
	header.BackgroundColor3 = Colors.PanelLight
	header.Size = UDim2.new(1, 0, 0, 50)
	header.Text = ""
	header.Parent = sec
	UITheme.corner(header, 10)
	local hl = UITheme.label(header, "+  " .. titleText, 19, Colors.White, true)
	hl.Position = UDim2.fromOffset(14, 0)
	hl.Size = UDim2.new(1, -28, 1, 0)
	local body = Instance.new("Frame")
	body.Name = "Body"
	body.BackgroundTransparency = 1
	body.Size = UDim2.new(1, 0, 0, 100)
	body.Position = UDim2.new(0, 0, 0, 56)
	body.Visible = false
	body.Parent = sec
	local bl = Instance.new("UIListLayout")
	bl.Padding = UDim.new(0, 8)
	bl.Parent = body
	header.MouseButton1Click:Connect(function()
		body.Visible = not body.Visible
		sec.Size = UDim2.new(1, 0, 0, body.Visible and 160 or 56)
		hl.Text = (body.Visible and "-  " or "+  ") .. titleText
	end)
	return body
end
local function adminButton(parent, text, color, fn)
	local b = Instance.new("TextButton")
	b.Text = text
	b.Font = Enum.Font.GothamBold
	b.TextSize = 18
	b.TextColor3 = Colors.White
	b.BackgroundColor3 = color
	b.Size = UDim2.new(1, 0, 0, 44)
	b.Parent = parent
	UITheme.corner(b, 10)
	b.MouseButton1Click:Connect(fn)
	return b
end
local cashSec = adminSection("Cash")
adminButton(cashSec, "+$10K", Colors.GreenDark, function() adminRemote:FireServer("Cash10K") end)
adminButton(cashSec, "+$1M", Colors.GreenDark, function() adminRemote:FireServer("Cash1M") end)
local cafeSec = adminSection("Cafe")
adminButton(cafeSec, "+6 Stations", Colors.Blue, function() adminRemote:FireServer("FillStations") end)
adminButton(cafeSec, "+1 Star", Colors.Blue, function() adminRemote:FireServer("Star") end)
local worldSec = adminSection("World")
adminButton(worldSec, "Start Orb Rush now", Colors.Purple, function() adminRemote:FireServer("StartComp") end)
adminButton(worldSec, "Toggle speed x2", Colors.Purple, function() adminRemote:FireServer("Speed") end)
local annSec = adminSection("Announce")
local annBox = Instance.new("TextBox")
annBox.PlaceholderText = "announcement text..."
annBox.Text = ""
annBox.Font = Enum.Font.Gotham
annBox.TextSize = 18
annBox.TextColor3 = Colors.White
annBox.BackgroundColor3 = Colors.BG
annBox.Size = UDim2.new(1, 0, 0, 44)
annBox.Parent = annSec
UITheme.corner(annBox, 10)
adminButton(annSec, "SEND TO EVERYONE", Colors.Red, function()
	if annBox.Text ~= "" then
		adminRemote:FireServer("Announce", annBox.Text)
		annBox.Text = ""
	end
end)
adminToggleRemote.OnClientEvent:Connect(function(on)
	h.adminBtn.Visible = on == true
end)

-- ---------------- panel open/close wiring ----------------
local allPanels = { panels.manage, panels.shop, franchise, codesPanel, panels.settings, panels.admin }
local function togglePanel(target)
	local willShow = not target.Visible
	for _, f in ipairs(allPanels) do f.Visible = false end
	target.Visible = willShow
end
h.shopBtn.MouseButton1Click:Connect(function() togglePanel(panels.shop) end)
h.manageBtn.MouseButton1Click:Connect(function() togglePanel(panels.manage); panels.selectTab("Stations") end)
h.expandBtn.MouseButton1Click:Connect(function() togglePanel(panels.manage); panels.selectTab("Upgrades") end)
h.codesBtn.MouseButton1Click:Connect(function() togglePanel(codesPanel) end)
h.franchiseBtn.MouseButton1Click:Connect(function() togglePanel(franchise) end)
h.vipBtn.MouseButton1Click:Connect(function() togglePanel(panels.shop) end)
h.settingsBtn.MouseButton1Click:Connect(function() togglePanel(panels.settings) end)
h.adminBtn.MouseButton1Click:Connect(function() togglePanel(panels.admin) end)
h.teleportBtn.MouseButton1Click:Connect(function()
	local cx = player:GetAttribute("CafeX")
	local cz = player:GetAttribute("CafeZ")
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if cx and hrp then
		hrp.CFrame = CFrame.new(cx, 4, cz + 32)
	else
		showNotice("Your cafe is still loading...")
	end
end)
actionRemote.OnClientEvent:Connect(function(msg)
	if msg == "__openShop" then
		for _, f in ipairs(allPanels) do f.Visible = false end
		panels.manage.Visible = true
		panels.selectTab("Stations")
	end
end)

-- ---------------- state refresh ----------------
local function ownedRow(r, owned, priceText, title, sub)
	r.title.Text = title
	r.sub.Text = sub
	if owned then
		r.btn.Text = "OWNED"
		r.btn.BackgroundColor3 = Colors.Panel
	else
		r.btn.Text = priceText
		r.btn.BackgroundColor3 = Colors.Green
	end
end

local function refresh()
	local ok, st = pcall(function() return getStateRemote:InvokeServer() end)
	if not ok or not st or not st.Cash then return end
	h.cashLabel.Text = "$" .. st.Cash
	h.incomeLabel.Text = "$" .. st.IncomePerMin .. " / min"
	h.starLabel.Text = string.format("Stars %d  x%.1f earnings", st.stars, 1 + st.stars * 0.5)
	h.regLabel.Text = "REGISTER $" .. st.Register .. " / $" .. st.RegisterCap
	panels.manageCash.Text = "Cash: $" .. st.Cash
	panels.shopCash.Text = "Cash: $" .. st.Cash

	stationInfo.title.Text = string.format("Stations: %d / %d   -   PC Tier %d", st.stations, st.maxStations, st.tier)
	stationInfo.sub.Text = "each station earns while a customer sits there"
	buyStation.title.Text = "Buy Gaming Station"
	buyStation.sub.Text = st.stations >= st.maxStations and "expand the cafe to fit more!" or "more stations = more customers paying"
	buyStation.btn.Text = st.stations >= st.maxStations and "MAX" or ("$" .. st.costStation)
	tierUpgrade.title.Text = "Upgrade ALL PCs"
	tierUpgrade.sub.Text = st.tier >= 7 and "reality-bending tier reached!" or string.format("tier %d -> %d  (x1.85 income)", st.tier, st.tier + 1)
	tierUpgrade.btn.Text = st.tier >= 7 and "MAX" or ("$" .. st.costUpgrade)

	ownedRow(snackRow, st.snack, "$" .. "2.5K", "Snack Bar", "snacks and drinks: x1.5 ALL income")
	expandRow.title.Text = "Expand Cafe"
	expandRow.sub.Text = st.expand >= 2 and "fully expanded - 18 stations max" or string.format("unlocks +6 station slots (now %d max)", st.maxStations)
	expandRow.btn.Text = st.expand >= 2 and "MAX" or ("$" .. st.costExpand)
	expandRow.btn.BackgroundColor3 = st.expand >= 2 and Colors.Panel or Colors.Green

	ownedRow(cleanerRow, st.cleaner, "$5K", "Cleaner Kim", "tidy cafe: +20% income")
	ownedRow(techRow, st.tech, "$12K", "Technician Ravi", "+25% income, auto-repairs PCs")
	ownedRow(managerRow, st.manager, "$30K", "Manager Ada", "+40% income, register cap x5")
	dailyRow.title.Text = "Daily Reward"
	dailyRow.sub.Text = st.dailyReady and "your free cash is ready!" or "come back later for free cash"
	dailyRow.btn.Text = st.dailyReady and "CLAIM!" or "WAIT"
	dailyRow.btn.BackgroundColor3 = st.dailyReady and Colors.Green or Colors.Panel

	frRow.title.Text = string.format("Franchise Stars: %d", st.stars)
	frRow.sub.Text = string.format("lifetime $%s  -  needs $%s for next star", st.Lifetime, st.rebirthReq)
	frRow.btn.BackgroundColor3 = Colors.Red

	for key, r in pairs(passRows) do
		local owned = st.passes and st.passes[key]
		local id = Config.PASSES[key]
		r.btn.Text = owned and "OWNED" or (id and id > 0 and "BUY" or "SOON")
		r.btn.BackgroundColor3 = owned and Colors.Panel or Colors.Gold
		r.btn.TextColor3 = owned and Colors.White or Color3.fromRGB(40, 32, 0)
	end

	-- cafe level from lifetime earnings (powers of 10)
	local e = st.lifetimeExp or 0
	local m = st.lifetimeMant or 0
	local level = 1 + math.max(0, e)
	local frac = m > 0 and math.log10(math.max(1, m)) or 0
	h.levelLabel.Text = "LV " .. level
	h.xpFill.Size = UDim2.new(math.clamp(frac, 0, 1), 0, 1, 0)
	h.xpText.Text = "lifetime $" .. st.Lifetime
end

task.spawn(function()
	while true do
		refresh()
		task.wait(2)
	end
end)
showNotice("Welcome to Pixel Cafe Tycoon v2! Your cafe is on Cafe Row (north).")
