--!nonstrict
-- Discovers and runs unit tests under Cases. Never replicates to clients (ServerStorage).
-- In a playtest, on the server:
--   require(game.ServerStorage.UnitTest.RunUnitTest)(filter, timeout)
-- Each case module returns function(t), using t.test(name, fn) and t.expect.

local function fmt(v)
	return if type(v) == "string" then string.format("%q", v) else tostring(v)
end

local expect = {}
function expect.equal(actual, expected)
	if actual ~= expected then
		error(`expected {fmt(expected)}, got {fmt(actual)}`, 2)
	end
end
function expect.truthy(value)
	if not value then
		error(`expected truthy, got {fmt(value)}`, 2)
	end
end
function expect.falsy(value)
	if value then
		error(`expected falsy, got {fmt(value)}`, 2)
	end
end
function expect.near(actual, expected, tolerance)
	if type(actual) ~= "number" or not (math.abs(actual - expected) <= (tolerance or 1e-6)) then
		error(`expected {fmt(actual)} to be near {fmt(expected)}`, 2)
	end
end
function expect.throws(fn)
	local ok, err = pcall(fn)
	if ok then
		error("expected the function to throw, but it returned normally", 2)
	end
	return err
end
function expect.deepEqual(actual, expected)
	local function same(a, b)
		if a == b then
			return true
		end
		if type(a) ~= "table" or type(b) ~= "table" then
			return false
		end
		for k, v in a do
			if not same(v, b[k]) then
				return false
			end
		end
		for k in b do
			if a[k] == nil then
				return false
			end
		end
		return true
	end
	if not same(actual, expected) then
		error("tables are not deeply equal", 2)
	end
end

-- The timeout only bounds cases that yield.
local function runOne(fn, timeout)
	local done, ok, err = false, false, nil
	task.spawn(function()
		ok, err = pcall(fn)
		done = true
	end)
	local waited = 0
	while not done and waited < timeout do
		waited += task.wait()
	end
	if not done then
		return false, `timed out after {timeout}s`
	end
	return ok, err
end

return function(filter: string?, timeout: number?)
	local totals = { run = 0, passed = 0, failed = 0, failures = {} }
	local function record(name, ok, err)
		totals.run += 1
		if ok then
			totals.passed += 1
			print(`[PASS] {name}`)
		else
			totals.failed += 1
			table.insert(totals.failures, `{name}: {err}`)
			warn(`[FAIL] {name} | {err}`)
		end
	end
	for _, module in script.Parent.Cases:GetDescendants() do
		if module:IsA("ModuleScript") and (not filter or string.find(module.Name, filter, 1, true)) then
			local t = { expect = expect }
			function t.test(name, fn)
				record(`{module.Name} > {name}`, runOne(fn, timeout or 5))
			end
			local ok, err = pcall(function()
				require(module)(t)
			end)
			if not ok then
				record(module.Name, false, err)
			end
		end
	end
	print(`[SUMMARY] {totals.run} run, {totals.passed} passed, {totals.failed} failed`)
	return totals
end
