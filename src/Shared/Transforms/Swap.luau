--!strict
-- Two exhibits trade places. params: with (ExhibitId of the other one).

local Snapshot = require(script.Parent:WaitForChild("Snapshot"))

local Swap = { revert = Snapshot.restore }

function Swap.apply(model: Model, params: { [string]: any }, env: any)
	local other = assert(env.find(params.with), `Swap: no exhibit "{params.with}"`)
	Snapshot.capture(other)
	Snapshot.capture(model, { other })
	local pivot, otherPivot = model:GetPivot(), other:GetPivot()
	model:PivotTo(otherPivot)
	other:PivotTo(pivot)
end

return Swap
