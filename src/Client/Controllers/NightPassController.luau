--!strict
-- The Night Pass page: 50 tiers with a free and a premium row, and one button to claim everything
-- that is ready. No countdowns: nothing here pushes anyone to buy.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage:WaitForChild("Catalog"))
local Net = require(ReplicatedStorage:WaitForChild("Net"))
local Progression = require(ReplicatedStorage:WaitForChild("Progression"))
local Rewards = require(ReplicatedStorage:WaitForChild("Rewards"))
local ClientProfile = require(script.Parent.Parent:WaitForChild("ClientProfile"))
local Price = require(script.Parent.Parent:WaitForChild("Price"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))

local NightPassController = {}

local MenuController: any
local ShopController: any
local Season = Rewards.Season
local CELL = 88

local SLOT_NAMES = {
	uniform = "Uniform", hat = "Hat", tag = "Tag", stamp = "Stamp", reveal = "Reveal", emote = "Emote", title = "Title", flashlight = "Flashlight",
}

local function describe(reward: Rewards.Reward?): string
	if not reward then
		return ""
	elseif reward.items then
		local item = Catalog.Cosmetics[reward.items[1]]
		return `{SLOT_NAMES[item.slot]}\n{item.name}`
	end
	return `{reward.tickets}\nTickets`
end

local function buildPage(page: any)
	local title = Ui.label(page, "", 17, { Size = UDim2.new(1, 0, 0, 22) })
	local setBar = Ui.bar(page, { Position = UDim2.fromOffset(0, 25), Size = UDim2.new(1, 0, 0, 8) })
	local track = Ui.scroll(page, {
		Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 1, -140), ScrollingDirection = Enum.ScrollingDirection.X,
		AutomaticCanvasSize = Enum.AutomaticSize.None, CanvasSize = UDim2.fromOffset(Season.tiers * (CELL + 4), 0),
	})
	local cells: { { frame: any, label: any, text: string, id: string, tier: number, premium: boolean } } = {}
	for tier = 1, Season.tiers do
		local x = (tier - 1) * (CELL + 4)
		Ui.label(track, tostring(tier), 13, { Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(CELL, 16) })
		for row, rewards in { Season.free, Season.premium } do
			local text = describe(rewards[tier])
			local frame = Ui.make("Frame", track, {
				Position = UDim2.new(0, x, (row - 1) * 0.5, if row == 1 then 17 else 11), Size = UDim2.new(0, CELL, 0.5, -20), BackgroundColor3 = Ui.CARD,
				BackgroundTransparency = if text == "" then 0.8 else 0,
			})
			Ui.round(frame, 6)
			local label = Ui.label(frame, text, 12, { Size = UDim2.fromScale(1, 1) })
			if text ~= "" then
				table.insert(cells, { frame = frame, label = label, text = text, id = (if row == 1 then "f" else "p") .. tier, tier = tier, premium = row == 2 })
			end
		end
	end

	local buttons = Ui.make("Frame", page, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 94), BackgroundTransparency = 1 })
	local layout = Ui.make("UIGridLayout", buttons, { CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder })
	local function place()
		local wide = page.AbsoluteSize.X >= 600
		layout.CellSize = UDim2.new(if wide then 0.2 else 1 / 3, -5, 0, 44)
		buttons.Size = UDim2.new(1, 0, 0, if wide then 44 else 94)
		track.Size = UDim2.new(1, 0, 1, if wide then -90 else -140)
	end
	page:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	place()
	local claim = Ui.button(buttons, "Claim", { LayoutOrder = 1, BackgroundColor3 = Ui.GREEN }, function()
		Net.get("ClaimPassTier"):FireServer(Season.tiers)
	end)
	local offers = {}
	for order, info in { { "NightPassPremium", "Premium" }, { "NightPassPremiumPlus10", "Premium +10" }, { "NightPassTierSkip", "Skip a tier" } } do
		local button = Ui.button(buttons, "", { LayoutOrder = order + 1, TextSize = 14 }, function()
			Net.get("BuyRequest"):FireServer(info[1])
		end)
		Price.show(button, info[1], info[2])
		offers[info[1]] = button
	end
	local gift = Ui.button(buttons, "", { LayoutOrder = 5, TextSize = 14 }, function()
		ShopController.chooseFriend("Give the Night Pass to...", function(userId)
			Net.get("BuyRequest"):FireServer("NightPassGift", userId)
		end)
	end)
	Price.show(gift, "NightPassGift", "Gift")

	local scrolled = false
	local function refresh()
		local profile = ClientProfile.get()
		if not profile then
			return
		end
		local pass = profile.pass
		local tier = Progression.passTier(pass.xp)
		title.Text = `{Season.name}: tier {tier} of {Season.tiers}{if pass.premium then "  ★ Premium" else ""}`
		setBar(if tier >= Season.tiers then 1 else pass.xp % Season.xpPerTier / Season.xpPerTier)
		local ready = 0
		for _, cell in cells do
			local claimed = pass.claimed[cell.id] == true
			local open = cell.tier <= tier and (pass.premium or not cell.premium)
			ready += if open and not claimed then 1 else 0
			cell.label.Text = if claimed then `✓\n{cell.text}` elseif cell.premium and not pass.premium then `★ {cell.text}` else cell.text
			cell.label.TextTransparency = if claimed then 0.5 else 0
			cell.frame.BackgroundColor3 = if open and not claimed then Ui.GREEN elseif cell.premium then Color3.fromRGB(78, 62, 40) else Ui.CARD
		end
		claim.Text = if ready > 0 then `Claim {ready}` else "Nothing to claim"
		claim.BackgroundTransparency = if ready > 0 then 0 else 0.6
		offers.NightPassPremium.Visible = not pass.premium
		offers.NightPassPremiumPlus10.Visible = not pass.premium
		offers.NightPassTierSkip.Visible = tier < Season.tiers
		if not scrolled then
			scrolled = true
			track.CanvasPosition = Vector2.new(math.max(0, tier - 1) * (CELL + 4), 0)
		end
	end
	ClientProfile.onChange(refresh)
	refresh()
end

function NightPassController.Init(modules: { [string]: any })
	MenuController = modules.MenuController
	ShopController = modules.ShopController
end

function NightPassController.Start()
	MenuController.addPage("Pass", buildPage)
end

return NightPassController
