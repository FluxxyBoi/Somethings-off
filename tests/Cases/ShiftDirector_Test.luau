-- Contract: GDD Rules and Selection. Uses synthetic defs so live tuning cannot break the tests.
return function(t)
	local Config = require(game.ReplicatedStorage.Config)
	local Seed = require(game.ReplicatedStorage.Seed)
	local AnomalyDefs = require(game.ReplicatedStorage.AnomalyDefs)
	local ShiftDirector = require(game.ServerScriptService.Services.ShiftDirector)
	local expect = t.expect

	local CATEGORIES = { "Extra", "Rotation", "Scale" }
	local function makeDefs()
		local defs = {}
		for difficulty = 1, 5 do
			for _, category in CATEGORIES do
				table.insert(defs, { id = category .. difficulty, category = category, difficulty = difficulty, enabled = true })
			end
		end
		return defs
	end
	local function context(overrides)
		local ctx = {
			defs = makeDefs(), loop = 3, correctLoops = 2, normalStreak = 0, anomalyStreak = 0,
			normalLoopChance = 0.35,
		}
		for key, value in overrides or {} do
			ctx[key] = value
		end
		return ctx
	end

	-- Plays many shifts with random calls and hands each loop to `check`.
	local function simulate(defs, check)
		local stream = Seed.new(2026)
		for _ = 1, 400 do
			local correct, strikes, loop = 0, 0, 1
			local normal, anomaly, category = 0, 0, nil
			while correct < 6 and strikes < 3 do
				local def = ShiftDirector.decide(context({
					defs = defs, loop = loop, correctLoops = correct, normalStreak = normal,
					anomalyStreak = anomaly, previousCategory = category,
				}), stream)
				if def then
					normal, anomaly = 0, anomaly + 1
				else
					normal, anomaly = normal + 1, 0
				end
				check(loop, correct, def, normal, anomaly, category)
				category = if def then def.category else category
				if stream:nextFloat() < 0.75 then
					correct += 1
				else
					strikes += 1
				end
				loop += 1
			end
		end
	end

	t.test("loop 1 is normal and loop 2 is a difficulty 1 anomaly", function()
		simulate(makeDefs(), function(loop, _, def)
			if loop == 1 then
				expect.equal(def, nil)
			elseif loop == 2 then
				expect.equal(def.difficulty, 1)
			end
		end)
	end)

	t.test("never three normal or four anomaly loops in a row", function()
		simulate(makeDefs(), function(_, _, _, normal, anomaly)
			expect.truthy(normal <= 2)
			expect.truthy(anomaly <= 3)
		end)
	end)

	t.test("difficulty stays inside the GDD band for the hour", function()
		local bands = { [0] = { 1, 1 }, { 1, 2 }, { 1, 3 }, { 2, 3 }, { 2, 4 }, { 3, 5 } }
		simulate(makeDefs(), function(loop, correct, def)
			if def and loop > 2 then
				expect.truthy(def.difficulty >= bands[correct][1] and def.difficulty <= bands[correct][2])
			end
		end)
	end)

	t.test("an anomaly never repeats the previous category", function()
		simulate(makeDefs(), function(_, _, def, _, _, previous)
			if def then
				expect.truthy(def.category ~= previous)
			end
		end)
	end)

	t.test("the real Wing 1 rows fill every band without repeating a category", function()
		local defs = AnomalyDefs.all()
		local bands = { [0] = { 1, 1 }, { 1, 2 }, { 1, 3 }, { 2, 3 }, { 2, 4 }, { 3, 5 } }
		simulate(defs, function(loop, correct, def, _, _, previous)
			if def and loop > 2 then
				expect.truthy(def.difficulty >= bands[correct][1] and def.difficulty <= bands[correct][2])
				expect.truthy(def.category ~= previous)
			end
		end)
	end)

	t.test("unforced loops are normal at the configured rate", function()
		local stream, normal = Seed.new(5), 0
		for _ = 1, 4000 do
			if ShiftDirector.isNormalLoop(context(), stream) then
				normal += 1
			end
		end
		expect.near(normal / 4000, 0.35, 0.03)
	end)

	t.test("new players get the tutorial anomaly on loop 2 only", function()
		local stream = Seed.new(1)
		for _ = 1, 30 do
			expect.equal(ShiftDirector.decide(context({ loop = 2, tutorialId = "Scale1" }), stream).id, "Scale1")
		end
		expect.equal(ShiftDirector.isNormalLoop(context({ loop = 1, tutorialId = "Scale1" }), stream), true)
	end)

	t.test("weights: unseen x3, used in the last 30 minutes x0.3", function()
		local def = { id = "A" }
		expect.near(ShiftDirector.weight(context({ seen = {} }), def), 3)
		expect.near(ShiftDirector.weight(context({ seen = { A = true } }), def), 1)
		expect.near(ShiftDirector.weight(context({ seen = { A = true }, secondsSinceUsed = { A = 60 } }), def), 0.3)
		expect.near(ShiftDirector.weight(context({ seen = { A = true }, secondsSinceUsed = { A = 1801 } }), def), 1)
	end)

	t.test("disabled anomalies are never picked", function()
		local defs = makeDefs()
		for _, def in defs do
			def.enabled = def.id == "Scale2"
		end
		for seed = 1, 50 do
			expect.equal(ShiftDirector.pickAnomaly(context({ defs = defs }), Seed.new(seed)).id, "Scale2")
		end
	end)

	t.test("with nothing left to pick, the loop is normal instead of an error", function()
		expect.equal(ShiftDirector.pickAnomaly(context({ defs = {} }), Seed.new(1)), nil)
	end)

	t.test("live overrides apply, and bad ones are ignored", function()
		local defs = { { id = "A", difficulty = 2, enabled = true }, { id = "B", difficulty = 2, enabled = true } }
		local result = AnomalyDefs.withOverrides(defs, { A = { enabled = false, difficulty = 4 }, B = { enabled = "no", difficulty = 9 } })
		expect.equal(result[1].enabled, false)
		expect.equal(result[1].difficulty, 4)
		expect.equal(result[2].enabled, true)
		expect.equal(result[2].difficulty, 2)
		expect.equal(defs[1].enabled, true)
	end)

	local function ids(plan)
		local list = {}
		for i, def in plan do
			list[i] = if def then def.id else "-"
		end
		return table.concat(list, ",")
	end

	t.test("the Daily plan is identical for one day and long enough for any shift", function()
		local day = 1797984000
		local plan = ShiftDirector.planDaily(makeDefs(), Seed.forDay(day))
		expect.equal(#plan, 8)
		expect.equal(ids(plan), ids(ShiftDirector.planDaily(makeDefs(), Seed.forDay(day + 80000))))
	end)

	t.test("Daily plans differ between days", function()
		local seen, distinct = {}, 0
		for day = 0, 29 do
			local key = ids(ShiftDirector.planDaily(makeDefs(), Seed.forDay(1797984000 + day * 86400)))
			if not seen[key] then
				seen[key] = true
				distinct += 1
			end
		end
		expect.truthy(distinct >= 28)
	end)

	t.test("the walk limit is 150 seconds", function()
		expect.equal(Config.Shift.walkLimitSeconds, 150)
	end)
end
