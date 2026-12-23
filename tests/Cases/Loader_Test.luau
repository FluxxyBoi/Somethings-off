-- Contract: Loader accepts an empty order, and every GDD service exists and is bootable.
return function(t)
	local Loader = require(game.ReplicatedStorage.Loader)
	local expect = t.expect

	t.test("an empty order boots nothing", function()
		expect.deepEqual(Loader.boot(Instance.new("Folder"), {}), {})
	end)

	t.test("the server's services all have Init or Start", function()
		local count = 0
		for _, module in game.ServerScriptService.Services:GetChildren() do
			local service = require(module)
			expect.truthy(service.Init or service.Start)
			count += 1
		end
		expect.equal(count, 15)
	end)
end
