-- Contract: a trap never fires without a warning, and paid scares respect every limit.
return function(t)
	local Config = require(game.ReplicatedStorage.Config)
	local CuratorMenu = require(game.ReplicatedStorage.CuratorMenu)
	local ScareService = require(game.ServerScriptService.Services.ScareService)
	local expect = t.expect

	t.test("a trap fires only near, once, and after a twitch the finder could see", function()
		local fires = ScareService.trapFires
		expect.falsy(fires(nil, 100, 1, false)) -- never twitched near them
		expect.falsy(fires(100, 100.1, 1, false)) -- no time to react yet
		expect.truthy(fires(100, 101, 5, false))
		expect.falsy(fires(100, 101, 10, false)) -- close enough to tag, too far to trigger
		expect.falsy(fires(100, 101, 5, true))
		expect.truthy(Config.Scares.trapRadius < Config.Tags.maxDistance)
	end)

	t.test("paid scares: two per shift, three minutes apart, one at a time, no new players", function()
		local why = ScareService.blockedReason
		expect.equal(why({ hits = 0 }, false, 1000), nil)
		expect.truthy(why({ hits = 0 }, true, 1000))
		expect.truthy(why({ hits = 1, lastHit = 900 }, false, 1000))
		expect.equal(why({ hits = 1, lastHit = 820 }, false, 1000), nil)
		expect.truthy(why({ hits = 2, lastHit = 0 }, false, 1000))
		expect.truthy(why({ hits = 0, buyer = "someone" }, false, 1000))
	end)

	t.test("the trap is a Scare Kit change like any other", function()
		local trap = CuratorMenu.get("Trap")
		expect.equal(trap.pass, "ScareKit")
		expect.equal(CuratorMenu.transformFor(trap, Instance.new("Model")).params.behaviour, "Trap")
	end)
end
