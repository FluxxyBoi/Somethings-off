--!strict
-- Passes, developer products and cosmetics (GDD: Monetization).
-- id = 0 is a placeholder. The developer creates the real items in Creator Hub and supplies the
-- IDs. Prices here are the GDD launch hypotheses, for reference and mock tests only: the UI must
-- show the live price from MarketplaceService.
-- onSale = false keeps an entry out of the shop even once it has an ID.

local Catalog = {}

export type Entry = { id: number, name: string, price: number, onSale: boolean }

-- slot is a key in Profile.equipped ("emote" fills its emotes list). An item has robux, or tickets,
-- or neither: then it can only be earned. `pass` items belong to whoever owns that game pass.
-- `look` is drawn by Outfit (uniform, hat, flashlight, title) or by the client.
export type Cosmetic = {
	name: string,
	slot: string,
	productId: number?,
	robux: number?,
	tickets: number?,
	pass: string?,
	look: { [string]: any },
}

Catalog.Passes = {
	CuratorToolkit = { id = 0, name = "Curator's Toolkit", price = 299, onSale = true },
	VIPNightGuard = { id = 0, name = "VIP Night Guard", price = 499, onSale = true },
	DoubleTickets = { id = 0, name = "Double Tickets", price = 249, onSale = true },
	-- Off sale until Wing 2 ships in Season 2: until then there is nothing to unlock.
	EarlyKeyWing2 = { id = 0, name = "Early Key: Wing 2", price = 149, onSale = false },
	EmotePackDrama = { id = 0, name = "Emote Pack: Drama", price = 99, onSale = true },
	ScareKit = { id = 0, name = "Scare Kit", price = 249, onSale = true },
} :: { [string]: Entry }

Catalog.Products = {
	NightPassPremium = { id = 0, name = "Night Pass Premium", price = 399, onSale = true },
	NightPassPremiumPlus10 = { id = 0, name = "Night Pass Premium + 10 tiers", price = 799, onSale = true },
	NightPassTierSkip = { id = 0, name = "Tier skip", price = 49, onSale = true },
	NightPassGift = { id = 0, name = "Gift Night Pass", price = 399, onSale = true },
	StarterPack = { id = 0, name = "Starter Pack", price = 99, onSale = true },
	ScareAGuard = { id = 0, name = "Scare a Guard", price = 25, onSale = true },
	ScareAGuard5 = { id = 0, name = "Scare a Guard x5", price = 99, onSale = true },
} :: { [string]: Entry }

-- Three or four items sold together; one bundle is on show each week.
Catalog.Bundles = {
	MidnightSet = { id = 0, name = "Midnight Set", price = 349, onSale = true, items = { "U_Midnight", "H_Moon", "T_Moonlit", "S_Moonrise" } },
	CarnivalSet = { id = 0, name = "Carnival Set", price = 349, onSale = true, items = { "U_Ringmaster", "H_Jester", "T_Ticket", "R_Confetti" } },
	GoldenSet = { id = 0, name = "Golden Set", price = 499, onSale = true, items = { "U_Gilded", "H_Crown", "T_Gold", "R_Fireworks" } },
} :: { [string]: Entry & { items: { string } } }

-- The reward for watching an opt-in ad. Roblox wants it to be a product that is also on sale, and
-- the game never sells Tickets, so it is one scare credit. Off until the developer switches it on.
Catalog.RewardedAd = { enabled = false, product = "ScareAGuard" }

-- Launch badges. The developer creates them in Creator Hub and supplies the ids.
Catalog.Badges = {
	FirstShift = { id = 0, name = "First Shift Survived" },
	FirstTag = { id = 0, name = "First Anomaly Tagged" },
	LoneWolf = { id = 0, name = "Lone Wolf" },
	FooledEveryone = { id = 0, name = "Fooled Everyone" },
	PerfectShift = { id = 0, name = "Perfect Shift" },
	DailyWeek = { id = 0, name = "Daily Shift x7" },
	LogbookComplete = { id = 0, name = "Logbook 100% (Wing 1)" },
} :: { [string]: { id: number, name: string } }

local rgb = Color3.fromRGB
local INK, WHITE, GOLD = rgb(35, 32, 40), rgb(245, 240, 228), rgb(235, 190, 80)

type Cost = { robux: number?, tickets: number?, pass: string? }
local EARNED: Cost = {}
local function robux(price: number): Cost
	return { robux = price }
end
local function tickets(price: number): Cost
	return { tickets = price }
end
local function pass(key: string): Cost
	return { pass = key }
end

Catalog.Cosmetics = {} :: { [string]: Cosmetic }

-- Ids are saved in profiles: never rename or reuse one.
local function add(slot: string, id: string, name: string, cost: Cost, look: { [string]: any })
	assert(not Catalog.Cosmetics[id], `duplicate cosmetic {id}`)
	Catalog.Cosmetics[id] = {
		name = name, slot = slot, robux = cost.robux, tickets = cost.tickets, pass = cost.pass,
		productId = if cost.robux then 0 else nil, look = look,
	}
end
local function uniform(id: string, name: string, cost: Cost, main: Color3, trim: Color3, style: string)
	add("uniform", id, name, cost, { main = main, trim = trim, style = style })
end
local function hat(id: string, name: string, cost: Cost, kind: string, main: Color3, trim: Color3)
	add("hat", id, name, cost, { kind = kind, main = main, trim = trim })
end
local function tag(id: string, name: string, cost: Cost, paper: Color3, ink: Color3, mark: string)
	add("tag", id, name, cost, { paper = paper, ink = ink, mark = mark })
end
local function stamp(id: string, name: string, cost: Cost, text: string, color: Color3)
	add("stamp", id, name, cost, { text = text, color = color })
end
local function reveal(id: string, name: string, cost: Cost, effect: string, color: Color3)
	add("reveal", id, name, cost, { effect = effect, color = color })
end
local function title(id: string, text: string, cost: Cost, color: Color3, animated: boolean?)
	add("title", id, text, cost, { text = text, color = color, animated = animated == true })
end
local function emote(id: string, text: string, cost: Cost)
	add("emote", id, text, cost, { text = text })
end
local function flashlight(id: string, name: string, cost: Cost, main: Color3, trim: Color3)
	add("flashlight", id, name, cost, { main = main, trim = trim })
end
local function scare(id: string, name: string, cost: Cost)
	add("scare", id, name, cost, { skin = id })
end

-- Shop: 30 items, 14 of them for Tickets ------------------------------------------------------
uniform("U_NavyVest", "Navy Vest", tickets(400), rgb(45, 60, 105), GOLD, "Vest")
uniform("U_OliveVest", "Olive Vest", tickets(400), rgb(85, 95, 60), WHITE, "Vest")
uniform("U_Burgundy", "Burgundy Coat", tickets(600), rgb(115, 35, 50), GOLD, "Coat")
uniform("U_Midnight", "Midnight Coat", robux(249), rgb(30, 32, 62), rgb(150, 170, 255), "Coat")
uniform("U_Ringmaster", "Ringmaster", robux(299), rgb(190, 40, 45), GOLD, "Coat")
uniform("U_Gilded", "Gilded Guard", robux(349), rgb(215, 170, 70), WHITE, "Coat")
hat("H_NavyCap", "Navy Cap", tickets(200), "Cap", rgb(45, 60, 105), GOLD)
hat("H_BlueLanyard", "Blue Lanyard", tickets(200), "Lanyard", rgb(60, 120, 200), WHITE)
hat("H_Moon", "Moon Cap", robux(99), "Cap", rgb(30, 32, 62), rgb(230, 230, 255))
hat("H_Jester", "Jester Hat", robux(149), "Cone", rgb(150, 60, 170), GOLD)
hat("H_Crown", "Museum Crown", robux(149), "Crown", GOLD, rgb(200, 45, 60))
tag("T_Mint", "Mint Note", tickets(150), rgb(170, 230, 200), INK, "")
tag("T_Peach", "Peach Note", tickets(150), rgb(255, 200, 170), INK, "")
tag("T_Eye", "Watchful Eye", tickets(300), WHITE, rgb(60, 90, 170), "◉")
tag("T_Moonlit", "Moonlit Note", robux(79), rgb(40, 42, 80), rgb(230, 230, 255), "☾")
tag("T_Ticket", "Carnival Ticket", robux(79), rgb(240, 90, 80), WHITE, "★")
tag("T_Gold", "Gold Leaf", robux(129), GOLD, INK, "✦")
stamp("S_Checked", "Checked", tickets(250), "CHECKED", rgb(80, 170, 110))
stamp("S_Hmm", "Hmm...", tickets(250), "HMM...", rgb(110, 150, 220))
stamp("S_Moonrise", "Moonrise", robux(99), "☾ GOOD NIGHT", rgb(170, 180, 255))
stamp("S_Certain", "100% Certain", robux(149), "100% CERTAIN", GOLD)
reveal("R_Confetti", "Confetti Pop", robux(149), "Confetti", rgb(255, 120, 150))
reveal("R_Spotlight", "Spotlight", robux(99), "Spotlight", rgb(255, 240, 190))
reveal("R_Fireworks", "Fireworks", robux(249), "Fireworks", GOLD)
emote("E_Think", "Hmm, let me think...", tickets(200))
emote("E_Suspicious", "That was NOT there.", tickets(200))
emote("E_Victory", "Called it!", robux(79))
title("N_NightOwl", "Night Owl", tickets(150), rgb(150, 180, 255))
title("N_Skeptic", "Professional Skeptic", tickets(150), rgb(200, 200, 200))
title("N_MuseumPiece", "Museum Piece", robux(79), GOLD)

-- Scare skins. SK_Lunge is the free default ------------------------------------------------------
scare("SK_LightsOut", "Lights-Out Face", robux(79))
scare("SK_Jack", "Jack-in-the-Box", robux(99))
scare("SK_Bust", "Screaming Bust", robux(149))
scare("SK_Portrait", "Portrait Pop-Out", robux(149))
scare("SK_Confetti", "Confetti Ghost", robux(199))

-- Game passes and the Starter Pack ---------------------------------------------------------------
uniform("U_VIP", "VIP Uniform", pass("VIPNightGuard"), rgb(40, 38, 48), GOLD, "Coat")
hat("H_VIP", "Gold VIP Lanyard", pass("VIPNightGuard"), "Lanyard", GOLD, WHITE)
title("N_VIP", "VIP Night Guard", pass("VIPNightGuard"), GOLD)
emote("E_Gasp", "*GASP*", pass("EmotePackDrama"))
emote("E_Faint", "I need to sit down.", pass("EmotePackDrama"))
emote("E_Betrayed", "The statue betrayed me!", pass("EmotePackDrama"))
emote("E_Doom", "We are DOOMED!", pass("EmotePackDrama"))
emote("E_Bravo", "Bravo! Encore!", pass("EmotePackDrama"))
emote("E_Resign", "I quit. Again.", pass("EmotePackDrama"))
uniform("U_Starter", "New Hire Vest", EARNED, rgb(60, 130, 125), WHITE, "Vest")
tag("T_Starter", "New Hire Note", EARNED, rgb(150, 225, 220), INK, "!")
stamp("S_Starter", "First Day!", EARNED, "FIRST DAY!", rgb(100, 210, 200))

-- Guard Rank: a uniform and a title every fifth rank ---------------------------------------------
uniform("U_Rank5", "Trainee Vest", EARNED, rgb(120, 120, 130), WHITE, "Vest")
uniform("U_Rank10", "Night Guard Vest", EARNED, rgb(50, 75, 70), GOLD, "Vest")
uniform("U_Rank15", "Senior Guard Coat", EARNED, rgb(70, 55, 90), WHITE, "Coat")
uniform("U_Rank20", "Head Guard Coat", EARNED, rgb(35, 60, 85), GOLD, "Coat")
uniform("U_Rank25", "Keymaster Sash", EARNED, rgb(150, 110, 50), INK, "Sash")
uniform("U_Rank30", "Director's Coat", EARNED, rgb(28, 26, 32), rgb(230, 60, 70), "Coat")
title("N_Rank5", "Trainee", EARNED, WHITE)
title("N_Rank10", "Night Guard", EARNED, rgb(150, 220, 190))
title("N_Rank15", "Senior Guard", EARNED, rgb(190, 160, 240))
title("N_Rank20", "Head Guard", EARNED, rgb(120, 190, 240))
title("N_Rank25", "Keymaster", EARNED, rgb(240, 190, 110))
title("N_Rank30", "The Director", EARNED, rgb(255, 110, 110))

-- Logbook milestones and Daily streaks -----------------------------------------------------------
tag("T_Inkblot", "Inkblot", EARNED, WHITE, INK, "✹")
hat("H_Patch", "Archive Patch", EARNED, "Patch", rgb(110, 60, 45), GOLD)
title("N_Archivist", "Night Archivist", EARNED, rgb(230, 200, 150))
hat("H_GoldLanyard", "Golden Lanyard", EARNED, "Lanyard", GOLD, INK)
tag("T_Calendar", "Calendar Page", EARNED, WHITE, rgb(210, 60, 60), "✓")
emote("E_Clockwork", "Like clockwork.", EARNED)
uniform("U_Streak", "Punctual Vest", EARNED, rgb(200, 195, 180), rgb(210, 60, 60), "Vest")
title("N_Streak", "Never Misses a Night", EARNED, rgb(255, 200, 90), true)

-- Season 1, "Opening Night" ----------------------------------------------------------------------
tag("T_S1Curtain", "Curtain Note", EARNED, rgb(150, 35, 50), WHITE, "")
tag("T_S1Star", "Star Note", EARNED, rgb(250, 225, 120), INK, "★")
tag("T_S1Usher", "Usher Note", EARNED, rgb(200, 210, 230), INK, "→")
emote("E_S1Shush", "Shh! It's listening.", EARNED)
uniform("U_S1Usher", "Usher Vest", EARNED, rgb(140, 40, 55), GOLD, "Vest")
uniform("U_S1Velvet", "Velvet Coat", EARNED, rgb(90, 20, 60), GOLD, "Coat")
uniform("U_S1Tuxedo", "Opening Night Tuxedo", EARNED, INK, WHITE, "Coat")
uniform("U_S1Premiere", "Premiere Sash", EARNED, rgb(220, 60, 80), GOLD, "Sash")
flashlight("F_S1Brass", "Brass Flashlight", EARNED, GOLD, INK)
flashlight("F_S1Ruby", "Ruby Flashlight", EARNED, rgb(190, 30, 50), GOLD)
tag("T_S1Velvet", "Velvet Note", EARNED, rgb(110, 25, 70), GOLD, "✦")
tag("T_S1Playbill", "Playbill", EARNED, rgb(240, 225, 190), rgb(150, 35, 50), "♛")
tag("T_S1Critic", "Critic's Note", EARNED, WHITE, rgb(200, 45, 45), "✎")
tag("T_S1Encore", "Encore Note", EARNED, rgb(60, 40, 90), rgb(255, 210, 120), "♪")
stamp("S_S1Premiere", "Premiere", EARNED, "★ PREMIERE ★", rgb(255, 200, 90))
stamp("S_S1Ovation", "Standing Ovation", EARNED, "OVATION!", rgb(240, 100, 130))
reveal("R_S1Curtain", "Curtain Call", EARNED, "Curtain", rgb(150, 30, 45))
reveal("R_S1Flash", "Paparazzi", EARNED, "Flash", WHITE)
emote("E_S1Bow", "*takes a bow*", EARNED)
emote("E_S1Critic", "Two stars.", EARNED)
title("N_S1Star", "Star of the Show", EARNED, rgb(255, 170, 200), true)

-- Every entry a receipt or price lookup may refer to: id -> { kind, key }. Placeholders are skipped.
function Catalog.findProduct(productId: number): (string?, string?)
	if productId <= 0 then
		return nil, nil
	end
	for key, entry in Catalog.Products do
		if entry.id == productId then
			return "product", key
		end
	end
	for key, entry in Catalog.Bundles do
		if entry.id == productId then
			return "bundle", key
		end
	end
	for key, item in Catalog.Cosmetics do
		if item.productId == productId then
			return "cosmetic", key
		end
	end
	return nil, nil
end

-- Finds anything that is sold for Robux by its key: its kind, and its id, name and price.
function Catalog.lookup(key: string): (string?, Entry?)
	if Catalog.Passes[key] then
		return "pass", Catalog.Passes[key]
	elseif Catalog.Products[key] then
		return "product", Catalog.Products[key]
	elseif Catalog.Bundles[key] then
		return "bundle", Catalog.Bundles[key]
	end
	local item = Catalog.Cosmetics[key]
	if item and item.robux then
		return "cosmetic", { id = item.productId or 0, name = item.name, price = item.robux, onSale = true }
	end
	return nil, nil
end

-- Studio only: gives every placeholder a made-up id, so purchases can be tried without products.
function Catalog.fillTestIds(): { [number]: boolean }
	local used, nextId = {}, 0
	local function newId(): number
		nextId += 1
		used[nextId] = true
		return nextId
	end
	for _, group in { Catalog.Passes, Catalog.Products, Catalog.Bundles } :: { any } do
		for _, entry in group do
			if entry.id == 0 then
				entry.id = newId()
			end
		end
	end
	for _, item in Catalog.Cosmetics do
		if item.productId == 0 then
			item.productId = newId()
		end
	end
	return used
end

-- True when the entry can really be offered to a player.
function Catalog.isPurchasable(entry: Entry): boolean
	return entry.onSale and entry.id > 0
end

return Catalog
