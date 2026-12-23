--!strict
-- The one window that holds the shop, Night Pass, Daily Shift, logbook, scares and settings. It only
-- ever opens because the player asked. Pages are built the first time they are shown.
-- `Page` on a ProximityPrompt tagged MenuPrompt opens that page.

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Progression = require(ReplicatedStorage:WaitForChild("Progression"))
local Rewards = require(ReplicatedStorage:WaitForChild("Rewards"))
local ClientProfile = require(script.Parent.Parent:WaitForChild("ClientProfile"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))

local MenuController = {}

local InputController: any
local gui: any
local hud: any
local builders: { [string]: (any) -> () } = {}
local built: { [string]: boolean } = {}
local current: string? = nil

function MenuController.addPage(name: string, build: (page: any) -> ())
	builders[name] = build
end

function MenuController.isOpen(): boolean
	return gui.Enabled
end

function MenuController.open(name: string)
	local pages = gui.Window.Pages
	if not built[name] then
		built[name] = true
		builders[name](pages[name])
	end
	for _, page in pages:GetChildren() do
		if page:IsA("GuiObject") then
			page.Visible = page.Name == name
		end
	end
	for _, tab in gui.Window.Tabs:GetChildren() do
		if tab:IsA("TextButton") then
			tab.BackgroundColor3 = if tab.Name == name then Ui.GOLD else Ui.GREY
			tab.TextColor3 = if tab.Name == name then Ui.INK else Color3.new(1, 1, 1)
		end
	end
	current = name
	hud.EmoteWheel.Visible = false
	InputController.setMenuOpen("EmoteWheel", false)
	gui.Enabled = true
	InputController.setMenuOpen("Menu", true)
	if InputController.isGamepad() then
		GuiService.SelectedObject = gui.Window.Tabs[name]
	end
end

function MenuController.close()
	if not gui.Enabled then
		return
	end
	gui.Enabled = false
	InputController.setMenuOpen("Menu", false)
	for _, page in gui.Window.Pages:GetChildren() do
		if page:IsA("GuiObject") then
			page.Visible = false -- pages stop refreshing while hidden
		end
	end
	local focused = GuiService.SelectedObject
	if focused and focused:IsDescendantOf(gui) then
		local results = (Players.LocalPlayer :: any).PlayerGui.Results
		GuiService.SelectedObject = if results.Enabled then results.Panel.Buttons.PlayAgain else nil
	end
end

function MenuController.toggle(name: string)
	if gui.Enabled and current == name then
		MenuController.close()
	else
		MenuController.open(name)
	end
end

-- One row of tabs on a wide screen; on an upright phone the tabs get their own row.
local function place()
	local window = gui.Window
	local wide = window.AbsoluteSize.X >= 600
	local top = if wide then 50 else 96
	window.Tabs.Position = UDim2.fromOffset(0, if wide then 0 else 48)
	window.Tabs.Size = if wide then UDim2.new(1, -216, 0, 44) else UDim2.new(1, 0, 0, 42)
	window.Top.Position = UDim2.fromScale(1, 0)
	window.Top.Size = if wide then UDim2.fromOffset(210, 44) else UDim2.new(1, 0, 0, 44)
	window.Pages.Position = UDim2.fromOffset(0, top)
	window.Pages.Size = UDim2.new(1, 0, 1, -top)
end

local function showHeader(profile: any)
	local top = gui.Window.Top
	local cost = Progression.rankCost(profile.rank)
	top.Rank.Text = if profile.rank >= Rewards.MaxRank then `Rank {profile.rank}` else `Rank {profile.rank}  ·  {profile.xp}/{cost} XP`
	top.Tickets.Text = `{profile.tickets} Tickets`
end

function MenuController.Init(modules: { [string]: any })
	InputController = modules.InputController
	local playerGui = (Players.LocalPlayer :: any):WaitForChild("PlayerGui")
	gui = playerGui:WaitForChild("Menu")
	hud = playerGui:WaitForChild("HUD")
end

function MenuController.Start()
	ClientProfile.onChange(showHeader)
	gui.Window:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	place()
	for _, tab in gui.Window.Tabs:GetChildren() do
		if tab:IsA("TextButton") then
			tab.Activated:Connect(function()
				MenuController.open(tab.Name)
			end)
		end
	end
	gui.Window.Top.Close.Activated:Connect(MenuController.close)
	hud.ShopButton.Activated:Connect(function()
		MenuController.toggle("Shop")
	end)
	hud.LogButton.Activated:Connect(function()
		MenuController.toggle("Logbook")
	end)
	InputController.onPressed("Logbook", function()
		MenuController.open("Logbook")
	end)
	InputController.onPressed("Close", MenuController.close)
	InputController.onPressed("CloseLogbook", MenuController.close)

	-- The boards and the mirror in the Break Room.
	local function watch(prompt: Instance)
		(prompt :: ProximityPrompt).Triggered:Connect(function()
			MenuController.open(prompt:GetAttribute("Page") :: string)
		end)
	end
	CollectionService:GetInstanceAddedSignal("MenuPrompt"):Connect(watch)
	for _, prompt in CollectionService:GetTagged("MenuPrompt") do
		watch(prompt)
	end
end

return MenuController
