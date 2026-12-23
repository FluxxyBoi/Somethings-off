--!strict
-- Runs the game: Lobby -> loops (Walk -> Vote -> Reveal) -> Results -> again.
-- M1 plays Night Shift. The state machine is one coroutine polling 10 times a second.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local AnomalyDefs = require(ReplicatedStorage:WaitForChild("AnomalyDefs"))
local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Net = require(ReplicatedStorage:WaitForChild("Net"))
local Seed = require(ReplicatedStorage:WaitForChild("Seed"))
local Types = require(ReplicatedStorage:WaitForChild("Types"))
local RemoteGuard = require(script.Parent.Parent:WaitForChild("RemoteGuard"))
local Zones = require(script.Parent.Parent:WaitForChild("Zones"))

local MatchController = {}

local TICK = 0.1

local AnomalyService: any
local LiveConfig: any
local ShiftDirector: any
local VoteService: any

local map: any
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
local finishedShifts: { [Player]: number } = {}
local found: { [Player]: { [string]: boolean } } = {}
local lastUsed: { [string]: number } = {}
local playAgain: { [Player]: boolean } = {}

-- Players and doors ---------------------------------------------------------------------------

local function isReady(player: Player): boolean
	return player.Presence == Enum.PlayerPresence.Connected and Zones.position(player) ~= nil
end

local function readyPlayers(): { Player }
	local list = {}
	for _, player in Players:GetPlayers() do
		if isReady(player) then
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

local function sendTo(player: Player, spotName: string)
	local character = player.Character
	if character then
		local index = table.find(Players:GetPlayers(), player) or 1
		character:PivotTo(Zones.standingCFrame(spotName, index))
	end
end

local function setDoor(name: string, open: boolean)
	local leaf: BasePart = map.Doors[name]
	leaf.Transparency = if open then 1 else 0
	leaf.CanCollide = not open
	leaf.CanQuery = not open
end

local function setVoteDoors(open: boolean)
	setDoor("RedDoor", open)
	setDoor("GreenDoor", open)
end

local function anyone(predicate: (Player) -> boolean): boolean
	for _, player in participants do
		if predicate(player) then
			return true
		end
	end
	return false
end

local function isInAirlock(player: Player): boolean
	return Zones.isIn(player, "Airlock")
end

local function isInStaffRoom(player: Player): boolean
	return Zones.isIn(player, "StaffRoom")
end

-- Messages ------------------------------------------------------------------------------------

local function sendState(player: Player)
	Net.get("StateUpdate"):FireClient(player, {
		mode = state.mode,
		phase = state.phase,
		loop = state.loop,
		correctLoops = state.correctLoops,
		strikes = state.strikes,
		timerEndsAt = state.timerEndsAt,
		guided = (finishedShifts[player] or 0) == 0,
	})
end

local function setPhase(phase: Types.Phase, timerEndsAt: number?)
	state.phase = phase
	state.timerEndsAt = timerEndsAt
	for _, player in Players:GetPlayers() do
		sendState(player)
	end
end

-- One loop ------------------------------------------------------------------------------------

local function chooseAnomaly(streaks: any): Types.AnomalyDef?
	local seen, sinceUsed = {}, {}
	local tutorialId: string? = nil
	for _, player in participants do
		for id in found[player] or {} do
			seen[id] = true
		end
		if (finishedShifts[player] or 0) == 0 then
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

-- Shuts each door once everyone has gone through it. Vote doors open only when the airlock is
-- empty, so nobody can vote without walking the gallery. Returns true when voting is possible.
local function updateEntryDoors(elapsed: number): boolean
	if not anyone(isInStaffRoom) then
		setDoor("StaffDoor", false)
	end
	if map.Doors.RedDoor.CanCollide then
		if anyone(isInAirlock) then
			if elapsed > Config.Shift.airlockLeaveSeconds then
				for _, player in participants do
					if isInAirlock(player) then
						sendTo(player, "PortraitHall")
					end
				end
			end
			return false
		end
		setDoor("AirlockExit", false)
		setVoteDoors(true)
	end
	return true
end

-- Waits for the group's votes. Returns the winning door, or nil if nobody voted in time.
local function collectVotes(): (Types.Door?, any)
	local startedAt = os.clock()
	VoteService.reset()
	setPhase("Walk")
	while true do
		task.wait(TICK)
		dropLeavers()
		if #participants == 0 then
			return nil, {}
		end
		local elapsed = os.clock() - startedAt
		local votes = if updateEntryDoors(elapsed) then VoteService.poll(participants) else {}
		if #votes == 0 then
			if state.phase == "Vote" then -- the only voter left
				setPhase("Walk")
				startedAt = os.clock()
			elseif elapsed > Config.Shift.walkLimitSeconds then
				return nil, {}
			end
		elseif #votes >= #participants then
			return VoteService.tally(votes), votes
		elseif state.phase == "Walk" then
			setPhase("Vote", Workspace:GetServerTimeNow() + LiveConfig.get("voteTimerSeconds"))
		elseif Workspace:GetServerTimeNow() >= (state.timerEndsAt :: number) then
			return VoteService.tally(votes), votes
		end
	end
end

local function gatherInAirlock()
	for _, player in participants do
		if not isInAirlock(player) then
			sendTo(player, "Airlock")
		end
	end
	setVoteDoors(false)
	setDoor("StaffDoor", false)
	setDoor("AirlockExit", false)
end

local function resetGallery()
	-- Someone may have respawned or been moved during the reveal.
	for _, player in participants do
		if Zones.isInGallery(player) then
			sendTo(player, "Airlock")
		end
	end
	AnomalyService.revert()
end

type Summary = { missed: { string }, correct: { [Player]: number }, votes: { [Player]: number } }

local function revealLoop(def: Types.AnomalyDef?, winner: Types.Door, votes: any, summary: Summary)
	local correctDoor: Types.Door = if def then "Red" else "Green"
	local _, red, green = VoteService.tally(votes)
	AnomalyService.showReveal()
	for _, player in participants do
		local vote = VoteService.voteOf(player)
		if vote then
			summary.votes[player] = (summary.votes[player] or 0) + 1
			if vote == correctDoor then
				summary.correct[player] = (summary.correct[player] or 0) + 1
				if def then
					found[player] = found[player] or {}
					found[player][def.id] = true
				end
			end
		end
		Net.get("RevealData"):FireClient(player, {
			groupCorrect = winner == correctDoor,
			yourVote = vote,
			correctDoor = correctDoor,
			red = red,
			green = green,
			anomaly = if def then { id = def.id, logName = def.logName, reveal = def.reveal } else nil,
		})
	end
	setPhase("Reveal", Workspace:GetServerTimeNow() + Config.Shift.revealSeconds)
	task.wait(Config.Shift.revealSeconds)
end

-- One shift -----------------------------------------------------------------------------------

local function runShift()
	state.correctLoops, state.strikes, state.loop = 0, 0, 1
	local streaks = { normal = 0, anomaly = 0, category = nil :: string? }
	local summary: Summary = { missed = {}, correct = {}, votes = {} }

	setVoteDoors(true)
	setDoor("AirlockExit", false)
	setDoor("StaffDoor", true)

	while state.correctLoops < Config.Shift.hoursToWin and state.strikes < Config.Shift.maxStrikes do
		local def = chooseAnomaly(streaks)
		if def and not AnomalyService.apply(def) then
			def = nil
		end
		local winner, votes = collectVotes()
		if #participants == 0 then
			AnomalyService.revert()
			return
		end
		gatherInAirlock()

		if winner then
			if def then
				lastUsed[def.id] = os.clock()
				streaks.normal, streaks.anomaly, streaks.category = 0, streaks.anomaly + 1, def.category
			else
				streaks.normal, streaks.anomaly = streaks.normal + 1, 0
			end
			if (winner == "Red") == (def ~= nil) then
				state.correctLoops += 1
			else
				state.strikes += 1
				if def then
					table.insert(summary.missed, def.logName)
				end
			end
			state.loop += 1
			revealLoop(def, winner, votes, summary)
		end
		resetGallery()
		LiveConfig.refresh()

		dropLeavers()
		for _, player in readyPlayers() do -- anyone who joined during the last loop
			if not table.find(participants, player) then
				table.insert(participants, player)
				sendTo(player, "Airlock")
			end
		end
		if #participants == 0 then
			return
		end
		if state.correctLoops < Config.Shift.hoursToWin and state.strikes < Config.Shift.maxStrikes then
			setDoor("AirlockExit", true)
		end
	end

	table.clear(playAgain)
	for _, player in participants do
		finishedShifts[player] = (finishedShifts[player] or 0) + 1
		Net.get("ResultsData"):FireClient(player, {
			won = state.correctLoops >= Config.Shift.hoursToWin,
			correctLoops = state.correctLoops,
			strikes = state.strikes,
			yourCorrect = summary.correct[player] or 0,
			yourVotes = summary.votes[player] or 0,
			missed = summary.missed,
		})
	end
	setPhase("Results")
	repeat
		task.wait(TICK)
		dropLeavers()
	until not anyone(function(player)
		return not playAgain[player]
	end)
end

function MatchController.Init(modules: { [string]: any })
	AnomalyService = modules.AnomalyService
	LiveConfig = modules.LiveConfig
	ShiftDirector = modules.ShiftDirector
	VoteService = modules.VoteService
	map = Workspace:WaitForChild("Map")
end

function MatchController.Start()
	RemoteGuard.listen("ModeVote", function(player, modeId)
		if state.phase == "Results" and modeId == "NightShift" then
			playAgain[player] = true
		end
	end)

	-- A character that respawns mid-shift would be locked in the Staff Room.
	local function onPlayer(player: Player)
		player.CharacterAdded:Connect(function()
			task.wait() -- let the engine place it at the spawn first
			if table.find(participants, player) and state.phase ~= "Results" and map.Doors.StaffDoor.CanCollide then
				local inAirlock = state.phase == "Reveal" or VoteService.voteOf(player) ~= nil
				sendTo(player, if inAirlock then "Airlock" else "PortraitHall")
			end
		end)
		sendState(player)
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayer, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		finishedShifts[player], found[player], playAgain[player] = nil, nil, nil
	end)

	while true do
		table.clear(participants)
		state.loop = 0
		setPhase("Lobby")
		repeat
			task.wait(TICK)
			participants = readyPlayers()
		until #participants > 0
		for _, player in participants do
			if not isInStaffRoom(player) then
				sendTo(player, "StaffRoom")
			end
		end
		runShift()
	end
end

return MatchController
