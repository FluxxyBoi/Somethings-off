--!strict
-- The six scares: short, comic faces made of simple shapes, shown in front of the camera (GDD:
-- Content rules for every scare). No blood, no injury, no strobing, never longer than 1.5 seconds.

local RunService = game:GetService("RunService")

local Ui = require(script.Parent:WaitForChild("Ui"))

local ScareArt = {}

export type Skin = { sound: string, pitch: number, build: (Instance) -> (), backdrop: number, motion: string }

local rgb = Color3.fromRGB
local BLACK, WHITE, CREAM = rgb(18, 16, 22), rgb(250, 248, 240), rgb(235, 225, 205)
local ball, cylinder = Enum.PartType.Ball, Enum.PartType.Cylinder
local FACING = CFrame.Angles(0, math.rad(90), 0) -- turns a cylinder's round end to the viewer

-- Faces look along +Z, toward the camera, around the origin. About 2 studs wide.
local function part(parent: Instance, size: Vector3, at: CFrame, color: Color3, shape: Enum.PartType?, material: Enum.Material?)
	local p = Instance.new("Part")
	p.Anchored = true
	p.Size, p.CFrame, p.Color = size, at, color
	p.Shape = shape or Enum.PartType.Block
	p.Material = material or Enum.Material.SmoothPlastic
	p.Parent = parent
end

local function eyes(parent: Instance, y: number, z: number, spread: number, size: number, pupil: number)
	for _, side in { -spread, spread } do
		part(parent, Vector3.one * size, CFrame.new(side, y, z), WHITE, ball)
		part(parent, Vector3.one * pupil, CFrame.new(side * 0.92, y, z + size * 0.42), BLACK, ball)
	end
end

local function mannequin(p: Instance)
	part(p, Vector3.new(2, 2, 2), CFrame.identity, CREAM, ball)
	part(p, Vector3.new(1.1, 1.4, 1.1), CFrame.new(0, -1.3, -0.1), CREAM, cylinder)
	for _, side in { -0.45, 0.45 } do
		part(p, Vector3.new(0.2, 0.55, 0.55), CFrame.new(side, 0.2, 0.9) * FACING, BLACK, cylinder)
		part(p, Vector3.new(0.2, 0.14, 0.14), CFrame.new(side, 0.25, 0.96) * FACING, WHITE, cylinder)
		part(p, Vector3.new(0.5, 0.5, 1.8), CFrame.new(side * 2.7, -0.9, 0.4) * CFrame.Angles(0.3, -side * 0.5, 0), CREAM)
		for finger = -1, 1 do
			part(p, Vector3.new(0.13, 0.13, 0.7), CFrame.new(side * 2.6 + finger * 0.18, -0.65, 1.5), CREAM)
		end
	end
	part(p, Vector3.new(0.2, 0.6, 0.85), CFrame.new(0, -0.45, 0.93) * CFrame.Angles(math.rad(25), 0, 0) * FACING, BLACK, cylinder)
end

local function lightsOut(p: Instance)
	for _, side in { -0.55, 0.55 } do
		part(p, Vector3.new(0.1, 0.65, 0.65), CFrame.new(side, 0.35, 0.8) * FACING, rgb(255, 235, 140), cylinder, Enum.Material.Neon)
		part(p, Vector3.new(0.1, 0.2, 0.2), CFrame.new(side * 0.85, 0.35, 0.9) * FACING, BLACK, cylinder)
	end
	for i = -4, 4 do -- a wide grin
		part(p, Vector3.new(0.2, 0.3, 0.1), CFrame.new(i * 0.23, -0.65 + i * i * 0.028, 0.8), rgb(255, 235, 140), nil, Enum.Material.Neon)
	end
end

local function jack(p: Instance)
	part(p, Vector3.new(1.8, 1.8, 1.8), CFrame.new(0, 0, -0.2), rgb(255, 225, 200), ball)
	for ring = 0, 3 do
		part(p, Vector3.new(0.14, 0.9, 0.9), CFrame.new(0, -1 - ring * 0.32, -0.3) * CFrame.Angles(0, 0, math.rad(90 + ring % 2 * 16 - 8)), rgb(120, 130, 150), cylinder, Enum.Material.Metal)
	end
	part(p, Vector3.new(2.4, 1.2, 1.8), CFrame.new(0, -2.8, -0.3), rgb(190, 50, 60))
	part(p, Vector3.new(2.4, 0.2, 1.8), CFrame.new(0, -2.3, -1.3) * CFrame.Angles(math.rad(-70), 0, 0), rgb(235, 190, 80))
	eyes(p, 0.3, 0.55, 0.38, 0.55, 0.24)
	part(p, Vector3.one * 0.45, CFrame.new(0, -0.05, 0.75), rgb(220, 50, 50), ball)
	part(p, Vector3.new(0.1, 0.5, 1), CFrame.new(0, -0.5, 0.62) * CFrame.Angles(math.rad(25), 0, 0) * FACING, rgb(150, 30, 45), cylinder)
	for i, x in { -0.8, 0, 0.8 } do -- a jester's hat
		part(p, Vector3.new(0.6, 1.1, 0.5), CFrame.new(x * 0.9, 1.05, -0.2) * CFrame.Angles(0, 0, -x * 0.9), if i == 2 then rgb(235, 190, 80) else rgb(140, 60, 170))
		part(p, Vector3.one * 0.35, CFrame.new(x * 1.5, 1.6 - math.abs(x) * 0.35, -0.2), rgb(255, 215, 90), ball)
	end
end

local function bust(p: Instance)
	local marble = rgb(225, 225, 230)
	part(p, Vector3.new(1.8, 2, 1.8), CFrame.new(0, 0.1, 0), marble, ball)
	part(p, Vector3.new(0.9, 0.9, 0.9), CFrame.new(0, -1.1, -0.1), marble)
	part(p, Vector3.new(2.6, 0.9, 1.2), CFrame.new(0, -1.7, -0.1), marble)
	for i = -3, 3 do -- curls
		part(p, Vector3.one * 0.55, CFrame.new(i * 0.28, 0.95 - i * i * 0.05, 0.15), marble:Lerp(rgb(170, 175, 190), i % 2 * 0.4), ball)
	end
	eyes(p, 0.25, 0.6, 0.36, 0.5, 0.12)
	part(p, Vector3.new(0.3, 0.4, 0.45), CFrame.new(0, 0, 0.85), marble)
	part(p, Vector3.new(0.12, 0.85, 0.7), CFrame.new(0, -0.55, 0.78) * CFrame.Angles(math.rad(15), 0, 0) * FACING, BLACK, cylinder)
end

local function portrait(p: Instance)
	local gold = rgb(215, 170, 70)
	part(p, Vector3.new(3, 3.6, 0.1), CFrame.new(0, 0, -0.9), rgb(70, 95, 90))
	for _, side in { -1, 1 } do
		part(p, Vector3.new(0.4, 4.2, 0.4), CFrame.new(side * 1.6, 0, -0.8), gold)
		part(p, Vector3.new(3.6, 0.4, 0.4), CFrame.new(0, side * 1.95, -0.8), gold)
	end
	part(p, Vector3.new(1.3, 1.1, 1.3), CFrame.new(0, -1.1, -0.4), rgb(120, 60, 80))
	part(p, Vector3.one * 1.7, CFrame.new(0, 0.1, 0.2), rgb(235, 200, 170), ball)
	part(p, Vector3.new(1.5, 0.6, 1.4), CFrame.new(0, 0.8, 0), rgb(75, 50, 40))
	eyes(p, 0.3, 0.8, 0.36, 0.62, 0.16)
	part(p, Vector3.new(0.12, 0.45, 0.8), CFrame.new(0, -0.38, 0.9) * CFrame.Angles(math.rad(18), 0, 0) * FACING, BLACK, cylinder)
	part(p, Vector3.new(0.8, 0.12, 0.12), CFrame.new(0, -0.1, 1.02), rgb(75, 50, 40)) -- moustache
end

local function ghost(p: Instance)
	local sheet = rgb(245, 245, 255)
	part(p, Vector3.one * 2, CFrame.new(0, 0.2, 0), sheet, ball)
	part(p, Vector3.new(1.9, 1.9, 1.9), CFrame.new(0, -0.7, 0) * CFrame.Angles(0, 0, math.rad(90)), sheet, cylinder)
	for i = -1, 1 do
		part(p, Vector3.one * 0.62, CFrame.new(i * 0.62, -1.7, 0.3), sheet, ball)
	end
	for _, side in { -0.4, 0.4 } do
		part(p, Vector3.new(0.12, 0.6, 0.42), CFrame.new(side, 0.4, 0.95) * FACING, BLACK, cylinder)
		part(p, Vector3.one * 0.35, CFrame.new(side * 1.7, 0, 0.75), rgb(255, 170, 190), ball)
	end
	part(p, Vector3.new(0.12, 0.55, 0.55), CFrame.new(0, -0.3, 1) * FACING, BLACK, cylinder)
	part(p, Vector3.new(0.7, 0.9, 0.7), CFrame.new(0, 1.5, 0), rgb(255, 120, 150)) -- party hat
	part(p, Vector3.one * 0.35, CFrame.new(0, 2.05, 0), rgb(255, 215, 90), ball)
end

ScareArt.skins = {
	SK_Lunge = { sound = "Scare", pitch = 1, build = mannequin, backdrop = 0.45, motion = "lunge" },
	SK_LightsOut = { sound = "Scare", pitch = 0.8, build = lightsOut, backdrop = 0, motion = "appear" },
	SK_Jack = { sound = "Spring", pitch = 1, build = jack, backdrop = 0.5, motion = "bounce" },
	SK_Bust = { sound = "Scare", pitch = 1.15, build = bust, backdrop = 0.45, motion = "lunge" },
	SK_Portrait = { sound = "Scare", pitch = 1.3, build = portrait, backdrop = 0.45, motion = "lunge" },
	SK_Confetti = { sound = "Spring", pitch = 1.25, build = ghost, backdrop = 0.6, motion = "bounce" },
} :: { [string]: Skin }

-- Puts the face into a frame. Returns a function that moves the camera: 1 is far, 0 is face to face.
function ScareArt.view(parent: Instance, skin: string): (any, (number, number) -> ())
	local view = Ui.make("ViewportFrame", parent, {
		Name = "Face", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		Ambient = rgb(150, 145, 155), LightColor = rgb(255, 245, 230), LightDirection = Vector3.new(-0.4, -1, -1),
	})
	local model = Instance.new("Model")
	ScareArt.skins[skin].build(model)
	model.Parent = view
	local camera = Instance.new("Camera")
	camera.FieldOfView = 55
	camera.Parent = view
	view.CurrentCamera = camera
	local function look(distance: number, tilt: number)
		camera.CFrame = CFrame.lookAt(Vector3.new(0, -0.2, 3.6 + distance * 14), Vector3.new(0, -0.2, 0)) * CFrame.Angles(0, 0, tilt)
	end
	look(0.12, 0)
	return view, look
end

-- Plays the whole scare over the screen. `still` leaves out the shaking.
function ScareArt.play(gui: Instance, skinId: string, seconds: number, still: boolean)
	local skin = ScareArt.skins[skinId]
	local layer = Ui.make("Frame", gui, { Name = "Scare", Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 1 })
	local view, look = ScareArt.view(layer, skinId)
	local startedAt = os.clock()
	local connection: RBXScriptConnection
	connection = RunService.RenderStepped:Connect(function()
		local t = os.clock() - startedAt
		if t >= seconds then
			connection:Disconnect()
			layer:Destroy()
			return
		end
		local arrive = math.clamp(t / 0.22, 0, 1)
		local leave = math.clamp((t - (seconds - 0.2)) / 0.2, 0, 1)
		local shake = if still then 0 else math.sin(t * 38) * 0.06 * (1 - t / seconds)
		layer.BackgroundTransparency = 1 - (1 - skin.backdrop) * arrive * (1 - leave)
		if skin.motion == "appear" then
			view.ImageTransparency = math.max(1 - math.clamp((t - 0.35) / 0.15, 0, 1), leave)
			look(0.1 - t * 0.05, shake)
		elseif skin.motion == "bounce" then
			local hop = math.exp(-t * 5) * math.cos(t * 16)
			view.Position = UDim2.fromScale(0, hop * 0.8 + leave)
			look(0.05, if still then 0 else hop * 0.4)
		else
			look((1 - arrive) ^ 2 + leave * 0.3, shake)
			view.ImageTransparency = leave
		end
	end)
end

return ScareArt
