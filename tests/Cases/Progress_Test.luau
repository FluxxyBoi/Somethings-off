-- Contract: the GDD's XP, Ticket, streak, logbook, challenge and Night Pass tables.
return function(t)
	local RS = game.ReplicatedStorage
	local Catalog = require(RS.Catalog)
	local Progression = require(RS.Progression)
	local Rewards = require(RS.Rewards)
	local AnomalyDefs = require(RS.AnomalyDefs)
	local Server = game.ServerScriptService
	local Grants = require(Server.Grants)
	local ProfileData = require(Server.ProfileData)
	local DailyService = require(Server.Services.DailyService)
	local expect = t.expect

	t.test("rank 20 takes 10,450 XP", function()
		local profile = { rank = 1, xp = 0 }
		expect.equal(#Progression.addXp(profile, 10449), 18)
		expect.equal(profile.rank, 19)
		expect.deepEqual(Progression.addXp(profile, 1), { 20 })
		expect.equal(profile.xp, 0)
	end)

	t.test("rank stops at 30", function()
		local profile = { rank = 1, xp = 0 }
		Progression.addXp(profile, 1e6)
		expect.equal(profile.rank, 30)
		expect.equal(profile.xp, 0)
	end)

	t.test("every reward names a real item that is not for sale", function()
		local function check(reward)
			expect.truthy(reward.tickets or reward.items)
			for _, id in reward.items or {} do
				local item = Catalog.Cosmetics[id]
				if not item then
					error("unknown item " .. id)
				end
				if item.robux or item.tickets or item.pass then
					error(id .. " is sold and also a reward")
				end
			end
		end
		for rank = 2, 30 do
			check(Rewards.Rank[rank])
			if rank % 5 == 0 then
				expect.equal(#Rewards.Rank[rank].items, 2)
			end
		end
		for _, step in Rewards.Logbook do
			check(step.reward)
		end
		for _, reward in Rewards.Streak do
			check(reward)
		end
		for _, track in { Rewards.Season.free, Rewards.Season.premium } do
			for tier, reward in track do
				expect.truthy(tier >= 1 and tier <= 50)
				check(reward)
			end
		end
		check(Rewards.StarterPack)
	end)

	t.test("the Night Pass has the GDD's contents", function()
		local function contents(track)
			local count, tickets, slots = 0, 0, {}
			for _, reward in track do
				count += 1
				tickets += reward.tickets or 0
				for _, id in reward.items or {} do
					local slot = Catalog.Cosmetics[id].slot
					slots[slot] = (slots[slot] or 0) + 1
				end
			end
			return count, tickets, slots
		end
		local count, tickets, slots = contents(Rewards.Season.premium)
		expect.equal(count, 30)
		expect.equal(tickets, 600)
		expect.deepEqual(slots, { uniform = 3, flashlight = 2, tag = 4, stamp = 2, reveal = 2, emote = 2, title = 1 })
		local freeCount, _, freeSlots = contents(Rewards.Season.free)
		expect.equal(freeCount, 20)
		expect.equal(freeSlots.uniform, 1)
		expect.equal(freeSlots.emote, 1)
	end)

	t.test("streaks: next day counts, one missed day a week is forgiven, two are not", function()
		local function nxt(...)
			local streak, frozen = Progression.nextStreak(...)
			return { streak, frozen }
		end
		expect.deepEqual(nxt(0, nil, 100, nil), { 1, false })
		expect.deepEqual(nxt(4, 99, 100, nil), { 5, false })
		expect.deepEqual(nxt(4, 98, 100, nil), { 5, true })
		expect.deepEqual(nxt(4, 98, 100, Progression.weekNumber(100)), { 1, false })
		expect.deepEqual(nxt(4, 97, 100, nil), { 1, false })
	end)

	t.test("weeks start on Monday", function()
		local monday = 1766361600 // 86400 -- 2025-12-22
		expect.equal(os.date("!%A", monday * 86400), "Monday")
		expect.equal(Progression.weekNumber(monday), Progression.weekNumber(monday + 6))
		expect.equal(Progression.weekNumber(monday - 1) + 1, Progression.weekNumber(monday))
	end)

	t.test("daily rewards come once per day and milestones once ever", function()
		local profile, log = ProfileData.new(), Grants.newLog()
		for day = 100, 102 do
			Grants.daily(profile, day, 10, "111", log)
			Grants.daily(profile, day, 99, "000", log)
		end
		expect.equal(profile.daily.streak, 3)
		expect.equal(profile.daily.todayResult.points, 10)
		expect.truthy(profile.owned.T_Calendar)
		expect.equal(#log.notices, 1)
		for day = 200, 202 do
			Grants.daily(profile, day, 10, "111", log)
		end
		expect.equal(#log.notices, 1)
	end)

	t.test("a 7-day streak gives the badge", function()
		local profile, log = ProfileData.new(), Grants.newLog()
		for day = 1, 7 do
			Grants.daily(profile, day, 1, "1", log)
		end
		expect.deepEqual(log.badges, { "DailyWeek" })
	end)

	t.test("logbook: 25 XP per new entry, milestones at each quarter", function()
		local ids = {}
		for _, def in AnomalyDefs.all() do
			table.insert(ids, def.id)
		end
		local profile, log = ProfileData.new(), Grants.newLog()
		for i = 1, 9 do
			expect.truthy(Grants.entry(profile, ids[i], 1, "main", ids, log))
		end
		expect.falsy(Grants.entry(profile, ids[1], 1, "main", ids, log))
		expect.equal(log.xp, 225)
		expect.falsy(profile.owned.T_Inkblot)
		Grants.entry(profile, ids[10], 1, "main", ids, log)
		expect.truthy(profile.owned.T_Inkblot)
		for i = 11, 40 do
			Grants.entry(profile, ids[i], 1, "main", ids, log)
		end
		expect.truthy(profile.owned.H_Patch and profile.owned.N_Archivist and profile.owned.H_GoldLanyard)
		expect.deepEqual(log.badges, { "LogbookComplete" })
	end)

	t.test("weekly challenges: three different ones, paid once, reset next week", function()
		for week = 2900, 2950 do
			local list = Progression.weeklyChallenges(week)
			expect.equal(#list, 3)
			expect.truthy(list[1].id ~= list[2].id and list[2].id ~= list[3].id and list[1].id ~= list[3].id)
			expect.deepEqual(list, Progression.weeklyChallenges(week))
		end
		local first = Progression.weeklyChallenges(3000)[1]
		local profile, log = ProfileData.new(), Grants.newLog()
		Grants.count(profile, first.event, first.goal - 1, 3000, log)
		expect.equal(profile.tickets, 0)
		Grants.count(profile, first.event, 5, 3000, log)
		Grants.count(profile, first.event, 5, 3000, log)
		expect.equal(profile.tickets, 50)
		expect.equal(profile.pass.xp, 150)
		Grants.count(profile, "nothing", 1, 3001, log)
		expect.deepEqual(profile.weekly.done, {})
	end)

	t.test("every tagging challenge can be done in Wing 1", function()
		local categories = {}
		for _, def in AnomalyDefs.all() do
			categories[def.category] = (categories[def.category] or 0) + 1
		end
		for _, challenge in Progression.ChallengePool do
			local category = string.match(challenge.event, "^exact:(.+)$")
			if category and (categories[category] or 0) < 3 then
				error(`{challenge.id}: only {categories[category] or 0} {category} anomalies`)
			end
		end
	end)

	t.test("XP fills the pass, and ranking up pays", function()
		local profile, log = ProfileData.new(), Grants.newLog()
		Grants.xp(profile, 100, log)
		expect.equal(profile.rank, 2)
		expect.equal(profile.pass.xp, 100)
		expect.equal(profile.tickets, Rewards.Rank[2].tickets)
	end)

	t.test("a friend's score counts only for its own day", function()
		local packed = DailyService.pack(20000, 37)
		expect.equal(DailyService.unpack(packed, 20000), 37)
		expect.equal(DailyService.unpack(packed, 20001), nil)
		expect.equal(DailyService.unpack(DailyService.pack(20000, 5000), 20000), 999)
	end)
end
