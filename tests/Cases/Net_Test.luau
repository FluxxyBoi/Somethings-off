-- Contract: GDD Remotes table. Malformed or hostile payloads never reach a handler.
return function(t)
	local Net = require(game.ReplicatedStorage.Net)
	local expect = t.expect
	local C = Net.ClientToServer

	t.test("defines exactly the GDD client remotes, and no vote remote", function()
		local names = {}
		for name in C do
			table.insert(names, name)
		end
		table.sort(names)
		expect.deepEqual(names, {
			"BuyRequest", "ClaimPassTier", "CuratorApply", "EmoteRequest", "Equip", "ModeVote",
			"PingRequest", "ScareRequest", "SetSetting", "ShopBuyWithTickets", "TagRequest", "UntagRequest",
		})
	end)

	t.test("tag requests are limited to 4 per second", function()
		expect.equal(C.TagRequest.rate, 4)
		expect.equal(C.TagRequest.burst, 4)
	end)

	t.test("ids accept real ids and reject everything else", function()
		expect.truthy(C.TagRequest.check("PH_Portrait_04"))
		for _, bad in { "", "a b", "../x", string.rep("a", 65), 5, true, {} } do
			expect.falsy(C.TagRequest.check(bad))
		end
		expect.falsy(C.TagRequest.check(nil))
	end)

	t.test("positions reject NaN, infinity, far values and non-vectors", function()
		expect.truthy(C.PingRequest.check(Vector3.new(1, 2, 3)))
		expect.falsy(C.PingRequest.check(Vector3.new(0 / 0, 0, 0)))
		expect.falsy(C.PingRequest.check(Vector3.new(0, math.huge, 0)))
		expect.falsy(C.PingRequest.check(Vector3.new(0, 0, 1e6)))
		expect.falsy(C.PingRequest.check("1,2,3"))
	end)

	t.test("curator targets are one or two different exhibits", function()
		local check = C.CuratorApply.check
		expect.truthy(check("Rotate", { "A" }))
		expect.truthy(check("Swap", { "A", "B" }))
		expect.falsy(check("Swap", { "A", "A" }))
		expect.falsy(check("Swap", {}))
		expect.falsy(check("Swap", { "A", "B", "C" }))
		expect.falsy(check("Swap", { x = "A" }))
		expect.falsy(check("Swap", { [2] = "A" }))
		expect.falsy(check("Swap", "A"))
		expect.falsy(check(nil, { "A" }))
		expect.truthy(check("Done", {}))
		expect.falsy(check("Done", { "A" }))
		expect.falsy(check("Done", nil))
	end)

	t.test("pass tiers are whole numbers from 1 to 50", function()
		local check = C.ClaimPassTier.check
		expect.truthy(check(1))
		expect.truthy(check(50))
		for _, bad in { 0, 51, 1.5, -1, 0 / 0, "1" } do
			expect.falsy(check(bad))
		end
	end)

	t.test("every remote exists in the running server", function()
		for name in C do
			expect.truthy(Net.get(name):IsA("RemoteEvent"))
		end
		for _, name in Net.ServerToClient do
			expect.truthy(Net.get(name):IsA("RemoteEvent"))
		end
	end)

	t.test("asking for an unknown remote throws", function()
		expect.throws(function()
			Net.get("CastVote")
		end)
	end)
end
