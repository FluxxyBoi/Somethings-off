--!strict
-- The reveal panel: what changed, before and after, and how the group voted.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage:WaitForChild("Net"))

local RevealController = {}

local AnomalyFXController: any
local SettingsController: any
local gui: any

local function addModel(view: ViewportFrame, source: Model): (Vector3, Vector3, CFrame)
	local copy = source:Clone()
	copy.Parent = view
	local box, size = copy:GetBoundingBox()
	local low, high, pivot = box.Position - size / 2, box.Position + size / 2, copy:GetPivot()
	AnomalyFXController.animate(copy)
	return low, high, pivot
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

local VERDICTS: { [string]: { text: string, good: boolean } } = {
	right = { text = "✓ Right call!", good = true },
	wrong = { text = "× Wrong call. Strike!", good = false },
	changed = { text = "Something changed!", good = false },
	bluff = { text = "It was a bluff!", good = true },
}

local function pointsText(data: any): string
	if data.points == nil then
		return ""
	elseif data.isCurator and data.points == 0 then
		return if data.verdict == "bluff" then "Not enough of them fell for it. +0" else "Too obvious! +0"
	elseif data.isCurator then
		return `You fooled them for +{data.points}`
	elseif data.exact > 0 then
		return `You spotted it! +{data.points}`
	elseif data.loneWolf then
		return `Lone Wolf! +{data.points}`
	end
	return `+{data.points}`
end

local shownId = 0

local function show(data: any)
	shownId += 1
	local id = shownId
	local panel = gui.Panel
	clearViews()
	local verdict = VERDICTS[data.verdict]
	panel.Verdict.Text = verdict.text
	local color = if verdict.good then SettingsController.goodColor() else SettingsController.badColor()
	panel.Verdict.TextColor3 = color:Lerp(Color3.new(1, 1, 1), 0.4)
	panel.Views.Visible = #data.changes > 0
	panel.Title.Text = "Nothing changed"
	panel.Detail.Text = "The gallery was exactly as you left it."
	local mine = if data.isCurator or data.points == nil
		then ""
		elseif data.yourVote == nil then "You didn't vote"
		elseif data.yourVote == data.correctDoor then "You were right"
		else "You were wrong"
	panel.Votes.Text = `× {data.red}   ✓ {data.green}   {mine}`
	panel.Points.Text = pointsText(data)
	gui.Enabled = true
	if #data.changes == 0 then
		return
	end
	local root = ReplicatedStorage:WaitForChild("RevealModels", 3)
	for index, change in data.changes do
		if shownId ~= id or not gui.Enabled then
			return
		end
		panel.Title.Text = `“{change.logName}”`
		panel.Detail.Text = if #change.foundBy > 0
			then `{change.reveal} Tagged by {table.concat(change.foundBy, ", ")}.`
			else `{change.reveal} Nobody tagged it.`
		local folder = root and root:WaitForChild(tostring(index), 3)
		if folder then
			clearViews()
			fillViews(folder)
		end
		if index < #data.changes then
			task.wait(data.seconds / #data.changes)
		end
	end
end

function RevealController.Init(modules: { [string]: any })
	AnomalyFXController = modules.AnomalyFXController
	SettingsController = modules.SettingsController
	gui = (Players.LocalPlayer :: any):WaitForChild("PlayerGui"):WaitForChild("Reveal")
end

function RevealController.Start()
	Net.onClient("RevealData", show)
	Net.onClient("StateUpdate", function(state)
		if state.phase ~= "Reveal" then
			shownId += 1
			gui.Enabled = false
			clearViews()
		end
	end)
end

return RevealController
