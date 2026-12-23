-- Contract: what purchases give, what is refused, rotation, and Night Pass claims.
return function(t)
	local RS = game.ReplicatedStorage
	local Catalog = require(RS.Catalog)
	local Rewards = require(RS.Rewards)
	local ShopRotation = require(RS.ShopRotation)
	local Server = game.ServerScriptService
	local Grants = require(Server.Grants)
	local ProfileData = require(Server.ProfileData)
	local Purchases = require(Server.Purchases)
	local NightPassService = require(Server.Services.NightPassService)
	local expect = t.expect

	t.test("everything sold for Robux can be granted, and has one key and one kind", function()
		local seen = {}
		local function check(group, kind)
			for key, entry in group do
				if kind == "cosmetic" and not entry.robux then
					continue
				end
				expect.falsy(seen[key])
				seen[key] = true
				expect.equal((Catalog.lookup(key)), kind)
				if kind ~= "pass" then
					local profile = ProfileData.new()
					Purchases.grant(profile, kind, key, Grants.newLog())
					expect.equal(profile.tickets, if key == "StarterPack" then 300 else 0)
				end
			end
		end
		check(Catalog.Passes, "pass")
		check(Catalog.Products, "product")
		check(Catalog.Bundles, "bundle")
		check(Catalog.Cosmetics, "cosmetic")
	end)

	t.test("nothing sold touches rank, XP, stats or the logbook", function()
		local fresh = ProfileData.new()
		for _, group in { Catalog.Products, Catalog.Bundles } do
			for key in group do
				local profile = ProfileData.new()
				Purchases.grant(profile, (Catalog.lookup(key)), key, Grants.newLog())
				for _, field in { "rank", "xp", "stats", "logbook", "daily" } do
					expect.deepEqual(profile[field], fresh[field])
				end
			end
		end
	end)

	t.test("no way to buy Tickets, except inside the once-only Starter Pack", function()
		for key, entry in Catalog.Products do
			if key ~= "StarterPack" then
				local profile = ProfileData.new()
				Purchases.grant(profile, "product", key, Grants.newLog())
				expect.equal(profile.tickets, 0)
			end
			expect.falsy(string.find(entry.name, "Ticket"))
		end
	end)

	t.test("owned things are refused, and a stray duplicate is made good", function()
		local profile, log = ProfileData.new(), Grants.newLog()
		expect.equal(Purchases.refusal(profile, "cosmetic", "U_Gilded"), nil)
		Purchases.grant(profile, "cosmetic", "U_Gilded", log)
		expect.truthy(Purchases.refusal(profile, "cosmetic", "U_Gilded"))
		expect.truthy(Purchases.refusal(profile, "bundle", "GoldenSet"))
		expect.equal(Purchases.refusal(profile, "bundle", "MidnightSet"), nil)
		Purchases.grant(profile, "cosmetic", "U_Gilded", log)
		expect.equal(profile.tickets, 349)
		Purchases.grant(profile, "product", "StarterPack", log)
		expect.truthy(Purchases.refusal(profile, "product", "StarterPack"))
	end)

	t.test("Night Pass products", function()
		local per = Rewards.Season.xpPerTier
		local profile, log = ProfileData.new(), Grants.newLog()
		profile.pass.xp = 100
		Purchases.grant(profile, "product", "NightPassTierSkip", log)
		expect.equal(profile.pass.xp, 100 + per)
		Purchases.grant(profile, "product", "NightPassPremiumPlus10", log)
		expect.truthy(profile.pass.premium)
		expect.equal(profile.pass.xp, 100 + 11 * per)
		expect.truthy(Purchases.refusal(profile, "product", "NightPassPremium"))
		expect.truthy(Purchases.refusal(profile, "product", "NightPassGift"))
		profile.pass.xp = 60 * per
		expect.truthy(Purchases.refusal(profile, "product", "NightPassTierSkip"))
	end)

	t.test("scare credits add up", function()
		local profile, log = ProfileData.new(), Grants.newLog()
		Purchases.grant(profile, "product", "ScareAGuard", log)
		Purchases.grant(profile, "product", "ScareAGuard5", log)
		expect.equal(profile.scareCredits, 6)
	end)

	t.test("only shop items and the Night Pass can be gifts", function()
		expect.truthy(Purchases.canGift("cosmetic", "U_Gilded"))
		expect.truthy(Purchases.canGift("product", "NightPassGift"))
		expect.falsy(Purchases.canGift("product", "StarterPack"))
		expect.falsy(Purchases.canGift("pass", "VIPNightGuard"))
	end)

	t.test("claims: only reached tiers, premium only with premium, each once", function()
		local profile, log = ProfileData.new(), Grants.newLog()
		expect.equal(NightPassService.claim(profile, 50, log), 0)
		profile.pass.xp = 5 * Rewards.Season.xpPerTier
		expect.equal(NightPassService.claim(profile, 50, log), 3) -- free tiers 1, 3 and 5
		expect.equal(NightPassService.claim(profile, 50, log), 0)
		profile.pass.premium = true -- a late buyer gets every tier already reached
		expect.equal(NightPassService.claim(profile, 50, log), 3) -- premium tiers 1, 2 and 4
		expect.truthy(profile.owned.U_S1Premiere)
		expect.equal(profile.tickets, 30 + 30 + 40)
	end)

	t.test("rotation: four different Robux items a day, all of them within one cycle", function()
		local total = 0
		for _, item in Catalog.Cosmetics do
			total += if item.robux then 1 else 0
		end
		local days = math.ceil(total / 4)
		local seen, count = {}, 0
		for day = days * 100, days * 101 - 1 do
			local today = {}
			local list = ShopRotation.featured(day)
			expect.equal(#list, 4)
			expect.deepEqual(list, ShopRotation.featured(day))
			for _, id in list do
				expect.falsy(today[id])
				today[id] = true
				expect.truthy(Catalog.Cosmetics[id].robux)
				count += if seen[id] then 0 else 1
				seen[id] = true
			end
		end
		expect.equal(count, total)
		local bundles = {}
		for week = 1, 3 do
			bundles[ShopRotation.bundle(week)] = true
		end
		expect.truthy(bundles.MidnightSet and bundles.CarnivalSet and bundles.GoldenSet)
	end)
end
