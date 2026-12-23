--!strict
-- The shop: categories on top, items on one side, and on the other a preview of the chosen item on
-- the player's own guard, with buttons to buy, wear or give it.

local AdService = game:GetService("AdService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Catalog = require(ReplicatedStorage:WaitForChild("Catalog"))
local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Net = require(ReplicatedStorage:WaitForChild("Net"))
local Outfit = require(ReplicatedStorage:WaitForChild("Outfit"))
local ClientProfile = require(script.Parent.Parent:WaitForChild("ClientProfile"))
local CosmeticArt = require(script.Parent.Parent:WaitForChild("CosmeticArt"))
local Price = require(script.Parent.Parent:WaitForChild("Price"))
local ScareArt = require(script.Parent.Parent:WaitForChild("ScareArt"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))

local ShopController = {}

type Entry = { key: string, kind: string, name: string, detail: string, color: Color3 }

local MenuController: any
local page: any = nil
local category = "Featured"
local chosen: Entry? = nil
local grid: any, detail: any, chips: any
local spinning: { step: (number) -> () }? = nil

local CATEGORIES = { "Featured", "Uniforms", "Hats", "Tags", "Stamps", "Reveals", "Emotes", "Titles", "Lights", "Scares", "Passes", "Free" }
local SLOT_OF = {
	Uniforms = "uniform", Hats = "hat", Tags = "tag", Stamps = "stamp", Reveals = "reveal", Emotes = "emote", Titles = "title",
	Lights = "flashlight", Scares = "scare",
}
local PASS_TEXT = {
	CuratorToolkit = "Six more changes for your turns as the Curator: Flicker, Gaze, Double, Forgery, Tilt and Drift.",
	VIPNightGuard = "Gold lanyard, VIP uniform, title and name colour, the VIP lounge, and 25% more Tickets.",
	DoubleTickets = "Twice the Tickets from every shift.",
	EmotePackDrama = "Six dramatic emotes.",
	ScareKit = "Adds the Jumpscare Trap to your turns as the Curator.",
	EarlyKeyWing2 = "Opens Wing 2 now. Friends in your server play it free.",
}
-- How an item that is not for sale is earned.
local EARNED = "Earned by playing: Guard Rank, logbook, streaks or the Night Pass."

local function colorOf(look: any): Color3
	return look.main or look.paper or look.color or Ui.GREY
end

local function cosmetic(id: string): Entry
	local item = Catalog.Cosmetics[id]
	local text = ""
	if not (item.robux or item.tickets) then
		text = if item.pass then `Comes with {Catalog.Passes[item.pass].name}.` else EARNED
	end
	return { key = id, kind = "cosmetic", name = item.name, detail = text, color = colorOf(item.look) }
end

local function entriesOf(name: string): { Entry }
	local list: { Entry } = {}
	if name == "Featured" then
		for _, id in string.split(Workspace:GetAttribute("Featured") :: string or "", ",") do
			if Catalog.Cosmetics[id] then
				table.insert(list, cosmetic(id))
			end
		end
		local bundle = Catalog.Bundles[Workspace:GetAttribute("Bundle") :: string or ""]
		if bundle then
			local names = {}
			for _, id in bundle.items do
				table.insert(names, Catalog.Cosmetics[id].name)
			end
			table.insert(list, 1, { key = Workspace:GetAttribute("Bundle") :: string, kind = "bundle", name = bundle.name, detail = `This week: {table.concat(names, ", ")}.`, color = Ui.GOLD })
		end
		local profile = ClientProfile.get()
		if profile and not profile.starterPackBought then
			table.insert(list, 1, { key = "StarterPack", kind = "product", name = "Starter Pack", detail = "New Hire vest, note and stamp, and 300 Tickets. Once per account.", color = Ui.GREEN })
		end
	elseif name == "Passes" then
		for key, pass in Catalog.Passes do
			if pass.onSale then
				table.insert(list, { key = key, kind = "pass", name = pass.name, detail = PASS_TEXT[key], color = Color3.fromRGB(120, 90, 170) })
			end
		end
		table.sort(list, function(a, b)
			return a.name < b.name
		end)
	elseif name ~= "Free" then
		for id, item in Catalog.Cosmetics do
			if item.slot == SLOT_OF[name] and (item.robux or item.tickets or ClientProfile.owns(id) or item.pass) then
				table.insert(list, cosmetic(id))
			end
		end
		-- Owned first, then Ticket items, then the rest, cheapest first.
		local function rank(entry: Entry): number
			local item = Catalog.Cosmetics[entry.key]
			return if ClientProfile.owns(entry.key) then 0 elseif item.tickets then item.tickets else 1000 + (item.robux or 1000)
		end
		table.sort(list, function(a, b)
			local ra, rb = rank(a), rank(b)
			return if ra == rb then a.key < b.key else ra < rb
		end)
	end
	return list
end

-- Preview -------------------------------------------------------------------------------------

local function guardView(parent: any, id: string)
	local character = Players.LocalPlayer.Character
	if not character then
		return
	end
	local wasArchivable = character.Archivable
	character.Archivable = true
	local copy = character:Clone()
	character.Archivable = wasArchivable
	for _, item in copy:GetDescendants() do
		if item:IsA("BasePart") then
			item.Anchored = true
		elseif item:IsA("LuaSourceContainer") or item:IsA("BillboardGui") then
			item:Destroy()
		end
	end
	local worn = Outfit.of(Players.LocalPlayer)
	local slot = Catalog.Cosmetics[id].slot;
	(worn :: any)[slot] = id
	Outfit.wear(copy, worn)
	for _, item in copy.Outfit:GetChildren() do
		(item :: BasePart).Anchored = true
	end
	local view = Ui.make("ViewportFrame", parent, {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Ambient = Color3.fromRGB(170, 165, 170), LightColor = Color3.fromRGB(255, 245, 230),
	})
	copy.Parent = view
	local centre = copy:GetPivot()
	local close = slot == "hat"
	local camera = Instance.new("Camera")
	camera.FieldOfView = 40
	camera.Parent = view
	view.CurrentCamera = camera
	spinning = {
		step = function(now)
			local target = centre * CFrame.new(0, if close then 1.2 else 0.1, 0)
			-- A narrow picture needs more distance to fit the shoulders.
			local size = view.AbsoluteSize
			local distance = (if close then 5 else 9.5) * math.clamp(0.75 * size.Y / math.max(size.X, 1), 1, 2.5)
			camera.CFrame = target * CFrame.Angles(0, math.sin(now * 0.8) * 1.1, 0) * CFrame.new(0, 0.6, -distance) * CFrame.Angles(math.rad(-4), math.pi, 0)
		end,
	}
end

local function preview(parent: any, entry: Entry)
	spinning = nil
	local item = Catalog.Cosmetics[entry.key]
	if not item then
		-- Passes and packs have no picture; what they contain matters more.
		Ui.label(parent, entry.detail, 14, { Position = UDim2.fromOffset(6, 0), Size = UDim2.new(1, -12, 1, 0), Font = Enum.Font.GothamMedium })
		return
	end
	local slot, look = item.slot, item.look
	if slot == "uniform" or slot == "hat" or slot == "flashlight" then
		guardView(parent, entry.key)
	elseif slot == "tag" then
		local me = Players.LocalPlayer
		local color = Config.GuardColors[me:GetAttribute(Config.Attribute.Slot) :: number or 1]
		local note = CosmeticArt.note(parent, entry.key, color, 80, me.UserId, me.DisplayName)
		note.AnchorPoint, note.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	elseif slot == "stamp" then
		CosmeticArt.stamp(parent, entry.key, 26)
	elseif slot == "emote" then
		local holder = Ui.make("Frame", parent, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0.9, 0, 0, 44), BackgroundTransparency = 1 })
		CosmeticArt.bubble(holder, look.text, Ui.PAPER)
	elseif slot == "title" then
		Ui.label(parent, Players.LocalPlayer.DisplayName, 20, { Position = UDim2.new(0, 0, 0.5, -26) })
		Ui.label(parent, look.text, 18, { Position = UDim2.new(0, 0, 0.5, 0), TextColor3 = look.color })
	elseif slot == "reveal" then
		Ui.label(parent, "It was... THIS ONE!", 16, { Size = UDim2.fromScale(1, 1) })
		CosmeticArt.reveal(parent, entry.key)
	elseif slot == "scare" then
		ScareArt.view(parent, entry.key)
	end
end

-- Friends in this server ----------------------------------------------------------------------

-- Opens a short list of the other guards; calls back with the chosen one's user id.
function ShopController.chooseFriend(title: string, callback: (number) -> ())
	local window = (Players.LocalPlayer :: any).PlayerGui.Menu.Window
	local old = window:FindFirstChild("FriendPicker")
	if old then
		old:Destroy()
	end
	local cover = Ui.make("TextButton", window, { Name = "FriendPicker", Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Ui.INK, BackgroundTransparency = 0.05, ZIndex = 30 })
	Ui.round(cover, 12)
	local scroll = Ui.scroll(cover, { Position = UDim2.fromOffset(12, 12), Size = UDim2.new(1, -24, 1, -24) })
	Ui.list(scroll, 6)
	Ui.label(scroll, title, 18, {})
	for _, player in Players:GetPlayers() do
		if player ~= Players.LocalPlayer then
			Ui.button(scroll, player.DisplayName, {}, function()
				cover:Destroy()
				callback(player.UserId)
			end)
		end
	end
	if #Players:GetPlayers() == 1 then
		Ui.label(scroll, "Gifts are for guards in the same server, and nobody else is here yet.", 15, { Font = Enum.Font.Gotham, AutomaticSize = Enum.AutomaticSize.Y })
	end
	Ui.button(scroll, "Cancel", { BackgroundTransparency = 0.4 }, function()
		cover:Destroy()
	end)
end

-- Page ----------------------------------------------------------------------------------------

local function isWorn(id: string): boolean
	local profile = ClientProfile.get()
	local slot = Catalog.Cosmetics[id].slot
	if slot == "emote" then
		return table.find(profile.equipped.emotes, id) ~= nil
	end
	return profile.equipped[slot] == id
end

local function isOwned(entry: Entry): boolean
	if entry.kind == "cosmetic" then
		return ClientProfile.owns(entry.key)
	elseif entry.kind == "pass" then
		return ClientProfile.hasPass(entry.key)
	elseif entry.kind == "bundle" then
		for _, id in Catalog.Bundles[entry.key].items do
			if not ClientProfile.owns(id) then
				return false
			end
		end
		return true
	end
	local profile = ClientProfile.get()
	return entry.key == "StarterPack" and profile ~= nil and profile.starterPackBought
end

local function showDetail()
	Ui.clear(detail.Buttons)
	local entry = chosen
	detail.Visible = entry ~= nil
	if not entry then
		return
	end
	detail.ItemName.Text = entry.name
	local item = Catalog.Cosmetics[entry.key]
	local owned = isOwned(entry)
	detail.Info.Text = if item and not owned then entry.detail else ""
	if owned and item then
		local worn = isWorn(entry.key)
		Ui.button(detail.Buttons, if worn then "Take off" else "Wear", { BackgroundColor3 = if worn then Ui.GREY else Ui.GREEN }, function()
			local slot = item.slot
			Net.get("Equip"):FireServer(slot, if slot ~= "emote" and isWorn(entry.key) then "None" else entry.key)
		end)
	elseif owned then
		Ui.label(detail.Buttons, "✓ Owned", 18, { Size = UDim2.new(1, 0, 0, 40) })
	elseif item and item.tickets then
		local profile = ClientProfile.get()
		local short = item.tickets - (if profile then profile.tickets else 0)
		Ui.button(detail.Buttons, if short > 0 then `{item.tickets} Tickets\n{short} to go` else `Buy: {item.tickets} Tickets`, {
			BackgroundColor3 = if short > 0 then Ui.GREY else Ui.GREEN, TextSize = 14,
		}, function()
			Net.get("ShopBuyWithTickets"):FireServer(entry.key)
		end)
	elseif not item or item.robux then
		Price.show(Ui.button(detail.Buttons, "", { BackgroundColor3 = Ui.GREEN }, function()
			Net.get("BuyRequest"):FireServer(entry.key)
		end), entry.key, "Buy")
	end
	if item and item.robux then
		Ui.button(detail.Buttons, "Gift", { LayoutOrder = 2 }, function()
			ShopController.chooseFriend(`Give {entry.name} to...`, function(userId)
				Net.get("BuyRequest"):FireServer(entry.key, userId)
			end)
		end)
	end
end

local function choose(entry: Entry?)
	chosen = entry
	Ui.clear(detail.Preview)
	if entry then
		preview(detail.Preview, entry)
	end
	showDetail()
end

local function freePage()
	local me = Players.LocalPlayer
	local plus = me :: any
	local ok, subscribed = pcall(function()
		return plus.HasRobloxSubscription
	end)
	Ui.label(grid, "Free stuff: play the Daily Shift, finish challenges and claim the free Night Pass track.", 14, { Font = Enum.Font.Gotham })
	if ok and subscribed then
		Ui.label(grid, "You have Roblox Plus: discounts apply here too.", 14, {})
	else
		Ui.button(grid, "Get Roblox Plus", { LayoutOrder = 2, TextSize = 14 }, function()
			pcall(MarketplaceService.PromptRobloxSubscriptionPurchase, MarketplaceService, me)
		end)
	end
	local ad = Catalog.RewardedAd
	if ad.enabled and Catalog.Products[ad.product].id > 0 then
		task.spawn(function()
			local found, result = pcall(AdService.GetAdAvailabilityNowAsync, AdService, Enum.AdFormat.RewardedVideo)
			if found and result.AdAvailabilityResult == Enum.AdAvailabilityResult.IsAvailable and category == "Free" then
				local button = Ui.button(grid, "Watch an ad: get 1 scare credit", { LayoutOrder = 3, TextSize = 14 }, function()
					Net.get("BuyRequest"):FireServer("RewardedAd")
				end)
				pcall(AdService.RegisterAdOpportunityAsync, AdService, button)
			end
		end)
	end
end

local function showGrid()
	Ui.clear(grid)
	for _, chip in chips:GetChildren() do
		if chip:IsA("TextButton") then
			chip.BackgroundColor3 = if chip.Name == category then Ui.GOLD else Ui.GREY
			chip.TextColor3 = if chip.Name == category then Ui.INK else Color3.new(1, 1, 1)
		end
	end
	if category == "Free" then
		freePage()
		return
	end
	for order, entry in entriesOf(category) do
		local card = Ui.button(grid, "", { Name = entry.key, LayoutOrder = order, BackgroundColor3 = Ui.CARD }, function()
			choose(entry)
		end)
		local swatch = Ui.make("Frame", card, { Position = UDim2.fromOffset(6, 6), Size = UDim2.new(0, 10, 1, -12), BackgroundColor3 = entry.color })
		Ui.round(swatch, 4)
		Ui.label(card, entry.name, 14, { Position = UDim2.fromOffset(22, 4), Size = UDim2.new(1, -26, 0, 34), TextXAlignment = Enum.TextXAlignment.Left })
		local item = Catalog.Cosmetics[entry.key]
		local owned = isOwned(entry)
		local line = Ui.label(card, "", 13, {
			Position = UDim2.new(0, 22, 1, -22), Size = UDim2.new(1, -26, 0, 18), Font = Enum.Font.GothamMedium, TextColor3 = Ui.GOLD,
			TextXAlignment = Enum.TextXAlignment.Left,
		})
		if owned then
			line.Text = if item and isWorn(entry.key) then "✓ Wearing" else "✓ Owned"
		elseif item and item.tickets then
			line.Text = `{item.tickets} Tickets`
		elseif item and not item.robux then
			line.Text = "With a pass"
		else
			Price.show(line, entry.key, "")
		end
	end
end

function ShopController.open(name: string?, key: string?)
	category = name or category
	MenuController.open("Shop")
	showGrid()
	for _, entry in entriesOf(category) do
		if entry.key == key then
			choose(entry)
		end
	end
end

local function buildPage(frame: any)
	page = frame
	chips = Ui.scroll(frame, {
		Name = "Chips", Size = UDim2.new(1, 0, 0, 44), ScrollingDirection = Enum.ScrollingDirection.X, AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollBarThickness = 3,
	})
	Ui.list(chips, 4, { FillDirection = Enum.FillDirection.Horizontal })
	for order, name in CATEGORIES do
		Ui.button(chips, name, { Name = name, LayoutOrder = order, Size = UDim2.fromOffset(78, 38), TextSize = 13 }, function()
			category = name
			showGrid()
			choose(entriesOf(name)[1])
		end)
	end
	grid = Ui.scroll(frame, { Name = "Grid" })
	Ui.make("UIGridLayout", grid, { CellSize = UDim2.new(0.5, -8, 0, 62), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder })
	detail = Ui.make("Frame", frame, { Name = "Detail", BackgroundColor3 = Ui.CARD, Visible = false })
	Ui.round(detail, 10)
	Ui.make("Frame", detail, { Name = "Preview", Position = UDim2.fromOffset(6, 6), BackgroundColor3 = Color3.fromRGB(85, 80, 95), ClipsDescendants = true })
	Ui.label(detail, "", 16, { Name = "ItemName", TextColor3 = Ui.GOLD })
	Ui.label(detail, "", 13, { Name = "Info", Font = Enum.Font.Gotham, TextYAlignment = Enum.TextYAlignment.Top })
	local buttons = Ui.make("Frame", detail, { Name = "Buttons", BackgroundTransparency = 1 })
	Ui.list(buttons, 4, { VerticalAlignment = Enum.VerticalAlignment.Bottom })

	-- Side by side when wide; on an upright phone the details sit below the items.
	local function place()
		local wide = frame.AbsoluteSize.X >= 480
		grid.Position = UDim2.fromOffset(0, 48)
		grid.Size = if wide then UDim2.new(0.56, -6, 1, -48) else UDim2.new(1, 0, 0.5, -52)
		detail.Position = if wide then UDim2.new(0.56, 0, 0, 48) else UDim2.fromScale(0, 0.5)
		detail.Size = if wide then UDim2.new(0.44, 0, 1, -48) else UDim2.fromScale(1, 0.5)
		local tall = wide and frame.AbsoluteSize.Y >= 400 -- room for the picture on top
		local x, y = if tall then 0 else 0.48, if tall then 0.55 else 0
		detail.Preview.Size = if tall then UDim2.new(1, -12, 0.55, -8) else UDim2.new(0.48, -8, 1, -12)
		detail.ItemName.Position, detail.ItemName.Size = UDim2.new(x, 2, y, 4), UDim2.new(1 - x, -6, 0, 38)
		detail.Info.Position, detail.Info.Size = UDim2.new(x, 2, y, 44), UDim2.new(1 - x, -6, 1 - y, -140)
		detail.Buttons.Position, detail.Buttons.Size = UDim2.new(x, 2, 1, -98), UDim2.new(1 - x, -8, 0, 92)
	end
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	place()

	local function refresh()
		if frame.Visible then
			showGrid()
			showDetail()
		end
	end
	ClientProfile.onChange(refresh)
	frame:GetPropertyChangedSignal("Visible"):Connect(refresh)
	Players.LocalPlayer.AttributeChanged:Connect(function(name)
		if string.sub(name, 1, 5) == "Pass_" then
			refresh()
		end
	end)
	Workspace:GetAttributeChangedSignal("Featured"):Connect(refresh)
	RunService.RenderStepped:Connect(function()
		if spinning and frame.Visible then
			spinning.step(os.clock())
		end
	end)
	showGrid()
	choose(entriesOf(category)[1])
end

function ShopController.Init(modules: { [string]: any })
	MenuController = modules.MenuController
end

function ShopController.Start()
	MenuController.addPage("Shop", buildPage)
end

return ShopController
