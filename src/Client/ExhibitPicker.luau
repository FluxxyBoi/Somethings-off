--!strict
-- Which exhibit is the player pointing at? An exact hit wins. Otherwise the nearest exhibit whose
-- on-screen box, enlarged 1.5x, contains the point: easier for thumbs, and the only way to pick an
-- exhibit that is missing.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local ExhibitPicker = {}

local ENLARGE = 1.5
local MIN_HALF_PIXELS = 22 -- a 44 px target

local function ignoreList(): { Instance }
	local list: { Instance } = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(list, player.Character)
		end
	end
	return list
end

-- `point` is in viewport pixels, as UserInputService:GetMouseLocation() returns.
function ExhibitPicker.raycast(point: Vector2): RaycastResult?
	local camera = Workspace.CurrentCamera :: Camera
	local ray = camera:ViewportPointToRay(point.X, point.Y)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = ignoreList()
	return Workspace:Raycast(ray.Origin, ray.Direction * 200, params)
end

-- Studs from the character's head to the nearest edge of the exhibit's box, as the server measures.
function ExhibitPicker.distance(model: Model): number
	local character = Players.LocalPlayer.Character
	local head = character and character:FindFirstChild("Head") :: BasePart?
	if not head then
		return math.huge
	end
	local box, size = model:GetBoundingBox()
	local offset = box:PointToObjectSpace(head.Position)
	return (offset - offset:Max(-size / 2):Min(size / 2)).Magnitude
end

function ExhibitPicker.at(point: Vector2, maxDistance: number, accept: ((Model) -> boolean)?): Model?
	local function isFine(model: Model): boolean
		return ExhibitPicker.distance(model) <= maxDistance and (accept == nil or accept(model))
	end
	local hit = ExhibitPicker.raycast(point)
	local exact = hit and hit.Instance:FindFirstAncestorWhichIsA("Model") :: Model?
	while exact and not CollectionService:HasTag(exact, Config.Tag.Exhibit) do
		exact = exact:FindFirstAncestorWhichIsA("Model") :: Model?
	end
	if exact and exact ~= Workspace :: any and isFine(exact) then
		return exact
	end

	local camera = Workspace.CurrentCamera :: Camera
	local best: Model?, bestOffset = nil, math.huge
	for _, instance in CollectionService:GetTagged(Config.Tag.Exhibit) do
		local model = instance :: Model
		if not isFine(model) then
			continue
		end
		local box, size = model:GetBoundingBox()
		local low, high, inFront = Vector2.new(math.huge, math.huge), Vector2.new(-math.huge, -math.huge), true
		for _, x in { -0.5, 0.5 } do
			for _, y in { -0.5, 0.5 } do
				for _, z in { -0.5, 0.5 } do
					local at = camera:WorldToViewportPoint(box * (size * Vector3.new(x, y, z)))
					inFront = inFront and at.Z > 0
					low = low:Min(Vector2.new(at.X, at.Y))
					high = high:Max(Vector2.new(at.X, at.Y))
				end
			end
		end
		local centre = (low + high) / 2
		local half = ((high - low) / 2 * ENLARGE):Max(Vector2.one * MIN_HALF_PIXELS)
		local offset = point - centre
		if inFront and math.abs(offset.X) <= half.X and math.abs(offset.Y) <= half.Y and offset.Magnitude < bestOffset then
			best, bestOffset = model, offset.Magnitude
		end
	end
	return best
end

return ExhibitPicker
