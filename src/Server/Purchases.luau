--!strict
-- What each purchase does to a profile, and when one makes no sense. Pure: MonetizationService
-- deals with receipts, prompts and saving.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage:WaitForChild("Catalog"))
local Rewards = require(ReplicatedStorage:WaitForChild("Rewards"))
local Types = require(ReplicatedStorage:WaitForChild("Types"))
local Grants = require(script.Parent:WaitForChild("Grants"))

local Purchases = {}

Purchases.GIFT = "NightPassGift"
local SCARES = { ScareAGuard = 1, ScareAGuard5 = 5 }

local function maxPassXp(): number
	return Rewards.Season.tiers * Rewards.Season.xpPerTier
end

-- Why this person should not be sold this, or nil. Checked before every prompt, and before a gift
-- for the person who would get it.
function Purchases.refusal(profile: Types.Profile, kind: string, key: string): string?
	if kind == "cosmetic" then
		return if profile.owned[key] then "Already owned" else nil
	elseif kind == "bundle" then
		for _, id in Catalog.Bundles[key].items do
			if profile.owned[id] then
				return `Already owns {Catalog.Cosmetics[id].name} from this bundle`
			end
		end
	elseif key == "StarterPack" then
		return if profile.starterPackBought then "Already owned" else nil
	elseif key == "NightPassPremium" or key == "NightPassPremiumPlus10" or key == Purchases.GIFT then
		return if profile.pass.premium then "Already has the premium track" else nil
	elseif key == "NightPassTierSkip" then
		return if profile.pass.xp >= maxPassXp() then "Every tier is already reached" else nil
	end
	return nil
end

function Purchases.canGift(kind: string, key: string): boolean
	return kind == "cosmetic" or key == Purchases.GIFT
end

-- Gives what was paid for. A receipt cannot be refused, so a duplicate, which the checks above
-- should have stopped, is made good in Tickets: one for each Robux of the list price.
function Purchases.grant(profile: Types.Profile, kind: string, key: string, log: Grants.Log)
	local _, entry = Catalog.lookup(key)
	assert(entry, `unknown purchase {key}`)
	local function makeGood(price: number)
		Grants.tickets(profile, price, "Duplicate", log)
		table.insert(log.notices, `You already had {entry.name}, so you got {price} Tickets instead`)
	end
	local pass = profile.pass

	if SCARES[key] then
		profile.scareCredits += SCARES[key]
	elseif kind == "bundle" then
		for _, id in Catalog.Bundles[key].items do
			if profile.owned[id] then
				makeGood(Catalog.Cosmetics[id].robux or 0)
			end
			profile.owned[id] = true
		end
	elseif Purchases.refusal(profile, kind, key) then
		makeGood(entry.price)
		return
	elseif kind == "cosmetic" then
		profile.owned[key] = true
	elseif key == "StarterPack" then
		profile.starterPackBought = true
		Grants.reward(profile, Rewards.StarterPack, "StarterPack", log)
	elseif key == "NightPassTierSkip" then
		pass.xp = math.min(pass.xp + Rewards.Season.xpPerTier, maxPassXp())
	elseif key == "NightPassPremium" or key == "NightPassPremiumPlus10" or key == Purchases.GIFT then
		pass.premium = true
		if key == "NightPassPremiumPlus10" then
			pass.xp = math.min(pass.xp + 10 * Rewards.Season.xpPerTier, math.max(pass.xp, maxPassXp()))
		end
	else
		error(`nothing to give for {key}`)
	end
	local name = if key == Purchases.GIFT then Catalog.Products.NightPassPremium.name else entry.name
	table.insert(log.notices, `You got {name}!`)
end

return Purchases
