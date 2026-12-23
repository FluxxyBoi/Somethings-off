--!strict
-- One Curator's turn in Swap Shift: which changes are fair, how many were made, and when the turn
-- is over (GDD: Swap Shift). Every rule is checked here; the client menu only mirrors it.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local CuratorMenu = require(ReplicatedStorage:WaitForChild("CuratorMenu"))
local Transforms = require(ReplicatedStorage:WaitForChild("Transforms"))
local Activity = require(script.Parent.Parent:WaitForChild("Activity"))
local RemoteGuard = require(script.Parent.Parent:WaitForChild("RemoteGuard"))
local Sightline = require(script.Parent.Parent:WaitForChild("Sightline"))

local CuratorService = {}

local AnomalyService: any
local Telemetry: any

type Turn = { player: Player, made: number, canBluff: boolean, done: boolean, onChange: () -> () }
local turn: Turn? = nil

local function round(n: number): number
	return math.round(n * 20) / 20
end

-- Describes what a model looks like, ignoring which part is which, so turning a round vase gives
-- the same text and is not offered as a change nobody could see.
function CuratorService.look(model: Model): string
	local lines = {}
	for _, item in model:GetDescendants() do
		if not item:IsA("BasePart") or item.Transparency >= 1 then
			continue
		end
		local points = {}
		local half = item.Size / 2
		if item:IsA("Part") and item.Shape == Enum.PartType.Ball then
			table.insert(points, item.Position)
		elseif item:IsA("Part") and item.Shape == Enum.PartType.Cylinder then
			table.insert(points, item.CFrame * Vector3.new(half.X, 0, 0))
			table.insert(points, item.CFrame * Vector3.new(-half.X, 0, 0))
		else
			for _, x in { -1, 1 } do
				for _, y in { -1, 1 } do
					for _, z in { -1, 1 } do
						table.insert(points, item.CFrame * (half * Vector3.new(x, y, z)))
					end
				end
			end
		end
		local corners = {}
		for _, p in points do
			-- "+ 0" turns -0 into 0
			table.insert(corners, `{round(p.X) + 0},{round(p.Y) + 0},{round(p.Z) + 0}`)
		end
		table.sort(corners)
		table.insert(lines, `{item.Color:ToHex()} {round(item.Size.Magnitude)} {table.concat(corners, " ")}`)
	end
	table.sort(lines)
	return table.concat(lines, "\n")
end

-- Menu ids that are allowed on this exhibit, visible from the path, and look different.
function CuratorService.optionsFor(model: Model): { string }
	local allowed = string.split(model:GetAttribute(Config.Attribute.AllowedTransforms) :: string or "", ",")
	local options = {}
	if not Sightline.isVisibleFromPath(model) then
		return options
	end
	local copy = model:Clone()
	local before = CuratorService.look(copy)
	for _, item in CuratorMenu.items do
		if table.find(allowed, item.transform) then
			local row = CuratorMenu.transformFor(item, copy)
			local transform = Transforms.get(row.type)
			transform.apply(copy, row.params, { find = AnomalyService.find } :: any)
			if CuratorService.look(copy) ~= before then
				table.insert(options, item.id)
			end
			transform.revert(copy)
		end
	end
	copy:Destroy()
	return options
end

local function options(model: Instance): { string }
	local text = model:GetAttribute(Config.Attribute.CuratorOptions)
	return if type(text) == "string" and text ~= "" then string.split(text, ",") else {}
end

local function change(current: Turn, itemId: string, model: Model): boolean
	local item = CuratorMenu.get(itemId)
	local exhibitId = model:GetAttribute(Config.Attribute.ExhibitId) :: string
	if not item or current.made >= Config.Curator.maxChanges or not table.find(options(model), itemId) then
		return false
	end
	local applied = AnomalyService.apply({
		id = `curator_{itemId}`,
		exhibit = exhibitId,
		transform = CuratorMenu.transformFor(item, model),
		logName = item.title,
		reveal = item.detail,
	})
	if applied then
		current.made += 1
		Telemetry.event(current.player, "curator_change", 1, { `Transform - {itemId}`, `Exhibit - {exhibitId}` })
	end
	return applied
end

local function canFinish(current: Turn): boolean
	return current.made >= Config.Curator.minChanges or current.canBluff
end

function CuratorService.begin(player: Player, canBluff: boolean, onChange: () -> ())
	turn = { player = player, made = 0, canBluff = canBluff, done = false, onChange = onChange }
end

function CuratorService.isDone(): boolean
	return turn == nil or turn.done
end

-- What the Curator's own menu needs to know.
function CuratorService.status(): { left: number, canFinish: boolean }?
	local current = turn
	return if current
		then { left = Config.Curator.maxChanges - current.made, canFinish = canFinish(current) }
		else nil
end

-- Ends the turn. A Curator who ran out of time without a change, when no bluff is left, gets a
-- random fair change. Returns true if the turn was a bluff.
function CuratorService.finish(): boolean
	local current = turn
	if not current then
		return false
	end
	if not canFinish(current) then
		local candidates = {}
		for _, model in CollectionService:GetTagged(Config.Tag.Exhibit) do
			if model:IsDescendantOf(workspace) and #options(model) > 0 then
				table.insert(candidates, model)
			end
		end
		local random = Random.new()
		random:Shuffle(candidates)
		for _, model in candidates do
			local list = options(model)
			if change(current, list[random:NextInteger(1, #list)], model :: Model) then
				break
			end
		end
	end
	turn = nil
	return current.made == 0
end

function CuratorService.Init(modules: { [string]: any })
	AnomalyService = modules.AnomalyService
	Telemetry = modules.Telemetry
end

function CuratorService.Start()
	for _, model in CollectionService:GetTagged(Config.Tag.Exhibit) do
		model:SetAttribute(Config.Attribute.CuratorOptions, table.concat(CuratorService.optionsFor(model :: Model), ","))
	end
	RemoteGuard.listen("CuratorApply", function(player, itemId: string, exhibitIds: { string })
		local current = turn
		if not current or current.player ~= player or current.done then
			return
		end
		Activity.touch(player)
		if itemId == "Done" then
			current.done = canFinish(current)
		elseif #exhibitIds == 1 then
			local model = AnomalyService.find(exhibitIds[1])
			if model and change(current, itemId, model) then
				current.onChange()
			end
		end
	end)
end

return CuratorService
