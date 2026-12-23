-- Contract: Loader accepts an empty order, and every GDD service exists and is bootable.
return function(t)
	local Loader = require(game.ReplicatedStorage.Loader)
	local expect = t.expect

	t.test("an empty order boots nothing", function()
		expect.deepEqual(Loader.boot(Instance.new("Folder"), {}), {})
	end)

	t.test("every GDD service exists and loads", function()
		for _, name in {
			"AnomalyService", "CuratorService", "DailyService", "LiveConfig", "MatchController", "MonetizationService",
			"NightPassService", "ProfileService", "ProgressService", "ScareService", "ScoreService", "ShiftDirector", "ShopService",
			"SocialWrapper", "TagService", "Telemetry", "VoteService",
		} do
			expect.equal(type(require(game.ServerScriptService.Services[name])), "table")
		end
	end)
end
