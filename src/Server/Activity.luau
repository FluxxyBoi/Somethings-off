--!strict
-- How long each player has stood still, measured from server-side positions (GDD: AFK).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Zones = require(script.Parent:WaitForChild("Zones"))

local Activity = {}

local MOVED_STUDS = 1
local TELEPORT_GRACE = 1.5 -- a move made by the server is not activity

type Entry = { position: Vector3?, activeAt: number, ignoreUntil: number, moved: boolean }
local entries: { [Player]: Entry } = {}

local function entryOf(player: Player): Entry
	local entry = entries[player]
	if not entry then
		entry = { position = nil, activeAt = os.clock(), ignoreUntil = 0, moved = false }
		entries[player] = entry
	end
	return entry
end

function Activity.teleported(player: Player)
	entryOf(player).ignoreUntil = os.clock() + TELEPORT_GRACE
end

-- Call when the player did something other than walk, such as pressing a button.
function Activity.touch(player: Player)
	entryOf(player).activeAt = os.clock()
end

function Activity.idleSeconds(player: Player): number
	return os.clock() - entryOf(player).activeAt
end

function Activity.isIdle(player: Player): boolean
	return Activity.idleSeconds(player) >= Config.Afk.idleSeconds
end

-- True once the player has walked anywhere by themselves.
function Activity.hasMoved(player: Player): boolean
	return entryOf(player).moved
end

function Activity.update()
	local now = os.clock()
	for _, player in Players:GetPlayers() do
		local position = Zones.position(player)
		if position then
			local entry = entryOf(player)
			if not entry.position or now < entry.ignoreUntil then
				entry.position = position
			elseif (position - entry.position).Magnitude > MOVED_STUDS then
				entry.position = position
				entry.activeAt = now
				entry.moved = true
			end
		end
	end
end

Players.PlayerRemoving:Connect(function(player)
	entries[player] = nil
end)

return Activity
