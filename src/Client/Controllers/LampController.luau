--!strict
-- The gallery's old wall lamps sometimes falter, and now and then a whole room sags into the dark.
-- Mood only: it never means an anomaly. So it stays off ceiling lights and out of the Gift Shop, where
-- a flickering light IS an anomaly, and it never uses that anomaly's buzz.
-- Everyone sees the same thing at the same moment, because the plan comes from the server's clock.

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LampController = {}

local AudioController: any
local SettingsController: any

type Event = { at: number, lamp: number, sag: boolean }

LampController.ROOMS = { "PortraitHall", "SculptureCourt", "NaturalHistory" }
LampController.SLOT = 16 -- seconds; at most one event per room in each
local FLICKER_CHANCE, SAG_CHANCE = 0.55, 0.12

-- { seconds, level } steps. Each dip starts at least 0.4 s after the last one: under three flashes a
-- second, for photosensitive players. Short, so an exhibit is never hidden for long.
LampController.FLICKER = { { 0.09, 0.2 }, { 0.34, 1 }, { 0.16, 0.1 }, { 0.5, 0.85 }, { 0.08, 0.3 } }
LampController.SAG = { { 0.35, 0.5 }, { 0.7, 0.06 }, { 0.12, 0.6 }, { 0.3, 0.06 }, { 0.5, 0.7 } }

-- What happens in a room during one slot, or nil. `lamp` is a fraction, for a room with any number of lamps.
function LampController.plan(room: number, slot: number): Event?
	local random = Random.new(slot * 31 + room)
	random:NextNumber() -- neighbouring seeds start alike
	local roll, at, lamp = random:NextNumber(), random:NextNumber(1, LampController.SLOT - 4), random:NextNumber()
	if roll >= FLICKER_CHANCE + SAG_CHANCE then
		return nil
	end
	return { at = at, lamp = lamp, sag = roll < SAG_CHANCE }
end

-- How bright a lamp is, 0 to 1, `elapsed` seconds into a pattern. Nil when the pattern is over.
function LampController.level(pattern: { { number } }, elapsed: number): number?
	for _, step in pattern do
		elapsed -= step[1]
		if elapsed < 0 then
			return step[2]
		end
	end
	return nil
end

type Lamp = { shade: BasePart, light: Light, color: Color3, brightness: number }

local function lampsIn(room: string): { Lamp }
	local lamps = {}
	local folder = (Workspace :: any).Map[room]:FindFirstChild("Lights")
	for _, shade in if folder then folder:GetChildren() else {} do
		local light = shade.Name == "Shade" and shade:FindFirstChildWhichIsA("Light", true)
		if light then
			table.insert(lamps, { shade = shade, light = light, color = shade.Color, brightness = light.Brightness })
		end
	end
	table.sort(lamps, function(a, b) -- the same order on every client
		local p, q = a.shade.Position, b.shade.Position
		return if p.X ~= q.X then p.X < q.X else p.Z < q.Z
	end)
	return lamps
end

local function set(lamp: Lamp, level: number)
	lamp.light.Brightness = lamp.brightness * level
	lamp.shade.Color = if level == 1 then lamp.color else Color3.new(0.06, 0.04, 0.03):Lerp(lamp.color, level)
end

local function run(room: string, event: Event)
	local lamps = lampsIn(room)
	if #lamps == 0 or SettingsController.get("reducedMotion") then
		return
	end
	if not event.sag then
		lamps = { lamps[math.min(#lamps, 1 + math.floor(event.lamp * #lamps))] }
	end
	local pattern = if event.sag then LampController.SAG else LampController.FLICKER
	if event.sag then
		-- One low groan for the room, from its first lamp.
		AudioController.playAt(lamps[1].shade, "Strike", 0.42, 0.9)
	end
	local startedAt, shown = os.clock(), 1
	while true do
		local level = LampController.level(pattern, os.clock() - startedAt)
		if not level then
			break
		end
		if level ~= shown then
			for _, lamp in lamps do
				set(lamp, level)
			end
			-- A dry tick from the lamp each time it cuts out or catches.
			AudioController.playAt(lamps[#lamps].shade, "StepMarble", 2.3 + level * 0.8, 1)
			shown = level
		end
		RunService.Heartbeat:Wait()
	end
	for _, lamp in lamps do
		set(lamp, 1)
	end
end

function LampController.Init(modules: { [string]: any })
	AudioController = modules.AudioController
	SettingsController = modules.SettingsController
end

function LampController.Start()
	Workspace:WaitForChild("Map")
	for index, room in LampController.ROOMS do
		task.spawn(function()
			while true do
				local now = Workspace:GetServerTimeNow()
				local slot = math.floor(now / LampController.SLOT)
				local event = LampController.plan(index, slot)
				local wait = event and slot * LampController.SLOT + event.at - now
				if event and wait and wait > 0 then
					task.wait(wait)
					run(room, event)
				end
				task.wait(math.max(0.1, (slot + 1) * LampController.SLOT - Workspace:GetServerTimeNow()))
			end
		end)
	end
end

return LampController
