--!strict
-- Decides what each loop contains (GDD: Rules, Selection). Pure: all state comes in through the
-- context and all randomness through the stream, so the tests can check it exhaustively.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Seed = require(ReplicatedStorage:WaitForChild("Seed"))
local Types = require(ReplicatedStorage:WaitForChild("Types"))

local ShiftDirector = {}

type Def = Types.AnomalyDef

export type Context = {
	defs: { Def },
	loop: number, -- 1-based
	correctLoops: number,
	normalStreak: number, -- normal loops in a row just before this one
	anomalyStreak: number,
	previousCategory: string?, -- category of the last anomaly
	normalLoopChance: number,
	tutorialId: string?, -- forced on loop 2 when a new player is present
	seen: { [string]: boolean }?, -- ids in any current lobby member's logbook
	secondsSinceUsed: { [string]: number }?, -- on this server
}

function ShiftDirector.isNormalLoop(ctx: Context, stream: Seed.Stream): boolean
	if ctx.loop == 1 then
		return true
	elseif ctx.loop == 2 or ctx.normalStreak >= Config.Shift.maxNormalStreak then
		return false
	elseif ctx.anomalyStreak >= Config.Shift.maxAnomalyStreak then
		return true
	end
	return stream:nextFloat() < ctx.normalLoopChance
end

function ShiftDirector.band(ctx: Context): (number, number)
	if ctx.loop <= 2 then
		return 1, 1
	end
	local bands = Config.Shift.difficultyBands
	local band = bands[math.clamp(ctx.correctLoops + 1, 1, #bands)]
	return band.min, band.max
end

function ShiftDirector.weight(ctx: Context, def: Def): number
	local weight = 1
	if ctx.seen and not ctx.seen[def.id] then
		weight *= Config.Selection.unseenWeight
	end
	local since = ctx.secondsSinceUsed and ctx.secondsSinceUsed[def.id]
	if since and since < Config.Selection.recentSeconds then
		weight *= Config.Selection.recentWeight
	end
	return weight
end

function ShiftDirector.pickAnomaly(ctx: Context, stream: Seed.Stream): Def?
	if ctx.loop == 2 and ctx.tutorialId then
		for _, def in ctx.defs do
			if def.id == ctx.tutorialId and def.enabled then
				return def
			end
		end
	end
	local min, max = ShiftDirector.band(ctx)
	-- The no-repeat rule gives way only if live overrides leave nothing else in the band.
	for _, allowRepeat in { false, true } do
		local candidates, weights = {}, {}
		for _, def in ctx.defs do
			if
				def.enabled
				and def.difficulty >= min
				and def.difficulty <= max
				and (allowRepeat or def.category ~= ctx.previousCategory)
			then
				table.insert(candidates, def)
				table.insert(weights, ShiftDirector.weight(ctx, def))
			end
		end
		local index = stream:pickWeighted(weights)
		if index then
			return candidates[index]
		end
	end
	return nil
end

-- The anomaly for the next loop, or nil for a normal loop.
function ShiftDirector.decide(ctx: Context, stream: Seed.Stream): Def?
	if ShiftDirector.isNormalLoop(ctx, stream) then
		return nil
	end
	return ShiftDirector.pickAnomaly(ctx, stream)
end

-- The whole Daily Shift up front: enough loops for six correct calls and two strikes. Difficulty
-- follows the loop number and lobby history is ignored, so every group gets the same list.
-- Each entry is an anomaly, or false for a normal loop.
function ShiftDirector.planDaily(defs: { Def }, stream: Seed.Stream): { Def | false }
	local plan: { Def | false } = {}
	local normalStreak, anomalyStreak = 0, 0
	local previousCategory: string? = nil
	for loop = 1, Config.Shift.hoursToWin + Config.Shift.maxStrikes - 1 do
		local def = ShiftDirector.decide({
			defs = defs,
			loop = loop,
			correctLoops = loop - 1,
			normalStreak = normalStreak,
			anomalyStreak = anomalyStreak,
			previousCategory = previousCategory,
			normalLoopChance = Config.Live.normalLoopChance,
		}, stream)
		plan[loop] = def or false
		if def then
			normalStreak, anomalyStreak = 0, anomalyStreak + 1
			previousCategory = def.category
		else
			normalStreak, anomalyStreak = normalStreak + 1, 0
		end
	end
	return plan
end

return ShiftDirector
