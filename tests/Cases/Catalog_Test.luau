-- Contract: GDD prices, and nothing is purchasable until the developer supplies a real ID.
return function(t)
	local Catalog = require(game.ReplicatedStorage.Catalog)
	local expect = t.expect

	t.test("prices match the GDD", function()
		expect.equal(Catalog.Passes.CuratorToolkit.price, 299)
		expect.equal(Catalog.Passes.VIPNightGuard.price, 499)
		expect.equal(Catalog.Passes.DoubleTickets.price, 249)
		expect.equal(Catalog.Passes.EarlyKeyWing2.price, 149)
		expect.equal(Catalog.Passes.EmotePackDrama.price, 99)
		expect.equal(Catalog.Products.NightPassPremium.price, 399)
		expect.equal(Catalog.Products.NightPassPremiumPlus10.price, 799)
		expect.equal(Catalog.Products.NightPassTierSkip.price, 49)
		expect.equal(Catalog.Products.NightPassGift.price, 399)
		expect.equal(Catalog.Products.StarterPack.price, 99)
		expect.equal(Catalog.Passes.ScareKit.price, 249)
		expect.equal(Catalog.Products.ScareAGuard.price, 25)
		expect.equal(Catalog.Products.ScareAGuard5.price, 99)
	end)

	t.test("placeholder ids and off-sale entries cannot be purchased", function()
		local function entry(id, onSale)
			return { id = id, name = "x", price = 1, onSale = onSale }
		end
		expect.falsy(Catalog.isPurchasable(entry(0, true)))
		expect.falsy(Catalog.isPurchasable(entry(5, false)))
		expect.truthy(Catalog.isPurchasable(entry(5, true)))
	end)

	t.test("no cosmetic mixes Robux and Tickets", function()
		for _, item in Catalog.Cosmetics do
			expect.truthy((item.robux == nil) ~= (item.tickets == nil))
		end
	end)

	t.test("real ids are never reused", function()
		local seen = {}
		for _, group in { Catalog.Passes, Catalog.Products } do
			for _, item in group do
				if item.id ~= 0 then
					expect.falsy(seen[item.id])
					seen[item.id] = true
				end
			end
		end
	end)
end
