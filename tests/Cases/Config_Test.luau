-- Contract: GDD numbers, plus LiveConfig falling back safely on bad published values.
return function(t)
	local Config = require(game.ReplicatedStorage.Config)
	local LiveConfig = require(game.ServerScriptService.Services.LiveConfig)
	local expect = t.expect

	t.test("defaults match the GDD", function()
		expect.equal(Config.Live.normalLoopChance, 0.35)
		expect.equal(Config.Live.voteTimerSeconds, 20)
		expect.equal(Config.Live.walkHintDelay, 15)
		expect.equal(Config.Live.rewardedVideoDailyCap, 3)
		expect.equal(Config.Shift.hoursToWin, 6)
		expect.equal(Config.Shift.maxStrikes, 3)
		expect.equal(Config.Tags.maxPerLoop, 2)
		expect.equal(Config.Tags.maxDistance, 14)
		expect.equal(Config.Curator.curateSeconds, 40)
	end)

	t.test("there is a valid difficulty band for every hour", function()
		expect.equal(#Config.Shift.difficultyBands, Config.Shift.hoursToWin)
		for _, band in Config.Shift.difficultyBands do
			expect.truthy(band.min >= 1 and band.min <= band.max and band.max <= 5)
		end
	end)

	t.test("a valid published value wins", function()
		expect.equal(LiveConfig.resolve("normalLoopChance", 0.5), 0.5)
		expect.equal(LiveConfig.resolve("voteTimerSeconds", 5), 5)
	end)

	t.test("missing, mistyped, NaN and out-of-range values use the default", function()
		expect.equal(LiveConfig.resolve("normalLoopChance", nil), 0.35)
		expect.equal(LiveConfig.resolve("normalLoopChance", "0.5"), 0.35)
		expect.equal(LiveConfig.resolve("normalLoopChance", 0 / 0), 0.35)
		expect.equal(LiveConfig.resolve("normalLoopChance", 1.5), 0.35)
		expect.equal(LiveConfig.resolve("voteTimerSeconds", 0), 20)
	end)

	t.test("an unknown key is a programming error", function()
		expect.throws(function()
			LiveConfig.resolve("notAKey", 1)
		end)
	end)
end
