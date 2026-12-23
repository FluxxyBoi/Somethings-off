--!strict
-- All anomaly rows, one child module per wing. Rows are plain data: exhibit + transform + params.

local Types = require(script.Parent:WaitForChild("Types"))

local AnomalyDefs = {}

local ORDER = { "Wing1" }

-- A fixed order, because the Daily Shift seed depends on it.
function AnomalyDefs.all(): { Types.AnomalyDef }
	local list = {}
	for _, name in ORDER do
		for _, def in (require :: any)(script:WaitForChild(name)) do
			table.insert(list, def)
		end
	end
	return list
end

-- Copies of the defs with live `enabled` and `difficulty` overrides; bad override values are ignored.
function AnomalyDefs.withOverrides(defs: { Types.AnomalyDef }, overrides: { [string]: any }): { Types.AnomalyDef }
	local result = {}
	for _, def in defs do
		local copy = table.clone(def)
		local override = overrides[def.id]
		if type(override) == "table" then
			if type(override.enabled) == "boolean" then
				copy.enabled = override.enabled
			end
			local difficulty = override.difficulty
			if type(difficulty) == "number" and difficulty >= 1 and difficulty <= 5 and difficulty % 1 == 0 then
				copy.difficulty = difficulty
			end
		end
		table.insert(result, copy)
	end
	return result
end

return AnomalyDefs
