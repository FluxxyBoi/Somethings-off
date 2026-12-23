--!strict
-- Applies changes to the gallery and undoes them. Night Shift uses one anomaly row per loop;
-- Swap Shift applies up to two Curator changes. Except for the Curator, nobody may be in the
-- gallery for either, so nobody sees a change happen.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Transforms = require(ReplicatedStorage:WaitForChild("Transforms"))

local AnomalyService = {}

local REVEAL_FOLDER = "RevealModels"

export type Change = {
	id: string,
	exhibit: string,
	transform: { type: string, params: { [string]: any } },
	logName: string,
	reveal: string,
}

type Active = { change: Change, model: Model, before: Model }

local active: { Active } = {}

function AnomalyService.find(exhibitId: string): Model?
	for _, model in CollectionService:GetTagged(Config.Tag.Exhibit) do
		if model:GetAttribute(Config.Attribute.ExhibitId) == exhibitId and model:IsDescendantOf(workspace) then
			return model :: Model
		end
	end
	return nil
end

function AnomalyService.changes(): { Change }
	local list = {}
	for _, entry in active do
		table.insert(list, entry.change)
	end
	return list
end

-- The exhibits a change touched. Tagging any of them counts as finding it.
function AnomalyService.targetsOf(change: Change): { string }
	local ids = { change.exhibit }
	if change.transform.type == "Swap" then
		table.insert(ids, change.transform.params.with)
	end
	return ids
end

function AnomalyService.targets(): { { string } }
	local list = {}
	for _, entry in active do
		table.insert(list, AnomalyService.targetsOf(entry.change))
	end
	return list
end

local function isChanged(exhibitId: string): boolean
	for _, ids in AnomalyService.targets() do
		if table.find(ids, exhibitId) then
			return true
		end
	end
	return false
end

local function copyForReveal(model: Model, name: string): Model
	local copy = model:Clone()
	CollectionService:RemoveTag(copy, Config.Tag.Exhibit)
	copy.Name = name
	return copy
end

-- False (and no change) if it does not fit the map or the exhibit is already changed, so a bad
-- row costs one normal loop instead of breaking the shift.
function AnomalyService.apply(change: Change): boolean
	for _, id in AnomalyService.targetsOf(change) do
		if isChanged(id) then
			return false
		end
	end
	local model = AnomalyService.find(change.exhibit)
	if not model then
		warn(`[AnomalyService] {change.id}: no exhibit "{change.exhibit}"`)
		return false
	end
	local before = copyForReveal(model, "Before")
	local transform = Transforms.get(change.transform.type)
	local ok, err = pcall(transform.apply, model, change.transform.params, {
		find = AnomalyService.find,
		props = ServerStorage:FindFirstChild("AnomalyProps"),
	})
	if not ok then
		transform.revert(model)
		before:Destroy()
		warn(`[AnomalyService] {change.id}: {err}`)
		return false
	end
	table.insert(active, { change = change, model = model, before = before })
	return true
end

-- Publishes before and after copies for the reveal screen, in folders named "1", "2".
function AnomalyService.showReveal()
	if #active == 0 then
		return
	end
	local root = Instance.new("Folder")
	root.Name = REVEAL_FOLDER
	for index, entry in active do
		local folder = Instance.new("Folder")
		folder.Name = tostring(index)
		entry.before.Parent = folder
		copyForReveal(entry.model, "After").Parent = folder
		folder.Parent = root
	end
	root.Parent = ReplicatedStorage
end

function AnomalyService.revert()
	for index = #active, 1, -1 do
		local entry = active[index]
		Transforms.get(entry.change.transform.type).revert(entry.model)
		entry.before:Destroy()
	end
	table.clear(active)
	local folder = ReplicatedStorage:FindFirstChild(REVEAL_FOLDER)
	if folder then
		folder:Destroy()
	end
end

return AnomalyService
