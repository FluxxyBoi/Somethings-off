--!strict
-- Which area a character is in, from the invisible boxes under Workspace.Map.Zones and DoorZones.
-- Positions are read on the server; clients never report them.

local Workspace = game:GetService("Workspace")

local Zones = {}

local GALLERY = { "PortraitHall", "SculptureCourt", "NaturalHistory", "GiftShop", "DecisionHall" }

function Zones.position(player: Player): Vector3?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root then (root :: BasePart).Position else nil
end

function Zones.inBox(box: BasePart, position: Vector3): boolean
	local offset = box.CFrame:PointToObjectSpace(position)
	local half = box.Size / 2
	return math.abs(offset.X) <= half.X and math.abs(offset.Y) <= half.Y and math.abs(offset.Z) <= half.Z
end

function Zones.isIn(player: Player, zoneName: string): boolean
	local position = Zones.position(player)
	return position ~= nil and Zones.inBox((Workspace :: any).Map.Zones[zoneName], position)
end

function Zones.isInGallery(player: Player): boolean
	for _, name in GALLERY do
		if Zones.isIn(player, name) then
			return true
		end
	end
	return false
end

-- Where the index-th player (1 to 6) stands at a spot: rows of three, spreading forwards and right.
function Zones.standingCFrame(spotName: string, index: number): CFrame
	local spot: BasePart = (Workspace :: any).Map.Spots[spotName]
	local slot = (index - 1) % 6
	return spot.CFrame * CFrame.new(slot // 3 * 3, 0, -(slot % 3) * 3)
end

-- "Red", "Green" or nil.
function Zones.door(player: Player): string?
	local position = Zones.position(player)
	if position then
		for _, zone in (Workspace :: any).Map.DoorZones:GetChildren() do
			if Zones.inBox(zone, position) then
				return zone:GetAttribute("Door")
			end
		end
	end
	return nil
end

return Zones
