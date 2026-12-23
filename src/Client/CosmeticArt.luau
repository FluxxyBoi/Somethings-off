--!strict
-- Draws the flat cosmetics: sticky notes, door stamps, emote bubbles and reveal effects. The game
-- and the shop's previews share this code, so what you see is what you get.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Catalog = require(ReplicatedStorage:WaitForChild("Catalog"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local CosmeticArt = {}

-- A sticky note. `style` is a tag item id; without one the note is plain, in the guard's colour.
function CosmeticArt.note(parent: Instance, style: string?, color: Color3, size: number, userId: number, name: string): any
	local item = style and Catalog.Cosmetics[style]
	local look = item and item.look
	local note = Ui.make("Frame", parent, {
		Size = UDim2.fromOffset(size, size), BackgroundColor3 = if look then look.paper else color, Rotation = -4,
	})
	if look then -- the guard's colour stays readable as a border
		Ui.make("UIStroke", note, { Color = color, Thickness = 3 })
	end
	Ui.make("TextLabel", note, { -- shows through until the avatar picture loads
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = size * 0.55,
		TextColor3 = if look then look.ink else Ui.INK, Text = string.upper(string.sub(name, 1, 1)),
	})
	if userId > 0 then
		Ui.make("ImageLabel", note, {
			Position = UDim2.fromScale(0.08, 0.08), Size = UDim2.fromScale(0.84, 0.84), BackgroundTransparency = 1,
			Image = `rbxthumb://type=AvatarHeadShot&id={userId}&w=48&h=48`,
		})
	end
	if look and look.mark ~= "" then
		Ui.make("TextLabel", note, {
			AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1.12, 1.12), Size = UDim2.fromScale(0.5, 0.5), Rotation = 8,
			BackgroundColor3 = look.paper, Font = Enum.Font.GothamBold, TextSize = size * 0.42, TextColor3 = look.ink, Text = look.mark,
		})
	end
	return note
end

-- A rubber stamp that thumps into place.
function CosmeticArt.stamp(parent: Instance, id: string, textSize: number): any
	local look = Catalog.Cosmetics[id].look
	local label = Ui.make("TextLabel", parent, {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -16, 0, textSize * 2), Rotation = -9,
		BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = textSize, TextColor3 = look.color, Text = look.text,
	})
	Ui.make("UIStroke", label, { Color = look.color, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	Ui.make("UIStroke", label, { Color = Ui.INK, Thickness = 1.5 })
	local scale = Ui.make("UIScale", label, { Scale = 2.2 })
	TweenService:Create(scale, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 1 }):Play()
	return label
end

function CosmeticArt.bubble(parent: Instance, text: string, color: Color3): any
	local label = Ui.make("TextLabel", parent, {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = color, Font = Enum.Font.GothamBold, TextSize = 17,
		TextColor3 = Ui.INK, Text = text, TextWrapped = true,
	})
	Ui.round(label, 10)
	return label
end

local random = Random.new()

local function piece(parent: Instance, size: UDim2, color: Color3, from: UDim2, to: UDim2, seconds: number, props: { [string]: any })
	local frame = Ui.make("Frame", parent, { AnchorPoint = Vector2.new(0.5, 0.5), Size = size, BackgroundColor3 = color, Position = from })
	props.Position = to
	TweenService:Create(frame, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
	return frame
end

-- A Curator's reveal effect, over `parent`, for up to 1.6 seconds. Nothing flashes more than once.
function CosmeticArt.reveal(parent: Instance, id: string)
	local look = Catalog.Cosmetics[id].look
	local color: Color3 = look.color
	local layer = Ui.make("Frame", parent, { Name = "RevealEffect", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 20 })
	if look.effect == "Confetti" then
		for i = 1, 40 do
			local x = random:NextNumber()
			piece(layer, UDim2.fromOffset(8, 12), Color3.fromHSV(random:NextNumber(), 0.6, 1), UDim2.fromScale(0.5, 0.4),
				UDim2.fromScale(x, 1.1), 0.9 + random:NextNumber() * 0.6, { Rotation = random:NextInteger(-360, 360) })
		end
	elseif look.effect == "Fireworks" then
		for burst = 0, 2 do
			task.delay(burst * 0.35, function()
				local centre = Vector2.new(0.25 + burst * 0.25, 0.3 + burst % 2 * 0.2)
				for i = 1, 14 do
					local angle = i / 14 * 2 * math.pi
					piece(layer, UDim2.fromOffset(7, 7), color:Lerp(Color3.fromHSV(burst / 3, 0.5, 1), 0.5), UDim2.fromScale(centre.X, centre.Y),
						UDim2.fromScale(centre.X + math.cos(angle) * 0.2, centre.Y + math.sin(angle) * 0.35), 0.8, { BackgroundTransparency = 1 })
				end
			end)
		end
	elseif look.effect == "Curtain" then
		for _, side in { 0, 1 } do
			for fold = 0, 4 do
				local x = if side == 0 then fold * 0.1 + 0.05 else 0.55 + fold * 0.1
				piece(layer, UDim2.fromScale(0.102, 1), color:Lerp(Color3.new(), fold % 2 * 0.25), UDim2.fromScale(x, 0.5),
					UDim2.fromScale(if side == 0 then x - 0.6 else x + 0.6, 0.5), 1.1, {})
			end
		end
	elseif look.effect == "Flash" then
		piece(layer, UDim2.fromScale(1, 1), color, UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.5, 0.5), 0.7, { BackgroundTransparency = 1 }).BackgroundTransparency = 0.35
		for i = 1, 5 do
			piece(layer, UDim2.fromOffset(60, 44), color, UDim2.fromScale(i / 6, 1.2), UDim2.fromScale(i / 6 + random:NextNumber(-0.05, 0.05), 0.85), 0.5, { Rotation = random:NextInteger(-25, 25) })
		end
	else -- Spotlight: a beam that sweeps to the middle
		local beam = piece(layer, UDim2.fromScale(0.28, 1.6), color, UDim2.fromScale(0.05, 0.4), UDim2.fromScale(0.5, 0.4), 1, { Rotation = 0 })
		beam.Rotation = 35
		beam.BackgroundTransparency = 0.6
		Ui.make("UIGradient", beam, { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }) })
	end
	task.delay(1.7, layer.Destroy, layer)
end

return CosmeticArt
