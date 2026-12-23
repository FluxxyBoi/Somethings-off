--!strict
-- Tags, pings and emotes on this client: sends requests, draws what the server reports.

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Net = require(ReplicatedStorage:WaitForChild("Net"))
local Catalog = require(ReplicatedStorage:WaitForChild("Catalog"))
local ClientProfile = require(script.Parent.Parent:WaitForChild("ClientProfile"))
local CosmeticArt = require(script.Parent.Parent:WaitForChild("CosmeticArt"))
local ExhibitPicker = require(script.Parent.Parent:WaitForChild("ExhibitPicker"))

local TagController = {}

local WHEEL_SLOTS = 8
local AIM_DISTANCE = 40 -- further than tags reach, so aiming from afar can explain why it failed

-- Notes do not show through walls; this keeps them from sinking into what they are stuck to.
local TOWARD_CAMERA = Vector3.new(0, 0, 2)

local AudioController: any
local HUDController: any
local InputController: any

local hud: any
local wheel: any
local tags: { any } = {}
local canTag = false
local notes: Folder

local function slotColor(slot: any): Color3
	return Config.GuardColors[slot] or Color3.new(1, 1, 1)
end

function TagController.mine(): { string }
	local list = {}
	for _, tag in tags do
		if tag.userId == Players.LocalPlayer.UserId then
			table.insert(list, tag.exhibitId)
		end
	end
	return list
end

-- Tags --------------------------------------------------------------------------------------

local function make(class: string, parent: Instance, props: { [string]: any }): any
	local object = Instance.new(class) :: any
	for key, value in props do
		object[key] = value
	end
	object.Parent = parent
	return object
end

local function findExhibit(id: string): Model?
	for _, model in CollectionService:GetTagged(Config.Tag.Exhibit) do
		if model:GetAttribute(Config.Attribute.ExhibitId) == id and model:IsDescendantOf(Workspace) then
			return model :: Model
		end
	end
	return nil
end

-- One floating board per exhibit, with a note for each guard who tagged it.
local function drawTags()
	notes:ClearAllChildren()
	local boards: { [string]: any } = {}
	for _, tag in tags do
		local model = findExhibit(tag.exhibitId)
		if not model then
			continue
		end
		local row = boards[tag.exhibitId]
		if not row then
			local box, size = model:GetBoundingBox()
			local anchor = make("Part", notes, {
				Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1,
				Size = Vector3.one * 0.2, Position = box.Position + Vector3.new(0, math.min(size.Y / 2 + 0.6, 3), 0),
			})
			local board = make("BillboardGui", anchor, {
				Size = UDim2.fromOffset(240, 40), StudsOffset = TOWARD_CAMERA, MaxDistance = 60, LightInfluence = 0,
			})
			make("UIListLayout", board, {
				FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4),
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
			})
			row = board
			boards[tag.exhibitId] = row
		end
		CosmeticArt.note(row, tag.style, slotColor(tag.slot), 36, tag.userId, tag.name)
	end
	local left = Config.Tags.maxPerLoop - #TagController.mine()
	hud.TagsLeft.Text = `Tags left: {left}`
end

local function onTagPoint(point: Vector2)
	if not canTag then
		return
	end
	local model = ExhibitPicker.at(point, AIM_DISTANCE)
	if not model then
		return
	end
	local id = model:GetAttribute(Config.Attribute.ExhibitId) :: string
	local mine = TagController.mine()
	if table.find(mine, id) then
		Net.get("UntagRequest"):FireServer(id)
	elseif #mine >= Config.Tags.maxPerLoop then
		HUDController.caption("No tags left. Tap one of yours to take it back.", 3)
	elseif ExhibitPicker.distance(model) > Config.Tags.maxDistance then
		HUDController.caption("Get closer to tag that.", 2)
	else
		Net.get("TagRequest"):FireServer(id)
	end
end

-- Pings and emotes ----------------------------------------------------------------------------

local function onPingPoint(point: Vector2)
	local hit = ExhibitPicker.raycast(point)
	if hit then
		Net.get("PingRequest"):FireServer(hit.Position)
	end
end

local function drawPing(marker: Instance)
	AudioController.play("Ping")
	local board = make("BillboardGui", marker, {
		Size = UDim2.fromOffset(120, 48), LightInfluence = 0, StudsOffset = Vector3.new(0, 1, 0) + TOWARD_CAMERA,
	})
	make("TextLabel", board, {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 16,
		TextColor3 = slotColor(marker:GetAttribute("Slot")), TextStrokeTransparency = 0.2,
		Text = `{marker:GetAttribute("From")}\nLook here!`,
	})
end

local function emoteText(id: string): string?
	for _, emote in Config.Emotes do
		if emote.id == id then
			return emote.text
		end
	end
	local item = Catalog.Cosmetics[id]
	return item and item.slot == "emote" and item.look.text or nil
end

local function showEmote(player: Player)
	local value = player:GetAttribute(Config.Attribute.Emote)
	local head = player.Character and player.Character:FindFirstChild("Head")
	if type(value) ~= "string" or not head then
		return
	end
	local text = emoteText(string.split(value, ":")[1])
	if not text then
		return
	end
	local old = head:FindFirstChild("EmoteBubble")
	if old then
		old:Destroy()
	end
	local bubble = make("BillboardGui", head, { -- above the name tag
		Name = "EmoteBubble", Size = UDim2.fromOffset(190, 34), StudsOffset = Vector3.new(0, 3.4, 0) + TOWARD_CAMERA,
		MaxDistance = 60, LightInfluence = 0,
	})
	CosmeticArt.bubble(bubble, text, slotColor(player:GetAttribute(Config.Attribute.Slot)))
	task.delay(Config.EmoteSeconds, bubble.Destroy, bubble)
end

local function watchPlayer(player: Player)
	player:GetAttributeChangedSignal(Config.Attribute.Emote):Connect(function()
		showEmote(player)
	end)
end

local function setWheel(open: boolean)
	wheel.Visible = open
	InputController.setMenuOpen("EmoteWheel", open)
	if open and InputController.isGamepad() then
		GuiService.SelectedObject = wheel.Emote1
	elseif not open and GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(wheel) then
		GuiService.SelectedObject = nil
	end
end

-- The base four, then the ones the player equipped.
local function wheelEmotes(): { string }
	local list = {}
	for _, emote in Config.Emotes do
		table.insert(list, emote.id)
	end
	local profile = ClientProfile.get()
	for _, id in if profile then profile.equipped.emotes else {} do
		table.insert(list, id)
	end
	return list
end

local function refreshWheel()
	local list = wheelEmotes()
	for index = 1, WHEEL_SLOTS do
		local button = wheel["Emote" .. index]
		button.Visible = list[index] ~= nil
		if list[index] then
			button.Text = `{index}  {emoteText(list[index])}`
		end
	end
end

local function chooseEmote(index: number)
	local id = wheelEmotes()[index]
	if wheel.Visible and id then
		Net.get("EmoteRequest"):FireServer(id)
		setWheel(false)
	end
end

function TagController.Init(modules: { [string]: any })
	AudioController = modules.AudioController
	HUDController = modules.HUDController
	InputController = modules.InputController
	hud = (Players.LocalPlayer :: any):WaitForChild("PlayerGui"):WaitForChild("HUD")
	wheel = hud:WaitForChild("EmoteWheel")
	local folder = Instance.new("Folder")
	folder.Name = "TagNotes"
	folder.Parent = Workspace
	notes = folder
end

function TagController.Start()
	Net.onClient("TagsUpdate", function(list)
		if #list > #tags then
			AudioController.play("Tag")
		end
		tags = list
		drawTags()
	end)
	Net.onClient("StateUpdate", function(state)
		canTag = state.phase == "Walk" and state.role == "guard"
		hud.TagsLeft.Visible = canTag
		hud.EmoteButton.Visible = state.phase ~= "Lobby" and state.phase ~= "Results" and state.phase ~= "ModeVote"
		if not hud.EmoteButton.Visible and wheel.Visible then
			setWheel(false)
		end
	end)
	InputController.onPoint("Tag", onTagPoint)
	InputController.onPoint("Ping", onPingPoint)
	InputController.onPressed("Emote", function()
		setWheel(true)
	end)
	InputController.onPressed("Close", function()
		setWheel(false)
	end)
	hud.EmoteButton.Activated:Connect(function()
		setWheel(not wheel.Visible)
	end)
	refreshWheel()
	ClientProfile.onChange(refreshWheel)
	for index = 1, WHEEL_SLOTS do
		wheel["Emote" .. index].Activated:Connect(function()
			chooseEmote(index)
		end)
		InputController.onPressed("Choice" .. index, function()
			chooseEmote(index)
		end)
	end
	InputController.onDeviceChanged(function()
		hud.Reticle.Visible = InputController.isGamepad()
	end)

	Players.PlayerAdded:Connect(watchPlayer)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
	local pings = Workspace:WaitForChild("Pings")
	pings.ChildAdded:Connect(drawPing)
end

return TagController
