--!strict
-- Shows another painting's picture in this painting's frame. params: from (ExhibitId).

local Snapshot = require(script.Parent:WaitForChild("Snapshot"))

local Repaint = { revert = Snapshot.restore }

function Repaint.apply(model: Model, params: { [string]: any }, env: any)
	local source: Model = assert(env.find(params.from), `Repaint: no exhibit "{params.from}"`)
	Snapshot.capture(model)
	local copies = {}
	for _, part in source:GetChildren() do
		if part:IsA("BasePart") and part.Name ~= "Frame" and part.Name ~= "Backing" then
			local copy = part:Clone()
			copy.CFrame = model:GetPivot() * source:GetPivot():ToObjectSpace(part.CFrame)
			table.insert(copies, copy)
		end
	end
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") and part.Name ~= "Frame" and part.Name ~= "Backing" then
			part.Transparency = 1
			part.CanCollide, part.CanQuery = false, false
		end
	end
	for _, copy in copies do
		copy.Parent = model
	end
end

return Repaint
