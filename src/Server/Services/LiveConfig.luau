--!strict
-- ConfigService reads with safe defaults. A missing, mistyped or out-of-range value falls back to
-- Config.Live, so a bad publish cannot break a shift.

local ConfigService = game:GetService("ConfigService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local LiveConfig = {}

local snapshot: any = nil
local updateWaiting = false
-- Values already read from the snapshot. ConfigService warns on every read of an unpublished key,
-- so each key is read once per published version.
local cache: { [string]: any } = {}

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
	if not snapshot then
		return LiveConfig.resolve(key, nil)
	end
	if cache[key] == nil then
		cache[key] = LiveConfig.resolve(key, snapshot:GetValue(key))
	end
	return cache[key]
end

-- Applies newly published values, if there are any. Call between loops, never during one.
function LiveConfig.refresh()
	if snapshot and updateWaiting then
		updateWaiting = false
		snapshot:Refresh()
		table.clear(cache)
	end
end

function LiveConfig.Start()
	local ok, result = pcall(function()
		return ConfigService:GetConfigAsync()
	end)
	if ok then
		snapshot = result
		snapshot.UpdateAvailable:Connect(function()
			updateWaiting = true
		end)
	else
		warn(`[LiveConfig] using defaults: {result}`)
	end
end

return LiveConfig
