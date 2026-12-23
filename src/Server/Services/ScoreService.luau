--!strict
-- Sharp Eye points and awards (GDD: Scoring, Swap Shift). Pure functions: the callers pass in what
-- happened. XP and Tickets arrive with profiles in M5.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Types = require(ReplicatedStorage:WaitForChild("Types"))

local ScoreService = {}

local Points = Config.Points

export type Tag = { player: any, exhibitId: string }
export type Vote = { player: any, door: Types.Door }
export type LoopScore = { points: number, correct: boolean?, exact: number, first: boolean, loneWolf: boolean }
export type Row = { points: number, votes: number, correct: number, exact: number, loneWolf: number, fooled: number }

local function emptyScore(): LoopScore
	return { points = 0, correct = nil, exact = 0, first = false, loneWolf = false }
end

-- Did the player tag this change? `ids` are all the exhibits it touched (two for a swap).
function ScoreService.tagged(tags: { Tag }, player: any, ids: { string }): boolean
	for _, tag in tags do
		if tag.player == player and table.find(ids, tag.exhibitId) then
			return true
		end
	end
	return false
end

-- Night Shift. `targets` has one list of exhibit ids per anomaly; tags are in placing order.
function ScoreService.nightLoop(players: { any }, votes: { Vote }, tags: { Tag }, targets: { { string } }): { [any]: LoopScore }
	local correctDoor: Types.Door = if #targets > 0 then "Red" else "Green"
	local right, wrong = 0, 0
	for _, vote in votes do
		if vote.door == correctDoor then
			right += 1
		else
			wrong += 1
		end
	end
	local scores: { [any]: LoopScore } = {}
	for _, player in players do
		scores[player] = emptyScore()
	end
	for _, vote in votes do
		local score = scores[vote.player]
		if score then
			score.correct = vote.door == correctDoor
			if score.correct then
				score.points += Points.correctVote
				if right < wrong then
					score.loneWolf = true
					score.points += Points.loneWolf
				end
			end
		end
	end
	for _, ids in targets do
		local firstGiven = false
		for _, tag in tags do
			if table.find(ids, tag.exhibitId) then
				local score = scores[tag.player]
				if not firstGiven then
					firstGiven = true
					if score then
						score.first = true
						score.points += Points.firstTag
					end
				end
			end
		end
		for player, score in scores do
			if ScoreService.tagged(tags, player, ids) then
				score.exact += 1
				score.points += Points.exactTag
			end
		end
	end
	return scores
end

-- One Swap Shift turn. Returns finder scores and the Curator's points.
function ScoreService.swapTurn(finders: { any }, votes: { Vote }, tags: { Tag }, targets: { { string } }): ({ [any]: LoopScore }, number)
	local correctDoor: Types.Door = if #targets > 0 then "Red" else "Green"
	local scores: { [any]: LoopScore } = {}
	local missed = 0
	for _, player in finders do
		local score = emptyScore()
		scores[player] = score
		for _, ids in targets do
			if ScoreService.tagged(tags, player, ids) then
				score.exact += 1
				score.points += Points.swapExactTag
			else
				missed += 1
			end
		end
	end
	local fooledByBluff = 0
	for _, vote in votes do
		local score = scores[vote.player]
		if score then
			score.correct = vote.door == correctDoor
			if score.correct then
				score.points += Points.swapCorrectVote
			else
				fooledByBluff += 1
			end
		end
	end
	if #targets == 0 then
		return scores, if fooledByBluff * 2 > #votes then Points.swapBluff else 0
	end
	return scores, math.min(missed * Points.swapFooled, Config.Curator.maxFooledPointsPerTurn)
end

function ScoreService.newRow(): Row
	return { points = 0, votes = 0, correct = 0, exact = 0, loneWolf = 0, fooled = 0 }
end

function ScoreService.add(row: Row, score: LoopScore)
	row.points += score.points
	row.exact += score.exact
	if score.correct ~= nil then
		row.votes += 1
		row.correct += if score.correct then 1 else 0
	end
	row.loneWolf += if score.loneWolf then 1 else 0
end

-- Everyone tied for the best non-zero value of each award.
function ScoreService.awards(board: { [any]: Row }): { [any]: { string } }
	local result: { [any]: { string } } = {}
	for player in board do
		result[player] = {}
	end
	for _, award in { { "exact", "Eagle Eye" }, { "loneWolf", "Lone Wolf" } } do
		local best = 0
		for _, row in board do
			best = math.max(best, (row :: any)[award[1]])
		end
		for player, row in board do
			if best > 0 and (row :: any)[award[1]] == best then
				table.insert(result[player], award[2])
			end
		end
	end
	return result
end

return ScoreService
