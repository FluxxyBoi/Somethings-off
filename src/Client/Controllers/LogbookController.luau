--!strict
-- Two pages: the logbook, with silhouettes for what is still missing, and the Daily Shift card with
-- the streak, friends' results and this week's challenges.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local AnomalyDefs = require(ReplicatedStorage:WaitForChild("AnomalyDefs"))
local Catalog = require(ReplicatedStorage:WaitForChild("Catalog"))
local Net = require(ReplicatedStorage:WaitForChild("Net"))
local Progression = require(ReplicatedStorage:WaitForChild("Progression"))
local Rewards = require(ReplicatedStorage:WaitForChild("Rewards"))
local ClientProfile = require(script.Parent.Parent:WaitForChild("ClientProfile"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))

local LogbookController = {}

local MenuController: any
local board: any = nil -- the last friends board from the server

local ROOM_NAMES = {
	PortraitHall = "Portrait Hall", SculptureCourt = "Sculpture Court", NaturalHistory = "Natural History", GiftShop = "Gift Shop",
	DecisionHall = "Decision Hall",
}

local function rewardText(reward: Rewards.Reward): string
	local parts = {}
	if reward.tickets then
		table.insert(parts, `{reward.tickets} Tickets`)
	end
	for _, id in reward.items or {} do
		table.insert(parts, Catalog.Cosmetics[id].name)
	end
	return table.concat(parts, " + ")
end

-- "110-1" as marks that differ in shape, not only in colour.
function LogbookController.gridText(grid: string): string
	return (string.gsub(grid, ".", { ["1"] = "■ ", ["0"] = "× ", ["-"] = "– " }))
end

local function buildLogbook(page: any)
	local defs = AnomalyDefs.all()
	local scroll = Ui.scroll(page, {})
	Ui.list(scroll, 8)
	local head = Ui.label(scroll, "", 18, { LayoutOrder = 1 })
	local steps = Ui.label(scroll, "", 14, { LayoutOrder = 2, Font = Enum.Font.Gotham, AutomaticSize = Enum.AutomaticSize.Y })
	local grid = Ui.make("Frame", scroll, { LayoutOrder = 3, BackgroundTransparency = 1, Size = UDim2.new(1, -10, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
	Ui.make("UIGridLayout", grid, { CellSize = UDim2.new(0, 158, 0, 62), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center })
	local cards = {}
	for index, def in defs do
		local card = Ui.make("Frame", grid, { LayoutOrder = index, BackgroundColor3 = Ui.CARD })
		Ui.round(card, 8)
		cards[def.id] = {
			frame = card,
			name = Ui.label(card, "", 15, { Position = UDim2.fromOffset(4, 6), Size = UDim2.new(1, -8, 0, 32) }),
			room = Ui.label(card, ROOM_NAMES[def.room] or def.room, 12, { Position = UDim2.new(0, 4, 1, -20), Size = UDim2.new(1, -8, 0, 16), Font = Enum.Font.Gotham }),
		}
	end
	local function refresh()
		local profile = ClientProfile.get()
		if not profile then
			return
		end
		local count = 0
		for _, def in defs do
			local known = profile.logbook[def.id] ~= nil
			count += if known then 1 else 0
			local card = cards[def.id]
			card.name.Text = if known then def.logName else "?"
			card.name.TextColor3 = if known then Ui.GOLD else Color3.fromRGB(120, 116, 130)
			card.frame.BackgroundTransparency = if known then 0 else 0.5
		end
		head.Text = `Main Gallery: {count}/{#defs} found`
		local lines = {}
		for _, step in Rewards.Logbook do
			local need = math.ceil(step.share * #defs)
			table.insert(lines, `{if count >= need then "✓" else "○"} {need}: {rewardText(step.reward)}`)
		end
		steps.Text = table.concat(lines, "     ")
	end
	ClientProfile.onChange(refresh)
	refresh()
end

local function buildDaily(page: any)
	local scroll = Ui.scroll(page, {})
	Ui.list(scroll, 6)
	local title = Ui.label(scroll, "", 20, { LayoutOrder = 1, TextColor3 = Ui.GOLD })
	local grid = Ui.label(scroll, "", 26, { LayoutOrder = 2 })
	local detail = Ui.label(scroll, "", 15, { LayoutOrder = 3, Font = Enum.Font.Gotham, AutomaticSize = Enum.AutomaticSize.Y })
	local friends = Ui.make("Frame", scroll, { LayoutOrder = 4, BackgroundTransparency = 1, Size = UDim2.new(1, -10, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
	Ui.list(friends, 2)
	Ui.label(scroll, "This week's challenges", 17, { LayoutOrder = 5, TextColor3 = Ui.GOLD })
	local challenges = Ui.make("Frame", scroll, { LayoutOrder = 6, BackgroundTransparency = 1, Size = UDim2.new(1, -10, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
	Ui.list(challenges, 4)

	local function refresh()
		local profile = ClientProfile.get()
		if not page.Visible or not profile then
			return
		end
		local day = Workspace:GetServerTimeNow() // 86400
		local daily = profile.daily
		local result = daily.todayResult
		local done = result ~= nil and result.day == day
		title.Text = if done then `Daily Shift: {result.points} points` else "Daily Shift: not played yet"
		grid.Text = if done then LogbookController.gridText(result.grid) else "□ □ □ □ □ □"
		local nextStep = "every reward won"
		for _, days in { 3, 7, 14, 30 } do
			if not profile.milestones[`streak_{days}`] then
				nextStep = `next reward at {days} days: {rewardText(Rewards.Streak[days])}`
				break
			end
		end
		detail.Text = `Streak: {daily.streak} {if daily.streak == 1 then "day" else "days"}, {nextStep}`
			.. (if done then "" else "\nThe same shift for everyone today. Vote for it on the results screen. Your first try counts.")
		Ui.clear(friends)
		if board and board.day == day and #board.rows > 1 then
			for place, row in board.rows do
				local label = Ui.label(friends, `{place}.  ...  {row.points} pts`, 15, { LayoutOrder = place, Size = UDim2.new(1, 0, 0, 20) })
				task.spawn(function()
					local ok, name = pcall(Players.GetNameFromUserIdAsync, Players, row.userId)
					if ok and label.Parent then
						label.Text = `{place}.  {name}  {row.points} pts`
					end
				end)
			end
		end
		Ui.clear(challenges)
		local week = Progression.weekNumber(day)
		for order, challenge in Progression.weeklyChallenges(week) do
			local count = if profile.weekly.week == week then profile.weekly.counts[challenge.id] or 0 else 0
			local card = Ui.make("Frame", challenges, { LayoutOrder = order, Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Ui.CARD })
			Ui.round(card, 8)
			Ui.label(card, `{if count >= challenge.goal then "✓ " else ""}{challenge.text}  ({count}/{challenge.goal})`, 14, { Position = UDim2.fromOffset(8, 2) })
			Ui.bar(card, { Position = UDim2.new(0, 10, 1, -13), Size = UDim2.new(1, -20, 0, 8) })(count / challenge.goal)
		end
	end
	ClientProfile.onChange(refresh)
	Net.onClient("DailyBoard", refresh)
	page:GetPropertyChangedSignal("Visible"):Connect(refresh)
	refresh()
end

function LogbookController.Init(modules: { [string]: any })
	MenuController = modules.MenuController
end

function LogbookController.Start()
	Net.onClient("DailyBoard", function(data)
		board = data
	end)
	MenuController.addPage("Logbook", buildLogbook)
	MenuController.addPage("Daily", buildDaily)
end

return LogbookController
