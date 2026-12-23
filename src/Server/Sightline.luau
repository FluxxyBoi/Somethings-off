--!strict
-- Can an exhibit be seen from a point? Used for tags (from the player) and Curator options (from
-- the walking path). Works for hidden exhibits too: the ray stops where the exhibit should be.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local Sightline = {}

function Sightline.isClear(from: Vector3, model: Model): boolean
	local characters: { Instance } = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(characters, player.Character)
		end
	end
	local ray = RaycastParams.new()
	ray.FilterDescendantsInstances = characters
	local box, size = model:GetBoundingBox()
	for _, height in { 0, 0.4, -0.3 } do
		local hit = Workspace:Raycast(from, box.Position + Vector3.new(0, size.Y * height, 0) - from, ray)
		if not hit or hit.Instance:IsDescendantOf(model) then
			return true
		end
	end
	return false
end

-- Studs from a point to the nearest edge of the exhibit's box.
function Sightline.distance(from: Vector3, model: Model): number
	local box, size = model:GetBoundingBox()
	local offset = box:PointToObjectSpace(from)
	local half = size / 2
	return (offset - offset:Max(-half):Min(half)).Magnitude
end

function Sightline.isVisibleFromPath(model: Model): boolean
	local centre = model:GetBoundingBox().Position
	for _, node in CollectionService:GetTagged(Config.Tag.PathNode) do
		local position = (node :: BasePart).Position
		if (centre - position).Magnitude <= Config.Curator.visibleWithin and Sightline.isClear(position, model) then
			return true
		end
	end
	return false
end

return Sightline
