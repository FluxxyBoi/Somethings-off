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
			local prices = (if item.robux then 1 else 0) + (if item.tickets then 1 else 0) + (if item.pass then 1 else 0)
			expect.truthy(prices <= 1)
			expect.truthy(item.pass == nil or Catalog.Passes[item.pass] ~= nil)
		end
	end)

	t.test("the shop has 30 items and 5 scare skins, priced inside the GDD's ranges", function()
		local robux = {
			uniform = { 149, 349 }, hat = { 79, 149 }, tag = { 49, 129 }, stamp = { 79, 149 }, reveal = { 99, 249 },
			emote = { 49, 99 }, title = { 49, 99 }, scare = { 79, 199 }, flashlight = { 79, 199 },
		}
		local tickets = {
			uniform = { 400, 600 }, hat = { 200, 350 }, tag = { 150, 300 }, stamp = { 250, 250 }, emote = { 200, 200 },
			title = { 150, 150 }, flashlight = { 250, 250 },
		}
		local items, skins = 0, 0
		for id, item in Catalog.Cosmetics do
			local range = if item.robux then robux[item.slot] elseif item.tickets then tickets[item.slot] else nil
			local price = item.robux or item.tickets
			if price then
				if not range or price < range[1] or price > range[2] then
					error(id .. " is outside the price range")
				end
				if item.slot == "scare" then
					skins += 1
				else
					items += 1
				end
			end
		end
		expect.equal(items, 30)
		expect.equal(skins, 5)
	end)

	t.test("bundles hold 3 or 4 shop items and cost less than buying them apart", function()
		for _, bundle in Catalog.Bundles do
			expect.truthy(#bundle.items >= 3 and #bundle.items <= 4)
			expect.truthy(bundle.price >= 299 and bundle.price <= 499)
			local apart = 0
			for _, id in bundle.items do
				apart += Catalog.Cosmetics[id].robux
			end
			expect.truthy(bundle.price < apart)
		end
	end)

	t.test("real ids are never reused", function()
		local seen = {}
		for _, group in { Catalog.Passes, Catalog.Products, Catalog.Bundles } do
			for _, item in group do
				if item.id ~= 0 then
					expect.falsy(seen[item.id])
					seen[item.id] = true
				end
			end
		end
	end)
end
