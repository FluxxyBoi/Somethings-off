--!strict
-- Changes to one profile, with every follow-on reward. Pure: callers log and announce the result.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage:WaitForChild("Catalog"))
local Progression = require(ReplicatedStorage:WaitForChild("Progression"))
local Rewards = require(ReplicatedStorage:WaitForChild("Rewards"))
local Types = require(ReplicatedStorage:WaitForChild("Types"))

local Grants = {}

-- What happened, in order. `notices` are sentences for the player.
export type Log = { xp: number, tickets: { { amount: number, source: string } }, notices: { string }, badges: { string } }

function Grants.newLog(): Log
	return { xp = 0, tickets = {}, notices = {}, badges = {} }
end

function Grants.tickets(profile: Types.Profile, amount: number, source: string, log: Log)
	if amount ~= 0 then
		profile.tickets += amount
		table.insert(log.tickets, { amount = amount, source = source })
	end
end

function Grants.reward(profile: Types.Profile, reward: Rewards.Reward, source: string, log: Log): string
	local parts = {}
	if reward.tickets then
		Grants.tickets(profile, reward.tickets, source, log)
		table.insert(parts, `{reward.tickets} Tickets`)
	end
	for _, id in reward.items or {} do
		profile.owned[id] = true
		table.insert(parts, Catalog.Cosmetics[id].name)
	end
	return table.concat(parts, " + ")
end

-- XP also fills the Night Pass.
function Grants.xp(profile: Types.Profile, amount: number, log: Log)
	log.xp += amount
	profile.pass.xp += amount
	for _, rank in Progression.addXp(profile, amount) do
		local text = Grants.reward(profile, Rewards.Rank[rank], "RankUp", log)
		table.insert(log.notices, `Guard Rank {rank}! {text}`)
	end
end

-- Once per profile, for logbook and streak milestones.
local function milestone(profile: Types.Profile, id: string, title: string, reward: Rewards.Reward, log: Log): boolean
	if profile.milestones[id] then
		return false
	end
	profile.milestones[id] = true
	table.insert(log.notices, `{title}: {Grants.reward(profile, reward, "Milestone", log)}`)
	return true
end

-- Adds a logbook entry. `wingIds` are all the anomalies of that wing. Returns true if it was new.
function Grants.entry(profile: Types.Profile, id: string, now: number, wing: string, wingIds: { string }, log: Log): boolean
	if profile.logbook[id] then
		return false
	end
	profile.logbook[id] = now
	Grants.xp(profile, Progression.Xp.newEntry, log)
	local foundCount = 0
	for _, wingId in wingIds do
		foundCount += if profile.logbook[wingId] then 1 else 0
	end
	for _, step in Rewards.Logbook do
		if foundCount >= math.ceil(step.share * #wingIds) then
			local new = milestone(profile, `log_{wing}_{step.share * 100}`, `Logbook {step.share * 100}%`, step.reward, log)
			if new and step.badge then
				table.insert(log.badges, step.badge)
			end
		end
	end
	return true
end

-- Counts something towards this week's challenges and pays for the ones it completes.
function Grants.count(profile: Types.Profile, event: string, amount: number, week: number, log: Log)
	local weekly = profile.weekly
	if weekly.week ~= week then
		weekly.week, weekly.counts, weekly.done = week, {}, {}
	end
	for _, challenge in Progression.weeklyChallenges(week) do
		if challenge.event == event and not weekly.done[challenge.id] then
			local count = math.min((weekly.counts[challenge.id] or 0) + amount, challenge.goal)
			weekly.counts[challenge.id] = count
			if count == challenge.goal then
				weekly.done[challenge.id] = true
				profile.pass.xp += Progression.ChallengePassXp
				Grants.tickets(profile, Progression.Tickets.challenge, "Challenge", log)
				table.insert(log.notices, `Challenge done: {challenge.text}. {Progression.Tickets.challenge} Tickets`)
			end
		end
	end
end

-- Finishing the scored Daily Shift of `day`.
function Grants.daily(profile: Types.Profile, day: number, points: number, grid: string, log: Log)
	local daily = profile.daily
	if daily.lastDay and daily.lastDay >= day then
		return
	end
	local streak, frozen = Progression.nextStreak(daily.streak, daily.lastDay, day, daily.freezeWeek)
	daily.streak = streak
	daily.lastDay = day
	daily.todayResult = { day = day, points = points, grid = grid }
	if frozen then
		daily.freezeWeek = Progression.weekNumber(day)
		table.insert(log.notices, "Streak freeze used: the day you missed is forgiven")
	end
	for _, days in { 3, 7, 14, 30 } do
		if streak >= days then
			milestone(profile, `streak_{days}`, `{days}-day streak`, Rewards.Streak[days], log)
		end
	end
	if streak == 7 then
		table.insert(log.badges, "DailyWeek")
	end
end

return Grants
