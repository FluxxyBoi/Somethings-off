--!strict
-- Game passes, purchase prompts, receipts and gifts (GDD: Monetization). A receipt is confirmed to
-- Roblox only after what it paid for has been saved, and is remembered so it can never pay twice.

local AdService = game:GetService("AdService")
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Catalog = require(ReplicatedStorage:WaitForChild("Catalog"))
local Net = require(ReplicatedStorage:WaitForChild("Net"))
local Seed = require(ReplicatedStorage:WaitForChild("Seed"))
local ProfileData = require(script.Parent.Parent:WaitForChild("ProfileData"))
local Purchases = require(script.Parent.Parent:WaitForChild("Purchases"))
local RemoteGuard = require(script.Parent.Parent:WaitForChild("RemoteGuard"))

local MonetizationService = {}

local GIFT_STORE = "Gifts_v1" -- gifts waiting for their receiver: purchaseId -> { key, from }
local RETRY_SECONDS = { 1, 3, 8, 20 }
local PROFILE_WAIT_SECONDS = 60

local LiveConfig: any
local ProfileService: any
local ProgressService: any
local Telemetry: any

local passes: { [Player]: { [string]: boolean } } = {}
local passCallbacks: { (Player) -> () } = {}
local offers: { [Player]: string } = {} -- the last thing the game itself suggested
local giftStore: any
local testIds: { [number]: boolean } = {} -- Studio only

local function notice(player: Player, text: string)
	Net.get("Notice"):FireClient(player, text)
end

-- Passes --------------------------------------------------------------------------------------

function MonetizationService.hasPass(player: Player, key: string): boolean
	return passes[player] ~= nil and passes[player][key] == true
end

function MonetizationService.onPassChanged(callback: (Player) -> ())
	table.insert(passCallbacks, callback)
end

local function setPass(player: Player, key: string)
	if passes[player] and not passes[player][key] then
		passes[player][key] = true
		player:SetAttribute("Pass_" .. key, true) -- for menus and name tags; the server never reads it
		for _, callback in passCallbacks do
			task.spawn(callback, player)
		end
	end
end

local function checkPasses(player: Player)
	for key, entry in Catalog.Passes do
		if entry.id > 0 and not testIds[entry.id] then
			task.spawn(function()
				for attempt = 0, #RETRY_SECONDS do
					task.wait(RETRY_SECONDS[attempt] or 0)
					local ok, owned = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, entry.id)
					if ok then
						if owned then
							setPass(player, key)
						end
						return
					end
				end
				warn(`[MonetizationService] could not check pass {key} for {player.UserId}`)
			end)
		end
	end
end

-- Applied to Tickets from shifts, not to rewards or purchases.
function MonetizationService.ticketMultiplier(player: Player): number
	return (if MonetizationService.hasPass(player, "DoubleTickets") then 2 else 1)
		* (if MonetizationService.hasPass(player, "VIPNightGuard") then 1.25 else 1)
end

-- Gifts ---------------------------------------------------------------------------------------

local function giftKey(userId: number): string
	return `player_{userId}`
end

-- Safe to repeat: the purchase id is the key.
local function sendGift(targetUserId: number, purchaseId: string, key: string, from: Player): boolean
	for attempt = 0, #RETRY_SECONDS do
		task.wait(RETRY_SECONDS[attempt] or 0)
		local ok, err = pcall(function()
			giftStore:UpdateAsync(giftKey(targetUserId), function(gifts)
				gifts = gifts or {}
				gifts[purchaseId] = { key = key, from = from.DisplayName }
				return gifts, { targetUserId }
			end)
		end)
		if ok then
			return true
		end
		warn(`[MonetizationService] gift not stored: {err}`)
	end
	return false
end

-- Moves waiting gifts into the receiver's profile. They leave the store only once that is saved.
local function collectGifts(player: Player)
	local ok, gifts = pcall(function()
		return giftStore:GetAsync(giftKey(player.UserId))
	end)
	if not ok or not gifts or not next(gifts) or not ProfileService.canSave(player) then
		return
	end
	for purchaseId, gift in gifts do
		ProgressService.apply(player, "IAP", function(profile, log)
			local receipt = "gift_" .. purchaseId
			local kind = Catalog.lookup(gift.key)
			if kind and not profile.receipts[receipt] then
				ProfileData.addReceipt(profile, receipt, os.time())
				table.insert(log.notices, `A gift from {gift.from}!`)
				Purchases.grant(profile, kind, gift.key, log)
			end
		end, true)
	end
	if ProfileService.saveNow(player) then
		pcall(function()
			giftStore:UpdateAsync(giftKey(player.UserId), function(current)
				for purchaseId in gifts do
					if current then
						current[purchaseId] = nil
					end
				end
				return current, { player.UserId }
			end)
		end)
	end
end

-- Receipts ------------------------------------------------------------------------------------

type Receipt = { PurchaseId: string, PlayerId: number, ProductId: number }

-- True once the purchase is saved. Roblox may call this again at any time, for the same purchase,
-- on this server or another one.
function MonetizationService.settle(receipt: Receipt): boolean
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	local kind, key = Catalog.findProduct(receipt.ProductId)
	if not kind or not key then
		warn(`[MonetizationService] no product {receipt.ProductId} in Catalog; receipt left open`)
		return false
	elseif not player then
		return false
	end
	local deadline = os.clock() + PROFILE_WAIT_SECONDS
	while not ProfileService.canSave(player) do
		if player.Parent ~= Players or os.clock() > deadline then
			return false -- asked again when they rejoin
		end
		task.wait(0.2)
	end

	local profile = ProfileService.get(player)
	if not profile.receipts[receipt.PurchaseId] then
		local target = profile.pendingGifts[key]
		if target and not sendGift(target, receipt.PurchaseId, key, player) then
			return false
		end
		if not ProfileService.canSave(player) then
			return false -- left while the gift was being stored; storing it again is harmless
		end
		ProgressService.apply(player, "IAP", function(current, log)
			if current.receipts[receipt.PurchaseId] then
				return
			end
			ProfileData.addReceipt(current, receipt.PurchaseId, os.time())
			if target then
				current.pendingGifts[key] = nil
				table.insert(log.notices, "Your gift is on its way!")
			else
				Purchases.grant(current, kind, key, log)
			end
		end, true)
		local receiver = target and Players:GetPlayerByUserId(target)
		if receiver then
			task.spawn(collectGifts, receiver)
		end
	end
	return ProfileService.saveNow(player)
end

local function processReceipt(info: any): Enum.ProductPurchaseDecision
	local ok, settled = pcall(MonetizationService.settle, info)
	if not ok then
		warn(`[MonetizationService] receipt failed: {settled}`)
	end
	return if ok and settled
		then Enum.ProductPurchaseDecision.PurchaseGranted
		else Enum.ProductPurchaseDecision.NotProcessedYet
end

-- Prompts -------------------------------------------------------------------------------------

-- Notes what the game suggested, so a purchase that follows can be linked to it.
function MonetizationService.offered(player: Player, key: string)
	offers[player] = key
	Telemetry.event(player, "offer_shown", 1, { `Offer - {key}` })
end

-- Studio has no real products, so there a purchase always succeeds, through the same receipt code.
local function simulate(player: Player, kind: string, key: string, id: number)
	if kind == "pass" then
		setPass(player, key)
		notice(player, `Test purchase: {Catalog.Passes[key].name}`)
	else
		processReceipt({ PurchaseId = HttpService:GenerateGUID(false), PlayerId = player.UserId, ProductId = id })
	end
end

local function watchAd(player: Player)
	local ad = Catalog.RewardedAd
	local product = Catalog.Products[ad.product]
	local profile = ProfileService.get(player)
	local day = Seed.dayNumber(os.time())
	if not ad.enabled or product.id == 0 or testIds[product.id] or not profile then
		return
	end
	if profile.ads.day == day and profile.ads.count >= LiveConfig.get("rewardedVideoDailyCap") then
		notice(player, "That was the last ad for today")
		return
	end
	local ok, result = pcall(function()
		return AdService:ShowRewardedVideoAdAsync(player, AdService:CreateAdRewardFromDevProductId(product.id))
	end)
	if ok and result == Enum.ShowAdResult.ShowCompleted then -- the reward itself comes as a receipt
		ProfileService.update(player, function(current)
			current.ads = { day = day, count = if current.ads.day == day then current.ads.count + 1 else 1 }
		end)
	end
end

local function onBuy(player: Player, key: string, targetUserId: number?)
	if key == "RewardedAd" then
		watchAd(player)
		return
	end
	local kind, entry = Catalog.lookup(key)
	if not kind or not entry or not Catalog.isPurchasable(entry) then
		notice(player, "Not on sale yet")
		return
	elseif not ProfileService.canSave(player) then
		notice(player, "Your save is still loading. Try again in a moment.")
		return
	end
	local receiver: Player? = player
	if targetUserId then
		receiver = Players:GetPlayerByUserId(targetUserId)
		if not receiver or receiver == player or not Purchases.canGift(kind, key) then
			return
		end
	elseif key == Purchases.GIFT then
		return -- a gift needs somebody to give it to
	end
	local profile = ProfileService.get(receiver)
	if not profile then
		return
	end
	local refusal = if kind == "pass"
		then (if MonetizationService.hasPass(player, key) then "Already owned" else nil)
		else Purchases.refusal(profile, kind, key)
	if refusal then
		notice(player, refusal)
		return
	end
	if offers[player] == key then
		offers[player] = nil
		Telemetry.event(player, "offer_clicked", 1, { `Offer - {key}` })
	end
	if kind ~= "pass" then
		ProfileService.update(player, function(current)
			current.pendingGifts[key] = targetUserId -- nil when buying for oneself
		end)
	end
	if testIds[entry.id] then
		simulate(player, kind, key, entry.id)
	elseif kind == "pass" then
		MarketplaceService:PromptGamePassPurchase(player, entry.id)
	else
		MarketplaceService:PromptProductPurchase(player, entry.id)
	end
end

function MonetizationService.Init(modules: { [string]: any })
	LiveConfig = modules.LiveConfig
	ProfileService = modules.ProfileService
	ProgressService = modules.ProgressService
	Telemetry = modules.Telemetry
	giftStore = ProfileService.dataStore(GIFT_STORE)
	if RunService:IsStudio() then
		testIds = Catalog.fillTestIds()
	end
	MarketplaceService.ProcessReceipt = processReceipt
end

function MonetizationService.Start()
	local function onPlayer(player: Player)
		if not passes[player] then
			passes[player] = {}
			checkPasses(player)
		end
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		passes[player] = nil
		offers[player] = nil
	end)
	ProfileService.onLoaded(collectGifts)
	RemoteGuard.listen("BuyRequest", onBuy)
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: Player, passId: number, bought: boolean)
		for key, entry in Catalog.Passes do
			if bought and entry.id == passId then
				setPass(player, key)
			end
		end
	end)
	-- A gift that was called off must not redirect the next purchase of the same thing.
	MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId: number, productId: number, bought: boolean)
		local player = Players:GetPlayerByUserId(userId)
		local _, key = Catalog.findProduct(productId)
		if player and key and not bought then
			ProfileService.update(player, function(profile)
				profile.pendingGifts[key] = nil
			end)
		end
	end)
end

return MonetizationService
