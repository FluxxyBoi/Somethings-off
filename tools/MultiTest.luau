--!nonstrict
-- Server side of a test with several clients. Start one from Edit mode:
--   task.spawn(function() game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(3, "MultiTest") end)
-- then on the server: local test = require(game.ServerStorage.DevTools.MultiTest); test.start(orders)
-- `orders` maps a player's index to bot attributes (see AutoPlayer). Read test.log afterwards.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MultiTest = { log = {} }

local began = os.clock()

function MultiTest.note(text)
	table.insert(MultiTest.log, string.format("%6.1fs %s", os.clock() - began, text))
end

function MultiTest.order(player, orders)
	for name, value in orders do
		player:SetAttribute(name, value)
	end
end

function MultiTest.join(player, orders)
	MultiTest.order(player, orders or {})
	local copy = script.Parent.AutoPlayer:Clone()
	copy.Parent = player:WaitForChild("PlayerGui")
end

-- Waits until the log has `text` after line `from`, or `seconds` pass. Returns whether it appeared.
function MultiTest.waitFor(text, from, seconds)
	local deadline = os.clock() + seconds
	local index = from
	repeat
		while index <= #MultiTest.log do
			if string.find(MultiTest.log[index], text, 1, true) then
				return true
			end
			index += 1
		end
		task.wait(0.1)
	until os.clock() > deadline
	return false
end

-- MultiTest.config("Shift", "hoursToWin", 2) changes a live setting for this test only.
function MultiTest.config(section, key, value)
	return game.ServerStorage:WaitForChild("TestAgent"):Invoke("config", section, key, value)
end

-- MultiTest.call("ProfileService", "get", player) runs a service function in the live game.
function MultiTest.call(service, name, ...)
	return game.ServerStorage:WaitForChild("TestAgent"):Invoke("call", service, name, ...)
end

-- See TestAgent for the commands: "failNext", "stored", "productId".
function MultiTest.agent(...)
	return game.ServerStorage:WaitForChild("TestAgent"):Invoke(...)
end

-- One line per player with their funnel steps, and one per custom event.
function MultiTest.telemetry()
	local recent, steps = game.ServerStorage:WaitForChild("TestAgent"):Invoke("telemetry")
	local funnel, counts, sample, lines = {}, {}, {}, {}
	for _, item in recent do
		if table.find(steps, item.name) then
			funnel[item.player] = (if funnel[item.player] then funnel[item.player] .. " > " else "") .. item.name
		else
			counts[item.name] = (counts[item.name] or 0) + 1
			sample[item.name] = `{item.value} | {table.concat(item.fields, " | ")}`
		end
	end
	for name, text in funnel do
		table.insert(lines, `{name}: {text}`)
	end
	for name, count in counts do
		table.insert(lines, `{name} x{count}, last: {sample[name]}`)
	end
	return table.concat(lines, "\n")
end

function MultiTest.setup()
	began = os.clock()
	if not game.ServerStorage:FindFirstChild("TestAgent") then
		script.Parent.TestAgent:Clone().Parent = game.ServerScriptService
	end
	if not ReplicatedStorage:FindFirstChild("BotReport") then
		script.Parent.PlaytestBot:Clone().Parent = ReplicatedStorage
		local remote = Instance.new("RemoteEvent")
		remote.Name = "BotReport"
		remote.Parent = ReplicatedStorage
		remote.OnServerEvent:Connect(function(player, text)
			MultiTest.note(`{player.Name}: {text}`)
		end)
	end
end

function MultiTest.start(orders)
	MultiTest.setup()
	for index, player in Players:GetPlayers() do
		MultiTest.join(player, orders[index])
	end
end

return MultiTest
