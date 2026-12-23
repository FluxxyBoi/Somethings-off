--!strict
-- Marks a light as misbehaving; AnomalyFXController animates it on each client. params: behaviour.

local Snapshot = require(script.Parent:WaitForChild("Snapshot"))

local Light = { revert = Snapshot.restore }

function Light.apply(model: Model, params: { [string]: any }, _env: any)
	Snapshot.capture(model)
	model:SetAttribute("Behaviour", params.behaviour)
end

return Light
