--!strict
-- Puts a second copy of an exhibit beside it. params: offset (CFrame from the pivot).

local Snapshot = require(script.Parent:WaitForChild("Snapshot"))

local Duplicate = { revert = Snapshot.restore }

function Duplicate.apply(model: Model, params: { [string]: any }, _env: any)
	Snapshot.capture(model)
	local copy = Instance.new("Model")
	copy.Name = "Copy"
	for _, child in model:GetChildren() do
		child:Clone().Parent = copy
	end
	copy.WorldPivot = model:GetPivot()
	copy:PivotTo(model:GetPivot() * params.offset)
	copy.Parent = model
end

return Duplicate
