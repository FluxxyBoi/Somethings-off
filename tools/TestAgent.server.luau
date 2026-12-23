--!nonstrict
-- Runs inside the game's own script environment during a test, so it can read live module state and
-- shorten waits. MultiTest.setup puts a copy in ServerScriptService. Never part of the live game:
-- DevTools stays in ServerStorage, where scripts do not run.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local Services = game:GetService("ServerScriptService"):WaitForChild("Services")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
local Telemetry = require(Services:WaitForChild("Telemetry"))
local Catalog = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalog"))
local MemoryData = require(game:GetService("ServerScriptService"):WaitForChild("MemoryData"))

local agent = Instance.new("BindableFunction")
agent.Name = "TestAgent"
agent.OnInvoke = function(command, section, key, value, ...)
	if command == "config" then
		assert(Config[section][key] ~= nil, "unknown setting")
		Config[section][key] = value
		return Config[section][key]
	elseif command == "telemetry" then
		return Telemetry.recent, Telemetry.STEPS
	elseif command == "call" then -- section is a service name, key one of its functions
		return require(Services:WaitForChild(section))[key](value, ...)
	elseif command == "failNext" then -- the next `key` requests to the store named `section` fail
		MemoryData.get(section).failNext = key
		return nil
	elseif command == "stored" then
		return MemoryData.get(section):GetAsync(key)
	elseif command == "productId" then
		local _, entry = Catalog.lookup(section)
		return entry.id
	end
	error("unknown command")
end
agent.Parent = game:GetService("ServerStorage")
