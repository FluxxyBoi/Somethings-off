--!nonstrict
-- Builds the ScreenGuis into StarterGui. Edit mode only; rerunning replaces them.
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
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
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
		Name = "Top", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4), Size = UDim2.fromOffset(196, 60),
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

	text(hud, "Status", 18, {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 100), Size = UDim2.new(0.8, 0, 0, 26),
		TextStrokeTransparency = 0.4, Visible = false,
	})
	text(hud, "TagsLeft", 16, {
		Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(110, 24), TextXAlignment = Enum.TextXAlignment.Left,
		TextStrokeTransparency = 0.4, Visible = false,
	})
	local reticle = make("Frame", hud, {
		Name = "Reticle", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = PAPER, Visible = false,
	})
	round(reticle, 4)
	make("UIStroke", reticle, { Color = INK, Thickness = 2 })
	local function button(parent, name, label, size, props)
		local object = make("TextButton", parent, {
			Name = name, Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = Color3.new(1, 1, 1), Text = label,
			BackgroundColor3 = Color3.fromRGB(70, 66, 80), Size = size,
		})
		for key, value in props or {} do
			object[key] = value
		end
		round(object, 10)
		return object
	end
	button(hud, "EmoteButton", "Emote", UDim2.fromOffset(76, 44), {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 8), TextSize = 16, BackgroundTransparency = 0.2, Visible = false,
	})
	local wheel = make("Frame", hud, {
		Name = "EmoteWheel", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -94, 0, 8), Size = UDim2.fromOffset(262, 206),
		BackgroundTransparency = 1, Visible = false,
	})
	make("UIGridLayout", wheel, {
		CellSize = UDim2.fromOffset(128, 46), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = Enum.FillDirection.Vertical, StartCorner = Enum.StartCorner.TopRight, HorizontalAlignment = Enum.HorizontalAlignment.Right,
	})
	for i = 1, 8 do
		button(wheel, "Emote" .. i, "", UDim2.fromOffset(0, 0), { LayoutOrder = i, TextSize = 14, TextWrapped = true })
	end
	button(hud, "ShopButton", "Shop", UDim2.fromOffset(76, 44), {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 58), TextSize = 16, BackgroundTransparency = 0.2,
	})
	button(hud, "LogButton", "Logbook", UDim2.fromOffset(76, 44), {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 108), TextSize = 15, BackgroundTransparency = 0.2,
	})

	-- Toasts: above every screen, at the left, never in the way of a tap.
	local toasts = make("Frame", screen("Toasts", 40, true), {
		Name = "List", BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 38), Size = UDim2.new(0.5, 0, 0, 200),
	})
	make("UISizeConstraint", toasts, { MaxSize = Vector2.new(270, 300) })
	make("UIListLayout", toasts, { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder })
	local toast = text(toasts, "Template", 15, {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Color3.fromRGB(78, 62, 40), BackgroundTransparency = 0, Visible = false,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	make("UIPadding", toast, { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) })
	round(toast, 8)

	-- Shop, Night Pass, Daily Shift, logbook, scares and settings. MenuController lays it out.
	local window = make("Frame", screen("Menu", 10, false), {
		Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.97, 0.97),
		BackgroundColor3 = INK, Active = true,
	})
	make("UISizeConstraint", window, { MaxSize = Vector2.new(900, 600) })
	round(window, 12)
	make("UIPadding", window, { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) })
	local header = make("Frame", window, { Name = "Top", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0) })
	text(header, "Rank", 14, { Size = UDim2.new(1, -52, 0, 22) })
	text(header, "Tickets", 14, { Size = UDim2.new(1, -52, 0, 22), Position = UDim2.fromOffset(0, 22), TextColor3 = GOLD })
	button(header, "Close", "×", UDim2.fromOffset(44, 44), { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), TextSize = 26 })
	local tabs = make("Frame", window, { Name = "Tabs", BackgroundTransparency = 1 })
	make("UIListLayout", tabs, { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder })
	local pages = make("Frame", window, { Name = "Pages", BackgroundTransparency = 1 })
	for i, tab in { { "Shop", "Shop" }, { "Pass", "Pass" }, { "Daily", "Daily" }, { "Logbook", "Logbook" }, { "Scares", "Scares" }, { "Settings", "Settings" } } do
		button(tabs, tab[1], tab[2], UDim2.new(1 / 6, -4, 1, 0), { LayoutOrder = i, TextSize = 13 })
		make("Frame", pages, { Name = tab[1], Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false })
	end

	-- Curator menu: along the bottom, clear of the thumbstick and jump button.
	local curator = screen("Curator", 3, false)
	local menu = make("Frame", curator, {
		Name = "Panel", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.new(0.62, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = INK, BackgroundTransparency = 0.15, Active = true,
	})
	make("UISizeConstraint", menu, { MinSize = Vector2.new(330, 0), MaxSize = Vector2.new(520, 400) })
	round(menu, 12)
	make("UIPadding", menu, { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) })
	make("UIListLayout", menu, { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center })
	local head = make("Frame", menu, { Name = "Header", LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44) })
	text(head, "Help", 16, { Size = UDim2.new(1, -138, 1, 0) })
	button(head, "Done", "Done", UDim2.new(0, 132, 1, 0), { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), BackgroundColor3 = GREEN, TextSize = 15, TextWrapped = true })
	local changes = make("Frame", menu, { Name = "Changes", LayoutOrder = 2, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 92) })
	local colours = make("Frame", menu, { Name = "Colours", LayoutOrder = 2, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 92), Visible = false })
	for _, grid in { changes, colours } do
		make("UIGridLayout", grid, { CellSize = UDim2.new(0.2, -4, 0, 44), CellPadding = UDim2.fromOffset(4, 4), SortOrder = Enum.SortOrder.LayoutOrder })
	end
	for i, item in require(game:GetService("ReplicatedStorage").CuratorMenu:Clone()).items do
		if item.color then
			local light = item.color.R + item.color.G + item.color.B > 1.4
			button(colours, item.id, item.label, UDim2.fromOffset(0, 0), { LayoutOrder = i, TextSize = 15, BackgroundColor3 = item.color, TextColor3 = if light then INK else PAPER })
		else
			button(changes, item.id, item.label, UDim2.fromOffset(0, 0), { LayoutOrder = i, TextSize = 15 })
		end
	end
	button(changes, "Paint", "Paint", UDim2.fromOffset(0, 0), { LayoutOrder = 99, TextSize = 15 })
	button(colours, "Back", "Back", UDim2.fromOffset(0, 0), { LayoutOrder = 99, TextSize = 15 })

	-- CCTV
	local cctv = screen("Cctv", 2, false)
	text(cctv, "Label", 20, {
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 1, -12), Size = UDim2.fromOffset(160, 28),
		TextXAlignment = Enum.TextXAlignment.Left, TextStrokeTransparency = 0.3,
	})

	-- Tutorial card
	local card = screen("TutorialCard", 5, false)
	card.ScreenInsets = Enum.ScreenInsets.None -- the dimming covers the whole screen
	make("TextButton", card, {
		Name = "Close", Size = UDim2.fromScale(1, 1), BackgroundColor3 = INK, BackgroundTransparency = 0.55, Text = "", AutoButtonColor = false,
	})
	local note = panel(card, "Card", 420, 256)
	note.BackgroundColor3, note.BackgroundTransparency, note.Active = PAPER, 0, false
	text(note, "Line1", 24, { LayoutOrder = 1, TextColor3 = INK, RichText = true, Text = 'Something changed? <font color="#C82D2D">× RED</font>' })
	text(note, "Line2", 24, { LayoutOrder = 2, TextColor3 = INK, RichText = true, Text = 'Nothing changed? <font color="#1F7A3D">✓ GREEN</font>' })
	text(note, "Line3", 20, { LayoutOrder = 3, TextColor3 = INK, Text = "Six right = sunrise." })
	text(note, "Lamps", 15, { LayoutOrder = 4, TextColor3 = INK, Text = "Old wall lamps flicker. That’s normal here." })
	text(note, "Hint", 15, { LayoutOrder = 5, TextColor3 = Color3.fromRGB(100, 92, 85), Font = Enum.Font.Gotham, Text = "Tap anywhere or start walking" })

	-- Reveal
	local revealScreen = screen("Reveal", 4, false)
	button(revealScreen, "GetEffect", "Get this effect", UDim2.fromOffset(116, 44), {
		AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -8, 1, -8), TextSize = 13, BackgroundTransparency = 0.2, Visible = false,
	})
	local reveal = panel(revealScreen, "Panel", 560, 350)
	text(reveal, "Verdict", 28, { LayoutOrder = 1 })
	local views = make("Frame", reveal, { Name = "Views", LayoutOrder = 2, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -168) })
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
	text(reveal, "Points", 18, { LayoutOrder = 6, TextColor3 = GOLD })

	-- Results
	local results = panel(screen("Results", 6, false), "Panel", 560, 380)
	text(results, "Outcome", 28, { LayoutOrder = 1, TextColor3 = GOLD })
	text(results, "Summary", 16, { LayoutOrder = 2, Font = Enum.Font.Gotham })
	local rows = make("ScrollingFrame", results, {
		Name = "Rows", LayoutOrder = 3, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -178), CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 8, ScrollBarImageColor3 = GOLD, ScrollingDirection = Enum.ScrollingDirection.Y, Selectable = false,
	})
	make("UIListLayout", rows, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) })
	text(rows, "Template", 16, { Visible = false, Font = Enum.Font.GothamMedium, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, -12, 0, 20) })
	local more = make("Frame", results, { Name = "More", LayoutOrder = 4, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44) })
	text(more, "Next", 14, { Size = UDim2.new(1, -166, 1, 0), Font = Enum.Font.Gotham })
	button(more, "Invite", "Invite", UDim2.new(0, 78, 1, 0), { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -82, 0, 0), TextSize = 15 })
	button(more, "Shop", "Shop", UDim2.new(0, 78, 1, 0), { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), TextSize = 15 })
	local buttons = make("Frame", results, { Name = "Buttons", LayoutOrder = 5, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 50) })
	make("UIListLayout", buttons, {
		FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
	})
	button(buttons, "PlayAgain", "Play again", UDim2.new(0.38, -4, 1, 0), { LayoutOrder = 1, BackgroundColor3 = GREEN, TextSize = 19 })
	button(buttons, "SwapShift", "Swap Shift", UDim2.new(0.31, -4, 1, 0), { LayoutOrder = 2, TextSize = 16, TextWrapped = true })
	button(buttons, "DailyShift", "Daily Shift", UDim2.new(0.31, -4, 1, 0), { LayoutOrder = 3, TextSize = 16, TextWrapped = true })

	return #StarterGui:GetChildren()
end
