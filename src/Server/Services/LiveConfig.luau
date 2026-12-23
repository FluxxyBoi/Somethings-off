--!strict
-- ConfigService reads with safe defaults. A missing, mistyped or out-of-range value falls back to
-- Config.Live, so a bad publish cannot break a shift.

local ConfigService = game:GetService("ConfigService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local LiveConfig = {}

local snapshot: any = nil

-- Pure: the value to use for a key, given what ConfigService returned.
function LiveConfig.resolve(key: string, published: any): any
	local default = (Config.Live :: any)[key]
	assert(default ~= nil, `Unknown live config key "{key}"`)
	if type(published) ~= type(default) then
		return default
	end
	local range = Config.LiveRanges[key]
	if range and not (published >= range.min and published <= range.max) then
		return default
	end
	return published
end

function LiveConfig.get(key: string): any
	return LiveConfig.resolve(key, if snapshot then snapshot:GetValue(key) else nil)
end

-- Pulls newly published values. Call between loops, never during one.
function LiveConfig.refresh()
	if snapshot then
		snapshot:Refresh()
	end
end

function LiveConfig.Start()
	local ok, result = pcall(function()
		return ConfigService:GetConfigAsync()
	end)
	if ok then
		snapshot = result
	else
		warn(`[LiveConfig] using defaults: {result}`)
	end
end

return LiveConfig
