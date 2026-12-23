--!strict
-- Dresses a guard: uniform, hat, belt flashlight and name tag, built from simple welded parts over
-- any R15 avatar. The server dresses characters; the shop uses the same code for its preview.

local Catalog = require(script.Parent:WaitForChild("Catalog"))

local Outfit = {}

export type Worn = { [string]: string? }

local NAME = "Outfit"
local TAG = "GuardTag"
local PAPER, GOLD = Color3.fromRGB(245, 238, 222), Color3.fromRGB(255, 205, 90)
local CYLINDER = Enum.PartType.Cylinder
local UPRIGHT = CFrame.Angles(0, 0, math.rad(90)) -- cylinders lie on their side

function Outfit.of(player: Player): Worn
	local worn = {}
	for _, slot in { "uniform", "hat", "flashlight", "title" } do
		worn[slot] = player:GetAttribute("Wears_" .. slot)
	end
	return worn :: any
end

-- Sticks a part to a limb. It has no weight and nothing can touch it, so movement never changes.
local function attach(folder: Instance, limb: BasePart, size: Vector3, offset: CFrame, color: Color3, shape: Enum.PartType?, material: Enum.Material?)
	local part = Instance.new("Part")
	part.Size = size
	part.Shape = shape or Enum.PartType.Block
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.CanCollide, part.CanQuery, part.CanTouch, part.Massless = false, false, false, true
	part.CastShadow = false
	part.CFrame = limb.CFrame * offset
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1 = limb, part
	weld.Parent = part
	part.Parent = folder
end

local function wearUniform(folder: Instance, limb: (string) -> BasePart?, look: any)
	local torso = limb("UpperTorso")
	if not torso then
		return
	end
	local size = torso.Size
	if look.style == "Sash" then
		local length = math.sqrt(size.X ^ 2 + size.Y ^ 2)
		for _, side in { -1, 1 } do
			local slope = CFrame.Angles(0, 0, math.atan2(size.Y, size.X))
			attach(folder, torso, Vector3.new(length, 0.35, 0.08), CFrame.new(0, 0, side * (size.Z / 2 + 0.05)) * slope, look.main)
			attach(folder, torso, Vector3.new(length, 0.08, 0.1), CFrame.new(0, 0.18, side * (size.Z / 2 + 0.05)) * slope, look.trim)
		end
		return
	end
	-- Two halves with a gap down the front, so what is underneath still shows.
	attach(folder, torso, Vector3.new(size.X + 0.14, size.Y + 0.04, size.Z / 2 + 0.1), CFrame.new(0, 0, size.Z / 4 + 0.02), look.main)
	for _, side in { -1, 1 } do
		attach(folder, torso, Vector3.new(size.X * 0.4, size.Y + 0.04, size.Z / 2 + 0.1), CFrame.new(side * (size.X * 0.3 + 0.07), 0, -size.Z / 4 - 0.02), look.main)
		attach(folder, torso, Vector3.new(0.08, size.Y + 0.05, 0.06), CFrame.new(side * (size.X * 0.1 + 0.09), 0, -size.Z / 2 - 0.08), look.trim)
	end
	attach(folder, torso, Vector3.new(0.3, 0.3, 0.06), CFrame.new(-size.X * 0.3, size.Y * 0.2, -size.Z / 2 - 0.1), look.trim, nil, Enum.Material.Metal) -- badge
	if look.style == "Coat" then
		local hips = limb("LowerTorso")
		if hips then
			attach(folder, hips, Vector3.new(size.X + 0.16, 1.1, 0.12), CFrame.new(0, -0.35, size.Z / 2 + 0.06), look.main)
		end
		for _, side in { "Left", "Right" } do
			local upper, lower = limb(side .. "UpperArm"), limb(side .. "LowerArm")
			if upper then
				attach(folder, upper, Vector3.new(upper.Size.X + 0.12, upper.Size.Y * 0.9, upper.Size.Z + 0.12), CFrame.identity, look.main)
				attach(folder, upper, Vector3.new(upper.Size.X + 0.2, 0.1, upper.Size.Z + 0.2), CFrame.new(0, upper.Size.Y * 0.42, 0), look.trim)
			end
			if lower then
				attach(folder, lower, Vector3.new(lower.Size.X + 0.12, lower.Size.Y * 0.6, lower.Size.Z + 0.12), CFrame.new(0, lower.Size.Y * 0.15, 0), look.main)
				attach(folder, lower, Vector3.new(lower.Size.X + 0.18, 0.1, lower.Size.Z + 0.18), CFrame.new(0, -lower.Size.Y * 0.12, 0), look.trim)
			end
		end
	end
end

local function wearHat(folder: Instance, limb: (string) -> BasePart?, look: any)
	local head, torso = limb("Head"), limb("UpperTorso")
	if not head or not torso then
		return
	end
	local width, top = math.max(head.Size.X, head.Size.Z), head.Size.Y / 2
	local front = -torso.Size.Z / 2 - 0.12
	if look.kind == "Cap" then
		attach(folder, head, Vector3.new(0.45, width + 0.15, width + 0.15), CFrame.new(0, top + 0.05, 0) * UPRIGHT, look.main, CYLINDER)
		attach(folder, head, Vector3.new(0.12, width + 0.19, width + 0.19), CFrame.new(0, top - 0.1, 0) * UPRIGHT, look.trim, CYLINDER)
		attach(folder, head, Vector3.new(width * 0.8, 0.08, 0.55), CFrame.new(0, top - 0.14, -width / 2 - 0.2) * CFrame.Angles(math.rad(-8), 0, 0), look.main)
	elseif look.kind == "Crown" then
		attach(folder, head, Vector3.new(0.3, width, width), CFrame.new(0, top + 0.12, 0) * UPRIGHT, look.main, CYLINDER, Enum.Material.Metal)
		for i = 0, 5 do
			local turn = CFrame.Angles(0, math.rad(i * 60), 0)
			attach(folder, head, Vector3.new(0.2, 0.35, 0.1), CFrame.new(0, top + 0.4, 0) * turn * CFrame.new(0, 0, -width * 0.45), look.main, nil, Enum.Material.Metal)
			attach(folder, head, Vector3.one * 0.14, CFrame.new(0, top + 0.6, 0) * turn * CFrame.new(0, 0, -width * 0.45), look.trim, Enum.PartType.Ball, Enum.Material.Neon)
		end
	elseif look.kind == "Cone" then
		for i = 0, 3 do
			local ring = (width + 0.1) * (1 - i * 0.25)
			attach(folder, head, Vector3.new(0.4, ring, ring), CFrame.new(0, top + 0.1 + i * 0.36, 0) * UPRIGHT, if i % 2 == 0 then look.main else look.trim, CYLINDER)
		end
		attach(folder, head, Vector3.one * 0.35, CFrame.new(0, top + 1.5, 0), look.trim, Enum.PartType.Ball)
	elseif look.kind == "Patch" then
		attach(folder, torso, Vector3.new(0.06, 0.5, 0.5), CFrame.new(torso.Size.X * 0.27, torso.Size.Y * 0.18, front - 0.02) * CFrame.Angles(0, math.rad(90), 0), look.main, CYLINDER)
		attach(folder, torso, Vector3.new(0.08, 0.28, 0.28), CFrame.new(torso.Size.X * 0.27, torso.Size.Y * 0.18, front - 0.03) * CFrame.Angles(0, math.rad(90), 0), look.trim, CYLINDER)
	else -- Lanyard: a V of ribbon and a card
		for _, side in { -1, 1 } do
			attach(folder, torso, Vector3.new(0.09, torso.Size.Y * 0.75, 0.05), CFrame.new(side * 0.22, torso.Size.Y * 0.12, front) * CFrame.Angles(0, 0, math.rad(side * -16)), look.main)
		end
		attach(folder, torso, Vector3.new(0.42, 0.55, 0.06), CFrame.new(0, -torso.Size.Y * 0.3, front - 0.02), look.trim, nil, Enum.Material.SmoothPlastic)
		attach(folder, torso, Vector3.new(0.42, 0.14, 0.07), CFrame.new(0, -torso.Size.Y * 0.3 + 0.2, front - 0.02), look.main, nil, Enum.Material.SmoothPlastic)
	end
end

local function wearFlashlight(folder: Instance, limb: (string) -> BasePart?, look: any)
	local hips = limb("LowerTorso")
	if hips then
		local at = CFrame.new(hips.Size.X / 2 + 0.16, -0.1, 0)
		attach(folder, hips, Vector3.new(0.9, 0.24, 0.24), at * UPRIGHT, look.main, CYLINDER, Enum.Material.Metal)
		attach(folder, hips, Vector3.new(0.22, 0.36, 0.36), at * CFrame.new(0, 0.5, 0) * UPRIGHT, look.trim, CYLINDER, Enum.Material.Metal)
	end
end

local function line(parent: Instance, name: string, text: string, color: Color3, y: number, height: number)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Size, label.Position = UDim2.new(1, 0, 0, height), UDim2.fromOffset(0, y)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = height - 3
	label.TextColor3 = color
	label.TextStrokeTransparency = 0.4
	label.Text = text
	label.Parent = parent
end

-- The guard's name over their head, with their title. It replaces Roblox's own name display.
local function nameTag(character: Model, player: Player, worn: Worn)
	local head = character:FindFirstChild("Head")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not head or not humanoid then
		return
	end
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local old = head:FindFirstChild(TAG)
	if old then
		old:Destroy()
	end
	local board = Instance.new("BillboardGui")
	board.Name = TAG
	board.Size = UDim2.fromOffset(220, 38)
	board.StudsOffsetWorldSpace = Vector3.new(0, 2.1, 0)
	board.MaxDistance = 50
	board.LightInfluence = 0
	line(board, "GuardName", player.DisplayName, if player:GetAttribute("Pass_VIPNightGuard") then GOLD else PAPER, 0, 19)
	local item = worn.title and Catalog.Cosmetics[worn.title]
	if item then
		line(board, "Title", item.look.text, item.look.color, 19, 17)
		board:SetAttribute("Animated", item.look.animated)
	end
	board.Parent = head
end

-- Replaces whatever the character wore. Without a player (a preview) there is no name tag.
function Outfit.wear(character: Model, worn: Worn, player: Player?)
	local old = character:FindFirstChild(NAME)
	if old then
		old:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = NAME
	local function limb(name: string): BasePart?
		return character:FindFirstChild(name) :: BasePart?
	end
	for slot, draw in { uniform = wearUniform, hat = wearHat, flashlight = wearFlashlight } :: { [string]: any } do
		local item = worn[slot] and Catalog.Cosmetics[worn[slot] :: string]
		if item then
			draw(folder, limb, item.look)
		end
	end
	folder.Parent = character
	if player then
		nameTag(character, player, worn)
	end
end

return Outfit
