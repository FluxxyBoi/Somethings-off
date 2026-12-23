--!strict
-- End of a match: outcome, everyone's points and awards, and the vote for what to play next.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")
local Workspace = game:GetService("Workspace")

local Net = require(ReplicatedStorage:WaitForChild("Net"))

local ResultsController = {}

local GOLD, PAPER = Color3.fromRGB(255, 205, 90), Color3.fromRGB(245, 238, 222)

local gui: any
local HUDController: any
local InputController: any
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
	buttons.SwapShift.Active = canSwap
	buttons.SwapShift.Selectable = canSwap
	buttons.SwapShift.BackgroundTransparency = if canSwap then 0 else 0.7
	buttons.SwapShift.TextTransparency = if canSwap then 0 else 0.5
end

local function show(data: any)
	local panel = gui.Panel
	local swap = data.mode == "SwapShift"
	if swap then
		panel.Outcome.Text = "Swap Shift over!"
		panel.Summary.Text = if data.rows[1] then `Sharpest eye: {data.rows[1].name}` else ""
	else
		panel.Outcome.Text = if data.won then "Sunrise! You made it." else "You're fired!"
		panel.Summary.Text = `Reached {HUDController.clockText(data.correctLoops)} with {data.strikes} of 3 strikes`
	end
	for _, child in panel.Rows:GetChildren() do
		if child:IsA("TextLabel") and child.Name ~= "Template" then
			child:Destroy()
		end
	end
	local order = 0
	local function add(text: string, color: Color3)
		order += 1
		addRow(order, text, color)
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
			gui.Panel.Next.Text = if below > 4 then `▼ Scroll for more    {text}` else text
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
	buttons.Invite.Activated:Connect(function()
		local ok, allowed = pcall(SocialService.CanSendGameInviteAsync, SocialService, Players.LocalPlayer)
		if ok and allowed then
			pcall(SocialService.PromptGameInvite, SocialService, Players.LocalPlayer)
		end
	end)
end

return ResultsController
