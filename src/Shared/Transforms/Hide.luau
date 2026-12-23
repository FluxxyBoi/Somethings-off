--!strict
-- Makes parts vanish. params: only / except (see Pick).

local Pick = require(script.Parent:WaitForChild("Pick"))
local Snapshot = require(script.Parent:WaitForChild("Snapshot"))

local Hide = { revert = Snapshot.restore }

function Hide.apply(model: Model, params: { [string]: any }, _env: any)
	Snapshot.capture(model)
	for _, item in model:GetDescendants() do
		if not Pick.matches(item, params) then
			continue
		end
		if item:IsA("BasePart") then
			item.Transparency = 1
			item.CanCollide = false
			item.CanQuery = false
		elseif item:IsA("Decal") then
			item.Transparency = 1
		elseif item:IsA("Light") or item:IsA("SurfaceGui") then
			(item :: any).Enabled = false
		end
	end
end

return Hide
