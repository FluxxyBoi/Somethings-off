--!strict
-- Applies one anomaly to the gallery and undoes it. The caller guarantees the gallery is empty
-- for both, so nobody ever sees a change happen.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Transforms = require(ReplicatedStorage:WaitForChild("Transforms"))
local Types = require(ReplicatedStorage:WaitForChild("Types"))

local AnomalyService = {}

local REVEAL_FOLDER = "RevealModels"

local active: { def: Types.AnomalyDef, model: Model, before: Model }? = nil

function AnomalyService.find(exhibitId: string): Model?
	for _, model in CollectionService:GetTagged(Config.Tag.Exhibit) do
		if model:GetAttribute(Config.Attribute.ExhibitId) == exhibitId and model:IsDescendantOf(workspace) then
			return model :: Model
		end
	end
	return nil
end

local function copyForReveal(model: Model, name: string): Model
	local copy = model:Clone()
	CollectionService:RemoveTag(copy, Config.Tag.Exhibit)
	copy.Name = name
	return copy
end

-- False (and no change) if the row does not fit the map, so a bad row costs one normal loop
-- instead of breaking the shift.
function AnomalyService.apply(def: Types.AnomalyDef): boolean
	assert(not active, "an anomaly is already active")
	local model = AnomalyService.find(def.exhibit)
	if not model then
		warn(`[AnomalyService] {def.id}: no exhibit "{def.exhibit}"`)
		return false
	end
	local before = copyForReveal(model, "Before")
	local transform = Transforms.get(def.transform.type)
	local ok, err = pcall(transform.apply, model, def.transform.params, {
		find = AnomalyService.find,
		props = ServerStorage:FindFirstChild("AnomalyProps"),
	})
	if not ok then
		transform.revert(model)
		before:Destroy()
		warn(`[AnomalyService] {def.id}: {err}`)
		return false
	end
	active = { def = def, model = model, before = before }
	return true
end

-- Publishes before and after copies for the reveal screen.
function AnomalyService.showReveal()
	if active then
		local folder = Instance.new("Folder")
		folder.Name = REVEAL_FOLDER
		active.before.Parent = folder
		copyForReveal(active.model, "After").Parent = folder
		folder.Parent = ReplicatedStorage
	end
end

function AnomalyService.revert()
	if active then
		Transforms.get(active.def.transform.type).revert(active.model)
		active.before:Destroy()
		active = nil
	end
	local folder = ReplicatedStorage:FindFirstChild(REVEAL_FOLDER)
	if folder then
		folder:Destroy()
	end
end

return AnomalyService
