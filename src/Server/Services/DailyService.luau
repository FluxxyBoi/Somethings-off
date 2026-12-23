--!strict
-- The Daily Shift: one scored attempt per UTC day, streaks, and friends' results.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage:WaitForChild("Net"))
local Progression = require(ReplicatedStorage:WaitForChild("Progression"))
local Seed = require(ReplicatedStorage:WaitForChild("Seed"))
local Grants = require(script.Parent.Parent:WaitForChild("Grants"))

local DailyService = {}

-- One number per player, day * 1000 + points: friends' results are read in one request, and that
-- needs an ordered store.
local STORE_NAME = "DailyScores_v1"
local MAX_FRIENDS = 100
local MAX_ROWS = 10

local MonetizationService: any
local ProfileService: any
local ProgressService: any
local store: any

function DailyService.pack(day: number, points: number): number
	return day * 1000 + math.clamp(points, 0, 999)
end

-- The points in a packed score, or nil if it is from another day.
function DailyService.unpack(score: number, day: number): number?
	return if score // 1000 == day then score % 1000 else nil
end

function DailyService.today(): number
	return Seed.dayNumber(os.time())
end

-- Uses up today's scored attempt. Returns false if it was used before: then this is practice.
function DailyService.begin(player: Player, day: number): boolean
	local profile = ProfileService.get(player)
	if not profile or (profile.daily.startedDay or 0) >= day then
		return false
	end
	ProfileService.update(player, function(p)
		p.daily.startedDay = day
	end)
	return true
end

local function sendBoard(player: Player, day: number)
	local ids: { number } = {}
	pcall(function()
		ids = player:GetFriendsWhoPlayedAsync()
	end)
	local keys = { `player_{player.UserId}` }
	for index = 1, math.min(#ids, MAX_FRIENDS - 1) do
		table.insert(keys, `player_{ids[index]}`)
	end
	local ok, result = pcall(function()
		return store:BatchGetAsync(keys)
	end)
	local rows = {}
	for key, entry in if ok then result else {} do
		local points = DailyService.unpack(entry.value, day)
		if points then
			table.insert(rows, { userId = tonumber(string.sub(key, #"player_" + 1)), points = points })
		end
	end
	table.sort(rows, function(a, b)
		return a.points > b.points
	end)
	if player.Parent == Players then
		Net.get("DailyBoard"):FireClient(player, { day = day, rows = table.move(rows, 1, MAX_ROWS, 1, {}) })
	end
end

-- Keeps the result of a scored attempt, then shows the friends board. `grid` has one character per
-- loop: 1 right, 0 wrong, - no vote.
function DailyService.finish(player: Player, day: number, scored: boolean, points: number, grid: string)
	if scored then
		ProgressService.apply(player, "TimedReward", function(profile, log)
			Grants.daily(profile, day, points, grid, log)
			Grants.xp(profile, Progression.Xp.firstDaily, log)
			local tickets = math.floor(Progression.Tickets.firstDaily * MonetizationService.ticketMultiplier(player))
			Grants.tickets(profile, tickets, "Daily", log)
			Grants.count(profile, "daily", 1, Progression.weekNumber(day), log)
		end)
	end
	task.spawn(function()
		if scored then
			local ok, err = pcall(function()
				store:SetAsync(`player_{player.UserId}`, DailyService.pack(day, points), { player.UserId })
			end)
			if not ok then
				warn(`[DailyService] could not save the score: {err}`)
			end
		end
		sendBoard(player, day)
	end)
end

function DailyService.Init(modules: { [string]: any })
	MonetizationService = modules.MonetizationService
	ProfileService = modules.ProfileService
	ProgressService = modules.ProgressService
	store = ProfileService.dataStore(STORE_NAME, true)
end

return DailyService
