--!strict
-- Runs the game: Lobby -> a match (Night Shift or Swap Shift) -> Results -> ModeVote -> again.
-- The state machine is one coroutine polling 10 times a second.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local AnomalyDefs = require(ReplicatedStorage:WaitForChild("AnomalyDefs"))
local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Net = require(ReplicatedStorage:WaitForChild("Net"))
local Seed = require(ReplicatedStorage:WaitForChild("Seed"))
local Types = require(ReplicatedStorage:WaitForChild("Types"))
local Activity = require(script.Parent.Parent:WaitForChild("Activity"))
local RemoteGuard = require(script.Parent.Parent:WaitForChild("RemoteGuard"))
local Stage = require(script.Parent.Parent:WaitForChild("Stage"))
local Zones = require(script.Parent.Parent:WaitForChild("Zones"))

local MatchController = {}

local TICK = 0.1

local AnomalyService: any
local CuratorService: any
local DailyService: any
local LiveConfig: any
local ProfileService: any
local ProgressService: any
local ScareService: any
local ScoreService: any
local ShiftDirector: any
local ShopService: any
local TagService: any
local Telemetry: any
local VoteService: any

local allDefs = AnomalyDefs.all()
local stream = Seed.new(Random.new():NextInteger(0, 2 ^ 31))

local state: Types.ShiftState = {
	mode = "NightShift",
	phase = "Lobby",
	loop = 0,
	correctLoops = 0,
	strikes = 0,
}
local participants: { Player } = {}
local benched: { [Player]: boolean } = {} -- idle too long; waiting in the Break Room
local curator: Player? = nil
local turnNumber, turnCount = 0, 0

type Board = { [Player]: any }
local board: Board = {}
local missed: { [string]: number } = {} -- logName -> how many players missed it this match
local newFinds: { [Player]: { string } } = {}

-- This session only. What a player keeps is in their profile.
local finishedMatches: { [Player]: number } = {}
local loopsPlayed: { [Player]: number } = {}
local idleLoops: { [Player]: number } = {}
local found: { [Player]: { [string]: boolean } } = {}
local lastUsed: { [string]: number } = {}

-- Daily Shift: the plan for the day the match began, who is on their scored attempt, and each
-- player's results so far, one character per loop.
local dailyDay = 0
local dailyPlan: { any } = {}
local dailyScored: { [Player]: boolean } = {}
local dailyGrid: { [Player]: string } = {}

type ModeChoice = { player: Player, mode: Types.ModeId }
local modeVotes: { ModeChoice } = {}

-- Players -------------------------------------------------------------------------------------

-- Has never finished a shift. Only meaningful once the profile has settled.
local function isNew(player: Player): boolean
	local profile = ProfileService.get(player)
	return (finishedMatches[player] or 0) == 0 and (profile == nil or profile.stats.shifts == 0)
end

local function readyPlayers(): { Player }
	local list = {}
	for _, player in Players:GetPlayers() do
		if benched[player] and Activity.idleSeconds(player) < 5 then
			benched[player] = nil
			idleLoops[player] = 0
		end
		if player.Presence == Enum.PlayerPresence.Connected and Zones.position(player) and not benched[player] and ProfileService.isSettled(player) then
			table.insert(list, player)
		end
	end
	return list
end

local function dropLeavers()
	for index = #participants, 1, -1 do
		if participants[index].Parent ~= Players then
			table.remove(participants, index)
		end
	end
end

local function addJoiners()
	for _, player in readyPlayers() do
		if not table.find(participants, player) then
			table.insert(participants, player)
			board[player] = board[player] or ScoreService.newRow()
		end
	end
end

-- Everyone who votes: all participants except the Curator.
local function voters(): { Player }
	local list = {}
	for _, player in participants do
		if player ~= curator then
			table.insert(list, player)
		end
	end
	return list
end

local function anyone(list: { Player }, zoneName: string): boolean
	for _, player in list do
		if Zones.isIn(player, zoneName) then
			return true
		end
	end
	return false
end

local function inMatch(): boolean
	return state.phase == "Walk" or state.phase == "Vote" or state.phase == "Reveal" or state.phase == "Curate"
end

-- Where a character that appears right now belongs; nil means the spawn is fine.
local function homeSpot(player: Player): string?
	if not inMatch() then
		return nil
	elseif benched[player] then
		return "BreakRoom"
	elseif not table.find(participants, player) then
		return if state.mode == "SwapShift" then "BreakRoom" else "Airlock"
	elseif state.phase == "Curate" then
		return if player == curator then "PortraitHall" else "BreakRoom"
	elseif state.phase == "Reveal" or VoteService.voteOf(player) then
		return "Airlock"
	end
	return if Stage.isOpen("StaffDoor") then nil else "PortraitHall"
end

-- Messages ------------------------------------------------------------------------------------

local function roleOf(player: Player): string
	if benched[player] then
		return "benched"
	elseif not table.find(participants, player) then
		return "waiting"
	elseif player == curator then
		return if state.phase == "Curate" then "curator" else "ghost"
	end
	return "guard"
end

local function sendState(player: Player)
	Net.get("StateUpdate"):FireClient(player, {
		mode = state.mode,
		phase = state.phase,
		loop = state.loop,
		correctLoops = state.correctLoops,
		strikes = state.strikes,
		timerEndsAt = state.timerEndsAt,
		guided = ProfileService.isSettled(player) and isNew(player),
		ownLoop = (loopsPlayed[player] or 0) + 1,
		hintDelay = LiveConfig.get("walkHintDelay"),
		role = roleOf(player),
		curatorName = if curator then curator.DisplayName else nil,
		turn = turnNumber,
		turns = turnCount,
		curating = if player == curator then CuratorService.status() else nil,
		players = #Players:GetPlayers(),
	})
end

local function setPhase(phase: Types.Phase, timerEndsAt: number?)
	state.phase = phase
	state.timerEndsAt = timerEndsAt
	for _, player in Players:GetPlayers() do
		sendState(player)
	end
end

local function secondsFromNow(seconds: number): number
	return Workspace:GetServerTimeNow() + seconds
end

local function timeIsUp(): boolean
	return Workspace:GetServerTimeNow() >= (state.timerEndsAt :: number)
end

-- Voting --------------------------------------------------------------------------------------

-- Shuts each door once everyone has gone through it. Vote doors open only when the airlock is
-- empty, so nobody can vote without walking the gallery. Returns true when voting is possible.
local function updateEntryDoors(elapsed: number): boolean
	if not anyone(participants, "StaffRoom") then
		Stage.setDoor("StaffDoor", false)
	end
	if not Stage.isOpen("RedDoor") then
		if anyone(participants, "Airlock") then
			if elapsed > Config.Shift.airlockLeaveSeconds then
				for _, player in participants do
					if Zones.isIn(player, "Airlock") then
						Stage.sendTo(player, "PortraitHall")
					end
				end
			end
			return false
		end
		Stage.setDoor("AirlockExit", false)
		Stage.setVoteDoors(true)
	end
	return true
end

-- Idle players abstain at once, so nobody waits out the timer for them.
local function everyoneVoted(): boolean
	for _, player in voters() do
		if not VoteService.voteOf(player) and not Activity.isIdle(player) then
			return false
		end
	end
	return true
end

-- Waits for the group's votes. No winner means nobody voted in time.
local function collectVotes(): (Types.Door?, { any })
	local startedAt = os.clock()
	VoteService.reset()
	TagService.clear()
	for _, player in participants do
		Stage.setHeld(player, false)
	end
	setPhase("Walk")
	while true do
		task.wait(TICK)
		dropLeavers()
		if #voters() == 0 then
			return nil, {}
		end
		for _, player in participants do
			if Activity.hasMoved(player) then
				Telemetry.step(player, "Card Closed") -- walking closes it, tap or not
			end
		end
		ScareService.update(state.phase == "Walk", voters(), curator)
		local elapsed = os.clock() - startedAt
		local votes = if updateEntryDoors(elapsed) then VoteService.poll(voters()) else {}
		for _, vote in votes do
			Stage.setHeld(vote.player, true)
			Telemetry.step(vote.player, "First Vote")
		end
		if #votes == 0 then
			if state.phase == "Vote" then -- the only voter left
				setPhase("Walk")
				startedAt = os.clock()
			elseif elapsed > Config.Shift.walkLimitSeconds then
				return nil, {}
			end
		elseif everyoneVoted() then
			return VoteService.tally(votes), votes
		elseif state.phase == "Walk" then
			setPhase("Vote", secondsFromNow(LiveConfig.get("voteTimerSeconds")))
		elseif timeIsUp() then
			return VoteService.tally(votes), votes
		end
	end
end

-- Moves everyone who was playing into the airlock and shuts it.
local function gatherInAirlock()
	for _, player in participants do
		if not Zones.isIn(player, "Airlock") then
			Stage.sendTo(player, "Airlock")
		end
	end
	Stage.setVoteDoors(false)
	Stage.setDoor("StaffDoor", false)
	Stage.setDoor("AirlockExit", false)
end

local function resetGallery()
	Stage.clearGallery() -- someone may have respawned or been moved during the reveal
	ScareService.endLoop()
	AnomalyService.revert()
	TagService.clear()
end

-- Counts idle loops and sends players who are away to the Break Room.
local function benchIdlePlayers()
	for index = #participants, 1, -1 do
		local player = participants[index]
		idleLoops[player] = if Activity.isIdle(player) then (idleLoops[player] or 0) + 1 else 0
		if idleLoops[player] >= Config.Afk.idleLoopsToBreakRoom then
			benched[player] = true
			table.remove(participants, index)
			Stage.sendTo(player, "BreakRoom")
		end
	end
end

-- Reveal --------------------------------------------------------------------------------------

local function finderNames(ids: { string }, tags: { any }): { string }
	local names = {}
	for _, tag in tags do
		if table.find(ids, tag.exhibitId) and not table.find(names, tag.player.DisplayName) then
			table.insert(names, tag.player.DisplayName)
		end
	end
	return names
end

-- Shows the result to everyone and waits. `verdict` is "right", "wrong", "changed" or "bluff".
local function reveal(verdict: string, votes: { any }, scores: { [Player]: any }, curatorPoints: number?)
	local changes = AnomalyService.changes()
	local tags = TagService.list()
	local correctDoor: Types.Door = if #changes > 0 then "Red" else "Green"
	local _, red, green = VoteService.tally(votes)
	local shown = {}
	for _, change in changes do
		table.insert(shown, {
			logName = change.logName,
			reveal = change.reveal,
			foundBy = finderNames(AnomalyService.targetsOf(change), tags),
		})
	end
	AnomalyService.showReveal()
	local seconds = Config.Shift.revealSeconds * math.max(1, #changes)
	for _, player in Players:GetPlayers() do
		local score = scores[player]
		Net.get("RevealData"):FireClient(player, {
			verdict = verdict,
			yourVote = VoteService.voteOf(player),
			correctDoor = correctDoor,
			red = red,
			green = green,
			changes = shown,
			seconds = seconds,
			points = if player == curator then curatorPoints elseif score then score.points else nil,
			exact = if score then score.exact else 0,
			loneWolf = score ~= nil and score.loneWolf,
			isCurator = player == curator,
			effect = if curator then ShopService.worn(curator, "reveal") else nil,
			effectBy = if curator then curator.UserId else nil,
		})
		if VoteService.voteOf(player) then
			Telemetry.step(player, "First Reveal")
		end
	end
	setPhase("Reveal", secondsFromNow(seconds))
	task.wait(seconds)
end

local function addScores(scores: { [Player]: any })
	for player, score in scores do
		if board[player] then
			ScoreService.add(board[player], score)
		end
	end
end

local function countMissed(scores: { [Player]: any }, tags: { any }, votes: { any })
	for _, change in AnomalyService.changes() do
		local ids = AnomalyService.targetsOf(change)
		for player in scores do
			local vote = VoteService.voteOf(player)
			if vote ~= "Red" and not ScoreService.tagged(tags, player, ids) then
				missed[change.logName] = (missed[change.logName] or 0) + 1
			end
		end
	end
end

local function logAnomaly(id: string, detected: boolean)
	-- Once per group, not per player, so big groups do not count more.
	local player = voters()[1]
	if player then
		Telemetry.event(player, "anomaly_result", if detected then 1 else 0, {
			`Anomaly - {id}`,
			`Detected - {detected}`,
			`Group - {state.mode} {#voters()}`,
		})
	end
end

local function endLoop()
	for _, player in voters() do
		loopsPlayed[player] = (loopsPlayed[player] or 0) + 1
		if VoteService.voteOf(player) then
			Telemetry.step(player, "Loop 1 Done")
		end
	end
end

-- Night Shift ---------------------------------------------------------------------------------

local function chooseAnomaly(streaks: any): Types.AnomalyDef?
	local seen, sinceUsed = {}, {}
	local tutorialId: string? = nil
	for _, player in participants do
		local profile = ProfileService.get(player)
		for id in if profile then profile.logbook else found[player] or {} do
			seen[id] = true
		end
		if isNew(player) then
			tutorialId = Config.Shift.tutorialAnomaly
		end
	end
	for id, at in lastUsed do
		sinceUsed[id] = os.clock() - at
	end
	return ShiftDirector.decide({
		defs = AnomalyDefs.withOverrides(allDefs, LiveConfig.get("anomalyOverrides")),
		loop = state.loop,
		correctLoops = state.correctLoops,
		normalStreak = streaks.normal,
		anomalyStreak = streaks.anomaly,
		previousCategory = streaks.category,
		normalLoopChance = LiveConfig.get("normalLoopChance"),
		tutorialId = tutorialId,
		seen = seen,
		secondsSinceUsed = sinceUsed,
	}, stream)
end

local function shiftIsOver(): boolean
	return state.correctLoops >= Config.Shift.hoursToWin or state.strikes >= Config.Shift.maxStrikes
end

local function noteFinds(def: Types.AnomalyDef)
	for _, player in voters() do
		if VoteService.voteOf(player) == "Red" then
			found[player] = found[player] or {}
			local profile = ProfileService.get(player)
			local known = found[player][def.id] or (profile ~= nil and profile.logbook[def.id] ~= nil)
			found[player][def.id] = true
			if not known then
				ProgressService.found(player, def)
				newFinds[player] = newFinds[player] or {}
				table.insert(newFinds[player], def.logName)
			end
		end
	end
end

-- Does this loop pay XP and Tickets? Not in Daily practice, where the answers are known.
local function earns(player: Player): boolean
	return state.mode ~= "DailyShift" or dailyScored[player] == true
end

local function beginDaily()
	dailyDay = DailyService.today()
	local defs = AnomalyDefs.withOverrides(allDefs, LiveConfig.get("anomalyOverrides"))
	dailyPlan = ShiftDirector.planDaily(defs, Seed.forDay(os.time()))
	for _, player in participants do
		dailyScored[player] = DailyService.begin(player, dailyDay)
		dailyGrid[player] = ""
	end
end

-- Also plays the Daily Shift, which only differs in where the anomalies come from.
local function runNightShift()
	local streaks = { normal = 0, anomaly = 0, category = nil :: string? }
	for _, player in participants do
		if not Zones.isIn(player, "StaffRoom") then
			Stage.sendTo(player, "StaffRoom")
		end
	end
	Stage.setVoteDoors(true)
	Stage.setDoor("AirlockExit", false)
	Stage.setDoor("StaffDoor", true)

	while not shiftIsOver() do
		local def = if state.mode == "DailyShift" then dailyPlan[state.loop] or nil else chooseAnomaly(streaks)
		if def and not AnomalyService.apply(def) then
			def = nil
		end
		local winner, votes = collectVotes()
		if #participants == 0 then
			resetGallery()
			return
		end
		gatherInAirlock()

		if winner then
			if def then
				lastUsed[def.id] = os.clock()
				streaks.normal, streaks.anomaly, streaks.category = 0, streaks.anomaly + 1, def.category
				logAnomaly(def.id, winner == "Red")
				noteFinds(def)
			else
				streaks.normal, streaks.anomaly = streaks.normal + 1, 0
			end
			local right = (winner == "Red") == (def ~= nil)
			if right then
				state.correctLoops += 1
			else
				state.strikes += 1
			end
			local tags = TagService.list()
			local scores = ScoreService.nightLoop(voters(), votes, tags, AnomalyService.targets())
			addScores(scores)
			countMissed(scores, tags, votes)
			for player, score in scores do
				local categories = if def and score.exact > 0 then { def.category } else {}
				ProgressService.loop(player, score, categories, earns(player))
				if dailyGrid[player] then
					dailyGrid[player] ..= if score.correct == nil then "-" elseif score.correct then "1" else "0"
				end
			end
			reveal(if right then "right" else "wrong", votes, scores)
			state.loop += 1
			endLoop()
		end
		resetGallery()
		LiveConfig.refresh()

		dropLeavers()
		benchIdlePlayers()
		if not shiftIsOver() then
			local before = #participants
			addJoiners()
			for index = before + 1, #participants do
				Stage.sendTo(participants[index], "Airlock")
			end
			if #participants == 0 then
				return
			end
			Stage.setDoor("AirlockExit", true)
		elseif #participants == 0 then
			return
		end
	end

	if state.correctLoops >= Config.Shift.hoursToWin then
		for _, player in participants do
			board[player].points += Config.Points.shiftCompleted
		end
	end
end

-- Swap Shift ----------------------------------------------------------------------------------

-- The next player to curate, in join order, and how many are still to come.
local function nextCurator(curated: { [Player]: boolean }): (Player?, number)
	local first: Player? = nil
	local waiting = 0
	for _, player in Players:GetPlayers() do
		if table.find(participants, player) and not curated[player] and not Activity.isIdle(player) then
			first = first or player
			waiting += 1
		end
	end
	return first, waiting
end

local function curate(player: Player, canBluff: boolean): boolean
	curator = player
	Stage.setVoteDoors(false)
	Stage.setDoor("AirlockExit", false)
	Stage.setDoor("StaffDoor", false)
	for _, other in Players:GetPlayers() do
		Stage.sendTo(other, if other == player then "PortraitHall" else "BreakRoom")
	end
	CuratorService.begin(player, canBluff, function()
		sendState(player)
	end)
	setPhase("Curate", secondsFromNow(Config.Curator.curateSeconds))
	repeat
		task.wait(TICK)
		dropLeavers()
	until CuratorService.isDone() or timeIsUp() or player.Parent ~= Players or #participants < 2
	return CuratorService.finish()
end

local function runSwapShift()
	local curated: { [Player]: boolean } = {}
	local bluffs = 0
	turnNumber = 0
	while #participants >= 2 do
		local player, waiting = nextCurator(curated)
		if not player then
			break
		end
		curated[player] = true
		turnNumber += 1
		turnCount = turnNumber + waiting - 1
		state.loop = turnNumber
		local wasBluff = curate(player, bluffs < Config.Curator.bluffsPerMatch)

		if player.Parent == Players and #participants >= 2 then
			if wasBluff then
				bluffs += 1
			end
			player:SetAttribute(Config.Attribute.Ghost, true)
			for _, other in participants do
				Stage.sendTo(other, "PortraitHall")
			end
			local _, votes = collectVotes()
			player:SetAttribute(Config.Attribute.Ghost, nil)
			gatherInAirlock()
			if #voters() > 0 then -- show the changes even if nobody voted in time
				local tags = TagService.list()
				local scores, curatorPoints = ScoreService.swapTurn(voters(), votes, tags, AnomalyService.targets())
				addScores(scores)
				countMissed(scores, tags, votes)
				local fooled, finders = 0, 0
				for finder, score in scores do
					ProgressService.loop(finder, score, {}, true)
					if score.correct ~= nil then
						finders += 1
						local missedOne = if wasBluff then not score.correct else score.exact < #AnomalyService.targets()
						fooled += if missedOne then 1 else 0
					end
				end
				if board[player] then
					board[player].curated = true
					ProgressService.curated(player, fooled, finders)
					board[player].points += curatorPoints
					board[player].fooled += curatorPoints
				end
				reveal(if wasBluff then "bluff" else "changed", votes, scores, curatorPoints)
				endLoop()
			end
		end
		curator = nil
		resetGallery()
		LiveConfig.refresh()
		dropLeavers()
		benchIdlePlayers()
		addJoiners()
	end
end

-- Results -------------------------------------------------------------------------------------

local function sendResults()
	local awards = ScoreService.awards(board)
	local rows = {}
	for _, player in participants do
		local row = board[player]
		table.insert(rows, {
			userId = player.UserId,
			name = player.DisplayName,
			points = row.points,
			votes = row.votes,
			correct = row.correct,
			awards = awards[player],
		})
	end
	table.sort(rows, function(a, b)
		return a.points > b.points
	end)
	local worst, worstCount = nil :: string?, 0
	for name, count in missed do
		if count > worstCount then
			worst, worstCount = name, count
		end
	end
	local won = state.mode == "SwapShift" or state.correctLoops >= Config.Shift.hoursToWin
	for _, player in participants do
		local row = board[player]
		if row.votes > 0 or row.curated then -- not for someone who stood still all match
			finishedMatches[player] = (finishedMatches[player] or 0) + 1
			ProgressService.finish(player, won, state.strikes, earns(player), state.mode)
		end
		local daily = nil
		if state.mode == "DailyShift" then
			local scored = dailyScored[player] == true and row.votes > 0
			DailyService.finish(player, dailyDay, scored, row.points, dailyGrid[player] or "")
			local profile = ProfileService.get(player)
			daily = {
				day = dailyDay,
				scored = scored,
				grid = dailyGrid[player] or "",
				streak = if profile then profile.daily.streak else 0,
			}
		end
		local gains = ProgressService.gains(player)
		local profile = ProfileService.get(player)
		Telemetry.step(player, "Shift Ended")
		Net.get("ResultsData"):FireClient(player, {
			mode = state.mode,
			won = state.correctLoops >= Config.Shift.hoursToWin,
			correctLoops = state.correctLoops,
			strikes = state.strikes,
			rows = rows,
			walkedPast = worst,
			newFinds = newFinds[player] or {},
			daily = daily,
			xp = gains.xp,
			tickets = gains.tickets,
			notices = gains.notices,
			rank = if profile then profile.rank else nil,
			rankXp = if profile then profile.xp else nil,
			offer = ShopService.offer(player),
		})
	end
end

-- Pure: the most-voted mode; a tie goes to whichever was voted for first; Night Shift by default.
function MatchController.tallyModes(list: { { mode: Types.ModeId } }): Types.ModeId
	local counts: { [string]: number } = {}
	for _, vote in list do
		counts[vote.mode] = (counts[vote.mode] or 0) + 1
	end
	local best: Types.ModeId, bestCount = "NightShift", 0
	for _, vote in list do
		if counts[vote.mode] > bestCount then
			best, bestCount = vote.mode, counts[vote.mode]
		end
	end
	return best
end

local function everyoneChose(): boolean
	for _, player in participants do
		local chose = false
		for _, vote in modeVotes do
			chose = chose or vote.player == player
		end
		if not chose and not Activity.isIdle(player) then
			return false
		end
	end
	return true
end

-- Results stay up until someone picks a mode or a newcomer is waiting; then there are 10 seconds.
-- Without the second rule, a newcomer would wait forever for a group that went away.
local function chooseNextMode()
	table.clear(modeVotes)
	setPhase("Results")
	repeat
		task.wait(TICK)
		dropLeavers()
	until #modeVotes > 0 or #participants == 0 or #readyPlayers() > #participants
	if #participants > 0 and not everyoneChose() then
		setPhase("ModeVote", secondsFromNow(Config.Shift.modeVoteSeconds))
		repeat
			task.wait(TICK)
			dropLeavers()
		until everyoneChose() or timeIsUp()
	end
	state.mode = MatchController.tallyModes(modeVotes)
end

local function runMatch()
	state.correctLoops, state.strikes, state.loop = 0, 0, 1
	turnNumber, turnCount = 0, 0
	table.clear(board)
	table.clear(missed)
	table.clear(newFinds)
	table.clear(dailyScored)
	table.clear(dailyGrid)
	ProgressService.beginMatch()
	ScareService.beginMatch()
	for _, player in participants do
		board[player] = ScoreService.newRow()
	end
	if state.mode == "SwapShift" and #participants < 2 then
		state.mode = "NightShift"
	end
	for _, player in participants do
		Telemetry.event(player, "mode_selected", 1, { `Mode - {state.mode}`, `Group - {#participants}` })
	end
	if state.mode == "SwapShift" then
		runSwapShift()
	else
		if state.mode == "DailyShift" then
			beginDaily()
		end
		runNightShift()
	end
end

function MatchController.Init(modules: { [string]: any })
	AnomalyService = modules.AnomalyService
	CuratorService = modules.CuratorService
	DailyService = modules.DailyService
	LiveConfig = modules.LiveConfig
	ProfileService = modules.ProfileService
	ProgressService = modules.ProgressService
	ScareService = modules.ScareService
	ScoreService = modules.ScoreService
	ShiftDirector = modules.ShiftDirector
	ShopService = modules.ShopService
	TagService = modules.TagService
	Telemetry = modules.Telemetry
	VoteService = modules.VoteService
	Workspace:WaitForChild("Map")
end

local function onModeVote(player: Player, modeId: string)
	if state.phase ~= "Results" and state.phase ~= "ModeVote" then
		return
	end
	if not table.find(participants, player) then
		return
	end
	if modeId ~= "NightShift" and modeId ~= "DailyShift" and not (modeId == "SwapShift" and #readyPlayers() >= 2) then
		return
	end
	Activity.touch(player)
	Telemetry.step(player, "Play Again")
	for _, vote in modeVotes do
		if vote.player == player then
			vote.mode = modeId :: Types.ModeId
			return
		end
	end
	table.insert(modeVotes, { player = player, mode = modeId :: Types.ModeId })
end

local function onPlayer(player: Player)
	local function onCharacter()
		task.wait() -- let the engine place it at the spawn first
		Activity.teleported(player)
		local spot = homeSpot(player)
		if spot then
			Stage.setHeld(player, spot == "Airlock")
			Stage.sendTo(player, spot)
		end
	end
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then
		onCharacter()
	end
	sendState(player)
end

function MatchController.Start()
	ProfileService.onLoaded(sendState) -- now it is known whether to show the tutorial
	RemoteGuard.listen("ModeVote", onModeVote)
	ScareService.setRule(function(player)
		return ProfileService.isSettled(player)
			and (not isNew(player) or (loopsPlayed[player] or 0) >= Config.Scares.newPlayerSafeLoops)
	end)
	TagService.setRule(function(player)
		return state.phase == "Walk"
			and player ~= curator
			and table.find(participants, player) ~= nil
			and Zones.isInGallery(player)
	end)
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayer, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		for _, map in { finishedMatches, loopsPlayed, idleLoops, found, benched, newFinds, board, dailyScored, dailyGrid } :: { any } do
			map[player] = nil
		end
	end)
	task.spawn(function()
		while true do
			Activity.update()
			task.wait(0.5)
		end
	end)

	while true do
		table.clear(participants)
		curator = nil
		setPhase("Lobby")
		repeat
			task.wait(TICK)
			participants = readyPlayers()
		until #participants > 0
		runMatch()
		curator = nil
		if #participants > 0 then
			sendResults()
			chooseNextMode()
		else
			state.mode = "NightShift"
		end
	end
end

return MatchController
