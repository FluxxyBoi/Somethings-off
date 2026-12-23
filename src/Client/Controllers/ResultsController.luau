--!strict
-- End of a match: outcome, everyone's points and awards, and the vote for what to play next.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")
local Workspace = game:GetService("Workspace")

local Catalog = require(ReplicatedStorage:WaitForChild("Catalog"))
local Net = require(ReplicatedStorage:WaitForChild("Net"))
local Progression = require(ReplicatedStorage:WaitForChild("Progression"))
local Price = require(script.Parent.Parent:WaitForChild("Price"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))

local ResultsController = {}

local GOLD, PAPER = Ui.GOLD, Ui.PAPER

local gui: any
local HUDController: any
local InputController: any
local LogbookController: any
local MenuController: any
local ShopController: any
local choice: string? = nil
local canSwap = false

local function addRow(order: number, text: string, color: Color3)
	local row = gui.Panel.Rows.Template:Clone()
	row.Name = "Row" .. order
	row.LayoutOrder = order
	row.Text = text
	row.TextColor3 = color
	row.Visible = true
	row.Parent = gui.Panel.Rows
end

local function refreshButtons()
	local buttons = gui.Panel.Buttons
	buttons.PlayAgain.Text = if choice == "NightShift" then "✓ Play again" else "Play again"
	buttons.SwapShift.Text = if choice == "SwapShift" then "✓ Swap Shift" else "Swap Shift"
	buttons.DailyShift.Text = if choice == "DailyShift" then "✓ Daily Shift" else "Daily Shift"
	buttons.SwapShift.Active = canSwap
	buttons.SwapShift.Selectable = canSwap
	buttons.SwapShift.BackgroundTransparency = if canSwap then 0 else 0.7
	buttons.SwapShift.TextTransparency = if canSwap then 0 else 0.5
end

-- One suggestion, in the list with everything else: no pop-up, no countdown.
local function addOffer(order: number, offer: { kind: string, key: string })
	local _, entry = Catalog.lookup(offer.key)
	local item = Catalog.Cosmetics[offer.key]
	if not entry and not item then
		return
	end
	local card = Ui.make("Frame", gui.Panel.Rows, { Name = "Offer", LayoutOrder = order, Size = UDim2.new(1, -12, 0, 50), BackgroundColor3 = Ui.CARD })
	Ui.round(card, 8)
	local name = if item then item.name else (entry :: any).name
	Ui.label(card, name, 16, { Position = UDim2.fromOffset(10, 3), Size = UDim2.new(1, -170, 1, -6), TextXAlignment = Enum.TextXAlignment.Left })
	local button = Ui.button(card, "", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(150, 44), TextSize = 15 }, function()
		if offer.kind == "nightpass" then
			MenuController.open("Pass")
		else
			ShopController.open("Featured", offer.key)
		end
	end)
	if item and item.tickets then
		button.Text = `See it: {item.tickets} Tickets`
	else
		Price.show(button, offer.key, "See it")
	end
end

local function show(data: any)
	local panel = gui.Panel
	local swap = data.mode == "SwapShift"
	if swap then
		panel.Outcome.Text = "Swap Shift over!"
		panel.Summary.Text = if data.rows[1] then `Sharpest eye: {data.rows[1].name}` else ""
	elseif data.mode == "DailyShift" and data.daily then
		panel.Outcome.Text = if data.won then "Daily Shift done!" else "Daily Shift: fired!"
		panel.Summary.Text = LogbookController.gridText(data.daily.grid)
			.. (if data.daily.scored then `  Streak: {data.daily.streak}` else "  Practice: only today's first try counts")
	else
		panel.Outcome.Text = if data.won then "Sunrise! You made it." else "You're fired!"
		panel.Summary.Text = `Reached {HUDController.clockText(data.correctLoops)} with {data.strikes} of 3 strikes`
	end
	for _, child in panel.Rows:GetChildren() do
		if child:IsA("GuiObject") and child.Name ~= "Template" then
			child:Destroy()
		end
	end
	local order = 0
	local function add(text: string, color: Color3)
		order += 1
		addRow(order, text, color)
	end
	if data.rank then
		local cost = Progression.rankCost(data.rank)
		add(`Rank {data.rank}   +{data.xp} XP   +{data.tickets} Tickets`, GOLD)
		order += 1
		Ui.bar(panel.Rows, { LayoutOrder = order, Size = UDim2.new(1, -12, 0, 10) })(data.rankXp / cost)
	end
	for _, row in data.rows do
		local accuracy = if row.votes > 0 then `{math.round(100 * row.correct / row.votes)}% right` else "no votes"
		local awards = if #row.awards > 0 then `  {table.concat(row.awards, ", ")}` else ""
		add(`{row.name}: {row.points} pts, {accuracy}{awards}`, if row.userId == Players.LocalPlayer.UserId then GOLD else PAPER)
	end
	if data.walkedPast then
		add(`Walked Right Past It: {data.walkedPast}`, PAPER)
	end
	if #data.newFinds > 0 then
		add(`You found: {table.concat(data.newFinds, ", ")}`, PAPER)
	end
	for _, notice in data.notices do
		add(notice, PAPER)
	end
	if data.offer then
		addOffer(order + 1, data.offer)
	end
	panel.Rows.CanvasPosition = Vector2.zero
	choice = nil
	gui.Enabled = true
	if InputController.isGamepad() then
		GuiService.SelectedObject = panel.Buttons.PlayAgain
	end
end

local function choose(mode: string)
	choice = mode
	refreshButtons()
	Net.get("ModeVote"):FireServer(mode)
end

function ResultsController.Init(modules: { [string]: any })
	HUDController = modules.HUDController
	InputController = modules.InputController
	LogbookController = modules.LogbookController
	MenuController = modules.MenuController
	ShopController = modules.ShopController
	gui = (Players.LocalPlayer :: any):WaitForChild("PlayerGui"):WaitForChild("Results")
end

function ResultsController.Start()
	Net.onClient("ResultsData", show)
	local endsAt: number? = nil
	Net.onClient("StateUpdate", function(state)
		canSwap = state.players >= 2
		endsAt = if state.phase == "ModeVote" then state.timerEndsAt else nil
		if state.phase ~= "Results" and state.phase ~= "ModeVote" then
			gui.Enabled = false
			local focused = GuiService.SelectedObject
			if focused and focused:IsDescendantOf(gui) then
				GuiService.SelectedObject = nil
			end
		end
		refreshButtons()
	end)
	task.spawn(function()
		while true do
			task.wait(0.2)
			local left = if endsAt then math.max(0, math.ceil(endsAt - Workspace:GetServerTimeNow())) else nil
			local rows = gui.Panel.Rows :: ScrollingFrame
			local below = rows.AbsoluteCanvasSize.Y - rows.CanvasPosition.Y - rows.AbsoluteWindowSize.Y
			local text = if left then `Next shift in {left}` else "What next?"
			gui.Panel.More.Next.Text = if below > 4 then `▼ Scroll for more\n{text}` else text
		end
	end)
	local buttons = gui.Panel.Buttons
	buttons.PlayAgain.Activated:Connect(function()
		choose("NightShift")
	end)
	buttons.SwapShift.Activated:Connect(function()
		if canSwap then
			choose("SwapShift")
		end
	end)
	buttons.DailyShift.Activated:Connect(function()
		choose("DailyShift")
	end)
	gui.Panel.More.Shop.Activated:Connect(function()
		ShopController.open("Featured")
	end)
	gui.Panel.More.Invite.Activated:Connect(function()
		local ok, allowed = pcall(SocialService.CanSendGameInviteAsync, SocialService, Players.LocalPlayer)
		if ok and allowed then
			pcall(SocialService.PromptGameInvite, SocialService, Players.LocalPlayer)
		end
	end)
end

return ResultsController
