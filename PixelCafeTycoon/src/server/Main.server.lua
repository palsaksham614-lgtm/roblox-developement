-- ============================================================
-- PIXEL CAFE TYCOON - SERVER (authoritative)
-- Multiplayer cafe street: each player gets a plot, NPC customers
-- walk in, sit, pay. Big-number economy, offline earnings, saves.
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local MarketplaceService = game:GetService("MarketplaceService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BigNum = require(Shared:WaitForChild("BigNum"))
local Config = require(Shared:WaitForChild("Config"))
local CafeBuilder = require(script.Parent:WaitForChild("CafeBuilder"))
local CityBuilder = require(script.Parent:WaitForChild("CityBuilder"))

Lighting.ClockTime = 14
Lighting.Brightness = 2.4
Lighting.Ambient = Color3.fromRGB(70, 76, 92)
Lighting.FogEnd = 600

math.randomseed(os.time())

-- ---------- remotes ----------
local remotes = Instance.new("Folder")
remotes.Name = "CafeRemotes"
remotes.Parent = ReplicatedStorage
local actionRemote = Instance.new("RemoteEvent")
actionRemote.Name = "Action"
actionRemote.Parent = remotes
local notifyRemote = Instance.new("RemoteEvent")
notifyRemote.Name = "Notify"
notifyRemote.Parent = remotes
local getStateRemote = Instance.new("RemoteFunction")
getStateRemote.Name = "GetState"
getStateRemote.Parent = remotes
local adminToggleRemote = Instance.new("RemoteEvent")
adminToggleRemote.Name = "AdminToggle"
adminToggleRemote.Parent = remotes
local adminActionRemote = Instance.new("RemoteEvent")
adminActionRemote.Name = "AdminAction"
adminActionRemote.Parent = remotes

local street = CafeBuilder.BuildStreet(Workspace)
local cityInfo = CityBuilder.BuildCity(Workspace)

-- ---------- profiles ----------
local store = nil
pcall(function()
	store = DataStoreService:GetDataStore(Config.SAVE_DATASTORE)
end)

local profiles = {} -- [player] = profile
local cafes = {} -- [player] = cafe record
local usedPlots = {}

local CUSTOMER_NAMES = { "Alex", "Mia", "Leo", "Zoe", "Max", "Ivy", "Sam", "Luna", "Kai", "Nina", "Omar", "Ruby", "Eli", "Tara", "Jay", "Maya" }

local function defaultProfile()
	return {
		Cash = BigNum.fromNumber(Config.START_CASH),
		Register = BigNum.fromNumber(0),
		Lifetime = BigNum.fromNumber(0),
		stations = 1,
		tier = 1,
		expand = 0,
		snack = false,
		cleaner = false,
		tech = false,
		manager = false,
		stars = 0,
		lastDaily = 0,
		redeemed = {},
		passes = { DoubleCash = false, AutoCollect = false, VIP = false },
	}
end

local function economyView(p)
	return {
		stations = p.stations, tier = p.tier, snack = p.snack, cleaner = p.cleaner,
		tech = p.tech, manager = p.manager, stars = p.stars, passes = p.passes,
	}
end

local function maxStations(p)
	return 6 + p.expand * 6
end

local function notify(player, text)
	notifyRemote:FireClient(player, text)
end

local function refreshAttributes(player)
	local p = profiles[player]
	if not p then return end
	player:SetAttribute("CashText", BigNum.format(p.Cash))
	player:SetAttribute("RegisterText", BigNum.format(p.Register))
	player:SetAttribute("IncomeText", BigNum.format(Config.IncomePerMinute(economyView(p))))
	player:SetAttribute("Stars", p.stars)
	player:SetAttribute("Stations", p.stations)
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		stats:FindFirstChild("Franchise").Value = p.stars
		stats:FindFirstChild("Stations").Value = p.stations
	end
end

-- ---------- cafe construction ----------
local function stationStateReset(rec)
	rec.stationState = {}
	for i = 1, #rec.stationRefs do
		rec.stationState[i] = { busy = false, broken = false, brokenAt = 0 }
	end
end

local function rebuildStations(player)
	local rec = cafes[player]
	local p = profiles[player]
	for _, s in ipairs(rec.stationRefs) do
		s.folder:Destroy()
	end
	rec.stationRefs = {}
	for i = 1, p.stations do
		local pos = CafeBuilder.StationPosition(rec.origin, i)
		local s = CafeBuilder.BuildStation(rec.refs.folder, i, pos, p.tier)
		table.insert(rec.stationRefs, s)
		local idx = i
		s.repairPrompt.Triggered:Connect(function(plr)
			if plr == player and rec.stationState[idx] and rec.stationState[idx].broken then
				rec.stationState[idx].broken = false
				s.repairPrompt.Enabled = false
				s.status.Color = Color3.fromRGB(60, 255, 120)
				notify(player, "Station " .. idx .. " repaired!")
			end
		end)
	end
	stationStateReset(rec)
end

local function spawnStaff(player, role)
	local rec = cafes[player]
	local names = { cleaner = "Cleaner Kim", tech = "Tech Ravi", manager = "Manager Ada" }
	local person = CafeBuilder.BuildPerson(rec.refs.folder, names[role] or "Staff", true)
	table.insert(rec.movers, {
		kind = "staff", person = person, cf = CFrame.new(rec.origin + Vector3.new(-8, 3.1, 8)),
		target = rec.origin + Vector3.new(math.random(-16, 16), 0, math.random(-10, 14)),
		phase = 0, sitting = false, speed = 4,
	})
	rec.staff[role] = person
end

local function buildPlayerCafe(player, plot)
	local origin = Vector3.new((plot - 1 - 5.5) * 72, 0, -6)
	local refs = CafeBuilder.BuildCafe(street, player.DisplayName, origin)
	local rec = {
		refs = refs, origin = origin, plot = plot, stationRefs = {},
		stationState = {}, npcs = {}, movers = {}, staff = {},
	}
	cafes[player] = rec
	player:SetAttribute("CafeX", origin.X)
	player:SetAttribute("CafeZ", origin.Z)
	rebuildStations(player)
	refs.buyPad.Prompt.Triggered:Connect(function(plr)
		if plr == player then actionRemote:FireClient(plr, "__openShop") end
	end)
	refs.collectPad.Prompt.Triggered:Connect(function(plr)
		if plr == player then doCollect(player) end
	end)
	local p = profiles[player]
	if p.cleaner then spawnStaff(player, "cleaner") end
	if p.tech then spawnStaff(player, "tech") end
	if p.manager then spawnStaff(player, "manager") end
end

-- ---------- money actions ----------
function doCollect(player)
	local p = profiles[player]
	if not p then return end
	if p.Register.m == 0 then
		notify(player, "Register is empty - customers pay while stations are busy.")
		return
	end
	p.Cash = BigNum.add(p.Cash, p.Register)
	notify(player, "Collected " .. BigNum.format(p.Register) .. " Cash!")
	p.Register = BigNum.fromNumber(0)
	refreshAttributes(player)
end

local function charge(player, cost, what)
	local p = profiles[player]
	if not BigNum.gte(p.Cash, cost) then
		notify(player, "Need " .. BigNum.format(cost) .. " Cash for " .. what .. " (you have " .. BigNum.format(p.Cash) .. ")")
		return false
	end
	p.Cash = BigNum.sub(p.Cash, cost)
	return true
end

local ACTIONS = {}

ACTIONS.BuyStation = function(player)
	local p = profiles[player]
	if p.stations >= maxStations(p) then
		notify(player, "Station limit reached - buy EXPAND to unlock more rows!")
		return
	end
	local cost = Config.StationCost(p.stations)
	if charge(player, cost, "a new station") then
		p.stations = p.stations + 1
		rebuildStations(player)
		notify(player, "New gaming station installed! (" .. p.stations .. " total)")
		refreshAttributes(player)
	end
end

ACTIONS.Upgrade = function(player)
	local p = profiles[player]
	if p.tier >= 7 then
		notify(player, "PCs are already REALITY-BENDING tier!")
		return
	end
	local cost = Config.UpgradeAllCost(p.stations, p.tier)
	if charge(player, cost, "PC upgrade") then
		p.tier = p.tier + 1
		rebuildStations(player)
		notify(player, "All PCs upgraded to Tier " .. p.tier .. "!")
		refreshAttributes(player)
	end
end

ACTIONS.Expand = function(player)
	local p = profiles[player]
	if p.expand >= 2 then
		notify(player, "Cafe fully expanded!")
		return
	end
	local cost = BigNum.mulNumber(BigNum.fromNumber(Config.EXPAND_COST), (p.expand + 1) * 4)
	if charge(player, cost, "expansion") then
		p.expand = p.expand + 1
		notify(player, "Expanded! Now up to " .. maxStations(p) .. " stations.")
		refreshAttributes(player)
	end
end

ACTIONS.Snack = function(player)
	local p = profiles[player]
	if p.snack then notify(player, "Snack bar already active!") return end
	if charge(player, BigNum.fromNumber(Config.SNACK_COST), "snack bar") then
		p.snack = true
		notify(player, "Snack bar active: income x" .. Config.SNACK_MULT .. "!")
		refreshAttributes(player)
	end
end

local function hire(role, cost, label)
	return function(player)
		local p = profiles[player]
		if p[role] then notify(player, label .. " already hired!") return end
		if charge(player, BigNum.fromNumber(cost), label) then
			p[role] = true
			spawnStaff(player, role)
			notify(player, label .. " hired!")
			refreshAttributes(player)
		end
	end
end
ACTIONS.Cleaner = hire("cleaner", Config.CLEANER_COST, "Cleaner")
ACTIONS.Tech = hire("tech", Config.TECH_COST, "Technician")
ACTIONS.Manager = hire("manager", Config.MANAGER_COST, "Manager")

ACTIONS.Collect = function(player) doCollect(player) end

ACTIONS.Daily = function(player)
	local p = profiles[player]
	if os.time() - (p.lastDaily or 0) < 20 * 3600 then
		notify(player, "Daily reward not ready yet.")
		return
	end
	p.lastDaily = os.time()
	local reward = BigNum.mulNumber(Config.IncomePerMinute(economyView(p)), 60)
	if BigNum.compare(reward, BigNum.fromNumber(2500)) < 0 then reward = BigNum.fromNumber(2500) end
	p.Cash = BigNum.add(p.Cash, reward)
	notify(player, "Daily reward: +" .. BigNum.format(reward) .. " Cash!")
	refreshAttributes(player)
end

ACTIONS.Rebirth = function(player)
	local p = profiles[player]
	local req = BigNum.grow(Config.REBIRTH_LIFETIME_REQ, 10, p.stars)
	if not BigNum.gte(p.Lifetime, req) then
		notify(player, "Rebirth needs " .. BigNum.format(req) .. " lifetime earnings.")
		return
	end
	p.stars = p.stars + 1
	p.Cash = BigNum.fromNumber(Config.START_CASH)
	p.Register = BigNum.fromNumber(0)
	p.stations = 1
	p.tier = 1
	p.expand = 0
	p.snack, p.cleaner, p.tech, p.manager = false, false, false, false
	local rec = cafes[player]
	for _, m in ipairs(rec.movers) do m.person.model:Destroy() end
	rec.movers = {}
	rec.staff = {}
	rebuildStations(player)
	notify(player, "FRANCHISE! You now have " .. p.stars .. " star(s): permanent income boost!")
	refreshAttributes(player)
end

actionRemote.OnServerEvent:Connect(function(player, actionName, arg)
	if actionName == "__openShop" then return end
	if actionName == "Redeem" then
		local p = profiles[player]
		if not p or type(arg) ~= "string" then return end
		local code = string.upper(string.gsub(arg, "%s", ""))
		local reward = Config.CODES[code]
		if not reward then notify(player, "That code does not exist.")
		elseif p.redeemed[code] then notify(player, "You already used that code!")
		else
			p.redeemed[code] = true
			p.Cash = BigNum.add(p.Cash, BigNum.fromNumber(reward))
			notify(player, "Code redeemed: +" .. BigNum.format(BigNum.fromNumber(reward)) .. " Cash!")
			refreshAttributes(player)
		end
		return
	end
	local fn = ACTIONS[actionName]
	if fn then fn(player) end
end)

-- ---------- NPC customers ----------
local allNPCs = {}

local function freeStation(rec)
	for i, st in ipairs(rec.stationState) do
		if not st.busy and not st.broken then return i end
	end
	return nil
end

local function spawnCustomer(player)
	local rec = cafes[player]
	local p = profiles[player]
	if not rec or not p then return end
	local idx = freeStation(rec)
	if not idx then return end
	rec.stationState[idx].busy = true
	local s = rec.stationRefs[idx]
	s.status.Color = Color3.fromRGB(255, 220, 80)
	local name = CUSTOMER_NAMES[math.random(1, #CUSTOMER_NAMES)]
	local person = CafeBuilder.BuildPerson(rec.refs.folder, name, false)
	local startPos = Vector3.new(rec.origin.X + math.random(-8, 8), 0, rec.origin.Z + 44)
	local npc = {
		kind = "customer", person = person, cafePlayer = player, station = idx,
		cf = CFrame.new(startPos + Vector3.new(0, 3.1, 0)),
		target = s.pos + Vector3.new(0, 0, 4.5), phase = math.random() * 6,
		sitting = false, speed = 5 + math.random() * 2, state = "toStation",
		sitTime = 0, sitDuration = math.random(18, 38),
	}
	table.insert(rec.npcs, npc)
	table.insert(allNPCs, npc)
	table.insert(rec.movers, npc)
end

local function removeNPC(npc)
	npc.person.model:Destroy()
	for i, n in ipairs(allNPCs) do if n == npc then table.remove(allNPCs, i) break end end
	local rec = cafes[npc.cafePlayer]
	if rec then
		for i, n in ipairs(rec.movers) do if n == npc then table.remove(rec.movers, i) break end end
	end
end

-- movement + animation loop
task.spawn(function()
	while true do
		local dt = task.wait(0.05)
		for _, rec in pairs(cafes) do
			local toRemove = {}
			for _, npc in ipairs(rec.movers) do
				if npc.kind == "customer" then
					if npc.state == "toStation" or npc.state == "leaving" then
						local pos = npc.cf.Position
						local target = Vector3.new(npc.target.X, pos.Y, npc.target.Z)
						local delta = target - pos
						delta = Vector3.new(delta.X, 0, delta.Z)
						local dist = delta.Magnitude
						if dist < 0.6 then
							if npc.state == "toStation" then
								npc.state = "sitting"
								npc.sitting = true
								local s = rec.stationRefs[npc.station]
								local chairPos = s.pos + Vector3.new(0, 0, 0.9)
								npc.cf = CFrame.lookAt(Vector3.new(chairPos.X, 2.75, chairPos.Z), Vector3.new(chairPos.X, 2.75, chairPos.Z - 1))
								CafeBuilder.Pose(npc.person, npc.cf, 0, true)
							else
								table.insert(toRemove, npc)
							end
						else
							local step = delta.Unit * math.min(dist, npc.speed * dt)
							local newPos = pos + step
							npc.phase = npc.phase + dt * 9
							local bob = math.abs(math.sin(npc.phase)) * 0.15
							npc.cf = CFrame.lookAt(Vector3.new(newPos.X, 3.1 + bob, newPos.Z), Vector3.new(target.X, 3.1, target.Z))
							CafeBuilder.Pose(npc.person, npc.cf, npc.phase, false)
						end
					elseif npc.state == "sitting" then
						npc.sitTime = npc.sitTime + dt
						CafeBuilder.Pose(npc.person, npc.cf, 0, true)
						if npc.sitTime >= npc.sitDuration then
							npc.state = "leaving"
							npc.sitting = false
							local st = rec.stationState[npc.station]
							st.busy = false
							local s = rec.stationRefs[npc.station]
							-- random breakage
							local breakChance = profiles[npc.cafePlayer].tech and 0.04 or 0.12
							if math.random() < breakChance then
								st.broken = true
								st.brokenAt = os.clock()
								s.status.Color = Color3.fromRGB(255, 60, 60)
								s.repairPrompt.Enabled = true
								notify(npc.cafePlayer, "Station " .. npc.station .. " broke! Repair it (or hire a Technician).")
							else
								s.status.Color = Color3.fromRGB(60, 255, 120)
							end
							npc.target = Vector3.new(rec.origin.X + math.random(-8, 8), 0, rec.origin.Z + 46)
						end
					end
				elseif npc.kind == "staff" then
					local pos = npc.cf.Position
					local target = Vector3.new(npc.target.X, pos.Y, npc.target.Z)
					local delta = Vector3.new(target.X - pos.X, 0, target.Z - pos.Z)
					if delta.Magnitude < 1 then
						npc.target = rec.origin + Vector3.new(math.random(-17, 17), 0, math.random(-12, 15))
					else
						local newPos = pos + delta.Unit * math.min(delta.Magnitude, npc.speed * dt)
						npc.phase = npc.phase + dt * 8
						npc.cf = CFrame.lookAt(Vector3.new(newPos.X, 3.1, newPos.Z), Vector3.new(target.X, 3.1, target.Z))
						CafeBuilder.Pose(npc.person, npc.cf, npc.phase, false)
					end
				end
			end
			for _, npc in ipairs(toRemove) do removeNPC(npc) end
		end
	end
end)

-- technician auto repair ticker
task.spawn(function()
	while true do
		task.wait(3)
		for player, rec in pairs(cafes) do
			local p = profiles[player]
			if p and p.tech then
				for i, st in ipairs(rec.stationState) do
					if st.broken and os.clock() - st.brokenAt > 8 then
						st.broken = false
						rec.stationRefs[i].repairPrompt.Enabled = false
						rec.stationRefs[i].status.Color = Color3.fromRGB(60, 255, 120)
						notify(player, "Technician repaired Station " .. i .. ".")
					end
				end
			end
		end
	end
end)

-- customer spawner + income tick
task.spawn(function()
	while true do
		task.wait(3)
		for player, _ in pairs(cafes) do
			if math.random() < 0.8 then spawnCustomer(player) end
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(5)
		for player, rec in pairs(cafes) do
			local p = profiles[player]
			if p then
				local sitting = 0
				for _, npc in ipairs(rec.npcs) do if npc.state == "sitting" then sitting = sitting + 1 end end
				-- clean finished npcs from rec.npcs list
				for i = #rec.npcs, 1, -1 do
					if not rec.npcs[i].person.model.Parent then table.remove(rec.npcs, i) end
				end
				if sitting > 0 and p.stations > 0 then
					local perMin = Config.IncomePerMinute(economyView(p))
					local gain = BigNum.mulNumber(perMin, (sitting / p.stations) * (5 / 60))
					if p.passes.AutoCollect then
						p.Cash = BigNum.add(p.Cash, gain)
					else
						local cap = Config.RegisterCapacity(economyView(p))
						local newReg = BigNum.add(p.Register, gain)
						if BigNum.compare(newReg, cap) > 0 then newReg = cap end
						p.Register = newReg
					end
					p.Lifetime = BigNum.add(p.Lifetime, gain)
				end
				refreshAttributes(player)
			end
		end
	end
end)

-- ---------- state for client UI ----------
getStateRemote.OnServerInvoke = function(player)
	local p = profiles[player]
	if not p then return {} end
	local rebirthReq = BigNum.grow(Config.REBIRTH_LIFETIME_REQ, 10, p.stars)
	return {
		Cash = BigNum.format(p.Cash),
		Register = BigNum.format(p.Register),
		RegisterCap = BigNum.format(Config.RegisterCapacity(economyView(p))),
		IncomePerMin = BigNum.format(Config.IncomePerMinute(economyView(p))),
		Lifetime = BigNum.format(p.Lifetime),
		stations = p.stations, maxStations = maxStations(p), tier = p.tier,
		snack = p.snack, cleaner = p.cleaner, tech = p.tech, manager = p.manager,
		stars = p.stars, expand = p.expand,
		dailyReady = os.time() - (p.lastDaily or 0) >= 20 * 3600,
		lifetimeExp = p.Lifetime.e or 0, lifetimeMant = p.Lifetime.m or 0,
		passes = p.passes,
		costStation = BigNum.format(Config.StationCost(p.stations)),
		costUpgrade = BigNum.format(Config.UpgradeAllCost(p.stations, p.tier)),
		costExpand = BigNum.format(BigNum.mulNumber(BigNum.fromNumber(Config.EXPAND_COST), (p.expand + 1) * 4)),
		rebirthReq = BigNum.format(rebirthReq),
	}
end

-- ---------- save / load ----------
local function savePlayer(player)
	local p = profiles[player]
	if not p or not store then return end
	local data = {
		Cash = BigNum.serialize(p.Cash), Register = BigNum.serialize(p.Register), Lifetime = BigNum.serialize(p.Lifetime),
		stations = p.stations, tier = p.tier, expand = p.expand, snack = p.snack,
		cleaner = p.cleaner, tech = p.tech, manager = p.manager, stars = p.stars,
		lastDaily = p.lastDaily, passes = p.passes, codes = p.redeemed,
		incomeSnap = BigNum.serialize(Config.IncomePerMinute(economyView(p))),
		lastSeen = os.time(),
	}
	pcall(function()
		store:SetAsync("player_" .. player.UserId, data)
	end)
end

local function loadPlayer(player)
	local p = defaultProfile()
	local offlineGain = nil
	if store then
		local ok, data = pcall(function()
			return store:GetAsync("player_" .. player.UserId)
		end)
		if ok and type(data) == "table" then
			p.Cash = BigNum.deserialize(data.Cash)
			p.Register = BigNum.deserialize(data.Register)
			p.Lifetime = BigNum.deserialize(data.Lifetime)
			p.stations = data.stations or 1
			p.tier = data.tier or 1
			p.expand = data.expand or 0
			p.snack = data.snack or false
			p.cleaner = data.cleaner or false
			p.tech = data.tech or false
			p.manager = data.manager or false
			p.stars = data.stars or 0
			p.lastDaily = data.lastDaily or 0
			p.passes = data.passes or p.passes
			p.redeemed = data.codes or {}
			-- offline earnings, capped at 12h
			if data.lastSeen and data.incomeSnap then
				local elapsed = math.min(os.time() - data.lastSeen, Config.OFFLINE_CAP_SECONDS)
				if elapsed > 300 then
					local rate = BigNum.deserialize(data.incomeSnap)
					local gain = BigNum.mulNumber(rate, (elapsed / 60) * Config.OfflineEfficiency(p))
					p.Cash = BigNum.add(p.Cash, gain)
					p.Lifetime = BigNum.add(p.Lifetime, gain)
					offlineGain = BigNum.format(gain)
				end
			end
		end
	end
	-- gamepass ownership
	for passName, passId in pairs(Config.PASSES) do
		if passId and passId > 0 then
			local ok, owns = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, passId)
			end)
			if ok and owns then p.passes[passName] = true end
		end
	end
	profiles[player] = p
	return offlineGain
end

Players.PlayerAdded:Connect(function(player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local fr = Instance.new("IntValue")
	fr.Name = "Franchise"
	fr.Parent = stats
	local st = Instance.new("IntValue")
	st.Name = "Stations"
	st.Parent = stats
	stats.Parent = player

	local plot = nil
	for i = 1, Config.MAX_PLOTS do
		if not usedPlots[i] then plot = i break end
	end
	if not plot then
		player:Kick("This cafe street is full - try another server!")
		return
	end
	usedPlots[plot] = player

	local offlineGain = loadPlayer(player)
	buildPlayerCafe(player, plot)
	refreshAttributes(player)
	if offlineGain then
		task.delay(4, function()
			notify(player, "While you were away your cafe earned " .. offlineGain .. " Cash! (offline, max 12h)")
		end)
	end
	task.delay(2, function()
		notify(player, "Welcome to Pixel Cafe Tycoon! Customers arrive automatically - collect the register and grow!")
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	savePlayer(player)
	local rec = cafes[player]
	if rec then
		usedPlots[rec.plot] = nil
		rec.refs.folder:Destroy()
		for _, npc in ipairs(rec.npcs) do
			npc.person.model:Destroy()
		end
		cafes[player] = nil
	end
	profiles[player] = nil
end)

task.spawn(function()
	while true do
		task.wait(60)
		for player, _ in pairs(profiles) do savePlayer(player) end
	end
end)

game:BindToClose(function()
	for player, _ in pairs(profiles) do savePlayer(player) end
end)

print("[PixelCafe] Server loaded - 12-plot city ready")

-- ================= COMPETITIONS (center-city Orb Rush) =================
local ARENA_CENTER = cityInfo.arenaCenter
local compState = { active = false, endsAt = 0, nextAt = os.time() + 45, scores = {}, orbs = {} }
local function setCompSign(text)
	local gui = cityInfo.compSign and cityInfo.compSign:FindFirstChildWhichIsA("SurfaceGui")
	local l = gui and gui:FindFirstChildWhichIsA("TextLabel")
	if l then l.Text = text end
end
local function giveCash(player, amount)
	local p = profiles[player]
	if not p then return end
	p.Cash = BigNum.add(p.Cash, amount)
	p.Lifetime = BigNum.add(p.Lifetime, amount)
	refreshAttributes(player)
end
local spawnOrb -- forward declaration
local function onOrbTouch(orb, other)
	local character = other and other.Parent
	local plr = character and Players:GetPlayerFromCharacter(character)
	if not plr or not compState.active then return end
	compState.scores[plr] = (compState.scores[plr] or 0) + 1
	notify(plr, string.format("Orb! %d collected", compState.scores[plr]))
	local i = table.find(compState.orbs, orb)
	if i then table.remove(compState.orbs, i) end
	orb:Destroy()
	spawnOrb()
end
spawnOrb = function()
	local ang = math.random() * math.pi * 2
	local r = math.random(8, 24)
	local pos = Vector3.new(ARENA_CENTER.X + math.cos(ang) * r, 3.5, ARENA_CENTER.Z + math.sin(ang) * r * 0.6)
	local orb = Instance.new("Part")
	orb.Name = "CompOrb"
	orb.Shape = Enum.PartType.Ball
	orb.Size = Vector3.new(2.4, 2.4, 2.4)
	orb.CFrame = CFrame.new(pos)
	orb.Color = Color3.fromRGB(255, 210, 60)
	orb.Material = Enum.Material.Neon
	orb.Anchored = true
	orb.CanCollide = false
	orb.Parent = cityInfo.orbFolder
	local pl = Instance.new("PointLight")
	pl.Color = Color3.fromRGB(255, 210, 60)
	pl.Range = 18
	pl.Brightness = 2
	pl.Parent = orb
	orb.Touched:Connect(function(other) onOrbTouch(orb, other) end)
	table.insert(compState.orbs, orb)
end
task.spawn(function()
	while true do
		task.wait(1)
		local now = os.time()
		if not compState.active and now >= compState.nextAt then
			compState.active = true
			compState.endsAt = now + Config.COMPETITION_DURATION
			compState.scores = {}
			for _ = 1, Config.COMPETITION_ORBS do spawnOrb() end
			for plr in pairs(profiles) do
				notify(plr, "ORB RUSH at the Esports Arena! Grab the gold orbs!")
			end
		elseif compState.active and now < compState.endsAt then
			setCompSign(string.format("ORB RUSH! %d s LEFT", compState.endsAt - now))
		elseif compState.active then
			compState.active = false
			compState.nextAt = now + Config.COMPETITION_INTERVAL
			for _, orb in ipairs(compState.orbs) do orb:Destroy() end
			compState.orbs = {}
			local best, bestN = nil, 0
			for plr, n in pairs(compState.scores) do
				if n > bestN then best, bestN = plr, n end
				if n > 0 then giveCash(plr, BigNum.fromNumber(5000 * n)) end
			end
			if best then
				for plr in pairs(profiles) do
					notify(plr, string.format("%s won Orb Rush with %d orbs!", best.DisplayName, bestN))
				end
				giveCash(best, BigNum.fromNumber(50000))
			end
		else
			setCompSign(string.format("NEXT ORB RUSH IN %d s", math.max(0, compState.nextAt - now)))
		end
	end
end)

-- ================= ADMIN (owner only) =================
Players.PlayerAdded:Connect(function(plr)
	while profiles[plr] == nil and plr.Parent == Players do task.wait(0.2) end
	if profiles[plr] == nil then return end
	if Config.IsAdmin(plr) then
		adminToggleRemote:FireClient(plr, true)
		notify(plr, "Welcome, owner! Admin panel unlocked (ADMIN button).")
	end
end)
adminActionRemote.OnServerEvent:Connect(function(plr, action, value)
	if not Config.IsAdmin(plr) then return end
	local p = profiles[plr]
	if not p then return end
	if action == "Cash10K" then giveCash(plr, BigNum.fromNumber(10000)) notify(plr, "+10K Cash (admin)")
	elseif action == "Cash1M" then giveCash(plr, BigNum.fromNumber(1000000)) notify(plr, "+1M Cash (admin)")
	elseif action == "Star" then
		p.stars = p.stars + 1
		notify(plr, "+1 Franchise Star (admin)")
	elseif action == "FillStations" then
		p.stations = math.min(maxStations(p), p.stations + 6)
		rebuildStations(plr)
		notify(plr, "Stations boosted (admin)")
	elseif action == "StartComp" then
		compState.nextAt = os.time()
		notify(plr, "Competition starting...")
	elseif action == "Announce" and type(value) == "string" then
		for p2 in pairs(profiles) do notify(p2, "ANNOUNCEMENT: " .. value:sub(1, 120)) end
	elseif action == "Speed" then
		local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = hum.WalkSpeed >= 32 and 16 or 32 end
	end
	refreshAttributes(plr)
end)
