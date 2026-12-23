--!strict
-- Looks up transform modules by name. Each has apply(model, params, env) and revert(model).

export type Env = {
	find: (exhibitId: string) -> Model?, -- another exhibit, for Swap
	props: Instance?, -- templates for Extra
}

export type Transform = {
	apply: (model: Model, params: { [string]: any }, env: Env) -> (),
	revert: (model: Model) -> (),
}

local Transforms = {}

function Transforms.get(name: string): Transform
	local module = script:FindFirstChild(name)
	assert(module and name ~= "Snapshot", `Unknown transform "{name}"`)
	return (require :: any)(module)
end

return Transforms
