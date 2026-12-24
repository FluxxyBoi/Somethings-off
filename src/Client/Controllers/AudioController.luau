--!strict
-- Every sound in the game, on the Audio API: room ambience, footsteps, stings and sounds that come
-- from exhibits. 2D sounds go straight to the speakers; 3D ones are heard from where they are.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Net = require(ReplicatedStorage:WaitForChild("Net"))
local Sounds = require(ReplicatedStorage:WaitForChild("Sounds"))

local AudioController = {}

local HEARING_RANGE = 28 -- studs; about one room
local FADE = TweenInfo.new(1.5)
local STEP_LENGTH, STEP_RANGE = 5.5, 40

-- How loud and how deep the building hum is in each room, and how loud the score is.
local ROOMS: { [string]: { bed: number, pitch: number, score: number } } = {
	StaffRoom = { bed = 0.35, pitch = 1, score = 1 },
	BreakRoom = { bed = 0.35, pitch = 1, score = 1 },
	PortraitHall = { bed = 0.8, pitch = 1, score = 0 },
	SculptureCourt = { bed = 1, pitch = 0.9, score = 0 },
	NaturalHistory = { bed = 0.9, pitch = 0.82, score = 0 },
	GiftShop = { bed = 0.6, pitch = 1.12, score = 0 },
	DecisionHall = { bed = 1, pitch = 0.76, score = 0 },
	Airlock = { bed = 0.8, pitch = 0.76, score = 0 },
}

local STEP_SOUNDS: { [Enum.Material]: string } = {
	[Enum.Material.WoodPlanks] = "StepWood",
	[Enum.Material.Wood] = "StepWood",
	[Enum.Material.Fabric] = "StepCarpet",
}

local HUDController: any
local SettingsController: any
local output: AudioDeviceOutput
local folder: Folder
local levels = { music = 1, sfx = 1 }

local function volumeOf(name: string, scale: number): number
	local info = Sounds.info[name]
	return math.min(info.volume * scale * levels[info.group], Sounds.MAX_VOLUME)
end

local function wire(from: Instance, to: Instance)
	local cable = Instance.new("Wire")
	cable.SourceInstance = from
	cable.TargetInstance = to
	cable.Parent = from
end

local function makePlayer(name: string, scale: number, parent: Instance): AudioPlayer
	local info = Sounds.info[name]
	local player = Instance.new("AudioPlayer")
	player.Name = name
	player.Asset = info.asset :: any
	player.Looping = info.loop == true
	player.Volume = volumeOf(name, scale)
	player.Parent = parent
	return player
end

local function makeEmitter(parent: Instance): AudioEmitter
	local emitter = Instance.new("AudioEmitter")
	emitter:SetDistanceAttenuation({ [0] = 1, [6] = 1, [14] = 0.5, [HEARING_RANGE] = 0 })
	emitter.Parent = parent
	return emitter
end

-- Stings are made once and reused, so the first one is loaded before it is needed.
local stings: { [string]: AudioPlayer } = {}

-- Plays a 2D sound from the start.
function AudioController.play(name: string, pitch: number?)
	local player = stings[name]
	player.PlaybackSpeed = pitch or 1
	player.Volume = volumeOf(name, 1)
	player.TimePosition = 0
	player:Play()
end

-- Plays a sound once from where a part is.
function AudioController.playAt(part: BasePart, name: string, pitch: number?, scale: number?)
	local emitter = makeEmitter(part)
	local player = makePlayer(name, scale or 1, emitter)
	player.PlaybackSpeed = pitch or 1
	wire(player, emitter)
	player:Play()
	task.delay(3, emitter.Destroy, emitter)
end

-- Plays a sound from a part until the returned function is called. A one-shot sound repeats every
-- `every` seconds. Copies outside the gallery, such as the ones on the reveal screen, stay silent.
function AudioController.attach(part: BasePart, name: string, every: number?): () -> ()
	if not part:IsDescendantOf(Workspace) then
		return function() end
	end
	local emitter = makeEmitter(part)
	local player = makePlayer(name, 1, emitter)
	wire(player, emitter)
	player:Play()
	local thread = every
		and task.spawn(function()
			while true do
				task.wait(every)
				player.TimePosition = 0
				player:Play()
			end
		end)
	return function()
		if thread then
			task.cancel(thread)
		end
		emitter:Destroy()
	end
end

-- Footsteps -----------------------------------------------------------------------------------

local floorRay = RaycastParams.new()
floorRay.FilterType = Enum.RaycastFilterType.Include

type Walker = { players: { [string]: AudioPlayer }, last: Vector3, walked: number }
local walkers: { [BasePart]: Walker } = {}

local function addWalker(character: Model)
	local root = character:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	if not root then
		return
	end
	-- Ours replace the engine's own running sound, which is the same on every floor.
	local function mute(child: Instance)
		if child.Name == "Running" and (child:IsA("Sound") or child:IsA("AudioPlayer")) then
			(child :: any).Volume = 0
		end
	end
	root.ChildAdded:Connect(mute)
	for _, child in root:GetChildren() do
		mute(child)
	end
	local emitter = makeEmitter(root)
	emitter.Name = "Footsteps"
	local players = {}
	for _, name in { "StepMarble", "StepWood", "StepCarpet" } do
		players[name] = makePlayer(name, 1, emitter)
		wire(players[name], emitter)
	end
	walkers[root] = { players = players, last = root.Position, walked = 0 }
	root.Destroying:Once(function()
		walkers[root] = nil
	end)
end

local function step(root: BasePart, walker: Walker)
	local moved = (root.Position - walker.last) * Vector3.new(1, 0, 1)
	walker.last = root.Position
	if moved.Magnitude > 8 then -- teleported
		walker.walked = 0
		return
	end
	walker.walked += moved.Magnitude
	if walker.walked < STEP_LENGTH then
		return
	end
	walker.walked = 0
	local owner = Players:GetPlayerFromCharacter(root.Parent :: Model)
	local camera = Workspace.CurrentCamera
	if not owner or owner:GetAttribute(Config.Attribute.Ghost) or (camera.CFrame.Position - root.Position).Magnitude > STEP_RANGE then
		return
	end
	local floor = Workspace:Raycast(root.Position, Vector3.new(0, -5, 0), floorRay)
	if floor then
		local name = STEP_SOUNDS[floor.Material] or "StepMarble"
		local player = walker.players[name]
		player.Volume = volumeOf(name, 1)
		player.PlaybackSpeed = 0.92 + math.random() * 0.16
		player.TimePosition = 0
		player:Play()
	end
end

-- Ambience ------------------------------------------------------------------------------------

local function roomAt(position: Vector3): string?
	for _, zone in (Workspace :: any).Map.Zones:GetChildren() do
		local offset, half = zone.CFrame:PointToObjectSpace(position), zone.Size / 2
		if math.abs(offset.X) <= half.X and math.abs(offset.Y) <= half.Y and math.abs(offset.Z) <= half.Z then
			return zone.Name
		end
	end
	return nil
end

local bed: AudioPlayer, score: AudioPlayer
local room = "StaffRoom"
local results = false

local function mix()
	local target = ROOMS[room]
	local bedScale = if results then 0.3 else target.bed
	local scoreScale = if results then 1 else target.score
	TweenService:Create(bed, FADE, { Volume = volumeOf("BedGallery", bedScale), PlaybackSpeed = target.pitch }):Play()
	TweenService:Create(score, FADE, { Volume = volumeOf("Score", scoreScale) }):Play()
end

-- group is "music" or "sfx", level 0 to 1. For the settings screen.
function AudioController.setLevel(group: string, level: number)
	(levels :: any)[group] = math.clamp(level, 0, 1)
	mix()
end

-- Stings --------------------------------------------------------------------------------------

local function onReveal(data: any)
	if data.verdict == "right" then
		AudioController.play("RevealCorrect")
		task.wait(0.8)
		AudioController.play("HourBell")
	elseif data.verdict == "bluff" then
		AudioController.play("RevealCorrect")
	else
		if data.correctDoor == "Red" then -- there was something, and they walked past it
			AudioController.play("RevealMissed")
			task.wait(0.6)
		end
		if data.verdict == "wrong" then
			AudioController.play("Strike")
			task.wait(0.8)
			AudioController.play("Boss")
			if SettingsController.get("captions") then
				HUDController.caption("Boss: “Again?!”", 2)
			end
		end
	end
end

function AudioController.Init(modules: { [string]: any })
	HUDController = modules.HUDController
	SettingsController = modules.SettingsController
	folder = Instance.new("Folder")
	folder.Name = "GameAudio"
	folder.Parent = SoundService
	output = Instance.new("AudioDeviceOutput")
	output.Parent = folder
	for name, info in Sounds.info do
		if not info.loop then
			stings[name] = makePlayer(name, 1, folder)
			wire(stings[name], output)
		end
	end
	bed, score = makePlayer("BedGallery", 0, folder), makePlayer("Score", 0, folder)
	wire(bed, output)
	wire(score, output)
end

function AudioController.Start()
	bed:Play()
	score:Play()
	mix()
	SettingsController.onChange(function()
		AudioController.setLevel("music", SettingsController.get("music"))
		AudioController.setLevel("sfx", SettingsController.get("sfx"))
	end)

	Net.onClient("RevealData", onReveal)
	Net.onClient("ResultsData", function(data)
		if data.mode ~= "SwapShift" then
			AudioController.play(if data.won then "Sunrise" else "Fired")
		end
	end)
	Net.onClient("StateUpdate", function(state)
		local now = state.phase == "Results" or state.phase == "ModeVote"
		if now ~= results then
			results = now
			mix()
		end
	end)

	floorRay.FilterDescendantsInstances = { Workspace:WaitForChild("Map") }
	local function watch(player: Player)
		player.CharacterAdded:Connect(addWalker)
		if player.Character then
			task.spawn(addWalker, player.Character)
		end
	end
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	RunService.Heartbeat:Connect(function()
		for root, walker in walkers do
			step(root, walker)
		end
	end)

	while true do
		local now = roomAt(Workspace.CurrentCamera.CFrame.Position)
		if now and now ~= room and ROOMS[now] then
			room = now
			mix()
		end
		task.wait(0.25)
	end
end

return AudioController
