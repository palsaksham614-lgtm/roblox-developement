-- Panels: Manage (tabbed), Shop/Passes, Settings, Offline, Admin.
local UITheme = require(script.Parent:WaitForChild("UITheme"))
local Colors = UITheme.Colors

local Panels = {}

local TABS = {
	{ id = "Stations", icon = "💻", label = "STATIONS" },
	{ id = "Upgrades", icon = "🚀", label = "UPGRADES" },
	{ id = "Staff", icon = "🧑‍💻", label = "STAFF" },
	{ id = "Rewards", icon = "🎁", label = "REWARDS" },
}

function Panels.Build(screen)
	local p = {}

	-- ============ MANAGE (tabbed, like real tycoon GUIs) ============
	local manage = UITheme.panel(screen, "ManagePanel", "🛠 Manage Cafe", "buy stations, upgrade your rigs, run your crew", UDim2.fromOffset(780, 540))
	p.manage = manage
	local rail = Instance.new("Frame")
	rail.Name = "TabRail"
	rail.BackgroundColor3 = Colors.BG
	rail.Size = UDim2.fromOffset(168, 380)
	rail.Position = UDim2.fromOffset(14, 86)
	rail.Parent = manage
	UITheme.corner(rail, 14)
	local railLayout = Instance.new("UIListLayout")
	railLayout.Padding = UDim.new(0, 8)
	railLayout.Parent = rail
	UITheme.pad(rail, 8, 8, 8, 8)

	p.tabButtons = {}
	p.tabPages = {}
	local activeTab = "Stations"
	local function selectTab(id)
		activeTab = id
		for tid, page in pairs(p.tabPages) do page.Visible = (tid == id) end
		for tid, btn in pairs(p.tabButtons) do
			btn.BackgroundColor3 = tid == id and Colors.Orange or Colors.PanelLight
		end
	end
	p.selectTab = selectTab

	for _, t in ipairs(TABS) do
		local b = Instance.new("TextButton")
		b.Name = "Tab_" .. t.id
		b.Text = ""
		b.BackgroundColor3 = Colors.PanelLight
		b.Size = UDim2.new(1, 0, 0, 62)
		b.Parent = rail
		UITheme.corner(b, 12)
		local ic = UITheme.label(b, t.icon, 26, Colors.White, true, Enum.TextXAlignment.Center)
		ic.Size = UDim2.fromOffset(52, 62)
		local lb = UITheme.label(b, t.label, 15, Colors.White, true)
		lb.Position = UDim2.fromOffset(54, 0)
		lb.Size = UDim2.new(1, -54, 1, 0)
		b.MouseButton1Click:Connect(function() selectTab(t.id) end)
		p.tabButtons[t.id] = b

		local page = Instance.new("Frame")
		page.Name = "Page_" .. t.id
		page.BackgroundTransparency = 1
		page.Size = UDim2.new(1, -214, 1, -150)
		page.Position = UDim2.fromOffset(198, 86)
		page.Visible = false
		page.Parent = manage
		local scroll = Instance.new("ScrollingFrame")
		scroll.Name = "Rows"
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.ScrollBarThickness = 6
		scroll.Size = UDim2.fromScale(1, 1)
		scroll.CanvasSize = UDim2.new(0, 0, 0, 1400)
		scroll.Parent = page
		local rl = Instance.new("UIListLayout")
		rl.Padding = UDim.new(0, 10)
		rl.Parent = scroll
		UITheme.pad(scroll, 4, 8, 2, 2)
		p.tabPages[t.id] = page
	end
	selectTab("Stations")
	local status = manage:FindFirstChild("StatusBar")
	p.manageCash = UITheme.label(status, "💵 $0", 20, Colors.White, true)
	p.manageCash.Position = UDim2.fromOffset(16, 0)
	p.manageCash.Size = UDim2.new(1, -32, 1, 0)
	manage.Close.MouseButton1Click:Connect(function() manage.Visible = false end)

	-- ============ SHOP / PASSES ============
	local shop = UITheme.panel(screen, "ShopPanel", "🛒 Shop", "game passes multiply your earnings", UDim2.fromOffset(680, 470))
	p.shop = shop
	p.shopRows = Instance.new("Frame")
	p.shopRows.Name = "ShopRows"
	p.shopRows.BackgroundTransparency = 1
	p.shopRows.Size = UDim2.new(1, -28, 1, -146)
	p.shopRows.Position = UDim2.fromOffset(14, 86)
	p.shopRows.Parent = shop
	local sl = Instance.new("UIListLayout")
	sl.Padding = UDim.new(0, 10)
	sl.Parent = p.shopRows
	local sstatus = shop:FindFirstChild("StatusBar")
	p.shopCash = UITheme.label(sstatus, "💵 $0", 20, Colors.White, true)
	p.shopCash.Position = UDim2.fromOffset(16, 0)
	p.shopCash.Size = UDim2.new(1, -32, 1, 0)
	shop.Close.MouseButton1Click:Connect(function() shop.Visible = false end)

	-- ============ OFFLINE ============
	local off = UITheme.panel(screen, "OfflinePanel", "🌙 While you were away...", "your cafe kept earning (25% rate)", UDim2.fromOffset(520, 330))
	off.Position = UDim2.new(0.5, -260, 0.5, -165)
	p.offline = off
	p.offlineText = UITheme.label(off, "", 24, Colors.White, true, Enum.TextXAlignment.Center)
	p.offlineText.Size = UDim2.new(1, -40, 0, 130)
	p.offlineText.Position = UDim2.fromOffset(20, 90)
	p.offlineText.TextWrapped = true
	local claim = Instance.new("TextButton")
	claim.Name = "Claim"
	claim.Text = "COLLECT"
	claim.Font = Enum.Font.GothamBold
	claim.TextSize = 22
	claim.TextColor3 = Colors.White
	claim.BackgroundColor3 = Colors.Green
	claim.Size = UDim2.fromOffset(240, 56)
	claim.Position = UDim2.new(0.5, -120, 1, -130)
	claim.Parent = off
	UITheme.corner(claim, 14)
	p.offlineClaim = claim
	off.Close.MouseButton1Click:Connect(function() off.Visible = false end)

	-- ============ SETTINGS ============
	local settings = UITheme.panel(screen, "SettingsPanel", "⚙️ Settings", "", UDim2.fromOffset(480, 340))
	settings.Position = UDim2.new(0.5, -240, 0.5, -170)
	p.settings = settings
	p.settingsBody = Instance.new("Frame")
	p.settingsBody.BackgroundTransparency = 1
	p.settingsBody.Size = UDim2.new(1, -28, 1, -140)
	p.settingsBody.Position = UDim2.fromOffset(14, 86)
	p.settingsBody.Parent = settings
	local setl = Instance.new("UIListLayout")
	setl.Padding = UDim.new(0, 10)
	setl.Parent = p.settingsBody
	settings.Close.MouseButton1Click:Connect(function() settings.Visible = false end)

	-- ============ ADMIN (owner only, expandable sections) ============
	local admin = UITheme.panel(screen, "AdminPanel", "👑 Admin Panel", "owner only — palsaksham614-lgtm", UDim2.fromOffset(620, 520))
	p.admin = admin
	p.adminBody = Instance.new("Frame")
	p.adminBody.Name = "AdminBody"
	p.adminBody.BackgroundTransparency = 1
	p.adminBody.Size = UDim2.new(1, -28, 1, -140)
	p.adminBody.Position = UDim2.fromOffset(14, 78)
	p.adminBody.Parent = admin
	local al = Instance.new("UIListLayout")
	al.Padding = UDim.new(0, 10)
	al.Parent = p.adminBody
	local astatus = admin:FindFirstChild("StatusBar")
	p.adminStatus = UITheme.label(astatus, "⚠ changes are server-verified (owner check)", 15, Colors.Dim)
	p.adminStatus.Position = UDim2.fromOffset(16, 0)
	p.adminStatus.Size = UDim2.new(1, -32, 1, 0)
	admin.Close.MouseButton1Click:Connect(function() admin.Visible = false end)
	p.adminOpen = false
	-- collapsible behaviour: the whole panel toggles from the rail button,
	-- and sections inside expand/collapse (see Main for wiring).

	return p
end

-- row used by manage/shop lists: title + subtitle + price button
function Panels.MakeRow(parent, title, subtitle)
	local row = Instance.new("Frame")
	row.Name = "Row"
	row.BackgroundColor3 = Colors.PanelLight
	row.Size = UDim2.new(1, 0, 0, 78)
	row.Parent = parent
	UITheme.corner(row, 12)
	local t = UITheme.label(row, title, 19, Colors.White, true)
	t.Position = UDim2.fromOffset(14, 6)
	t.Size = UDim2.new(1, -170, 0, 30)
	local s = UITheme.label(row, subtitle, 15, Colors.Dim)
	s.Position = UDim2.fromOffset(14, 38)
	s.Size = UDim2.new(1, -170, 0, 26)
	local btn = Instance.new("TextButton")
	btn.Name = "Buy"
	btn.Text = ""
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 17
	btn.TextColor3 = Colors.White
	btn.BackgroundColor3 = Colors.Green
	btn.Size = UDim2.fromOffset(140, 52)
	btn.Position = UDim2.new(1, -152, 0.5, -26)
	btn.Parent = row
	UITheme.corner(btn, 10)
	return { frame = row, title = t, sub = s, btn = btn }
end

return Panels
