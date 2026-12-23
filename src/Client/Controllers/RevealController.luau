--!strict
-- The reveal panel: what changed, before and after, and how the group voted.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage:WaitForChild("Net"))

local RevealController = {}

local RED, GREEN = Color3.fromRGB(255, 120, 110), Color3.fromRGB(120, 220, 150)

local gui: any

local function addModel(view: ViewportFrame, source: Model): (Vector3, Vector3, CFrame)
	local copy = source:Clone()
	copy.Parent = view
	local box, size = copy:GetBoundingBox()
	return box.Position - size / 2, box.Position + size / 2, copy:GetPivot()
end

local function clearViews()
	for _, view in { gui.Panel.Views.Before, gui.Panel.Views.After } do
		for _, child in view:GetChildren() do
			if child:IsA("Model") or child:IsA("Camera") then
				child:Destroy()
			end
		end
	end
end

-- Both pictures use one camera, so a change of size or position stays visible.
local function fillViews(folder: Instance)
	local views = gui.Panel.Views
	local low1, high1, pivot = addModel(views.Before, folder:WaitForChild("Before") :: Model)
	local low2, high2 = addModel(views.After, folder:WaitForChild("After") :: Model)
	local low, high = low1:Min(low2), high1:Max(high2)
	local centre = (low + high) / 2
	local distance = math.max((high - low).Magnitude, 2) * 1.15
	local direction = (pivot.LookVector + pivot.RightVector * 0.35 + Vector3.new(0, 0.25, 0)).Unit
	for _, view in { views.Before, views.After } do
		local camera = Instance.new("Camera")
		camera.FieldOfView = 50
		camera.CFrame = CFrame.lookAt(centre + direction * distance, centre)
		camera.Parent = view
		view.CurrentCamera = camera
	end
end

local function show(data: any)
	local panel = gui.Panel
	clearViews()
	panel.Verdict.Text = if data.groupCorrect then "✓ Right call!" else "× Wrong call. Strike!"
	panel.Verdict.TextColor3 = if data.groupCorrect then GREEN else RED
	panel.Views.Visible = data.anomaly ~= nil
	if data.anomaly then
		panel.Title.Text = `“{data.anomaly.logName}”`
		panel.Detail.Text = data.anomaly.reveal
	else
		panel.Title.Text = "Nothing changed"
		panel.Detail.Text = "The gallery was exactly as you left it."
	end
	local mine = if data.yourVote == nil
		then "You didn't vote"
		elseif data.yourVote == data.correctDoor then "You were right"
		else "You were wrong"
	panel.Votes.Text = `× {data.red}   ✓ {data.green}   {mine}`
	gui.Enabled = true
	if data.anomaly then
		local folder = ReplicatedStorage:WaitForChild("RevealModels", 3)
		if folder then
			fillViews(folder)
		end
	end
end

function RevealController.Init(_modules: { [string]: any })
	gui = (Players.LocalPlayer :: any):WaitForChild("PlayerGui"):WaitForChild("Reveal")
end

function RevealController.Start()
	Net.onClient("RevealData", show)
	Net.onClient("StateUpdate", function(state)
		if state.phase ~= "Reveal" then
			gui.Enabled = false
			clearViews()
		end
	end)
end

return RevealController
