--!strict
-- Rank, streak and weekly challenge arithmetic (GDD: Progression). Pure; used by both sides.

local Rewards = require(script.Parent:WaitForChild("Rewards"))
local Seed = require(script.Parent:WaitForChild("Seed"))

local Progression = {}

Progression.Xp = {
	correctVote = 10,
	exactTag = 15,
	firstTag = 5,
	loneWolf = 20,
	shiftCompleted = 50,
	shiftFailed = 15,
	fooledFinder = 10,
	firstDaily = 100,
	newEntry = 25,
	friendBonus = 0.2,
}

-- 25 to 40 for a completed shift, depending on strikes left.
Progression.Tickets = { completed = 25, perStrikeLeft = 5, failed = 10, firstDaily = 60, challenge = 50 }
Progression.ChallengePassXp = 150

-- XP from this rank to the next.
function Progression.rankCost(rank: number): number
	return 100 + 50 * (rank - 1)
end

-- Adds XP and returns the ranks reached. At the top rank XP stops counting.
function Progression.addXp(profile: { rank: number, xp: number }, amount: number): { number }
	local reached = {}
	profile.xp += amount
	while profile.rank < Rewards.MaxRank and profile.xp >= Progression.rankCost(profile.rank) do
		profile.xp -= Progression.rankCost(profile.rank)
		profile.rank += 1
		table.insert(reached, profile.rank)
	end
	if profile.rank >= Rewards.MaxRank then
		profile.xp = 0
	end
	return reached
end

function Progression.passTier(passXp: number): number
	return math.min(Rewards.Season.tiers, passXp // Rewards.Season.xpPerTier)
end

-- Weeks start on Monday, UTC. Day 0 of Unix time was a Thursday.
function Progression.weekNumber(day: number): number
	return (day + 3) // 7
end

-- The streak after finishing a Daily Shift on `day`, and whether this week's free freeze was used.
-- One missed day is forgiven once a week. Counting never goes back: rewards already won are kept.
function Progression.nextStreak(streak: number, lastDay: number?, day: number, freezeWeek: number?): (number, boolean)
	if not lastDay or day <= lastDay then
		return math.max(streak, 1), false
	elseif day - lastDay == 1 then
		return streak + 1, false
	elseif day - lastDay == 2 and freezeWeek ~= Progression.weekNumber(day) then
		return streak + 1, true
	end
	return 1, false
end

export type Challenge = { id: string, text: string, event: string, goal: number }

-- `event` names are counted by ProgressService.
Progression.ChallengePool = {
	{ id = "Votes20", text = "Make 20 correct calls", event = "correct", goal = 20 },
	{ id = "Tags10", text = "Tag 10 anomalies exactly", event = "exact", goal = 10 },
	{ id = "First5", text = "Be first to tag 5 anomalies", event = "first", goal = 5 },
	{ id = "Shifts5", text = "Finish 5 shifts", event = "shift", goal = 5 },
	{ id = "Wins3", text = "Reach sunrise 3 times", event = "win", goal = 3 },
	{ id = "Rotation3", text = "Tag 3 turned exhibits", event = "exact:Rotation", goal = 3 },
	{ id = "Swap3", text = "Tag 3 swapped exhibits", event = "exact:Swap", goal = 3 },
	{ id = "Behaviour3", text = "Tag 3 exhibits that move", event = "exact:Behaviour", goal = 3 },
	{ id = "Daily3", text = "Finish 3 Daily Shifts", event = "daily", goal = 3 },
	{ id = "Fooled5", text = "Fool 5 finders as the Curator", event = "fooled", goal = 5 },
} :: { Challenge }

-- The same three for everyone, all week.
function Progression.weeklyChallenges(week: number): { Challenge }
	local stream = Seed.new(Seed.hash(`weekly:{week}`))
	local pool = table.clone(Progression.ChallengePool)
	local picked = {}
	for _ = 1, 3 do
		table.insert(picked, table.remove(pool, stream:nextInteger(1, #pool)) :: Challenge)
	end
	return picked
end

return Progression
