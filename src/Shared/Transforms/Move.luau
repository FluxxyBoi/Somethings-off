--!strict
-- Moves an exhibit or some of its parts. params: offset (Vector3 in the pivot frame); only (see Pick).

local Pick = require(script.Parent:WaitForChild("Pick"))
local Snapshot = require(script.Parent:WaitForChild("Snapshot"))

local Move = { revert = Snapshot.restore }

function Move.apply(model: Model, params: { [string]: any }, _env: any)
	Snapshot.capture(model)
	local pivot = model:GetPivot()
	local shift = pivot:VectorToWorldSpace(params.offset)
	if not params.only then
		model:PivotTo(pivot + shift)
		return
	end
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and Pick.matches(part, params) then
			part.CFrame += shift
		end
	end
end

return Move
