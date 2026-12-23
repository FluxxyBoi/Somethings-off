--!strict
-- The Curator's menu in Swap Shift: pick an exhibit, then a change. It mirrors the server's rules
-- so unfair choices are greyed out; the server checks everything again.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local CuratorMenu = require(ReplicatedStorage:WaitForChild("CuratorMenu"))
local Net = require(ReplicatedStorage:WaitForChild("Net"))
local ExhibitPicker = require(script.Parent.Parent:WaitForChild("ExhibitPicker"))

local CuratorController = {}

local PICK_DISTANCE = 40

local InputController: any
local gui: any
local highlight: Highlight
local active = false
local selected: Model? = nil
local step = "change" -- what the menu asks for: "change", "colour", or "partner" for Swap
local status = { left = 0, canFinish = false }

local function listOf(model: Model, attribute: string): { string }
	local text = model:GetAttribute(attribute)
	return if type(text) == "string" and text ~= "" then string.split(text, ",") else {}
end

local function hasPassFor(item: CuratorMenu.Item): boolean
	return item.pass == nil or Players.LocalPlayer:GetAttribute("Pass_" .. item.pass) == true
end

local function options(model: Model): { string }
	local list = {}
	for _, id in listOf(model, Config.Attribute.CuratorOptions) do
		local item = CuratorMenu.get(id)
		if item and hasPassFor(item) then
			table.insert(list, id)
		end
	end
	return list
end

local function setUsable(button: any, usable: boolean)
	button.Active = usable
	button.AutoButtonColor = usable
	button.Selectable = usable
	button.BackgroundTransparency = if usable then 0 else 0.7
	button.TextTransparency = if usable then 0 else 0.6
end

-- Bigger menus, with the Toolkit or the Scare Kit, get narrower buttons on a wide screen, so that
-- the panel never covers much of the gallery.
local function fit()
	local shown = 1 -- Paint
	for _, item in CuratorMenu.items do
		if not item.color and hasPassFor(item) then
			shown += 1
		end
	end
	local width = gui.Panel.AbsoluteSize.X
	local columns = if shown > 10 and width >= 420 then 7 else 5
	local rows = math.ceil(shown / columns)
	gui.Panel.Changes.Size = UDim2.new(1, 0, 0, rows * 48 - 4)
	gui.Panel.Changes.UIGridLayout.CellSize = UDim2.new(1 / columns, -4, 0, 44)
end

local function refresh()
	local panel = gui.Panel
	local list = if selected then options(selected) else {}
	highlight.Adornee = selected
	highlight.Enabled = selected ~= nil
	panel.Header.Help.Text = if status.left == 0
		then "No changes left. Press Done."
		elseif step == "partner" then "Pick the exhibit to swap it with"
		elseif step == "colour" then "Pick a colour"
		elseif selected then `Change this exhibit ({status.left} left)`
		else `Pick an exhibit to change ({status.left} left)`
	-- Hidden while picking, to keep small screens clear.
	panel.Changes.Visible = selected ~= nil and status.left > 0 and step == "change"
	panel.Colours.Visible = selected ~= nil and status.left > 0 and step == "colour"
	local canPaint = false
	for _, item in CuratorMenu.items do
		local usable = status.left > 0 and table.find(list, item.id) ~= nil
		local button = if item.color then panel.Colours[item.id] else panel.Changes[item.id]
		setUsable(button, usable)
		button.Visible = hasPassFor(item)
		canPaint = canPaint or (usable and item.color ~= nil)
	end
	setUsable(panel.Changes.Paint, canPaint)
	local done = panel.Header.Done
	done.Active = status.canFinish
	done.BackgroundTransparency = if status.canFinish then 0 else 0.7
	done.Text = if status.left == Config.Curator.maxChanges and status.canFinish then "Bluff: change nothing" else "Done"
	fit()
end

local function onState(state: any)
	local wasActive = active
	active = state.role == "curator" and state.phase == "Curate"
	gui.Enabled = active
	if active and state.curating then
		if not wasActive or state.curating.left ~= status.left then
			selected = nil
			step = "change"
		end
		status = state.curating
		refresh()
	elseif wasActive then
		selected = nil
		highlight.Enabled = false
	end
end

-- On an upright phone the panel would cover the walking stick, so it sits above it.
local function place()
	local size = (Workspace.CurrentCamera :: Camera).ViewportSize
	local upright = size.X < size.Y and InputController.isTouch()
	gui.Panel.Position = UDim2.new(0.5, 0, 1, if upright then -150 else -6)
end

-- Everyone sees the Curator as a ghost while the others search.
local function watchGhost(player: Player)
	local glow: Highlight? = nil
	local function update()
		if glow then
			glow:Destroy()
			glow = nil
		end
		if player:GetAttribute(Config.Attribute.Ghost) and player.Character then
			local created = Instance.new("Highlight")
			created.FillColor = Color3.fromRGB(150, 220, 255)
			created.FillTransparency = 0.35
			created.OutlineTransparency = 0.6
			created.DepthMode = Enum.HighlightDepthMode.Occluded
			created.Parent = player.Character
			glow = created
		end
	end
	player:GetAttributeChangedSignal(Config.Attribute.Ghost):Connect(update)
	player.CharacterAdded:Connect(update)
	update()
end

function CuratorController.Init(modules: { [string]: any })
	InputController = modules.InputController
	gui = (Players.LocalPlayer :: any):WaitForChild("PlayerGui"):WaitForChild("Curator")
	highlight = Instance.new("Highlight")
	highlight.FillTransparency = 1 -- a tint would look like paint
	highlight.OutlineColor = Color3.fromRGB(255, 205, 90)
	highlight.Enabled = false
	highlight.Parent = Workspace
end

function CuratorController.Start()
	Net.onClient("StateUpdate", onState)
	InputController.onDeviceChanged(place)
	;(Workspace.CurrentCamera :: Camera):GetPropertyChangedSignal("ViewportSize"):Connect(place)
	InputController.onPoint("Tag", function(point)
		if not active then
			return
		end
		local first = selected
		if step == "partner" and first then
			local partners = listOf(first, Config.Attribute.SwapWith)
			local partner = ExhibitPicker.at(point, PICK_DISTANCE, function(model)
				return table.find(partners, model:GetAttribute(Config.Attribute.ExhibitId) :: string) ~= nil
			end)
			step = "change"
			if partner then
				Net.get("CuratorApply"):FireServer("Swap", {
					first:GetAttribute(Config.Attribute.ExhibitId),
					partner:GetAttribute(Config.Attribute.ExhibitId),
				})
			end
		else
			step = "change"
			selected = ExhibitPicker.at(point, PICK_DISTANCE, function(model)
				return #options(model) > 0
			end)
		end
		refresh()
	end)
	for _, item in CuratorMenu.items do
		local button = if item.color then gui.Panel.Colours[item.id] else gui.Panel.Changes[item.id]
		button.Activated:Connect(function()
			if not active or not selected or not table.find(options(selected), item.id) then
				return
			elseif item.id == "Swap" then
				step = "partner"
				refresh()
			else
				Net.get("CuratorApply"):FireServer(item.id, { selected:GetAttribute(Config.Attribute.ExhibitId) })
			end
		end)
	end
	gui.Panel.Changes.Paint.Activated:Connect(function()
		if active and selected and gui.Panel.Changes.Paint.Active then
			step = "colour"
			refresh()
		end
	end)
	gui.Panel.Colours.Back.Activated:Connect(function()
		step = "change"
		refresh()
	end)
	gui.Panel.Header.Done.Activated:Connect(function()
		if active and status.canFinish then
			Net.get("CuratorApply"):FireServer("Done", {})
		end
	end)
	Players.PlayerAdded:Connect(watchGhost)
	for _, player in Players:GetPlayers() do
		watchGhost(player)
	end
end

return CuratorController
