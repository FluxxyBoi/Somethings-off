--!strict
-- The one-card tutorial and first-shift guidance (GDD: First-time experience). Loop 1 draws floor
-- arrows along the route to the GREEN door. In loop 2 a pulsing hint explains tagging to anyone who
-- has not tagged yet, and tagging draws arrows to the RED door.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Net = require(ReplicatedStorage:WaitForChild("Net"))

local TutorialController = {}

local ARROW_SPACING = 7
local ARROW_COLOR = Color3.fromRGB(255, 205, 90)

local HUDController: any
local TagController: any
local hud: any
local card: any
local arrows: Folder? = nil

local function clearArrows()
	if arrows then
		arrows:Destroy()
		arrows = nil
	end
end

-- `door` is "Green" or "Red"; nil stops at the Decision Hall, when the answer is not certain.
local function routePoints(door: string?): { Vector3 }
	local nodes = CollectionService:GetTagged(Config.Tag.PathNode)
	table.sort(nodes, function(a, b)
		return a:GetAttribute("Order") < b:GetAttribute("Order")
	end)
	local points = {}
	for _, node in nodes do
		table.insert(points, (node :: BasePart).Position)
	end
	for _, zone in CollectionService:GetTagged(Config.Tag.DoorZone) do
		if door and zone:GetAttribute("Door") == door then
			local position = (zone :: BasePart).Position
			table.insert(points, position + Vector3.new(0, 0, 8)) -- in front of the door
			table.insert(points, position)
		end
	end
	return points
end

local function drawArrows(door: string?, onlyLast: number?)
	clearArrows()
	local folder = Instance.new("Folder")
	folder.Name = "TutorialArrows"
	local points = routePoints(door)
	for i = if onlyLast then math.max(1, #points - onlyLast) else 1, #points - 1 do
		local from = Vector3.new(points[i].X, 0.08, points[i].Z)
		local to = Vector3.new(points[i + 1].X, 0.08, points[i + 1].Z)
		local count = math.max(1, math.round((to - from).Magnitude / ARROW_SPACING))
		for step = 1, count do
			local at = CFrame.lookAt(from:Lerp(to, step / count), to + (to - from))
			for _, side in { -1, 1 } do
				local bar = Instance.new("Part")
				bar.Anchored, bar.CanCollide, bar.CanQuery, bar.CanTouch = true, false, false, false
				bar.Material = Enum.Material.Neon
				bar.Color = ARROW_COLOR
				bar.Size = Vector3.new(0.3, 0.05, 1.5)
				bar.CFrame = at * CFrame.new(side * 0.45, 0, 0) * CFrame.Angles(0, math.rad(side * 40), 0)
				bar.Parent = folder
			end
		end
	end
	folder.Parent = Workspace
	arrows = folder
end

local function closeCard()
	card.Enabled = false
end

local function openCard()
	card.Enabled = true
	card.Close.Activated:Once(closeCard)
	local from: Vector3? = nil
	local connection: RBXScriptConnection
	connection = RunService.Heartbeat:Connect(function()
		local character = Players.LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not card.Enabled then
			connection:Disconnect()
		elseif root and character:FindFirstChildOfClass("Humanoid").FloorMaterial ~= Enum.Material.Air then
			local start = from or root.Position
			from = start
			if ((root.Position - start) * Vector3.new(1, 0, 1)).Magnitude > 1.5 then
				closeCard()
			end
		end
	end)
end

local HINTS = {
	[Enum.PreferredInput.Touch] = "Something odd? Tap it to tag it.",
	[Enum.PreferredInput.Gamepad] = "Something odd? Aim at it and press X to tag it.",
	[Enum.PreferredInput.KeyboardAndMouse] = "Something odd? Click it to tag it.",
}

local pulse: Tween? = nil

local function stopPulse()
	if pulse then
		pulse:Cancel()
		pulse = nil
		hud.Caption.TextTransparency = 0
	end
end

local function showTagHint()
	HUDController.caption(HINTS[UserInputService.PreferredInput] or HINTS[Enum.PreferredInput.KeyboardAndMouse])
	local tween = TweenService:Create(hud.Caption, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { TextTransparency = 0.6 })
	tween:Play()
	pulse = tween
end

function TutorialController.Init(modules: { [string]: any })
	HUDController = modules.HUDController
	TagController = modules.TagController
	local playerGui = (Players.LocalPlayer :: any):WaitForChild("PlayerGui")
	card = playerGui:WaitForChild("TutorialCard")
	hud = playerGui:WaitForChild("HUD")
end

function TutorialController.Start()
	local cardShown = false
	local lastKey = ""
	local tagLoop = false -- this loop teaches tagging
	local certain = false -- loop 2 of a shift always has an anomaly
	local tagged = false

	Net.onClient("TagsUpdate", function()
		if tagLoop and not tagged and #TagController.mine() > 0 then
			tagged = true
			stopPulse()
			HUDController.caption(if certain then "Tagged! Something changed, so take the RED door." else nil, 6)
			if certain then
				drawArrows("Red", 3)
			end
		end
	end)

	Net.onClient("StateUpdate", function(state)
		if state.guided and not cardShown and state.phase ~= "Results" and state.phase ~= "ModeVote" then
			cardShown = true
			openCard()
		end
		local key = `{state.mode}:{state.phase}:{state.loop}:{state.role}`
		if key == lastKey then
			return
		end
		lastKey = key
		clearArrows()
		stopPulse()
		tagLoop, tagged = false, false
		HUDController.caption(nil)
		if state.phase ~= "Walk" or state.role ~= "guard" or state.mode ~= "NightShift" or not state.guided or state.ownLoop > 2 then
			return
		end
		if state.loop == 1 then
			drawArrows("Green")
			HUDController.caption("Remember how it looks.")
			return
		end
		-- Someone who joined mid-shift gets the route on their first loop, but not the answer.
		if state.ownLoop == 1 then
			drawArrows(nil)
		end
		tagLoop, certain = true, state.loop == 2
		HUDController.caption("Walk it again. Did anything change?", 8)
		task.delay(state.hintDelay, function()
			if lastKey == key and not tagged then
				showTagHint()
			end
		end)
	end)
end

return TutorialController
