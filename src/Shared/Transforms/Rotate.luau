--!strict
-- Turns an exhibit about its own centre. params: axis ("X", "Y", "Z" in the pivot frame), degrees.

local Snapshot = require(script.Parent:WaitForChild("Snapshot"))

local Rotate = { revert = Snapshot.restore }

function Rotate.apply(model: Model, params: { [string]: any }, _env: any)
	Snapshot.capture(model)
	local pivot = model:GetPivot()
	local centre = model:GetBoundingBox().Position
	local axis = Vector3.new(
		if params.axis == "X" then 1 else 0,
		if params.axis == "Y" then 1 else 0,
		if params.axis == "Z" then 1 else 0
	)
	local turn = CFrame.fromAxisAngle(pivot:VectorToWorldSpace(axis), math.rad(params.degrees))
	model:PivotTo(CFrame.new(centre) * turn * CFrame.new(-centre) * pivot)
end

return Rotate
