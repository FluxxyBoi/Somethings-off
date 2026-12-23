--!strict
-- For players in the airlock: late joiners watch the gallery cameras until the next loop, and an
-- invisible barrier keeps them and early voters from walking back out through the vote doors.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Net = require(ReplicatedStorage:WaitForChild("Net"))

local CctvController = {}

local SECONDS_PER_CAMERA = 5

local gui: any
local card: any
local watching = false
local viewing = 0
local barrier: Folder? = nil

local function setBarrier(on: boolean)
	if barrier then
		barrier:Destroy()
		barrier = nil
	end
	if on then
		local folder = Instance.new("Folder")
		folder.Name = "AirlockBarrier"
		for _, name in { "RedDoor", "GreenDoor" } do
			local leaf = (Workspace :: any).Map.Doors[name] :: BasePart
			local wall = Instance.new("Part")
			wall.Anchored = true
			wall.Transparency = 1
			wall.CanQuery = false
			wall.Size = leaf.Size
			wall.CFrame = leaf.CFrame
			wall.Parent = folder
		end
		folder.Parent = Workspace
		barrier = folder
	end
end

local function cameras(): { BasePart }
	local list = (Workspace :: any).Map:WaitForChild("Cameras"):GetChildren()
	table.sort(list, function(a, b)
		return a:GetAttribute("Order") < b:GetAttribute("Order")
	end)
	return list
end

-- Each viewing has its own number, so an old loop can never touch the camera after it stopped.
local function watch()
	if watching then
		return
	end
	watching = true
	viewing += 1
	local mine = viewing
	local function on(): boolean
		return watching and viewing == mine
	end
	task.spawn(function()
		while on() and card.Enabled do -- read the rules first
			task.wait(0.1)
		end
		local list = cameras()
		local index = 0
		while on() do
			index = index % #list + 1
			local camera = Workspace.CurrentCamera :: Camera
			camera.CameraType = Enum.CameraType.Scriptable
			camera.CFrame = list[index].CFrame
			gui.Label.Text = `CCTV {index}/{#list}`
			gui.Enabled = true
			task.wait(SECONDS_PER_CAMERA)
		end
	end)
end

local function stopWatching()
	if watching then
		watching = false
		gui.Enabled = false
		local camera = Workspace.CurrentCamera :: Camera
		camera.CameraType = Enum.CameraType.Custom
	end
end

function CctvController.Init(_modules: { [string]: any })
	local playerGui = (Players.LocalPlayer :: any):WaitForChild("PlayerGui")
	gui = playerGui:WaitForChild("Cctv")
	card = playerGui:WaitForChild("TutorialCard")
end

function CctvController.Start()
	local player = Players.LocalPlayer
	player:GetAttributeChangedSignal(Config.Attribute.Held):Connect(function()
		setBarrier(player:GetAttribute(Config.Attribute.Held) == true)
	end)
	setBarrier(player:GetAttribute(Config.Attribute.Held) == true)
	Net.onClient("StateUpdate", function(state)
		-- Never in Swap Shift: finders must not see the Curator at work.
		if state.role == "waiting" and state.mode ~= "SwapShift" and (state.phase == "Walk" or state.phase == "Vote") then
			watch()
		else
			stopWatching()
		end
	end)
end

return CctvController
