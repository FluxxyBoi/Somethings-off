--!strict
-- Records a model's exact state before a transform and puts it back afterwards. Every transform
-- reverts through here, so undo never relies on inverse maths and cannot drift.

local Snapshot = {}

local PROPERTIES: { { class: string, names: { string } } } = {
	{ class = "BasePart", names = { "Size", "CFrame", "Color", "Material", "Transparency", "CanCollide", "CanQuery" } },
	{ class = "Decal", names = { "Texture", "Transparency", "Color3" } },
	{ class = "Light", names = { "Enabled", "Brightness", "Color" } },
	{ class = "SurfaceGui", names = { "Enabled" } },
	{ class = "TextLabel", names = { "Text", "TextColor3" } },
}

type Record = {
	scale: number,
	worldPivot: CFrame?,
	behaviour: any,
	instances: { [Instance]: { [string]: any } },
	linked: { Model },
}

local records: { [Model]: Record } = {}

-- `linked` models are restored together with this one (used by Swap).
function Snapshot.capture(model: Model, linked: { Model }?)
	assert(not records[model], `{model.Name} is already transformed`)
	local instances = {}
	for _, instance in model:GetDescendants() do
		local values = {}
		for _, group in PROPERTIES do
			if instance:IsA(group.class) then
				for _, name in group.names do
					values[name] = (instance :: any)[name]
				end
			end
		end
		instances[instance] = values
	end
	records[model] = {
		scale = model:GetScale(),
		worldPivot = if model.PrimaryPart then nil else model.WorldPivot,
		behaviour = model:GetAttribute("Behaviour"),
		instances = instances,
		linked = linked or {},
	}
end

function Snapshot.restore(model: Model)
	local record = records[model]
	if not record then
		return
	end
	records[model] = nil
	for _, instance in model:GetDescendants() do
		if not record.instances[instance] then
			instance:Destroy()
		end
	end
	if model:GetScale() ~= record.scale then
		model:ScaleTo(record.scale)
	end
	for instance, values in record.instances do
		-- Size before CFrame: resizing can nudge a part.
		if values.Size then
			(instance :: any).Size = values.Size
		end
		for name, value in values do
			(instance :: any)[name] = value
		end
	end
	if record.worldPivot then
		model.WorldPivot = record.worldPivot
	end
	model:SetAttribute("Behaviour", record.behaviour)
	for _, other in record.linked do
		Snapshot.restore(other)
	end
end

return Snapshot
