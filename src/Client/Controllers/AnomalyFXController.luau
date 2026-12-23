--!strict
-- Animates exhibits whose Behaviour attribute the server has set. Purely local: the server's copy
-- never moves, so clearing the attribute puts everything back. "Idle" is what an exhibit does
-- normally, such as a clock ticking; a Behaviour replaces it.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local AnomalyFXController = {}

type Effect = { step: (elapsed: number) -> (), stop: () -> () }

local SPIN_RADIANS_PER_SECOND = 0.6
-- Seconds on, off, on, off... Under three flashes a second, for photosensitive players.
local FLICKER = { 1.4, 0.12, 0.5, 0.25, 2.1, 0.15 }

-- Turns a whole model about its pivot. Every frame starts from the saved positions, so nothing
-- drifts and reset() is exact: a leftover hair's breadth would be an anomaly in the next loop.
local function turnable(model: Model): ((number) -> (), () -> ())
	local pivot = model:GetPivot()
	local parts: { [BasePart]: { original: CFrame, offset: CFrame } } = {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			parts[part] = { original = part.CFrame, offset = pivot:ToObjectSpace(part.CFrame) }
		end
	end
	return function(radians)
		local turned = pivot * CFrame.Angles(0, radians, 0)
		for part, saved in parts do
			part.CFrame = turned * saved.offset
		end
	end, function()
		for part, saved in parts do
			part.CFrame = saved.original
		end
	end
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
			set(true)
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
				local now, size = model:GetPivot(), model:GetScale()
				for _, hand in hands do
					hand.part.CFrame = now * (hand.offset.Rotation + hand.offset.Position * size)
				end
			end,
		}
	end
end

local EYE_TRAVEL = 0.11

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

local EFFECTS: { [string]: (Model) -> Effect? } = {
	Spin = spin,
	Flicker = flicker,
	Clock = clock(FORWARD),
	ClockReverse = clock(BACKWARD),
	EyesFollow = eyesFollow,
	Snow = snow,
	FacePlayer = facePlayer,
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

function AnomalyFXController.Start()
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
