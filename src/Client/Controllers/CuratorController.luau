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
local status = { left = 0, canFinish = false }

local function options(model: Model): { string }
	local text = model:GetAttribute(Config.Attribute.CuratorOptions)
	return if type(text) == "string" and text ~= "" then string.split(text, ",") else {}
end

local function refresh()
	local panel = gui.Panel
	local list = if selected then options(selected) else {}
	highlight.Adornee = selected
	highlight.Enabled = selected ~= nil
	panel.Help.Text = if status.left == 0
		then "No changes left. Press Done."
		elseif selected then `Change this exhibit ({status.left} left)`
		else `Pick an exhibit to change ({status.left} left)`
	panel.Changes.Visible = selected ~= nil and status.left > 0 -- keep small screens clear while picking
	for _, item in CuratorMenu.items do
		local button = panel.Changes[item.id]
		local usable = status.left > 0 and table.find(list, item.id) ~= nil
		button.Active = usable
		button.AutoButtonColor = usable
		button.Selectable = usable
		button.BackgroundTransparency = if usable then 0 else 0.7
		button.TextTransparency = if usable then 0 else 0.6
	end
	panel.Done.Active = status.canFinish
	panel.Done.BackgroundTransparency = if status.canFinish then 0 else 0.7
	panel.Done.Text = if status.left == Config.Curator.maxChanges and status.canFinish then "Done (bluff: change nothing)" else "Done"
end

local function onState(state: any)
	local wasActive = active
	active = state.role == "curator" and state.phase == "Curate"
	gui.Enabled = active
	if active and state.curating then
		if not wasActive or state.curating.left ~= status.left then
			selected = nil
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
	highlight.FillTransparency = 0.7
	highlight.OutlineColor = Color3.fromRGB(255, 205, 90)
	highlight.Enabled = false
	highlight.Parent = Workspace
end

function CuratorController.Start()
	Net.onClient("StateUpdate", onState)
	InputController.onDeviceChanged(place)
	;(Workspace.CurrentCamera :: Camera):GetPropertyChangedSignal("ViewportSize"):Connect(place)
	InputController.onPoint("Tag", function(point)
		if active then
			selected = ExhibitPicker.at(point, PICK_DISTANCE, function(model)
				return #options(model) > 0
			end)
			refresh()
		end
	end)
	for _, item in CuratorMenu.items do
		gui.Panel.Changes[item.id].Activated:Connect(function()
			if active and selected and table.find(options(selected), item.id) then
				Net.get("CuratorApply"):FireServer(item.id, { selected:GetAttribute(Config.Attribute.ExhibitId) })
			end
		end)
	end
	gui.Panel.Done.Activated:Connect(function()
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
