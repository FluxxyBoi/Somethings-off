--!strict
-- What each guard owns and wears, Ticket purchases, and the shop's rotation. What is worn is
-- published as player attributes, "Wears_<slot>", so every client can draw it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Catalog = require(ReplicatedStorage:WaitForChild("Catalog"))
local Outfit = require(ReplicatedStorage:WaitForChild("Outfit"))
local Progression = require(ReplicatedStorage:WaitForChild("Progression"))
local Rewards = require(ReplicatedStorage:WaitForChild("Rewards"))
local Seed = require(ReplicatedStorage:WaitForChild("Seed"))
local ShopRotation = require(ReplicatedStorage:WaitForChild("ShopRotation"))
local Grants = require(script.Parent.Parent:WaitForChild("Grants"))
local RemoteGuard = require(script.Parent.Parent:WaitForChild("RemoteGuard"))

local ShopService = {}

ShopService.SLOTS = { "uniform", "hat", "tag", "stamp", "reveal", "title", "flashlight", "scare" }
ShopService.MAX_EMOTES = 4
local NOTHING = "None" -- what a client sends to take something off

local LiveConfig: any
local MonetizationService: any
local ProfileService: any
local ProgressService: any
local offerCount: { [Player]: number } = {}

function ShopService.owns(player: Player, id: string): boolean
	local item = Catalog.Cosmetics[id]
	local profile = ProfileService.get(player)
	if not item or not profile then
		return false
	end
	return profile.owned[id] == true or (item.pass ~= nil and MonetizationService.hasPass(player, item.pass))
end

-- The item in a slot, if it is still owned.
function ShopService.worn(player: Player, slot: string): string?
	local profile = ProfileService.get(player)
	local id = profile and profile.equipped[slot]
	return if type(id) == "string" and ShopService.owns(player, id) then id else nil
end

local function publish(player: Player)
	for _, slot in ShopService.SLOTS do
		player:SetAttribute("Wears_" .. slot, ShopService.worn(player, slot))
	end
	if player.Character then
		Outfit.wear(player.Character, Outfit.of(player), player)
	end
end

local function onEquip(player: Player, slot: string, id: string)
	local profile = ProfileService.get(player)
	if not profile then
		return
	end
	local item = Catalog.Cosmetics[id]
	if slot == "emote" then
		if item and item.slot == "emote" and ShopService.owns(player, id) then
			ProfileService.update(player, function(current)
				local emotes = current.equipped.emotes
				local index = table.find(emotes, id)
				if index then
					table.remove(emotes, index)
				else
					table.insert(emotes, id)
					if #emotes > ShopService.MAX_EMOTES then
						table.remove(emotes, 1)
					end
				end
			end)
		end
		return
	end
	if not table.find(ShopService.SLOTS, slot) then
		return
	end
	if id ~= NOTHING and not (item and item.slot == slot and ShopService.owns(player, id)) then
		return
	end
	ProfileService.update(player, function(current)
		(current.equipped :: any)[slot] = if id == NOTHING then nil else id
	end)
	publish(player)
end

local function onBuyWithTickets(player: Player, id: string)
	local item = Catalog.Cosmetics[id]
	local price = item and item.tickets
	local profile = ProfileService.get(player)
	if not price or not profile or ShopService.owns(player, id) or profile.tickets < price then
		return
	end
	ProgressService.apply(player, "Shop", function(current, log)
		Grants.tickets(current, -price, id, log)
		current.owned[id] = true
		table.insert(log.notices, `You got {item.name}!`)
	end, true)
end

-- The one suggestion on the results screen: the Starter Pack once, after the first finished shift,
-- then the Night Pass and today's featured items in turn.
function ShopService.offer(player: Player): { kind: string, key: string }?
	local profile = ProfileService.get(player)
	if not profile then
		return nil
	end
	local offer: { kind: string, key: string }
	if not profile.starterPackOffered and not profile.starterPackBought and profile.stats.shifts >= 1 then
		ProfileService.update(player, function(current)
			current.starterPackOffered = true
		end)
		offer = { kind = "product", key = "StarterPack" }
	else
		local count = (offerCount[player] or 0) + 1
		offerCount[player] = count
		local choices = {}
		for _, id in string.split(Workspace:GetAttribute("Featured") :: string or "", ",") do
			if Catalog.Cosmetics[id] and not ShopService.owns(player, id) then
				table.insert(choices, id)
			end
		end
		if count % 2 == 1 or #choices == 0 then
			offer = { kind = "nightpass", key = "NightPassPremium" }
		else
			offer = { kind = "cosmetic", key = choices[(count // 2 - 1) % #choices + 1] }
		end
	end
	MonetizationService.offered(player, offer.key)
	return offer
end

local function rotate()
	local day = Seed.dayNumber(os.time())
	local pinned = {}
	for _, id in LiveConfig.get("featuredRotation") do
		if Catalog.Cosmetics[id] and #pinned < ShopRotation.FEATURED then
			table.insert(pinned, id)
		end
	end
	Workspace:SetAttribute("Featured", table.concat(if #pinned > 0 then pinned else ShopRotation.featured(day), ","))
	Workspace:SetAttribute("Bundle", ShopRotation.bundle(Progression.weekNumber(day)))
	Workspace:SetAttribute("Season", Rewards.Season.name)
end

function ShopService.Init(modules: { [string]: any })
	LiveConfig = modules.LiveConfig
	MonetizationService = modules.MonetizationService
	ProfileService = modules.ProfileService
	ProgressService = modules.ProgressService
end

function ShopService.Start()
	RemoteGuard.listen("Equip", onEquip)
	RemoteGuard.listen("ShopBuyWithTickets", onBuyWithTickets)
	ProfileService.onLoaded(publish)
	MonetizationService.onPassChanged(publish)
	local function onPlayer(player: Player)
		player.CharacterAppearanceLoaded:Connect(function() -- the body has its final size now
			publish(player)
		end)
		publish(player)
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		offerCount[player] = nil
	end)
	while true do
		rotate()
		task.wait(60)
	end
end

return ShopService
