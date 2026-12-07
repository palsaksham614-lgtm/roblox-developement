-- HUD: the always-on tycoon layout.
-- TOP: currency pills. LEFT RAIL: big menu buttons.
-- RIGHT RAIL: franchise / VIP. BOTTOM: register + level/XP bar.
local UITheme = require(script.Parent:WaitForChild("UITheme"))
local Colors = UITheme.Colors

local HUD = {}

function HUD.Build(screen)
	local h = {}

	-- ===== top-centre currency pills =====
	local topBar = Instance.new("Frame")
	topBar.Name = "TopBar"
	topBar.BackgroundTransparency = 1
	topBar.Size = UDim2.new(0, 620, 0, 64)
	topBar.Position = UDim2.new(0.5, -310, 0, 10)
	topBar.Parent = screen

	local cashPill = Instance.new("Frame")
	cashPill.Name = "CashPill"
	cashPill.BackgroundColor3 = Colors.BG
	cashPill.Size = UDim2.fromOffset(330, 58)
	cashPill.Position = UDim2.new(0, 0, 0, 0)
	cashPill.Parent = topBar
	UITheme.corner(cashPill, 18)
	UITheme.stroke(cashPill, Colors.Green, 3)
	h.cashLabel = UITheme.label(cashPill, "💵 $500", 26, Colors.White, true, Enum.TextXAlignment.Center)
	h.cashLabel.Size = UDim2.new(1, 0, 1, 0)
	local income = UITheme.label(cashPill, "", 14, Colors.Dim, false, Enum.TextXAlignment.Center)
	income.Name = "IncomeLabel"
	income.Position = UDim2.new(0, 0, 1, -20)
	income.Size = UDim2.new(1, 0, 0, 18)
	h.incomeLabel = income

	local starPill = Instance.new("Frame")
	starPill.Name = "StarPill"
	starPill.BackgroundColor3 = Colors.BG
	starPill.Size = UDim2.fromOffset(270, 58)
	starPill.Position = UDim2.new(1, -270, 0, 0)
	starPill.Parent = topBar
	UITheme.corner(starPill, 18)
	UITheme.stroke(starPill, Colors.Gold, 3)
	h.starLabel = UITheme.label(starPill, "⭐ 0  ×1.0 earnings", 20, Colors.White, true, Enum.TextXAlignment.Center)
	h.starLabel.Size = UDim2.fromScale(1, 1)

	-- ===== left rail (main menus) =====
	local rail = Instance.new("Frame")
	rail.Name = "LeftRail"
	rail.BackgroundTransparency = 1
	rail.Size = UDim2.fromOffset(92, 470)
	rail.Position = UDim2.new(0, 12, 0.5, -235)
	rail.Parent = screen
	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 10)
	lay.HorizontalAlignment = Enum.HorizontalAlignment.Center
	lay.Parent = rail
	h.shopBtn = UITheme.button(rail, "ShopBtn", "🛒", "SHOP", Colors.Green)
	h.manageBtn = UITheme.button(rail, "ManageBtn", "💻", "MANAGE", Colors.Orange)
	h.expandBtn = UITheme.button(rail, "ExpandBtn", "🏗️", "EXPAND", Colors.Blue)
	h.codesBtn = UITheme.button(rail, "CodesBtn", "🎁", "CODES", Colors.Purple)
	h.adminBtn = UITheme.button(rail, "AdminBtn", "👑", "ADMIN", Colors.Gold)
	h.adminBtn.Visible = false

	-- ===== right rail =====
	local rrail = Instance.new("Frame")
	rrail.Name = "RightRail"
	rrail.BackgroundTransparency = 1
	rrail.Size = UDim2.fromOffset(92, 380)
	rrail.Position = UDim2.new(1, -104, 0.5, -190)
	rrail.Parent = screen
	local rlay = Instance.new("UIListLayout")
	rlay.Padding = UDim.new(0, 10)
	rlay.HorizontalAlignment = Enum.HorizontalAlignment.Center
	rlay.Parent = rrail
	h.franchiseBtn = UITheme.button(rrail, "FranchiseBtn", "🏆", "REBIRTH", Colors.Red)
	h.vipBtn = UITheme.button(rrail, "VipBtn", "👑", "VIP", Colors.Gold)
	h.teleportBtn = UITheme.button(rrail, "TeleportBtn", "🏠", "MY CAFE", Colors.Teal)
	h.settingsBtn = UITheme.button(rrail, "SettingsBtn", "⚙️", "SETUP", Colors.PanelLight)

	-- ===== bottom centre: register + collect =====
	local reg = Instance.new("Frame")
	reg.Name = "RegisterBar"
	reg.BackgroundColor3 = Colors.BG
	reg.Size = UDim2.fromOffset(430, 66)
	reg.Position = UDim2.new(0.5, -215, 1, -150)
	reg.Parent = screen
	UITheme.corner(reg, 16)
	UITheme.stroke(reg)
	h.regLabel = UITheme.label(reg, "🗄 REGISTER $0", 20, Colors.White, true)
	h.regLabel.Size = UDim2.new(1, -130, 1, 0)
	h.regLabel.Position = UDim2.fromOffset(14, 0)
	h.collectBtn = Instance.new("TextButton")
	h.collectBtn.Name = "Collect"
	h.collectBtn.Text = "COLLECT"
	h.collectBtn.Font = Enum.Font.GothamBold
	h.collectBtn.TextSize = 17
	h.collectBtn.TextColor3 = Colors.White
	h.collectBtn.BackgroundColor3 = Colors.Green
	h.collectBtn.Size = UDim2.fromOffset(118, 48)
	h.collectBtn.Position = UDim2.new(1, -128, 0.5, -24)
	h.collectBtn.Parent = reg
	UITheme.corner(h.collectBtn, 12)

	-- ===== bottom edge: level + XP bar =====
	local lv = Instance.new("Frame")
	lv.Name = "LevelBar"
	lv.BackgroundColor3 = Colors.BG
	lv.Size = UDim2.new(0, 560, 0, 52)
	lv.Position = UDim2.new(0.5, -280, 1, -76)
	lv.Parent = screen
	UITheme.corner(lv, 14)
	UITheme.stroke(lv)
	h.levelLabel = UITheme.label(lv, "LV 1", 20, Colors.Gold, true, Enum.TextXAlignment.Center)
	h.levelLabel.Size = UDim2.fromOffset(84, 52)
	local track = Instance.new("Frame")
	track.Name = "XpTrack"
	track.BackgroundColor3 = Colors.PanelLight
	track.Size = UDim2.new(1, -104, 0, 18)
	track.Position = UDim2.new(0, 92, 0.5, -9)
	track.Parent = lv
	UITheme.corner(track, 9)
	local fill = Instance.new("Frame")
	fill.Name = "XpFill"
	fill.BackgroundColor3 = Colors.Gold
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.Parent = track
	UITheme.corner(fill, 9)
	h.xpFill = fill
	h.xpText = UITheme.label(track, "", 13, Colors.White, true, Enum.TextXAlignment.Center)
	h.xpText.Size = UDim2.fromScale(1, 1)

	-- ===== notice (competitions, alerts) =====
	h.notice = UITheme.label(screen, "", 26, Color3.fromRGB(255, 220, 90), true, Enum.TextXAlignment.Center)
	h.notice.Name = "Notice"
	h.notice.Size = UDim2.new(1, -40, 0, 40)
	h.notice.Position = UDim2.new(0, 20, 0, 84)
	h.notice.TextStrokeTransparency = 0.3

	-- version, tiny top-right-ish
	h.versionLabel = UITheme.label(screen, "PIXEL CAFE TYCOON v2.0", 12, Colors.Dim, false, Enum.TextXAlignment.Right)
	h.versionLabel.Name = "Version"
	h.versionLabel.Size = UDim2.new(0, 260, 0, 16)
	h.versionLabel.Position = UDim2.new(1, -268, 1, -22)

	return h
end

return HUD
