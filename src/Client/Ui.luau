--!strict
-- Small building blocks for screens whose contents come from data, in the game's own look.

local Ui = {}

Ui.INK, Ui.PAPER = Color3.fromRGB(28, 26, 32), Color3.fromRGB(245, 238, 222)
Ui.GOLD, Ui.GREEN, Ui.GREY = Color3.fromRGB(255, 205, 90), Color3.fromRGB(45, 160, 80), Color3.fromRGB(70, 66, 80)
Ui.CARD = Color3.fromRGB(48, 45, 56)

function Ui.make(class: string, parent: Instance?, props: { [string]: any }): any
	local object = Instance.new(class) :: any
	if object:IsA("GuiObject") then
		object.BorderSizePixel = 0
	end
	for key, value in props do
		object[key] = value
	end
	object.Parent = parent
	return object
end

function Ui.round(parent: Instance, radius: number)
	Ui.make("UICorner", parent, { CornerRadius = UDim.new(0, radius) })
end

function Ui.label(parent: Instance, text: string, size: number, props: { [string]: any }?): any
	local label = Ui.make("TextLabel", parent, {
		BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = size, TextColor3 = Ui.PAPER,
		TextWrapped = true, Text = text, Size = UDim2.new(1, 0, 0, size + 8),
	})
	for key, value in props or {} do
		label[key] = value
	end
	return label
end

function Ui.button(parent: Instance, text: string, props: { [string]: any }, onPress: () -> ()): any
	local button = Ui.make("TextButton", parent, {
		Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = Color3.new(1, 1, 1), Text = text,
		BackgroundColor3 = Ui.GREY, Size = UDim2.new(1, 0, 0, 44), TextWrapped = true,
	})
	for key, value in props do
		button[key] = value
	end
	Ui.round(button, 8)
	button.Activated:Connect(onPress)
	return button
end

-- A vertical list that scrolls.
function Ui.scroll(parent: Instance, props: { [string]: any }): any
	local frame = Ui.make("ScrollingFrame", parent, {
		BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 6, ScrollBarImageColor3 = Ui.GOLD, ScrollingDirection = Enum.ScrollingDirection.Y, Selectable = false,
	})
	for key, value in props do
		frame[key] = value
	end
	return frame
end

function Ui.list(parent: Instance, gap: number, props: { [string]: any }?)
	local layout = Ui.make("UIListLayout", parent, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, gap) })
	for key, value in props or {} do
		layout[key] = value
	end
end

-- Removes everything except layouts, padding and corners.
function Ui.clear(parent: Instance)
	for _, child in parent:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

-- Progress from 0 to 1. Returns a function that sets it.
function Ui.bar(parent: Instance, props: { [string]: any }): (number) -> ()
	local back = Ui.make("Frame", parent, { BackgroundColor3 = Ui.GREY, Size = UDim2.new(1, 0, 0, 12) })
	for key, value in props do
		back[key] = value
	end
	Ui.round(back, 6)
	local fill = Ui.make("Frame", back, { Name = "Fill", BackgroundColor3 = Ui.GOLD, Size = UDim2.fromScale(0, 1) })
	Ui.round(fill, 6)
	return function(share)
		fill.Size = UDim2.fromScale(math.clamp(share, 0, 1), 1)
	end
end

return Ui
