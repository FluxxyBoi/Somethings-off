--!nonstrict
-- Boots services (server) and controllers (client) the same way: require all in order, run every
-- Init in order, then every Start. Init must not yield; Start may, since each has its own thread.
-- Init receives the table of all modules, so services never require each other in a cycle.

local Loader = {}

function Loader.boot(folder: Instance, order: { string }): { [string]: any }
	local modules = {}
	for _, name in order do
		modules[name] = require(folder:WaitForChild(name))
	end
	for _, name in order do
		if modules[name].Init then
			modules[name].Init(modules)
		end
	end
	for _, name in order do
		if modules[name].Start then
			task.spawn(modules[name].Start)
		end
	end
	return modules
end

return Loader
