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
	n += 0.0013 -- parts sit on neat numbers: keep those off the rounding edge, where noise decides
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
		local meshId = if item:IsA("MeshPart") then item.MeshId else ""
		table.insert(lines, `{meshId} {item.Color:ToHex()} {round(item.Size.Magnitude)} {table.concat(corners, " ")}`)
	end
	table.sort(lines)
	return `{table.concat(lines, "\n")}{model:GetAttribute("Behaviour")}`
end

-- How different an exhibit would look painted `color`, from 0 to about 1. Red and green are added
-- together, so a change that only a full-colour eye can see scores low.
function CuratorService.paintChange(model: Model, color: Color3): number
	local total, change = 0, 0
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 0.4 then
			local area = part.Size.X * part.Size.Y + part.Size.Y * part.Size.Z + part.Size.X * part.Size.Z
			local old = part.Color
			total += area
			change += area * Vector2.new((old.R + old.G - color.R - color.G) / 2, old.B - color.B).Magnitude
		end
	end
	return if total > 0 then change / total else 0
end

local function clearsPath(model: Model): boolean
	for _, node in CollectionService:GetTagged(Config.Tag.PathNode) do
		if Sightline.distance((node :: BasePart).Position, model) < Config.Curator.pathClearance then
			return false
		end
	end
	return true
end

-- Two exhibits may trade places if they hang or stand alike, are about the same size, look
-- different, and neither ends up in the way.
function CuratorService.canSwap(a: Model, b: Model): boolean
	local Attribute = Config.Attribute
	if
		a == b
		or a:GetAttribute(Attribute.SizeClass) ~= b:GetAttribute(Attribute.SizeClass)
		or a:GetAttribute("Mount") ~= b:GetAttribute("Mount")
	then
		return false
	end
	for _, model in { a, b } do
		local allowed = string.split(model:GetAttribute(Attribute.AllowedTransforms) :: string or "", ",")
		if not table.find(allowed, "Swap") or not Sightline.isVisibleFromPath(model) then
			return false
		end
	end
	local _, sizeA = a:GetBoundingBox()
	local _, sizeB = b:GetBoundingBox()
	for _, axis in { "X", "Y", "Z" } do
		local x, y = (sizeA :: any)[axis], (sizeB :: any)[axis]
		if math.max(x, y) / math.max(math.min(x, y), 0.1) > Config.Curator.swapSizeRatio then
			return false
		end
	end
	local copyA, copyB = a:Clone(), b:Clone()
	local pivotA, pivotB = a:GetPivot(), b:GetPivot()
	copyA:PivotTo(pivotB)
	local fair = CuratorService.look(copyA) ~= CuratorService.look(copyB) and clearsPath(copyA)
	copyB:PivotTo(pivotA)
	fair = fair and clearsPath(copyB)
	copyA:Destroy()
	copyB:Destroy()
	return fair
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
		if item.transform == "Swap" then
			if (model:GetAttribute(Config.Attribute.SwapWith) or "") ~= "" then
				table.insert(options, item.id)
			end
		elseif item.color and CuratorService.paintChange(copy, item.color) < Config.Curator.minPaintChange then
			continue
		elseif table.find(allowed, item.transform) then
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

local function listOf(model: Instance, attribute: string): { string }
	local text = model:GetAttribute(attribute)
	return if type(text) == "string" and text ~= "" then string.split(text, ",") else {}
end

local function options(model: Instance): { string }
	return listOf(model, Config.Attribute.CuratorOptions)
end

local function change(current: Turn, itemId: string, model: Model, with: string?): boolean
	local item = CuratorMenu.get(itemId)
	local exhibitId = model:GetAttribute(Config.Attribute.ExhibitId) :: string
	if not item or current.made >= Config.Curator.maxChanges or not table.find(options(model), itemId) then
		return false
	end
	if (item.transform == "Swap") ~= (with ~= nil) then
		return false
	end
	if with and not table.find(listOf(model, Config.Attribute.SwapWith), with) then
		return false
	end
	local applied = AnomalyService.apply({
		id = `curator_{itemId}`,
		exhibit = exhibitId,
		transform = CuratorMenu.transformFor(item, model, with),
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
			local itemId = list[random:NextInteger(1, #list)]
			local partners = listOf(model, Config.Attribute.SwapWith)
			local with = if itemId == "Swap" then partners[random:NextInteger(1, #partners)] else nil
			if change(current, itemId, model :: Model, with) then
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
	local exhibits = CollectionService:GetTagged(Config.Tag.Exhibit)
	for _, model in exhibits do
		local partners = {}
		for _, other in exhibits do
			if CuratorService.canSwap(model :: Model, other :: Model) then
				table.insert(partners, other:GetAttribute(Config.Attribute.ExhibitId) :: string)
			end
		end
		model:SetAttribute(Config.Attribute.SwapWith, table.concat(partners, ","))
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
		else
			local model = AnomalyService.find(exhibitIds[1])
			if model and change(current, itemId, model, exhibitIds[2]) then
				current.onChange()
			end
		end
	end)
end

return CuratorService
