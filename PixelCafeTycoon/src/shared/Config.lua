-- Pixel Cafe Tycoon - shared configuration & economy formulas.
local BigNum = require(script.Parent.BigNum)

local Config = {}

Config.MAX_PLOTS = 12

-- Admin panel access (owner only). Put your Roblox USERNAME(S) here,
-- or numeric UserIds in ADMIN_USERIDS for permanent safety.
Config.ADMIN_USERNAMES = { "palsaksham614-lgtm" }
Config.ADMIN_USERIDS = {}

function Config.IsAdmin(player)
	for _, id in ipairs(Config.ADMIN_USERIDS) do
		if player.UserId == id then return true end
	end
	for _, name in ipairs(Config.ADMIN_USERNAMES) do
		if player.Name == name then return true end
	end
	return false
end

-- Central city competition (Orb Rush at the arena)
Config.COMPETITION_INTERVAL = 150 -- seconds between competitions
Config.COMPETITION_DURATION = 60
Config.COMPETITION_ORBS = 8
Config.MAX_STATIONS = 18
Config.OFFLINE_CAP_SECONDS = 12 * 60 * 60
Config.SAVE_DATASTORE = "PixelCafeTycoon_v1"

-- GamePass IDs: create passes on the Creator Dashboard and paste IDs here.
-- 0 = disabled (nobody owns it). Checking is server-side and safe.
Config.PASSES = {
	DoubleCash = 0,
	AutoCollect = 0,
	VIP = 0,
}

-- Economy bases
Config.START_CASH = 500
Config.STATION_BASE_COST = 150
Config.STATION_COST_GROWTH = 1.52
Config.STATION_BASE_INCOME_PER_MIN = 30 -- per occupied station at tier 1
Config.TIER_INCOME_GROWTH = 1.85
Config.TIER_COST_GROWTH = 2.1
Config.SNACK_COST = 2500
Config.SNACK_MULT = 1.5
Config.CLEANER_COST = 5000
Config.TECH_COST = 12000
Config.MANAGER_COST = 30000
Config.EXPAND_COST = 7500 -- unlocks stations 7-12, then 13-18 price doubles
Config.REBIRTH_LIFETIME_REQ = BigNum.new(5, 8) -- 5e8 lifetime to first rebirth

function Config.StationCost(existingCount)
	return BigNum.grow(BigNum.fromNumber(Config.STATION_BASE_COST), Config.STATION_COST_GROWTH, existingCount)
end

function Config.UpgradeAllCost(stationCount, currentTier)
	if stationCount <= 0 then return BigNum.fromNumber(0) end
	local per = BigNum.grow(BigNum.fromNumber(120), Config.TIER_COST_GROWTH, currentTier - 1)
	return BigNum.mulNumber(per, stationCount)
end

function Config.IncomePerMinute(profile)
	-- profile: {stations, tier, snack, cleaner, tech, manager, stars, passes}
	local stationPart = BigNum.fromNumber(Config.STATION_BASE_INCOME_PER_MIN)
	stationPart = BigNum.mulNumber(stationPart, profile.stations)
	stationPart = BigNum.grow(stationPart, Config.TIER_INCOME_GROWTH, profile.tier - 1)
	if profile.snack then stationPart = BigNum.mulNumber(stationPart, Config.SNACK_MULT) end
	if profile.cleaner then stationPart = BigNum.mulNumber(stationPart, 1.2) end
	if profile.tech then stationPart = BigNum.mulNumber(stationPart, 1.25) end
	if profile.manager then stationPart = BigNum.mulNumber(stationPart, 1.4) end
	stationPart = BigNum.mulNumber(stationPart, 1 + (profile.stars or 0) * 0.5)
	if profile.passes and profile.passes.DoubleCash then stationPart = BigNum.mulNumber(stationPart, 2) end
	if profile.passes and profile.passes.VIP then stationPart = BigNum.mulNumber(stationPart, 1.5) end
	return stationPart
end

function Config.RegisterCapacity(profile)
	local cap = BigNum.grow(BigNum.fromNumber(2000), 3.2, profile.stations)
	if profile.manager then cap = BigNum.mulNumber(cap, 5) end
	return cap
end

function Config.OfflineEfficiency(profile)
	if profile.manager then return 0.7 end
	if profile.tech then return 0.55 end
	if profile.cleaner then return 0.4 end
	return 0.25
end

return Config
