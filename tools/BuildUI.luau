--!nonstrict
-- Builds the M1 ScreenGuis into StarterGui. Edit mode only; rerunning replaces them.
-- Controllers find elements by name, so names here are part of the contract.
-- Run: require(game.ServerStorage.DevTools.BuildUI:Clone())()

local StarterGui = game:GetService("StarterGui")

local INK, PAPER = Color3.fromRGB(28, 26, 32), Color3.fromRGB(245, 238, 222)
local RED, GREEN, GOLD = Color3.fromRGB(200, 45, 45), Color3.fromRGB(45, 160, 80), Color3.fromRGB(255, 205, 90)

local function make(class, parent, props)
	local object = Instance.new(class)
	if object:IsA("GuiObject") then
		object.BorderSizePixel = 0
	end
	for key, value in props do
		object[key] = value
	end
	object.Parent = parent
	return object
end

local function text(parent, name, size, props)
	local label = make("TextLabel", parent, {
		Name = name, BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = size,
		TextColor3 = PAPER, TextWrapped = true, Text = "", Size = UDim2.new(1, 0, 0, size + 8),
	})
	for key, value in props or {} do
		label[key] = value
	end
	return label
end

local function round(parent, radius)
	make("UICorner", parent, { CornerRadius = UDim.new(0, radius) })
end

local function screen(name, order, enabled)
	local old = StarterGui:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	return make("ScreenGui", StarterGui, {
		Name = name, ResetOnSpawn = false, DisplayOrder = order, Enabled = enabled,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	})
end

-- A centred column that fits its content and never exceeds the screen.
local function panel(gui, name, maxWidth, maxHeight)
	local frame = make("Frame", gui, {
		Name = name, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0.94, 0, 0.94, 0), BackgroundColor3 = INK, BackgroundTransparency = 0.08,
	})
	make("UISizeConstraint", frame, { MaxSize = Vector2.new(maxWidth, maxHeight) })
	round(frame, 14)
	make("UIPadding", frame, {
		PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16),
	})
	make("UIListLayout", frame, {
		SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6),
		HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
	})
	return frame
end

return function()
	-- HUD
	local hud = screen("HUD", 1, true)
	local top = make("Frame", hud, {
		Name = "Top", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4), Size = UDim2.fromOffset(190, 60),
		BackgroundColor3 = INK, BackgroundTransparency = 0.25, Visible = false,
	})
	round(top, 12)
	text(top, "Clock", 26, { Position = UDim2.fromOffset(0, 2) })
	local strikes = make("Frame", top, {
		Name = "Strikes", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 0, 18),
	})
	make("UIListLayout", strikes, {
		FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 8),
	})
	for i = 1, 3 do
		local lamp = text(strikes, "Lamp" .. i, 13, {
			Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(75, 72, 80), LayoutOrder = i,
		})
		round(lamp, 9)
	end
	text(hud, "Timer", 24, {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 68), Size = UDim2.fromOffset(260, 30), TextColor3 = GOLD,
		TextStrokeTransparency = 0.4,
	})
	local caption = text(hud, "Caption", 20, {
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0.8, 0), Size = UDim2.new(0.6, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 0.3, BackgroundColor3 = INK, Visible = false,
	})
	make("UISizeConstraint", caption, { MaxSize = Vector2.new(460, 200) })
	make("UIPadding", caption, { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) })
	round(caption, 10)

	-- Tutorial card
	local card = screen("TutorialCard", 5, false)
	card.ScreenInsets = Enum.ScreenInsets.None -- the dimming covers the whole screen
	make("TextButton", card, {
		Name = "Close", Size = UDim2.fromScale(1, 1), BackgroundColor3 = INK, BackgroundTransparency = 0.55, Text = "", AutoButtonColor = false,
	})
	local note = panel(card, "Card", 420, 230)
	note.BackgroundColor3, note.BackgroundTransparency, note.Active = PAPER, 0, false
	text(note, "Line1", 24, { LayoutOrder = 1, TextColor3 = INK, RichText = true, Text = 'Something changed? <font color="#C82D2D">× RED</font>' })
	text(note, "Line2", 24, { LayoutOrder = 2, TextColor3 = INK, RichText = true, Text = 'Nothing changed? <font color="#1F7A3D">✓ GREEN</font>' })
	text(note, "Line3", 20, { LayoutOrder = 3, TextColor3 = INK, Text = "Six right = sunrise." })
	text(note, "Hint", 15, { LayoutOrder = 4, TextColor3 = Color3.fromRGB(100, 92, 85), Font = Enum.Font.Gotham, Text = "Tap anywhere or start walking" })

	-- Reveal
	local reveal = panel(screen("Reveal", 4, false), "Panel", 560, 330)
	text(reveal, "Verdict", 28, { LayoutOrder = 1 })
	local views = make("Frame", reveal, { Name = "Views", LayoutOrder = 2, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -140) })
	for i, name in { "Before", "After" } do
		local view = make("ViewportFrame", views, {
			Name = name, Position = UDim2.new((i - 1) * 0.5, (i - 1) * 4, 0, 0), Size = UDim2.new(0.5, -4, 1, 0),
			BackgroundColor3 = Color3.fromRGB(85, 80, 95), Ambient = Color3.fromRGB(190, 185, 190), LightColor = Color3.fromRGB(255, 245, 230),
		})
		round(view, 10)
		text(view, "Label", 14, { Text = string.upper(name), Position = UDim2.fromOffset(0, 2) })
	end
	text(reveal, "Title", 20, { LayoutOrder = 3, TextColor3 = GOLD })
	text(reveal, "Detail", 17, { LayoutOrder = 4, Font = Enum.Font.Gotham })
	text(reveal, "Votes", 15, { LayoutOrder = 5, Font = Enum.Font.Gotham })

	-- Results
	local results = panel(screen("Results", 6, false), "Panel", 480, 320)
	text(results, "Outcome", 30, { LayoutOrder = 1, TextColor3 = GOLD })
	text(results, "Summary", 18, { LayoutOrder = 2, Font = Enum.Font.Gotham })
	text(results, "Accuracy", 18, { LayoutOrder = 3, Font = Enum.Font.Gotham })
	text(results, "Missed", 16, { LayoutOrder = 4, Font = Enum.Font.Gotham, Size = UDim2.new(1, 0, 0, 44) })
	local again = make("TextButton", results, {
		Name = "PlayAgain", LayoutOrder = 5, Size = UDim2.new(0.8, 0, 0, 56), BackgroundColor3 = GREEN,
		Font = Enum.Font.GothamBold, TextSize = 24, TextColor3 = Color3.new(1, 1, 1), Text = "Play again",
	})
	round(again, 12)

	return #StarterGui:GetChildren()
end
