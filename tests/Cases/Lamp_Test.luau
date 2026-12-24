-- Contract: the lamps' own flicker is rare, short, safe for photosensitive players, and can never be
-- mistaken for the anomaly that is a flickering light.
return function(t)
	local Lamps = require(game.StarterPlayer.StarterPlayerScripts.Controllers.LampController)
	local expect = t.expect

	t.test("lamps never flicker where a flickering light is an anomaly", function()
		expect.falsy(table.find(Lamps.ROOMS, "GiftShop"))
		expect.falsy(table.find(Lamps.ROOMS, "StaffRoom")) -- the safe room stays safe
		for _, room in Lamps.ROOMS do
			local shades = 0
			for _, light in workspace.Map[room].Lights:GetChildren() do
				if light.Name == "Shade" then
					shades += 1
				end
			end
			expect.truthy(shades > 0)
		end
	end)

	t.test("under three flashes a second, and never dark for long", function()
		for _, pattern in { Lamps.FLICKER, Lamps.SAG } do
			local at, lastDip, level, dark = 0, -1, 1, 0
			for _, step in pattern do
				if step[2] < level and step[2] < 0.5 and level > 0.5 then
					expect.truthy(at - lastDip > 1 / 3)
					lastDip = at
				end
				dark += if step[2] < 0.5 then step[1] else 0
				at += step[1]
				level = step[2]
			end
			expect.truthy(dark <= 1.1 and at < 3)
			expect.equal(Lamps.level(pattern, at + 0.01), nil)
		end
	end)

	t.test("events are the same for everyone, sometimes happen, and end inside their slot", function()
		local events, sags, slots = 0, 0, 3000
		for slot = 110000000, 110000000 + slots - 1 do
			local event = Lamps.plan(1, slot)
			if event then
				expect.deepEqual(event, Lamps.plan(1, slot))
				expect.truthy(event.at >= 1 and event.at <= Lamps.SLOT - 4)
				events += 1
				sags += if event.sag then 1 else 0
			end
		end
		expect.near(events / slots, 0.67, 0.04)
		expect.near(sags / slots, 0.12, 0.03)
	end)
end
