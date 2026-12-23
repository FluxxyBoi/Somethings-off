--!strict
-- The shape of a saved profile: defaults, migrations and what a client may see (GDD: Player data).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Rewards = require(ReplicatedStorage:WaitForChild("Rewards"))
local Types = require(ReplicatedStorage:WaitForChild("Types"))

local ProfileData = {}

ProfileData.SCHEMA = 1
ProfileData.MAX_RECEIPTS = 100

function ProfileData.new(): Types.Profile
	return {
		schema = ProfileData.SCHEMA,
		rank = 1,
		xp = 0,
		tickets = 0,
		logbook = {},
		owned = {},
		equipped = { emotes = {} },
		stats = { shifts = 0, wins = 0, perfect = 0, tags = 0, exactTags = 0, loneWolf = 0, curatorFools = 0 },
		daily = { streak = 0 },
		weekly = { week = 0, counts = {}, done = {} },
		pass = { season = Rewards.Season.number, premium = false, xp = 0, claimed = {} },
		starterPackBought = false,
		starterPackOffered = false,
		ads = { day = 0, count = 0 },
		milestones = {},
		receipts = {},
		pendingGifts = {},
		scareCredits = 0,
		settings = { scares = true, captions = true, colourBlind = false, reducedMotion = false, music = 0.8, sfx = 0.8 },
	}
end

-- Migrations[n] turns a schema n profile into schema n + 1. Append only; never remove data.
ProfileData.Migrations = {} :: { [number]: (any) -> () }

-- Adds fields that newer code expects, without touching what is there.
local function fill(target: any, defaults: any)
	for key, value in defaults do
		if target[key] == nil then
			target[key] = if type(value) == "table" then table.clone(value) else value
		elseif type(value) == "table" and type(target[key]) == "table" then
			fill(target[key], value)
		end
	end
end

-- A usable profile from saved data, or nil if it was written by a newer version of the game: then
-- this server must not touch it.
function ProfileData.prepare(saved: any): Types.Profile?
	if saved == nil then
		return ProfileData.new()
	end
	if type(saved.schema) ~= "number" or saved.schema > ProfileData.SCHEMA then
		return nil
	end
	while saved.schema < ProfileData.SCHEMA do
		local migrate = assert(ProfileData.Migrations[saved.schema], `no migration from schema {saved.schema}`)
		migrate(saved)
		saved.schema += 1
	end
	fill(saved, ProfileData.new())
	if saved.pass.season ~= Rewards.Season.number then
		saved.pass = ProfileData.new().pass -- a new season; its rewards already claimed stay owned
	end
	return saved
end

-- Remembers a purchase. Keeps the newest 100.
function ProfileData.addReceipt(profile: Types.Profile, purchaseId: string, now: number)
	profile.receipts[purchaseId] = now
	local count, oldestId, oldestAt = 0, nil :: string?, math.huge
	for id, at in profile.receipts do
		count += 1
		if at < oldestAt and id ~= purchaseId then
			oldestId, oldestAt = id, at
		end
	end
	if count > ProfileData.MAX_RECEIPTS and oldestId then
		profile.receipts[oldestId] = nil
	end
end

function ProfileData.copy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local result = {}
	for key, item in value do
		result[key] = ProfileData.copy(item)
	end
	return result
end

-- What the owner's client is sent.
function ProfileData.forClient(profile: Types.Profile): { [string]: any }
	local view = ProfileData.copy(profile)
	view.receipts, view.pendingGifts, view.schema = nil, nil, nil
	return view
end

return ProfileData
