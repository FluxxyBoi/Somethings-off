--!strict
-- Adds an object to an exhibit. params: prop (template name), offset (CFrame from the pivot).

local Snapshot = require(script.Parent:WaitForChild("Snapshot"))

local Extra = { revert = Snapshot.restore }

function Extra.apply(model: Model, params: { [string]: any }, env: any)
	local template = env.props and env.props:FindFirstChild(params.prop)
	assert(template, `Extra: no prop "{params.prop}"`)
	Snapshot.capture(model)
	local extra = template:Clone()
	extra:PivotTo(model:GetPivot() * params.offset)
	extra.Parent = model
end

return Extra
