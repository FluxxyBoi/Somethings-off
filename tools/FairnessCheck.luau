--!nonstrict
-- The GDD's fairness check: applies every anomaly to the real map and measures whether the parts
-- that changed can be seen from the walking path. Works in Edit mode and in a playtest.
--   local report = require(game.ServerStorage.DevTools.FairnessCheck:Clone()).run()
-- Each entry: id, visible, distance (studs, from the best path node), degrees (how large the
-- changed area looks from there), changed (exhibit ids that changed), reverted.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local FairnessCheck = { maxDistance = 25, minDegrees = 1.5 }

local SEE_THROUGH = 0.4

local function describe(instance)
	if instance:IsA("BasePart") then
		return `{instance.CFrame} {instance.Size} {instance.Color} {instance.Transparency} {instance.Material} {instance.CanCollide} {instance.CanQuery}`
	elseif instance:IsA("Light") then
		return `{instance.Enabled} {instance.Color} {instance.Brightness}`
	elseif instance:IsA("TextLabel") then
		return `{instance.Text} {instance.TextColor3}`
	end
	return ""
end

local function record(model)
	local parts = {}
	for _, d in model:GetDescendants() do
		local shown = d:IsA("BasePart") and d.Transparency < 1
		parts[d] = { text = describe(d), position = if d:IsA("BasePart") then d.Position else nil, size = if d:IsA("BasePart") then d.Size else nil, shown = shown }
	end
	return { parts = parts, state = `{model:GetAttribute("Behaviour")} {model:GetScale()} {model:GetPivot()}` }
end

-- Parts whose look differs, with where they can be seen (their new place if shown, else the old).
local function difference(before, after)
	local spots = {}
	local function add(info, instance)
		local part = if instance:IsA("BasePart") then instance else instance:FindFirstAncestorWhichIsA("BasePart")
		if info.position then
			table.insert(spots, { part = part, position = info.position, size = info.size })
		elseif part then
			table.insert(spots, { part = part, position = part.Position, size = part.Size })
		end
	end
	for instance, new in after.parts do
		local old = before.parts[instance]
		if not old or old.text ~= new.text then
			add(if new.shown or not old then new else old, instance)
		end
	end
	return spots
end

local function canSee(from, spot, seeThrough)
	local ray = RaycastParams.new()
	ray.FilterDescendantsInstances = seeThrough
	local hit = workspace:Raycast(from, spot.position - from, ray)
	if hit and hit.Instance ~= spot.part and hit.Instance:FindFirstAncestor("Structure") then
		return false -- walls always block, however thin and close to the exhibit
	end
	return not hit or hit.Instance == spot.part or (hit.Position - spot.position).Magnitude <= spot.size.Magnitude / 2 + 0.1
end

local function measure(spots, seeThrough)
	local best = { visible = false, distance = math.huge, degrees = 0 }
	for _, node in CollectionService:GetTagged("PathNode") do
		local low, high, nearest = nil, nil, math.huge
		for _, spot in spots do
			local distance = (spot.position - node.Position).Magnitude
			if distance <= FairnessCheck.maxDistance and canSee(node.Position, spot, seeThrough) then
				local half = Vector3.one * (math.max(spot.size.X, spot.size.Y, spot.size.Z) / 2)
				low = if low then low:Min(spot.position - half) else spot.position - half
				high = if high then high:Max(spot.position + half) else spot.position + half
				nearest = math.min(nearest, distance)
			end
		end
		if low then
			local degrees = math.deg(2 * math.atan((high - low).Magnitude / 2 / nearest))
			if degrees > best.degrees then
				best = { visible = true, distance = nearest, degrees = degrees, from = node.Position, low = low, high = high }
			end
		end
	end
	return best
end

function FairnessCheck.run()
	local AnomalyDefs = require(ReplicatedStorage.AnomalyDefs)
	local Transforms = require(ReplicatedStorage.Transforms)
	local exhibits = {}
	for _, model in CollectionService:GetTagged("Exhibit") do
		if model:IsDescendantOf(workspace) then
			exhibits[model:GetAttribute("ExhibitId")] = model
		end
	end
	local seeThrough = {}
	for _, player in Players:GetPlayers() do
		table.insert(seeThrough, player.Character)
	end
	for _, part in workspace.Map:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency >= SEE_THROUGH then
			table.insert(seeThrough, part)
		end
	end
	local env = {
		find = function(id)
			return exhibits[id]
		end,
		props = ServerStorage.AnomalyProps,
	}
	local report = {}
	for _, def in AnomalyDefs.all() do
		local model = exhibits[def.exhibit]
		local entry = { id = def.id, visible = false, distance = 0, degrees = 0, changed = {}, reverted = false }
		table.insert(report, entry)
		if not model then
			continue
		end
		local before = {}
		for id, exhibit in exhibits do
			before[id] = record(exhibit)
		end
		local transform = Transforms.get(def.transform.type)
		transform.apply(model, def.transform.params, env)
		local spots = {}
		for id, exhibit in exhibits do
			local after = record(exhibit)
			local found = difference(before[id], after)
			if #found > 0 or after.state ~= before[id].state then
				entry.changed[id] = true
				table.move(found, 1, #found, #spots + 1, spots)
			end
		end
		if #spots == 0 then -- animated on clients: judge the whole exhibit
			for instance, info in record(model).parts do
				if info.shown then
					table.insert(spots, { part = instance, position = info.position, size = info.size })
				end
			end
		end
		local best = measure(spots, seeThrough)
		entry.visible, entry.distance, entry.degrees = best.visible, best.distance, best.degrees
		entry.from, entry.low, entry.high = best.from, best.low, best.high
		transform.revert(model)
		entry.reverted = true
		for id, exhibit in exhibits do
			local after = record(exhibit)
			if #difference(before[id], after) > 0 or after.state ~= before[id].state then
				entry.reverted = false
			end
			for instance in before[id].parts do
				if not after.parts[instance] then
					entry.reverted = false
				end
			end
		end
	end
	return report
end

-- For the contrast check (art/check_contrast.py): where to stand, where to look, and the part of
-- the screen that changes, as { left, top, right, bottom } from 0 to 1.
function FairnessCheck.view(entry, aspect)
	local at = (entry.low + entry.high) / 2
	local camera = CFrame.lookAt(entry.from, at)
	local tall = math.tan(math.rad(70) / 2)
	local rect = { 1, 1, 0, 0 }
	for i = 0, 7 do
		local corner = Vector3.new(
			if i % 2 == 0 then entry.low.X else entry.high.X,
			if i // 2 % 2 == 0 then entry.low.Y else entry.high.Y,
			if i // 4 == 0 then entry.low.Z else entry.high.Z
		)
		local p = camera:PointToObjectSpace(corner)
		local depth = math.max(-p.Z, 0.5)
		local x, y = 0.5 + p.X / depth / tall / aspect / 2, 0.5 - p.Y / depth / tall / 2
		rect = { math.min(rect[1], x), math.min(rect[2], y), math.max(rect[3], x), math.max(rect[4], y) }
	end
	for i = 1, 4 do
		rect[i] = math.clamp(rect[i], 0, 1)
	end
	return entry.from, at, rect
end

return FairnessCheck
