--!nonstrict
-- Plays through the real client: walks the path at normal speed, compares what it sees with
-- loop 1, and picks a door. Playtests only. On the server:
--   game.ServerStorage.DevTools.PlaytestBot:Clone().Parent = game.ReplicatedStorage
-- then on the client:
--   return require(game.ReplicatedStorage.PlaytestBot)({ loops = 9 })
-- Options: loops, wrong (always pick the wrong door), stopAtReveal, baseline.

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local player = Players.LocalPlayer
local gui = player.PlayerGui

local function look()
	local seen = {}
	for _, model in CollectionService:GetTagged("Exhibit") do
		local parts = {}
		for _, d in model:GetDescendants() do
			-- Spinning parts move every frame; the Behaviour attribute covers them.
			if d:IsA("BasePart") and not d:FindFirstAncestor("Spinner") and not model:GetAttribute("Behaviour") then
				table.insert(parts, d.Name .. tostring(d.CFrame) .. tostring(d.Size) .. tostring(d.Color) .. d.Transparency)
			end
		end
		table.sort(parts)
		seen[model:GetAttribute("ExhibitId")] = table.concat(parts) .. tostring(model:GetAttribute("Behaviour"))
	end
	return seen
end

local function walk(x, z)
	local target = Vector3.new(x, 3, z)
	local deadline = os.clock() + 12
	while os.clock() < deadline do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if root and humanoid then
			local flat = (root.Position - target) * Vector3.new(1, 0, 1)
			if flat.Magnitude < 2 then
				return true
			end
			humanoid:MoveTo(target)
		end
		task.wait(0.05)
	end
	return false
end

local function play(options)
	local log = {}
	local began = os.clock()
	local function note(text)
		table.insert(log, string.format("%5.1fs %s", os.clock() - began, text))
	end
	local nodes = CollectionService:GetTagged("PathNode")
	table.sort(nodes, function(a, b)
		return a:GetAttribute("Order") < b:GetAttribute("Order")
	end)
	local baseline = options.baseline or look()
	for loop = 1, options.loops do
		local root = player.Character.HumanoidRootPart
		if root.Position.Z > 18 then -- in the airlock: leave by the exit
			walk(33, 24)
			walk(45, 24)
		end
		for i, node in nodes do
			if (i > 1 or root.Position.X < 40 and root.Position.Z < 18) and not walk(node.Position.X, node.Position.Z) then
				note("STUCK before node " .. i .. " at " .. tostring(root.Position))
				return table.concat(log, "\n")
			end
		end
		local changed = {}
		for id, state in look() do
			if state ~= baseline[id] then
				table.insert(changed, id)
			end
		end
		local red = #changed > 0
		if options.wrong then
			red = not red
		end
		local x = if red then 18 else 32
		walk(x, 36)
		walk(x, 27)
		local waited = os.clock()
		repeat
			task.wait(0.05)
		until gui.Reveal.Enabled or os.clock() - waited > 5
		task.wait(0.5)
		local panel = gui.Reveal.Panel
		local function count(view)
			local model = view:FindFirstChildWhichIsA("Model")
			return if model then #model:GetDescendants() else 0
		end
		note(string.format("loop %d saw[%s] chose %s | %s | %s | views %d/%d | clock %s", loop, table.concat(changed, ","),
			if red then "RED" else "GREEN", panel.Verdict.Text, panel.Title.Text, count(panel.Views.Before), count(panel.Views.After), gui.HUD.Top.Clock.Text))
		if options.stopAtReveal then
			break
		end
		repeat
			task.wait(0.05)
		until not gui.Reveal.Enabled
		task.wait(0.3)
		if gui.Results.Enabled then
			local results = gui.Results.Panel
			note(`RESULTS {results.Outcome.Text} | {results.Summary.Text} | {results.Accuracy.Text} | {results.Missed.Text}`)
			break
		end
	end
	return table.concat(log, "\n")
end

return play
