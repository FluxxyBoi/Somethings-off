--!strict
-- Shows a scare on this player's own screen, or the BOO! sticker when Scares are off, and the page
-- where a guard picks someone to scare. The tell of a Jumpscare Trap is in AnomalyFXController.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Net = require(ReplicatedStorage:WaitForChild("Net"))
local ClientProfile = require(script.Parent.Parent:WaitForChild("ClientProfile"))
local Price = require(script.Parent.Parent:WaitForChild("Price"))
local ScareArt = require(script.Parent.Parent:WaitForChild("ScareArt"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))

local ScareController = {}

local SECONDS = 1.3 -- inside the GDD's limit of 1.5

local AudioController: any
local HUDController: any
local MenuController: any
local SettingsController: any
local gui: ScreenGui

local function exhibit(id: string): Model?
	for _, model in CollectionService:GetTagged(Config.Tag.Exhibit) do
		if model:GetAttribute(Config.Attribute.ExhibitId) == id and model:IsDescendantOf(workspace) then
			return model :: Model
		end
	end
	return nil
end

local function sticker(model: Model)
	local anchor = model:FindFirstChildWhichIsA("BasePart", true)
	if not anchor then
		return
	end
	local board = Ui.make("BillboardGui", anchor, {
		Name = "BooSticker", Size = UDim2.fromScale(4, 2.4), StudsOffset = Vector3.new(0, 1, 2), LightInfluence = 0, AlwaysOnTop = true,
	})
	local label = Ui.make("TextLabel", board, {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Ui.GOLD, Rotation = -8, Font = Enum.Font.GothamBlack, TextScaled = true, Text = "BOO!", TextColor3 = Ui.INK,
	})
	Ui.round(label, 16)
	local scale = Ui.make("UIScale", label, { Scale = 0.1 })
	TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	AudioController.play("Pop")
	task.delay(SECONDS + 0.7, board.Destroy, board)
end

local function onScare(data: any)
	if data.boo then
		local model = exhibit(data.exhibitId)
		if model then
			sticker(model)
		end
	else
		local skin = ScareArt.skins[data.skin]
		AudioController.play(skin.sound, skin.pitch)
		ScareArt.play(gui, data.skin, SECONDS, SettingsController.get("reducedMotion"))
	end
	task.wait(SECONDS)
	HUDController.toast(`Scared by {data.fromName}`)
end

-- The picker ----------------------------------------------------------------------------------

local function buildPage(page: any)
	local credits = Ui.label(page, "", 18, { Size = UDim2.new(1, 0, 0, 26) })
	local list = Ui.scroll(page, { Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 1, -84) })
	Ui.list(list, 6)
	local buy = Ui.make("Frame", page, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1 })
	Ui.list(buy, 8, { FillDirection = Enum.FillDirection.Horizontal })
	for order, key in { "ScareAGuard", "ScareAGuard5" } do
		local button = Ui.button(buy, "", { Size = UDim2.new(0.5, -4, 1, 0), BackgroundColor3 = Ui.GREEN, LayoutOrder = order }, function()
			Net.get("BuyRequest"):FireServer(key)
		end)
		Price.show(button, key, if order == 1 then "Buy 1" else "Buy 5")
	end

	local function refresh()
		if not page.Visible then
			return
		end
		local profile = ClientProfile.get()
		local count = if profile then profile.scareCredits else 0
		credits.Text = `Scare a Guard: {count} {if count == 1 then "credit" else "credits"}. A credit is used only when the scare lands.`
		Ui.clear(list)
		local others = 0
		for _, player in Players:GetPlayers() do
			if player == Players.LocalPlayer then
				continue
			end
			others += 1
			local reason = player:GetAttribute("ScareBlocked")
			local usable = reason == nil and count > 0
			local button = Ui.button(list, "", {
				Name = player.Name, AutoButtonColor = usable, Selectable = usable, BackgroundTransparency = if usable then 0 else 0.6,
				TextTransparency = if usable then 0 else 0.4,
				Text = if reason then `{player.DisplayName}: {reason}` else `Scare {player.DisplayName}`,
			}, function()
				if usable then
					Net.get("ScareRequest"):FireServer(player.UserId)
				end
			end)
			button.Active = usable
		end
		if others == 0 then
			Ui.label(list, "Nobody else is here yet. Invite a friend first!", 16, { Font = Enum.Font.Gotham })
		end
	end
	ClientProfile.onChange(refresh)
	page:GetPropertyChangedSignal("Visible"):Connect(refresh)
	task.spawn(function()
		while true do
			task.wait(1)
			refresh()
		end
	end)
end

function ScareController.Init(modules: { [string]: any })
	AudioController = modules.AudioController
	HUDController = modules.HUDController
	MenuController = modules.MenuController
	SettingsController = modules.SettingsController
	gui = Ui.make("ScreenGui", (Players.LocalPlayer :: any):WaitForChild("PlayerGui"), {
		Name = "ScareScreen", ResetOnSpawn = false, DisplayOrder = 50, ScreenInsets = Enum.ScreenInsets.None,
	})
end

function ScareController.Start()
	Net.onClient("ScarePlay", onScare)
	MenuController.addPage("Scares", buildPage)
end

return ScareController
