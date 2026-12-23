--!strict
-- Passes, developer products and cosmetics (GDD: Monetization).
-- id = 0 is a placeholder. The developer creates the real items in Creator Hub and supplies the
-- IDs. Prices here are the GDD launch hypotheses, for reference and mock tests only: the UI must
-- show the live price from MarketplaceService.
-- onSale = false keeps an entry out of the shop even once it has an ID.

local Catalog = {}

export type Entry = { id: number, name: string, price: number, onSale: boolean }

export type Cosmetic = {
	name: string,
	slot: string, -- key in Profile.equipped
	productId: number?, -- Robux item
	robux: number?,
	tickets: number?, -- Ticket item; never set together with robux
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

-- Filled in M5 (about 30 items).
Catalog.Cosmetics = {} :: { [string]: Cosmetic }

-- True when the entry can really be offered to a player.
function Catalog.isPurchasable(entry: Entry): boolean
	return entry.onSale and entry.id > 0
end

return Catalog
