--!strict
-- Turns an exhibit, or some of its parts. params: axis ("X", "Y", "Z" in the pivot frame), degrees;
-- only (see Pick) with hinge (Vector3 in the pivot frame) to turn a head or an arm.

local Pick = require(script.Parent:WaitForChild("Pick"))
local Snapshot = require(script.Parent:WaitForChild("Snapshot"))

local Rotate = { revert = Snapshot.restore }

function Rotate.apply(model: Model, params: { [string]: any }, _env: any)
	Snapshot.capture(model)
	local pivot = model:GetPivot()
	local centre = if params.hinge then pivot * params.hinge else model:GetBoundingBox().Position
	local axis = Vector3.new(
		if params.axis == "X" then 1 else 0,
		if params.axis == "Y" then 1 else 0,
		if params.axis == "Z" then 1 else 0
	)
	local turn = CFrame.new(centre)
		* CFrame.fromAxisAngle(pivot:VectorToWorldSpace(axis), math.rad(params.degrees))
		* CFrame.new(-centre)
	if not params.only then
		model:PivotTo(turn * pivot)
		return
	end
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and Pick.matches(part, params) then
			part.CFrame = turn * part.CFrame
		end
	end
end

return Rotate
