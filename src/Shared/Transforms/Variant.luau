--!strict
-- Shows a spare version of some parts that the map keeps hidden, such as closed eyelids.
-- params: show, hide (names or lists of names).

local Pick = require(script.Parent:WaitForChild("Pick"))
local Snapshot = require(script.Parent:WaitForChild("Snapshot"))

local Variant = { revert = Snapshot.restore }

function Variant.apply(model: Model, params: { [string]: any }, _env: any)
	Snapshot.capture(model)
	local shown = 0
	for _, item in model:GetDescendants() do
		if Pick.has(params.show, item.Name) then
			shown += 1
			if item:IsA("BasePart") then
				item.Transparency = 0
			elseif item:IsA("Light") then
				item.Enabled = true
			end
		elseif params.hide and Pick.has(params.hide, item.Name) and item:IsA("BasePart") then
			item.Transparency = 1
		end
	end
	assert(shown > 0, `Variant: nothing to show in {model.Name}`)
end

return Variant
