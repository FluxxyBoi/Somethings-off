--!strict
-- Chooses which parts of an exhibit a transform touches. params: only / except, each a name or a
-- list of names. With neither, every part is touched.

local Pick = {}

function Pick.has(names: any, name: string): boolean
	return names == name or (type(names) == "table" and table.find(names, name) ~= nil)
end

function Pick.matches(item: Instance, params: { [string]: any }): boolean
	if params.only and not Pick.has(params.only, item.Name) then
		return false
	end
	return not (params.except and Pick.has(params.except, item.Name))
end

return Pick
