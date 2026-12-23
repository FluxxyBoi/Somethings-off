-- Contract: majority wins; a tie goes to the first voter's door.
return function(t)
	local VoteService = require(game.ServerScriptService.Services.VoteService)
	local expect = t.expect
	local function tally(...)
		local votes = {}
		for i, door in { ... } do
			votes[i] = { player = i, door = door }
		end
		return VoteService.tally(votes)
	end

	t.test("a solo vote decides", function()
		expect.equal(tally("Red"), "Red")
		expect.equal(tally("Green"), "Green")
	end)
	t.test("the majority wins whatever the order", function()
		expect.equal(tally("Red", "Green", "Green"), "Green")
		expect.equal(tally("Green", "Red", "Red", "Red"), "Red")
	end)
	t.test("a tie goes to the first voter", function()
		expect.equal(tally("Red", "Green"), "Red")
		expect.equal(tally("Green", "Red", "Red", "Green"), "Green")
	end)
	t.test("no votes means no winner", function()
		expect.equal(tally(), nil)
	end)
	t.test("counts both doors", function()
		local _, red, green = tally("Red", "Green", "Green")
		expect.equal(red, 1)
		expect.equal(green, 2)
	end)
end
