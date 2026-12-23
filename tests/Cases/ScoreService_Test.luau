-- Contract: the GDD's scoring tables for Night Shift and Swap Shift.
return function(t)
	local Score = require(game.ServerScriptService.Services.ScoreService)
	local expect = t.expect
	local function vote(player, door)
		return { player = player, door = door }
	end
	local function tag(player, id)
		return { player = player, exhibitId = id }
	end

	t.test("correct vote 1, exact tag 2, first tag 1", function()
		local s = Score.nightLoop({ "A", "B" }, { vote("A", "Red"), vote("B", "Red") }, { tag("B", "X"), tag("A", "X") }, { { "X" } })
		expect.equal(s.A.points, 3)
		expect.equal(s.B.points, 4)
		expect.truthy(s.B.first and not s.A.first)
	end)

	t.test("a wrong vote or tag scores zero, never less", function()
		local s = Score.nightLoop({ "A" }, { vote("A", "Green") }, { tag("A", "Y") }, { { "X" } })
		expect.equal(s.A.points, 0)
		expect.equal(s.A.correct, false)
	end)

	t.test("tags score nothing in a normal loop", function()
		expect.equal(Score.nightLoop({ "A" }, { vote("A", "Green") }, { tag("A", "X") }, {}).A.points, 1)
	end)

	t.test("lone wolf needs to be right and in the minority", function()
		local s = Score.nightLoop({ "A", "B", "C" }, { vote("A", "Red"), vote("B", "Green"), vote("C", "Green") }, {}, { { "X" } })
		expect.equal(s.A.points, 4)
		expect.truthy(s.A.loneWolf)
		s = Score.nightLoop({ "A", "B" }, { vote("A", "Red"), vote("B", "Green") }, {}, { { "X" } })
		expect.falsy(s.A.loneWolf) -- a tie is not a minority
	end)

	t.test("either half of a swap counts, once", function()
		local s = Score.nightLoop({ "A" }, {}, { tag("A", "X"), tag("A", "Z") }, { { "X", "Z" } })
		expect.equal(s.A.points, 3)
		expect.equal(s.A.correct, nil)
	end)

	t.test("swap: finders get 2 per door and 2 per change", function()
		local s, curator = Score.swapTurn({ "A", "B" }, { vote("A", "Red"), vote("B", "Green") }, { tag("A", "X"), tag("A", "Y") }, { { "X" }, { "Y" } })
		expect.equal(s.A.points, 6)
		expect.equal(s.B.points, 0)
		expect.equal(curator, 2)
	end)

	t.test("swap: the Curator earns at most 4 for missed changes", function()
		local _, curator = Score.swapTurn({ "A", "B", "C", "D", "E" }, {}, {}, { { "X" }, { "Y" } })
		expect.equal(curator, 4)
	end)

	t.test("swap: too obvious scores 0", function()
		local _, curator = Score.swapTurn({ "A" }, { vote("A", "Red") }, { tag("A", "X") }, { { "X" } })
		expect.equal(curator, 0)
	end)

	t.test("swap: a bluff pays only if it fools the majority", function()
		local _, all = Score.swapTurn({ "A", "B", "C" }, { vote("A", "Red"), vote("B", "Red"), vote("C", "Green") }, {}, {})
		expect.equal(all, 3)
		local _, half = Score.swapTurn({ "A", "B" }, { vote("A", "Red"), vote("B", "Green") }, {}, {})
		expect.equal(half, 0)
		local _, none = Score.swapTurn({ "A" }, {}, {}, {})
		expect.equal(none, 0)
	end)

	t.test("awards go to every player tied for best, and never for zero", function()
		local a, b, c = Score.newRow(), Score.newRow(), Score.newRow()
		a.exact, b.exact = 2, 2
		local awards = Score.awards({ A = a, B = b, C = c })
		expect.deepEqual(awards, { A = { "Eagle Eye" }, B = { "Eagle Eye" }, C = {} })
	end)
end
