--!strict
-- Resizes an exhibit about its pivot. params: factor.

local Snapshot = require(script.Parent:WaitForChild("Snapshot"))

local Scale = { revert = Snapshot.restore }

function Scale.apply(model: Model, params: { [string]: any }, _env: any)
	Snapshot.capture(model)
	model:ScaleTo(model:GetScale() * params.factor)
end

return Scale
