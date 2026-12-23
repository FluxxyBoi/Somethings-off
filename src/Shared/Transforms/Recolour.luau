--!strict
-- Recolours parts. params: color; only (optional: just parts with this name).

local Snapshot = require(script.Parent:WaitForChild("Snapshot"))

local Recolour = { revert = Snapshot.restore }

function Recolour.apply(model: Model, params: { [string]: any }, _env: any)
	Snapshot.capture(model)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and (not params.only or part.Name == params.only) then
			part.Color = params.color
		end
	end
end

return Recolour
