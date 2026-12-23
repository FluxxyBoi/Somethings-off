-- Contract: every enabled anomaly fits the real map, changes something visible from the path
-- within 25 studs, meets the GDD minimum change, and undoes itself exactly.
return function(t)
	local CollectionService = game:GetService("CollectionService")
	local AnomalyDefs = require(game.ReplicatedStorage.AnomalyDefs)
	local FairnessCheck = require(game.ServerStorage.DevTools.FairnessCheck)
	local expect = t.expect

	local exhibits = {}
	for _, model in CollectionService:GetTagged("Exhibit") do
		exhibits[model:GetAttribute("ExhibitId")] = model
	end

	t.test("every exhibit has a unique id and the GDD attributes", function()
		local count = 0
		for _ in exhibits do
			count += 1
		end
		expect.equal(count, #CollectionService:GetTagged("Exhibit"))
		for _, model in exhibits do
			expect.truthy(model:GetAttribute("Room"))
			expect.truthy(table.find({ "S", "M", "L" }, model:GetAttribute("SizeClass")))
			expect.equal(type(model:GetAttribute("AllowedTransforms")), "string")
			expect.equal(model.ModelStreamingMode, Enum.ModelStreamingMode.Persistent)
		end
	end)

	t.test("there are 40 anomalies, with the GDD's spread of rooms and difficulties", function()
		local seen, rooms, difficulties = {}, {}, {}
		for _, def in AnomalyDefs.all() do
			expect.falsy(seen[def.id])
			seen[def.id] = true
			rooms[def.room] = (rooms[def.room] or 0) + 1
			difficulties[def.difficulty] = (difficulties[def.difficulty] or 0) + 1
		end
		expect.deepEqual(rooms, { PortraitHall = 10, SculptureCourt = 10, NaturalHistory = 10, GiftShop = 10 })
		expect.deepEqual(difficulties, { 5, 10, 13, 9, 3 })
	end)

	local report = {}
	for _, entry in FairnessCheck.run() do
		report[entry.id] = entry
	end

	for _, def in AnomalyDefs.all() do
		t.test(def.id .. " changes only its exhibit and reverts exactly", function()
			expect.truthy(exhibits[def.exhibit])
			expect.equal(exhibits[def.exhibit]:GetAttribute("Room"), def.room)
			local allowed = { [def.exhibit] = true }
			if def.transform.type == "Swap" then
				allowed[def.transform.params.with] = true
			end
			expect.deepEqual(report[def.id].changed, allowed)
			expect.truthy(report[def.id].reverted)
		end)

		t.test(def.id .. " meets the minimum change", function()
			local params = def.transform.params
			if def.transform.type == "Scale" then
				expect.truthy(params.factor >= 1.25 or params.factor <= 0.75)
			elseif def.transform.type == "Rotate" then
				expect.truthy(math.abs(params.degrees) >= 45)
			elseif def.transform.type == "Move" then
				expect.truthy(params.offset.Magnitude >= 3)
			end
			expect.truthy(def.logName ~= "" and def.reveal ~= "")
		end)

		t.test(def.id .. " can be seen from the path", function()
			local entry = report[def.id]
			if not entry.visible or entry.degrees < FairnessCheck.minDegrees then
				error(string.format("visible %s, %.1f studs, %.1f degrees", tostring(entry.visible), entry.distance, entry.degrees))
			end
		end)
	end
end
