-- Contract: at most `rate` requests per second per player after the initial burst.
return function(t)
	local RemoteGuard = require(game.ServerScriptService.RemoteGuard)
	local expect = t.expect

	t.test("allows the burst, then blocks", function()
		local bucket = RemoteGuard.newBucket(4, 4)
		for _ = 1, 4 do
			expect.truthy(bucket.allow("a", 0))
		end
		expect.falsy(bucket.allow("a", 0))
	end)

	t.test("refills at the sustained rate and never above the burst", function()
		local bucket = RemoteGuard.newBucket(4, 4)
		for _ = 1, 4 do
			bucket.allow("a", 0)
		end
		expect.truthy(bucket.allow("a", 0.25))
		expect.falsy(bucket.allow("a", 0.25))
		local allowed = 0
		for _ = 1, 10 do
			if bucket.allow("a", 1000) then
				allowed += 1
			end
		end
		expect.equal(allowed, 4)
	end)

	t.test("players do not share a limit", function()
		local bucket = RemoteGuard.newBucket(1, 1)
		expect.truthy(bucket.allow("a", 0))
		expect.truthy(bucket.allow("b", 0))
		expect.falsy(bucket.allow("a", 0))
	end)

	t.test("listening to a server-to-client remote throws", function()
		expect.throws(function()
			RemoteGuard.listen("StateUpdate", function() end)
		end)
	end)
end
