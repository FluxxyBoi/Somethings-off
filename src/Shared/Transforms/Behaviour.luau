--!strict
-- Marks an exhibit as animated; AnomalyFXController animates it on each client. params: behaviour.

local Snapshot = require(script.Parent:WaitForChild("Snapshot"))

local Behaviour = { revert = Snapshot.restore }

function Behaviour.apply(model: Model, params: { [string]: any }, _env: any)
	Snapshot.capture(model)
	model:SetAttribute("Behaviour", params.behaviour)
end

return Behaviour
