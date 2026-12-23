-- Contract: every server produces the same Daily Shift sequence for the same UTC day.
-- The pinned numbers come from an independent JavaScript implementation, not from Seed.luau.
return function(t)
	local Seed = require(game.ReplicatedStorage.Seed)
	local expect = t.expect
	local DEC_23_2026 = 1797984000

	t.test("hash matches published FNV-1a vectors", function()
		expect.equal(Seed.hash(""), 2166136261)
		expect.equal(Seed.hash("a"), 3826002220)
		expect.equal(Seed.hash("foobar"), 3214735720)
	end)

	t.test("stream matches the reference generator", function()
		local stream = Seed.new(42)
		for _, expected in { 2581720956, 1925393290, 3661312704, 2876485805, 750819978 } do
			expect.equal(stream:nextU32(), expected)
		end
	end)

	t.test("daily stream matches the reference for a known date", function()
		local stream = Seed.forDay(DEC_23_2026)
		for _, expected in { 2077175708, 46236072, 3495505083 } do
			expect.equal(stream:nextU32(), expected)
		end
	end)

	t.test("the seed is constant within a UTC day and changes at midnight", function()
		local first = Seed.forDay(DEC_23_2026):nextU32()
		expect.equal(Seed.forDay(DEC_23_2026 + 86399):nextU32(), first)
		expect.truthy(Seed.forDay(DEC_23_2026 + 86400):nextU32() ~= first)
		expect.truthy(Seed.forDay(DEC_23_2026 - 1):nextU32() ~= first)
	end)

	t.test("day keys and numbers use UTC, including leap days", function()
		expect.equal(Seed.dayKey(DEC_23_2026), "2026-12-23")
		expect.equal(Seed.dayKey(DEC_23_2026 - 1), "2026-12-22")
		expect.equal(Seed.dayKey(1835395200), "2028-02-29")
		expect.equal(Seed.dayNumber(DEC_23_2026) - Seed.dayNumber(DEC_23_2026 - 1), 1)
	end)

	t.test("nextInteger covers both ends and never leaves the range", function()
		local stream, seen = Seed.new(7), {}
		for _ = 1, 500 do
			local n = stream:nextInteger(1, 4)
			expect.truthy(n >= 1 and n <= 4 and n % 1 == 0)
			seen[n] = true
		end
		expect.truthy(seen[1] and seen[2] and seen[3] and seen[4])
	end)

	t.test("pickWeighted never picks zero weights and follows proportions", function()
		local stream, counts = Seed.new(11), { 0, 0, 0 }
		for _ = 1, 4000 do
			counts[stream:pickWeighted({ 1, 0, 3 })] += 1
		end
		expect.equal(counts[2], 0)
		expect.near(counts[3] / 4000, 0.75, 0.04)
	end)

	t.test("pickWeighted returns nil when nothing can be picked", function()
		expect.equal(Seed.new(1):pickWeighted({}), nil)
		expect.equal(Seed.new(1):pickWeighted({ 0, 0 }), nil)
	end)
end
