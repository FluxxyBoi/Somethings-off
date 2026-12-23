--!strict
-- What progress gives (GDD: Progression and retention, Night Pass). Data only.

export type Reward = { tickets: number?, items: { string }? }

local Rewards = {}

local function tickets(amount: number): Reward
	return { tickets = amount }
end
local function item(id: string): Reward
	return { items = { id } }
end

-- Reached rank -> reward. Every rank gives something; every fifth gives a uniform and a title.
Rewards.MaxRank = 30
Rewards.Rank = {} :: { [number]: Reward }
for rank = 2, Rewards.MaxRank do
	Rewards.Rank[rank] = if rank % 5 == 0
		then { items = { `U_Rank{rank}`, `N_Rank{rank}` } }
		else tickets(40 + 2 * rank)
end

-- Share of a wing's anomalies found -> reward.
Rewards.Logbook = {
	{ share = 0.25, reward = item("T_Inkblot") },
	{ share = 0.5, reward = { tickets = 200, items = { "H_Patch" } } },
	{ share = 0.75, reward = item("N_Archivist") },
	{ share = 1, reward = item("H_GoldLanyard"), badge = "LogbookComplete" },
} :: { { share: number, reward: Reward, badge: string? } }

Rewards.Streak = {
	[3] = item("T_Calendar"),
	[7] = item("E_Clockwork"),
	[14] = item("U_Streak"),
	[30] = item("N_Streak"),
} :: { [number]: Reward }

Rewards.StarterPack = { tickets = 300, items = { "U_Starter", "T_Starter", "S_Starter" } } :: Reward

-- A new season gets the next number; a profile from an older season starts its pass again.
-- The free track ends by tier 40, which about 4 sessions a week reach.
Rewards.Season = {
	number = 1,
	name = "Opening Night",
	tiers = 50,
	xpPerTier = 375,
	free = {
		[1] = item("T_S1Usher"), [3] = tickets(30), [5] = tickets(30), [7] = tickets(30), [9] = tickets(30),
		[11] = item("T_S1Star"), [13] = tickets(30), [15] = tickets(30), [17] = tickets(30), [19] = item("E_S1Shush"),
		[21] = tickets(30), [23] = tickets(30), [25] = tickets(30), [27] = item("T_S1Curtain"), [29] = tickets(30),
		[31] = tickets(30), [33] = tickets(30), [35] = tickets(30), [37] = tickets(30), [40] = item("U_S1Usher"),
	} :: { [number]: Reward },
	premium = {
		[1] = item("U_S1Premiere"), [2] = tickets(40), [4] = item("T_S1Playbill"), [6] = tickets(40),
		[8] = item("E_S1Bow"), [10] = item("F_S1Brass"), [12] = tickets(40), [14] = item("S_S1Premiere"),
		[16] = tickets(40), [18] = item("T_S1Critic"), [20] = item("R_S1Flash"), [22] = tickets(40),
		[24] = item("T_S1Velvet"), [26] = tickets(40), [28] = item("E_S1Critic"), [30] = item("U_S1Velvet"),
		[32] = tickets(40), [34] = item("T_S1Encore"), [36] = tickets(40), [38] = item("F_S1Ruby"),
		[39] = tickets(40), [41] = item("S_S1Ovation"), [42] = tickets(40), [43] = tickets(40),
		[44] = item("R_S1Curtain"), [45] = tickets(40), [46] = tickets(60), [47] = tickets(60),
		[48] = item("U_S1Tuxedo"), [50] = item("N_S1Star"),
	} :: { [number]: Reward },
}

return Rewards
