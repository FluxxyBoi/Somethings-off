--!nonstrict
-- Plays through the real client: walks the path at normal speed, compares what it sees with
-- loop 1, and picks a door. Playtests only. On the server:
--   game.ServerStorage.DevTools.PlaytestBot:Clone().Parent = game.ReplicatedStorage
-- then on the client:
--   return require(game.ReplicatedStorage.PlaytestBot).play({ loops = 9 })
-- Options: loops, wrong (always pick the wrong door), tag (tag what changed), stopAtReveal, baseline.
-- MultiTest and AutoPlayer reuse look, walkRoute and vote for tests with several clients.

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local player = Players.LocalPlayer
local gui = player.PlayerGui

local function look()
	local seen = {}
	for _, model in CollectionService:GetTagged("Exhibit") do
		local parts = {}
		for _, d in model:GetDescendants() do
			-- Animated exhibits move every frame; the Behaviour attribute covers them.
			if d:IsA("BasePart") and d.Name ~= "SecondHand" and d.Name ~= "MinuteHand" and not model:GetAttribute("Behaviour") then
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

local function nodes()
	local list = CollectionService:GetTagged("PathNode")
	table.sort(list, function(a, b)
		return a:GetAttribute("Order") < b:GetAttribute("Order")
	end)
	return list
end

local function changedSince(baseline)
	local changed = {}
	for id, state in look() do
		if state ~= baseline[id] then
			table.insert(changed, id)
		end
	end
	return changed
end

-- Walks from wherever the loop starts to the Decision Hall. onNode(position) runs at every node.
-- Returns nil, or a description of where it got stuck.
local function walkRoute(onNode)
	local root = player.Character.HumanoidRootPart
	if root.Position.Z > 18 and root.Position.X < 40 then -- in the airlock: leave by the exit
		walk(33, 24)
		walk(45, 24)
	end
	local inStaffRoom = root.Position.X < 40 and root.Position.Z < 18
	if inStaffRoom then -- line up with the door first
		walk(37, 7)
		walk(44, 7)
	end
	for i, node in nodes() do
		if i > 1 then -- node 1 is in the Staff Room
			if not walk(node.Position.X, node.Position.Z) then
				return `STUCK before node {i} at {player.Character.HumanoidRootPart.Position}`
			end
			if onNode then
				onNode(node.Position)
			end
		end
	end
	return nil
end

local function vote(red)
	local x = if red then 18 else 32
	walk(x, 36)
	walk(x, 27)
end

-- Tags each changed exhibit when a path node is close enough, through the real remote.
local function tagger(baseline)
	local sent = {}
	return function()
		for _, id in changedSince(baseline) do
			for _, model in CollectionService:GetTagged("Exhibit") do
				if model:GetAttribute("ExhibitId") == id and not sent[id] then
					local at = model:GetBoundingBox().Position
					if (at - player.Character.Head.Position).Magnitude < 13 then
						sent[id] = true
						game.ReplicatedStorage.Remotes.TagRequest:FireServer(id)
					end
				end
			end
		end
	end
end

local function results()
	local panel = gui.Results.Panel
	local rows = {}
	for _, row in panel.Rows:GetChildren() do
		if row:IsA("TextLabel") and row.Visible then
			table.insert(rows, row.Text)
		end
	end
	return `{panel.Outcome.Text} | {panel.Summary.Text} | {table.concat(rows, " / ")}`
end

local function play(options)
	local log = {}
	local began = os.clock()
	local function note(text)
		table.insert(log, string.format("%5.1fs %s", os.clock() - began, text))
	end
	local baseline = options.baseline or look()
	for loop = 1, options.loops do
		local stuck = walkRoute(if options.tag then tagger(baseline) else nil)
		if stuck then
			note(stuck)
			break
		end
		local changed = changedSince(baseline)
		local red = #changed > 0
		if options.wrong then
			red = not red
		end
		vote(red)
		local waited = os.clock()
		repeat
			task.wait(0.05)
		until gui.Reveal.Enabled or os.clock() - waited > 25
		task.wait(0.5)
		local panel = gui.Reveal.Panel
		local function count(view)
			local model = view:FindFirstChildWhichIsA("Model")
			return if model then #model:GetDescendants() else 0
		end
		note(string.format("loop %d saw[%s] chose %s | %s | %s | %s | %s | views %d/%d | clock %s", loop, table.concat(changed, ","),
			if red then "RED" else "GREEN", panel.Verdict.Text, panel.Title.Text, panel.Detail.Text, panel.Points.Text,
			count(panel.Views.Before), count(panel.Views.After), gui.HUD.Top.Clock.Text))
		if options.stopAtReveal then
			break
		end
		repeat
			task.wait(0.05)
		until not gui.Reveal.Enabled
		task.wait(0.3)
		if gui.Results.Enabled then
			note("RESULTS " .. results())
			break
		end
	end
	return table.concat(log, "\n")
end

return { play = play, look = look, walk = walk, walkRoute = walkRoute, changedSince = changedSince, vote = vote, tagger = tagger, results = results }
