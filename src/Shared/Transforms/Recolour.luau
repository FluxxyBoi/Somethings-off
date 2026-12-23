--!strict
-- Recolours parts, not see-through ones. params: color, material (optional); only / except (see Pick).

local Pick = require(script.Parent:WaitForChild("Pick"))
local Snapshot = require(script.Parent:WaitForChild("Snapshot"))

local Recolour = { revert = Snapshot.restore }

function Recolour.apply(model: Model, params: { [string]: any }, _env: any)
	Snapshot.capture(model)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 0.4 and Pick.matches(part, params) then
			part.Color = params.color
			if params.material then
				part.Material = params.material
			end
		end
	end
end

return Recolour
