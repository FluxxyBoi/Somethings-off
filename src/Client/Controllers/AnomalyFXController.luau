--!strict
-- Animates exhibits whose Behaviour attribute the server has set. Purely local: the server's copy
-- never moves, so clearing the attribute puts everything back. "Idle" is what an exhibit does
-- normally, such as a clock ticking; a Behaviour replaces it.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local AnomalyFXController = {}

local AudioController: any
local SettingsController: any

type Effect = { step: (elapsed: number) -> (), stop: () -> () }

-- A sound from an exhibit, with a small note over it so that players who can't hear it have the
-- same chance. The note is hidden by walls and fades out with the sound.
local soundNotes: { [BillboardGui]: boolean } = {}

local function soundNote(part: BasePart, caption: string): () -> ()
	local note = Instance.new("BillboardGui")
	note.Name = "SoundNote"
	note.Size = UDim2.fromOffset(130, 24)
	note.StudsOffsetWorldSpace = Vector3.new(0, part.Size.Y / 2 + 0.8, 0)
	note.MaxDistance = 24
	note.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 15
	label.TextColor3 = Color3.fromRGB(245, 238, 222)
	label.TextStrokeTransparency = 0.4
	label.Text = "♪ " .. caption
	label.Parent = note
	note.Enabled = SettingsController.get("captions")
	note.Parent = part
	soundNotes[note] = true
	return function()
		soundNotes[note] = nil
		note:Destroy()
	end
end

local function captioned(part: BasePart, sound: string, caption: string, every: number?): () -> ()
	local silence = AudioController.attach(part, sound, every)
	local hide = soundNote(part, caption)
	return function()
		silence()
		hide()
	end
end

local SPIN_RADIANS_PER_SECOND = 0.6
-- Seconds on, off, on, off... Under three flashes a second, for photosensitive players.
local FLICKER = { 1.4, 0.12, 0.5, 0.25, 2.1, 0.15 }

-- Moves a whole model relative to its pivot. Every frame starts from the saved positions, so nothing
-- drifts and reset() is exact: a leftover hair's breadth would be an anomaly in the next loop.
local function posable(model: Model): ((CFrame) -> (), () -> ())
	local pivot = model:GetPivot()
	local parts: { [BasePart]: { original: CFrame, offset: CFrame } } = {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			parts[part] = { original = part.CFrame, offset = pivot:ToObjectSpace(part.CFrame) }
		end
	end
	return function(pose)
		local turned = pivot * pose
		for part, saved in parts do
			part.CFrame = turned * saved.offset
		end
	end, function()
		for part, saved in parts do
			part.CFrame = saved.original
		end
	end
end

local function turnable(model: Model): ((number) -> (), () -> ())
	local pose, reset = posable(model)
	return function(radians)
		pose(CFrame.Angles(0, radians, 0))
	end, reset
end

local function spin(model: Model): Effect?
	local spinner = model:FindFirstChild("Spinner") :: Model?
	if not spinner then
		return nil
	end
	local turn, reset = turnable(spinner)
	return {
		step = function(elapsed)
			turn(elapsed * SPIN_RADIANS_PER_SECOND)
		end,
		stop = reset,
	}
end

local function flicker(model: Model): Effect?
	local light = model:FindFirstChildWhichIsA("Light", true)
	local panel = light and light.Parent :: BasePart
	if not light or not panel then
		return nil
	end
	local color = panel.Color
	local silence = captioned(panel, "LightBuzz", "buzzing")
	local length = 0
	for _, seconds in FLICKER do
		length += seconds
	end
	local function set(on: boolean)
		light.Enabled = on
		panel.Color = if on then color else color:Lerp(Color3.new(), 0.8)
	end
	return {
		step = function(elapsed)
			local t = elapsed % length
			for index, seconds in FLICKER do
				t -= seconds
				if t < 0 then
					set(index % 2 == 1)
					return
				end
			end
		end,
		stop = function()
			silence()
			set(true)
		end,
	}
end

-- For exhibits without a lamp of their own: the whole thing falls dark and comes back.
local function flickerAny(model: Model): Effect?
	if model:FindFirstChildWhichIsA("Light", true) and model:GetAttribute("ExhibitId") == "GS_CeilingLight_01" then
		return flicker(model)
	end
	local colors: { [BasePart]: Color3 } = {}
	local anchor: BasePart? = nil
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 1 then
			colors[part] = part.Color
			anchor = anchor or part
		end
	end
	if not anchor then
		return nil
	end
	local silence = captioned(anchor, "LightBuzz", "buzzing")
	local length = 0
	for _, seconds in FLICKER do
		length += seconds
	end
	local function set(on: boolean)
		for part, color in colors do
			part.Color = if on then color else color:Lerp(Color3.new(), 0.8)
		end
	end
	return {
		step = function(elapsed)
			local t = elapsed % length
			for index, seconds in FLICKER do
				t -= seconds
				if t < 0 then
					set(index % 2 == 1)
					return
				end
			end
		end,
		stop = function()
			silence()
			set(true)
		end,
	}
end

local DRIFT_STUDS, DRIFT_SECONDS = 0.7, 6

local function drift(model: Model): Effect?
	local parts: { [BasePart]: CFrame } = {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			parts[part] = part.CFrame
		end
	end
	local sideways = model:GetPivot().RightVector * DRIFT_STUDS
	return {
		step = function(elapsed)
			local shift = sideways * math.sin(elapsed / DRIFT_SECONDS * 2 * math.pi)
			for part, original in parts do
				part.CFrame = original + shift
			end
		end,
		stop = function()
			for part, original in parts do
				part.CFrame = original
			end
		end,
	}
end

local FORWARD, BACKWARD = 1, -1

-- Hands are placed from the model's live pivot and scale, so a clock that was moved, turned or
-- resized still works. Positive turns are clockwise for the viewer.
local function clock(direction: number): (Model) -> Effect?
	return function(model)
		local pivot, scale = model:GetPivot(), model:GetScale()
		local hands = {}
		for name, degreesPerSecond in { SecondHand = 6, MinuteHand = 0.1 } do
			local part = model:FindFirstChild(name) :: BasePart?
			if part then
				local offset = pivot:ToObjectSpace(part.CFrame)
				table.insert(hands, { part = part, offset = offset.Rotation + offset.Position / scale, speed = degreesPerSecond })
			end
		end
		local face = model:FindFirstChild("Face") :: BasePart?
		local silence = face and AudioController.attach(face, "ClockTick")
		return {
			step = function(elapsed)
				local ticks = math.floor(elapsed) + math.min(elapsed % 1 * 8, 1) -- a quick tick, then rest
				local now, size = model:GetPivot(), model:GetScale()
				for _, hand in hands do
					local offset = hand.offset.Rotation + hand.offset.Position * size
					hand.part.CFrame = now * CFrame.Angles(0, 0, math.rad(ticks * hand.speed * direction)) * offset
				end
			end,
			stop = function()
				if silence then
					silence()
				end
				local now, size = model:GetPivot(), model:GetScale()
				for _, hand in hands do
					hand.part.CFrame = now * (hand.offset.Rotation + hand.offset.Position * size)
				end
			end,
		}
	end
end

local EYE_TRAVEL = 0.07 -- keeps the pupil inside the painted eye

-- Pupils slide toward whoever is looking, so every player feels watched.
local function eyesFollow(model: Model): Effect?
	local pupils = {}
	for _, part in model:GetChildren() do
		if part.Name == "Pupil" and part:IsA("BasePart") then
			table.insert(pupils, { part = part, original = part.CFrame })
		end
	end
	local pivot = model:GetPivot()
	return {
		step = function()
			local character = Players.LocalPlayer.Character
			local head = character and character:FindFirstChild("Head") :: BasePart?
			if head then
				local toward = pivot:PointToObjectSpace(head.Position).Unit
				local shift = pivot:VectorToWorldSpace(Vector3.new(toward.X, toward.Y, 0) * EYE_TRAVEL)
				for _, pupil in pupils do
					pupil.part.CFrame = pupil.original + shift
				end
			end
		end,
		stop = function()
			for _, pupil in pupils do
				pupil.part.CFrame = pupil.original
			end
		end,
	}
end

local function snow(model: Model): Effect?
	local dome = model:FindFirstChild("Dome") :: BasePart?
	if not dome then
		return nil
	end
	local silence = captioned(dome, "GlobeChime", "chiming", 6)
	local flakes = {}
	local random = Random.new(1)
	for _ = 1, 24 do
		local flake = Instance.new("Part")
		flake.Shape = Enum.PartType.Ball
		flake.Size = Vector3.one * 0.11
		flake.Color = Color3.new(1, 1, 1)
		flake.Material = Enum.Material.Neon
		flake.Anchored, flake.CanCollide, flake.CanQuery, flake.CanTouch = true, false, false, false
		flake.Parent = model
		local angle, radius = random:NextNumber(0, 2 * math.pi), math.sqrt(random:NextNumber()) * 0.42
		table.insert(flakes, { part = flake, x = math.cos(angle) * radius, z = math.sin(angle) * radius, phase = random:NextNumber() })
	end
	return {
		step = function(elapsed)
			for _, flake in flakes do
				local fall = (flake.phase + elapsed * 0.35) % 1
				local height = math.sqrt(0.25 - flake.x ^ 2 - flake.z ^ 2) * 0.9 -- stays inside the dome
				local size = dome.Size.Y
				flake.part.Position = dome.Position + Vector3.new(flake.x, height * (1 - 2 * fall), flake.z) * size
			end
		end,
		stop = function()
			silence()
			for _, flake in flakes do
				flake.part:Destroy()
			end
		end,
	}
end

local LOOK_RANGE, TURN_SPEED = 60, 3

-- Turns the statue toward the nearest finder. The Curator, a ghost, does not count.
local function facePlayer(model: Model): Effect?
	local original = model:GetPivot()
	local turn, reset = turnable(model)
	local last = 0
	local angle = 0
	return {
		step = function(elapsed)
			local nearest: Vector3?, best = nil, LOOK_RANGE
			for _, player in Players:GetPlayers() do
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
				if root and not player:GetAttribute(Config.Attribute.Ghost) then
					local distance = (root.Position - original.Position).Magnitude
					if distance < best then
						nearest, best = root.Position, distance
					end
				end
			end
			if nearest then
				local toward = original:PointToObjectSpace(nearest)
				local gap = (math.atan2(-toward.X, -toward.Z) - angle + math.pi) % (2 * math.pi) - math.pi
				angle += gap * math.min(1, (elapsed - last) * TURN_SPEED)
				turn(angle)
			end
			last = elapsed
		end,
		stop = reset,
	}
end

local function music(model: Model): Effect?
	local box = model:FindFirstChildWhichIsA("BasePart")
	if not box then
		return nil
	end
	return { step = function() end, stop = captioned(box, "MusicBox", "music playing") }
end

local TWITCH_SECONDS, NEAR = 0.55, 8

local function puff(position: Vector3)
	local spot = Instance.new("Part")
	spot.Name = "DustPuff"
	spot.Anchored, spot.CanCollide, spot.CanQuery, spot.CanTouch = true, false, false, false
	spot.Transparency, spot.Size, spot.Position = 1, Vector3.one * 2, position
	local dust = Instance.new("ParticleEmitter")
	dust.Enabled = false
	dust.Texture = "rbxasset://textures/particles/smoke_main.dds"
	dust.Color = ColorSequence.new(Color3.fromRGB(205, 190, 165))
	dust.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) })
	dust.Size = NumberSequence.new(0.7, 2)
	dust.Lifetime = NumberRange.new(0.6, 1.1)
	dust.Speed = NumberRange.new(1.5, 3.5)
	dust.SpreadAngle = Vector2.new(180, 180)
	dust.Parent = spot
	spot.Parent = Workspace
	AudioController.playAt(spot, "Puff")
	dust:Emit(16)
	task.delay(3.2, spot.Destroy, spot)
end

-- The Jumpscare Trap's only tell: every few seconds a small shudder and a quiet creak, a little
-- stronger up close. The server says when, so everyone sees the same twitch, and when it is disarmed.
local function trap(model: Model): Effect?
	local part = model:FindFirstChildWhichIsA("BasePart", true)
	if not part or model:GetAttribute("Disarmed") then
		return nil
	end
	local pose, reset = posable(model)
	local inGallery = model:IsDescendantOf(Workspace)
	local startedAt: number? = nil
	local strength = 1
	local hide: (() -> ())? = nil
	local connections: { RBXScriptConnection } = {}
	local function twitch()
		local distance = ((Workspace.CurrentCamera :: Camera).CFrame.Position - part.Position).Magnitude
		strength = if not inGallery or distance <= NEAR then 1.6 else 1
		startedAt = os.clock()
		if inGallery then
			AudioController.playAt(part, "Creak")
			if hide then
				hide()
			end
			local mine = soundNote(part, "creaking")
			hide = mine
			task.delay(1.4, function()
				if hide == mine then
					hide = nil
					mine()
				end
			end)
		end
	end
	local function stop()
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
		if hide then
			hide()
			hide = nil
		end
		startedAt = nil
		reset()
	end
	if inGallery then
		table.insert(connections, model:GetAttributeChangedSignal("Twitch"):Connect(function()
			if model:GetAttribute("Twitch") then
				twitch()
			end
		end))
		table.insert(connections, model:GetAttributeChangedSignal("Disarmed"):Connect(function()
			if model:GetAttribute("Disarmed") then
				stop()
				puff(model:GetBoundingBox().Position)
			end
		end))
	end
	local lastShown = 0
	return {
		step = function(elapsed)
			if not inGallery and elapsed - lastShown > 2 then -- the reveal's copy keeps its own time
				lastShown = elapsed
				twitch()
			end
			local from = startedAt
			if from then
				local t = (os.clock() - from) / TWITCH_SECONDS
				if t >= 1 then
					startedAt = nil
					reset()
				else
					local swing = math.sin(t * 22) * (1 - t) * strength
					pose(CFrame.new(swing * 0.05, 0, 0) * CFrame.Angles(0, math.rad(swing * 1.5), math.rad(swing * 2.4)))
				end
			end
		end,
		stop = stop,
	}
end

local EFFECTS: { [string]: (Model) -> Effect? } = {
	Spin = spin,
	Flicker = flicker,
	FlickerAny = flickerAny,
	Drift = drift,
	Clock = clock(FORWARD),
	ClockReverse = clock(BACKWARD),
	EyesFollow = eyesFollow,
	Snow = snow,
	Music = music,
	FacePlayer = facePlayer,
	Trap = trap,
}

local running: { [Model]: { effect: Effect, startedAt: number } } = {}

local function refresh(model: Model)
	local current = running[model]
	if current then
		running[model] = nil
		current.effect.stop()
	end
	local name = model:GetAttribute("Behaviour") or model:GetAttribute("Idle")
	local make = EFFECTS[name :: string]
	local effect = make and make(model)
	if effect then
		running[model] = { effect = effect, startedAt = os.clock() }
	end
end

-- Animates a copy outside the gallery, such as the one on the reveal screen, until it is destroyed.
function AnomalyFXController.animate(copy: Model)
	refresh(copy)
	copy.Destroying:Once(function()
		running[copy] = nil
	end)
end

function AnomalyFXController.Init(modules: { [string]: any })
	AudioController = modules.AudioController
	SettingsController = modules.SettingsController
end

function AnomalyFXController.Start()
	SettingsController.onChange(function()
		for note in soundNotes do
			note.Enabled = SettingsController.get("captions")
		end
	end)
	local function watch(instance: Instance)
		local model = instance :: Model
		model:GetAttributeChangedSignal("Behaviour"):Connect(function()
			refresh(model)
		end)
		refresh(model)
	end
	CollectionService:GetInstanceAddedSignal(Config.Tag.Exhibit):Connect(watch)
	for _, model in CollectionService:GetTagged(Config.Tag.Exhibit) do
		watch(model)
	end
	RunService.RenderStepped:Connect(function()
		for _, entry in running do
			entry.effect.step(os.clock() - entry.startedAt)
		end
	end)
end

return AnomalyFXController
