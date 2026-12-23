--!strict
-- Animates exhibits whose Behaviour attribute the server has set. Purely local: the server's copy
-- never moves, so clearing the attribute puts everything back.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local AnomalyFXController = {}

type Effect = { step: (elapsed: number) -> (), stop: () -> () }

local SPIN_RADIANS_PER_SECOND = 0.6
-- Seconds on, off, on, off... Under three flashes a second, for photosensitive players.
local FLICKER = { 1.4, 0.12, 0.5, 0.25, 2.1, 0.15 }

local function spin(model: Model): Effect?
	local spinner = model:FindFirstChild("Spinner") :: Model?
	if not spinner then
		return nil
	end
	local original = spinner:GetPivot()
	return {
		step = function(elapsed)
			spinner:PivotTo(original * CFrame.Angles(0, elapsed * SPIN_RADIANS_PER_SECOND, 0))
		end,
		stop = function()
			spinner:PivotTo(original)
		end,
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

local EFFECTS: { [string]: (Model) -> Effect? } = { Spin = spin, Flicker = flicker }

local running: { [Model]: { effect: Effect, startedAt: number } } = {}

local function refresh(model: Model)
	local current = running[model]
	if current then
		running[model] = nil
		current.effect.stop()
	end
	local make = EFFECTS[model:GetAttribute("Behaviour") :: string]
	local effect = make and make(model)
	if effect then
		running[model] = { effect = effect, startedAt = os.clock() }
	end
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
