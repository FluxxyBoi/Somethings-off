--!strict
-- Moves players and doors for MatchController.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Activity = require(script.Parent:WaitForChild("Activity"))
local Zones = require(script.Parent:WaitForChild("Zones"))

local Stage = {}

function Stage.sendTo(player: Player, spotName: string)
	local character = player.Character
	if character then
		Activity.teleported(player)
		if spotName ~= "Airlock" then
			Stage.setHeld(player, false)
		end
		character:PivotTo(Zones.standingCFrame(spotName, table.find(Players:GetPlayers(), player) or 1))
	end
end

local function door(name: string): BasePart
	return (Workspace :: any).Map.Doors[name]
end

function Stage.setDoor(name: string, open: boolean)
	local leaf = door(name)
	leaf.Transparency = if open then 1 else 0
	leaf.CanCollide = not open
	leaf.CanQuery = not open
end

function Stage.isOpen(name: string): boolean
	return not door(name).CanCollide
end

function Stage.setVoteDoors(open: boolean)
	Stage.setDoor("RedDoor", open)
	Stage.setDoor("GreenDoor", open)
end

-- A held player's client blocks the vote doors, so voters and late joiners stay in the airlock.
function Stage.setHeld(player: Player, held: boolean)
	player:SetAttribute(Config.Attribute.Held, if held then true else nil)
end

-- Everyone, playing or not, so the gallery is empty before anything in it changes.
function Stage.clearGallery(except: Player?)
	for _, player in Players:GetPlayers() do
		if player ~= except and Zones.isInGallery(player) then
			Stage.sendTo(player, "Airlock")
		end
	end
end

return Stage
