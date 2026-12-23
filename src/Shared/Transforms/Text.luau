--!strict
-- Changes designer-written sign text. params: text.

local Snapshot = require(script.Parent:WaitForChild("Snapshot"))

local Text = { revert = Snapshot.restore }

function Text.apply(model: Model, params: { [string]: any }, _env: any)
	Snapshot.capture(model)
	for _, label in model:GetDescendants() do
		if label:IsA("TextLabel") then
			label.Text = params.text
		end
	end
end

return Text
