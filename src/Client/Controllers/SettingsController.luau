--!strict
-- Scares, captions, colour-blind palette, reduced motion and volume. Saved in the profile. Other
-- controllers read get() or listen with onChange().

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage:WaitForChild("Net"))
local ClientProfile = require(script.Parent.Parent:WaitForChild("ClientProfile"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))

local SettingsController = {}

local MenuController: any

local values: { [string]: any } = { scares = true, captions = true, colourBlind = false, reducedMotion = false, music = 0.8, sfx = 0.8 }
local listeners: { () -> () } = {}

local SWITCHES = {
	{ "scares", "Scares", "Off: a cartoon BOO! sticker instead" },
	{ "captions", "Sound captions", "A note where a sound comes from" },
	{ "colourBlind", "Colour-blind colours", "Orange and blue instead of red and green" },
	{ "reducedMotion", "Reduced motion", "No shaking, and steady wall lamps" },
}
local LEVELS = { { "music", "Music" }, { "sfx", "Sounds" } }

function SettingsController.get(name: string): any
	return values[name]
end

-- Also calls back at once.
function SettingsController.onChange(callback: () -> ())
	table.insert(listeners, callback)
	callback()
end

-- The colours for "wrong/changed" and "right/clear". Shapes and words always say the same thing.
function SettingsController.badColor(): Color3
	return if values.colourBlind then Color3.fromRGB(230, 120, 20) else Color3.fromRGB(200, 45, 45)
end

function SettingsController.goodColor(): Color3
	return if values.colourBlind then Color3.fromRGB(40, 130, 220) else Color3.fromRGB(45, 160, 80)
end

local function announce()
	for _, callback in listeners do
		task.spawn(callback)
	end
end

local function set(name: string, value: any)
	values[name] = value
	announce()
	Net.get("SetSetting"):FireServer(name, value)
end

local function buildPage(page: any)
	local scroll = Ui.scroll(page, {})
	Ui.list(scroll, 6)
	local refreshers = {}
	local function row(order: number, title: string, detail: string): any
		local frame = Ui.make("Frame", scroll, { LayoutOrder = order, Size = UDim2.new(1, -10, 0, 48), BackgroundColor3 = Ui.CARD })
		Ui.round(frame, 8)
		Ui.label(frame, title, 16, { Position = UDim2.fromOffset(12, 3), Size = UDim2.new(1, -170, 0, 22), TextXAlignment = Enum.TextXAlignment.Left })
		Ui.label(frame, detail, 13, { Position = UDim2.fromOffset(12, 24), Size = UDim2.new(1, -170, 0, 20), TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.Gotham, TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false })
		return frame
	end
	for order, info in SWITCHES do
		local name = info[1]
		local frame = row(order, info[2], info[3])
		local button = Ui.button(frame, "", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(90, 44) }, function()
			set(name, not values[name])
		end)
		table.insert(refreshers, function()
			button.Text = if values[name] then "On ✓" else "Off"
			button.BackgroundColor3 = if values[name] then Ui.GREEN else Ui.GREY
		end)
	end
	for order, info in LEVELS do
		local name = info[1]
		local frame = row(#SWITCHES + order, info[2], "")
		local text = Ui.label(frame, "", 16, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -52, 0.5, 0), Size = UDim2.fromOffset(54, 24) })
		for _, side in { -1, 1 } do
			Ui.button(frame, if side < 0 then "−" else "+", {
				AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, if side < 0 then -110 else -4, 0.5, 0), Size = UDim2.fromOffset(46, 44), TextSize = 22,
			}, function()
				set(name, math.clamp(math.round(values[name] * 5 + side) / 5, 0, 1))
			end)
		end
		table.insert(refreshers, function()
			text.Text = `{math.round(values[name] * 100)}%`
		end)
	end
	SettingsController.onChange(function()
		for _, refresh in refreshers do
			refresh()
		end
	end)
end

function SettingsController.Init(modules: { [string]: any })
	MenuController = modules.MenuController
end

function SettingsController.Start()
	MenuController.addPage("Settings", buildPage)
	local loaded = false
	ClientProfile.onChange(function(profile)
		if not loaded then -- after this, the screen is always ahead of the server
			loaded = true
			for name, value in profile.settings do
				values[name] = value
			end
			announce()
		end
	end)
end

return SettingsController
