-- Contract: one server at a time owns a profile, nothing is ever wiped, bad saves are never written.
return function(t)
	local Server = game.ServerScriptService
	local ProfileData = require(Server.ProfileData)
	local ProfileStore = require(Server.ProfileStore)
	local MemoryData = require(Server.MemoryData)
	local expect = t.expect

	local function fresh()
		return MemoryData.new()
	end

	t.test("a first visit loads nothing and takes the lock", function()
		local store = fresh()
		local status, data = ProfileStore.load(store, 1, "A", 1000)
		expect.equal(status, "ok")
		expect.equal(data, nil)
		expect.equal(ProfileStore.load(store, 1, "B", 1001), "locked")
	end)

	t.test("a saved profile comes back whole after release", function()
		local store = fresh()
		ProfileStore.load(store, 1, "A", 1000)
		local profile = ProfileData.new()
		profile.tickets = 77
		profile.logbook.PH_rubber_duck = 123
		expect.equal(ProfileStore.save(store, 1, "A", 1010, profile, true), "ok")
		local status, data = ProfileStore.load(store, 1, "B", 1011)
		expect.equal(status, "ok")
		expect.deepEqual(ProfileData.prepare(data), profile)
	end)

	t.test("a crashed server's lock expires; saving renews it", function()
		local store = fresh()
		ProfileStore.load(store, 1, "A", 1000)
		ProfileStore.save(store, 1, "A", 1100, ProfileData.new(), false)
		expect.equal(ProfileStore.load(store, 1, "B", 1100 + ProfileStore.LOCK_SECONDS - 1), "locked")
		expect.equal(ProfileStore.load(store, 1, "B", 1100 + ProfileStore.LOCK_SECONDS), "ok")
	end)

	t.test("a server that lost the lock cannot overwrite newer data", function()
		local store = fresh()
		ProfileStore.load(store, 1, "A", 1000)
		ProfileStore.load(store, 1, "B", 2000)
		local newer = ProfileData.new()
		newer.tickets = 500
		ProfileStore.save(store, 1, "B", 2001, newer, true)
		expect.equal(ProfileStore.save(store, 1, "A", 2002, ProfileData.new(), true), "lost")
		local _, data = ProfileStore.load(store, 1, "C", 2003)
		expect.equal(data.tickets, 500)
	end)

	t.test("a failed request reports an error and changes nothing", function()
		local store = fresh()
		ProfileStore.load(store, 1, "A", 1000)
		local profile = ProfileData.new()
		profile.tickets = 9
		store.failNext = 1
		expect.equal(ProfileStore.save(store, 1, "A", 1001, profile, false), "error")
		expect.equal(ProfileStore.save(store, 1, "A", 1002, profile, false), "ok")
		store.failNext = 1
		expect.equal(ProfileStore.load(store, 1, "A", 1003), "error")
	end)

	t.test("old saves gain new fields and keep everything they had", function()
		local saved = { schema = 1, rank = 7, tickets = 42, owned = { U_NavyVest = true }, settings = { scares = false } }
		local profile = ProfileData.prepare(saved)
		expect.equal(profile.rank, 7)
		expect.equal(profile.tickets, 42)
		expect.truthy(profile.owned.U_NavyVest)
		expect.equal(profile.settings.scares, false)
		expect.equal(profile.settings.captions, true)
		expect.equal(profile.stats.shifts, 0)
	end)

	t.test("a save from a newer game version is refused, not guessed at", function()
		expect.equal(ProfileData.prepare({ schema = ProfileData.SCHEMA + 1 }), nil)
		expect.equal(ProfileData.prepare({}), nil)
	end)

	t.test("a new season restarts the pass but keeps owned items", function()
		local profile = ProfileData.prepare({
			schema = 1, owned = { U_S1Velvet = true }, pass = { season = 0, premium = true, xp = 9000, claimed = { p1 = true } },
		})
		expect.equal(profile.pass.premium, false)
		expect.equal(profile.pass.xp, 0)
		expect.truthy(profile.owned.U_S1Velvet)
	end)

	t.test("receipts keep the newest 100, always including the latest", function()
		local profile = ProfileData.new()
		for i = 1, 105 do
			ProfileData.addReceipt(profile, "p" .. i, i)
		end
		local count = 0
		for _ in profile.receipts do
			count += 1
		end
		expect.equal(count, 100)
		expect.truthy(profile.receipts.p105)
		expect.falsy(profile.receipts.p5)
		expect.truthy(profile.receipts.p6)
	end)

	t.test("clients are not sent receipts or pending gifts", function()
		local view = ProfileData.forClient(ProfileData.new())
		expect.equal(view.receipts, nil)
		expect.equal(view.pendingGifts, nil)
		expect.equal(view.tickets, 0)
	end)

	t.test("defaults are not shared between players", function()
		local a = ProfileData.new()
		a.owned.X = true
		a.equipped.emotes[1] = "E_Think"
		expect.falsy(ProfileData.new().owned.X)
		expect.equal(#ProfileData.new().equipped.emotes, 0)
	end)
end
