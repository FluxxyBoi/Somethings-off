--!strict
-- Turns what happens in a match into XP, Tickets, logbook entries, challenges and badges
-- (GDD: Progression). Nothing here affects anomalies, votes or points.

local BadgeService = game:GetService("BadgeService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AnomalyDefs = require(ReplicatedStorage:WaitForChild("AnomalyDefs"))
local Catalog = require(ReplicatedStorage:WaitForChild("Catalog"))
local Net = require(ReplicatedStorage:WaitForChild("Net"))
local Progression = require(ReplicatedStorage:WaitForChild("Progression"))
local Seed = require(ReplicatedStorage:WaitForChild("Seed"))
local Types = require(ReplicatedStorage:WaitForChild("Types"))
local Grants = require(script.Parent.Parent:WaitForChild("Grants"))

local ProgressService = {}

local MonetizationService: any
local ProfileService: any
local SocialWrapper: any
local Telemetry: any

type Gains = { xp: number, tickets: number, notices: { string } }
local gains: { [Player]: Gains } = {} -- this match, for the results screen

local wingIds: { [string]: { string } } = {}
for _, def in AnomalyDefs.all() do
	wingIds[def.wing] = wingIds[def.wing] or {}
	table.insert(wingIds[def.wing], def.id)
end

function ProgressService.week(): number
	return Progression.weekNumber(Seed.dayNumber(os.time()))
end

function ProgressService.badge(player: Player, key: string)
	local id = Catalog.Badges[key].id
	if id > 0 then
		task.spawn(function()
			local ok, err = pcall(function()
				BadgeService:AwardBadgeAsync(player.UserId, id)
			end)
			if not ok then
				warn(`[ProgressService] badge {key}: {err}`)
			end
		end)
	end
end

-- Runs `change` on the profile, then logs Tickets, gives badges and tells the player. During a match
-- it counts towards the results screen, unless `now` is set, as for purchases.
function ProgressService.apply(player: Player, kind: string, change: (Types.Profile, Grants.Log) -> (), now: boolean?)
	ProfileService.update(player, function(profile)
		local log = Grants.newLog()
		local balance = profile.tickets
		change(profile, log)
		for _, entry in log.tickets do
			balance += entry.amount
			Telemetry.tickets(player, entry.amount, balance, kind, entry.source)
		end
		for _, key in log.badges do
			ProgressService.badge(player, key)
		end
		local mine = if now then nil else gains[player]
		if mine then
			mine.xp += log.xp
			for _, entry in log.tickets do
				mine.tickets += math.max(entry.amount, 0)
			end
		end
		for _, text in log.notices do
			if mine then
				table.insert(mine.notices, text)
			else
				Net.get("Notice"):FireClient(player, text)
			end
		end
	end)
end

function ProgressService.beginMatch()
	table.clear(gains)
end

-- What the player earned this match so far.
function ProgressService.gains(player: Player): Gains
	gains[player] = gains[player] or { xp = 0, tickets = 0, notices = {} }
	return gains[player]
end

local function withFriendBonus(player: Player, xp: number): number
	return math.floor(xp * (if SocialWrapper.hasFriendHere(player) then 1 + Progression.Xp.friendBonus else 1))
end

-- One finished loop. `score` comes from ScoreService; `categories` are those of the anomalies the
-- player tagged; `earns` is false in Daily practice, where the answers are already known.
function ProgressService.loop(player: Player, score: any, categories: { string }, earns: boolean)
	ProgressService.gains(player)
	if not earns then
		return
	end
	local Xp = Progression.Xp
	ProgressService.apply(player, "Gameplay", function(profile, log)
		local week = ProgressService.week()
		local xp = score.exact * Xp.exactTag
		profile.stats.exactTags += score.exact
		if score.correct then
			xp += Xp.correctVote
			Grants.count(profile, "correct", 1, week, log)
		end
		if score.first then
			xp += Xp.firstTag
			Grants.count(profile, "first", 1, week, log)
		end
		if score.loneWolf then
			xp += Xp.loneWolf
			profile.stats.loneWolf += 1
			table.insert(log.badges, "LoneWolf")
		end
		if score.exact > 0 then
			Grants.count(profile, "exact", score.exact, week, log)
			if profile.stats.exactTags == score.exact then
				table.insert(log.badges, "FirstTag")
			end
		end
		for _, category in categories do
			Grants.count(profile, `exact:{category}`, 1, week, log)
		end
		if xp > 0 then
			Grants.xp(profile, withFriendBonus(player, xp), log)
		end
	end)
end

function ProgressService.found(player: Player, def: Types.AnomalyDef)
	ProgressService.gains(player)
	ProgressService.apply(player, "Gameplay", function(profile, log)
		Grants.entry(profile, def.id, os.time(), def.wing, wingIds[def.wing], log)
	end)
end

function ProgressService.curated(player: Player, fooled: number, finders: number)
	ProgressService.gains(player)
	ProgressService.apply(player, "Gameplay", function(profile, log)
		if fooled > 0 then
			profile.stats.curatorFools += fooled
			Grants.count(profile, "fooled", fooled, ProgressService.week(), log)
			Grants.xp(profile, withFriendBonus(player, fooled * Progression.Xp.fooledFinder), log)
			if fooled == finders then
				table.insert(log.badges, "FooledEveryone")
			end
		end
	end)
end

-- The end of a match for someone who took part. Swap Shift has no way to lose.
function ProgressService.finish(player: Player, won: boolean, strikes: number, earns: boolean, mode: string)
	ProgressService.gains(player)
	ProgressService.apply(player, "Gameplay", function(profile, log)
		profile.stats.shifts += 1 -- also ends the tutorial, so it counts in practice too
		if not earns then
			return
		end
		local week = ProgressService.week()
		local Tickets, Xp = Progression.Tickets, Progression.Xp
		local tickets = Tickets.failed
		Grants.count(profile, "shift", 1, week, log)
		if won then
			tickets = Tickets.completed
				+ (if mode == "SwapShift" then Tickets.perStrikeLeft else Tickets.perStrikeLeft * (3 - strikes))
			Grants.xp(profile, withFriendBonus(player, Xp.shiftCompleted), log)
			if mode ~= "SwapShift" then
				profile.stats.wins += 1
				Grants.count(profile, "win", 1, week, log)
				table.insert(log.badges, "FirstShift")
				if strikes == 0 then
					profile.stats.perfect += 1
					table.insert(log.badges, "PerfectShift")
				end
			end
		else
			Grants.xp(profile, withFriendBonus(player, Xp.shiftFailed), log)
		end
		Grants.tickets(profile, math.floor(tickets * MonetizationService.ticketMultiplier(player)), "Shift", log)
	end)
end

function ProgressService.tagged(player: Player)
	ProfileService.update(player, function(profile)
		profile.stats.tags += 1
	end)
end

function ProgressService.Init(modules: { [string]: any })
	MonetizationService = modules.MonetizationService
	ProfileService = modules.ProfileService
	SocialWrapper = modules.SocialWrapper
	Telemetry = modules.Telemetry
end

function ProgressService.Start()
	Players.PlayerRemoving:Connect(function(player)
		gains[player] = nil
	end)
end

return ProgressService
