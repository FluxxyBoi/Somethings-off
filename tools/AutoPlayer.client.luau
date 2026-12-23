--!nonstrict
-- One bot per client for tests with several clients. MultiTest puts a copy in every PlayerGui.
-- It reads its orders from attributes on its player, set by the server:
--   BotVote = "right" | "wrong" | "none"; BotTag = boolean; BotMode = mode to vote for at the end;
--   BotCurate = comma list of "MenuId:ExhibitId" ("Swap:One+Other"), or "bluff", or "idle" (let the timer run out);
--   BotFire = JSON ["Remote", args...], sent whenever it changes;
--   BotHostile = also send requests this player must not be allowed to make

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local bot = require(ReplicatedStorage:WaitForChild("PlaytestBot"))
local Net = require(ReplicatedStorage:WaitForChild("Net"))
local report = ReplicatedStorage:WaitForChild("BotReport")
local player = Players.LocalPlayer
local gui = player.PlayerGui
repeat
	task.wait()
until player.Character and player.Character:FindFirstChild("Head")
local baseline = bot.look()
local latest = nil

local function say(text)
	report:FireServer(text)
end

local function guard()
	local stuck = bot.walkRoute(if player:GetAttribute("BotTag") then bot.tagger(baseline) else nil)
	if stuck then
		say(stuck)
		return
	end
	local changed = bot.changedSince(baseline)
	local order = player:GetAttribute("BotVote") or "right"
	if order == "none" then
		say(`saw[{table.concat(changed, ",")}] and did not vote`)
		return
	end
	local red = #changed > 0
	if order == "wrong" then
		red = not red
	end
	bot.vote(red)
	say(`saw[{table.concat(changed, ",")}] voted {if red then "RED" else "GREEN"}`)
end

-- Sends everything this role must not be able to do. The server log shows whether any of it worked.
local function misbehave(role)
	local fire = function(name, ...)
		Net.get(name):FireServer(...)
	end
	fire("CuratorApply", "Hide", { "PH_Portrait_01" })
	fire("CuratorApply", "Done", {})
	fire("CuratorApply", "Hide", { "SC_Pedestal_01" }) -- not allowed on this exhibit
	fire("CuratorApply", "Explode", { "PH_Bench_01" })
	fire("TagRequest", "PH_Bench_01")
	fire("TagRequest", "GS_Till_01")
	fire("PingRequest", player.Character.Head.Position)
	fire("PingRequest", Vector3.new(0 / 0, 0, 0))
	fire("EmoteRequest", "PaidEmote")
	fire("ModeVote", "SwapShift")
	fire("ModeVote", "DailyShift")
	say(`misbehaved as {role}`)
end

local function curate()
	local order = player:GetAttribute("BotCurate") or "bluff"
	if order == "idle" then
		say("curating nothing until time runs out")
		return
	end
	if order ~= "bluff" then
		for _, item in string.split(order, ",") do
			local parts = string.split(item, ":")
			Net.get("CuratorApply"):FireServer(parts[1], string.split(parts[2], "+"))
			task.wait(0.5)
		end
	end
	say(`curated {order}; menu says "{gui.Curator.Panel.Header.Help.Text}"`)
	Net.get("CuratorApply"):FireServer("Done", {})
end

player:GetAttributeChangedSignal("BotFire"):Connect(function()
	local list = game:GetService("HttpService"):JSONDecode(player:GetAttribute("BotFire"))
	Net.get(list[1]):FireServer(table.unpack(list, 2))
end)
Net.onClient("Notice", function(text)
	say(`notice: {text}`)
end)
Net.onClient("ScarePlay", function(data)
	task.wait(0.15)
	local shown = if gui.ScareScreen:FindFirstChild("Scare") then "full scare" elseif workspace.Map:FindFirstChild("BooSticker", true) then "sticker" else "nothing"
	say(`scared: {data.skin} at {data.exhibitId} by {data.fromName}, boo={data.boo}, on screen: {shown}`)
end)

workspace.CurrentCamera:GetPropertyChangedSignal("CameraType"):Connect(function()
	local at = if latest then `{latest.mode} {latest.phase} as {latest.role}` else "before any state"
	say(`camera is now {workspace.CurrentCamera.CameraType.Name} ({at})`)
end)

local lastKey = ""
Net.onClient("StateUpdate", function(state)
	latest = state
	local key = `{state.mode}:{state.phase}:{state.loop}:{state.role}`
	if key == lastKey then
		return
	end
	local wasVoteOfSameLoop = lastKey == `{state.mode}:Vote:{state.loop}:{state.role}`
	lastKey = key
	task.wait(0.4)
	if player:GetAttribute("BotHostile") and state.role ~= "guard" then
		misbehave(`{state.role} in {state.phase}`)
	elseif player:GetAttribute("BotHostile") and state.phase == "Curate" then
		misbehave("finder in Curate")
	end
	if state.phase == "Walk" and state.role == "guard" and not wasVoteOfSameLoop then
		guard()
	elseif state.phase == "Curate" and state.role == "curator" then
		curate()
	elseif state.phase == "Curate" then
		local camera = workspace.CurrentCamera.CameraType.Name
		say(`waits in the Break Room: status "{gui.HUD.Status.Text}", at {player.Character.HumanoidRootPart.Position}, camera {camera}`)
	elseif state.phase == "Walk" and state.role == "waiting" then
		task.wait(1)
		say(`waiting: status "{gui.HUD.Status.Text}", CCTV {gui.Cctv.Enabled} ({gui.Cctv.Label.Text})`)
	elseif state.phase == "Reveal" then
		task.wait(0.4)
		local panel = gui.Reveal.Panel
		say(`reveal: {panel.Verdict.Text} | {panel.Title.Text} | {panel.Detail.Text} | {panel.Votes.Text} | {panel.Points.Text}`)
	elseif state.phase == "Results" then
		task.wait(0.5)
		say(`results: {bot.results()}`)
		local mode = player:GetAttribute("BotMode")
		if mode then
			Net.get("ModeVote"):FireServer(mode)
		end
	end
end)
