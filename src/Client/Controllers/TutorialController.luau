--!strict
-- The one-card tutorial and first-shift guidance (GDD: First-time experience). Loop 1 draws floor
-- arrows along the route to the GREEN door; later loops have none. The tag hint arrives in M2.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Net = require(ReplicatedStorage:WaitForChild("Net"))

local TutorialController = {}

local ARROW_SPACING = 7
local ARROW_COLOR = Color3.fromRGB(255, 205, 90)

local HUDController: any
local card: any
local arrows: Folder? = nil

local function clearArrows()
	if arrows then
		arrows:Destroy()
		arrows = nil
	end
end

local function routePoints(): { Vector3 }
	local nodes = CollectionService:GetTagged(Config.Tag.PathNode)
	table.sort(nodes, function(a, b)
		return a:GetAttribute("Order") < b:GetAttribute("Order")
	end)
	local points = {}
	for _, node in nodes do
		table.insert(points, (node :: BasePart).Position)
	end
	for _, zone in CollectionService:GetTagged(Config.Tag.DoorZone) do
		if zone:GetAttribute("Door") == "Green" then
			local position = (zone :: BasePart).Position
			table.insert(points, position + Vector3.new(0, 0, 8)) -- in front of the door
			table.insert(points, position)
		end
	end
	return points
end

local function drawArrows()
	clearArrows()
	local folder = Instance.new("Folder")
	folder.Name = "TutorialArrows"
	local points = routePoints()
	for i = 1, #points - 1 do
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
	local connection: RBXScriptConnection
	connection = RunService.Heartbeat:Connect(function()
		local character = Players.LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not card.Enabled then
			connection:Disconnect()
		elseif humanoid and humanoid.MoveDirection.Magnitude > 0 then
			closeCard()
		end
	end)
end

function TutorialController.Init(modules: { [string]: any })
	HUDController = modules.HUDController
	card = (Players.LocalPlayer :: any):WaitForChild("PlayerGui"):WaitForChild("TutorialCard")
end

function TutorialController.Start()
	local cardShown = false
	local lastKey = ""
	Net.onClient("StateUpdate", function(state)
		if state.guided and not cardShown and state.phase ~= "Results" then
			cardShown = true
			openCard()
		end
		local key = `{state.phase}:{state.loop}`
		if key == lastKey then
			return
		end
		lastKey = key
		clearArrows()
		if state.phase ~= "Walk" or not state.guided or state.loop > 2 then
			HUDController.caption(nil)
		elseif state.loop == 1 then
			drawArrows()
			HUDController.caption("Remember how it looks.")
		else
			HUDController.caption("Walk it again. Did anything change?", 8)
		end
	end)
end

return TutorialController
