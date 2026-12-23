--!strict
-- Claiming Night Pass rewards. The season itself is data, in Rewards.Season.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Progression = require(ReplicatedStorage:WaitForChild("Progression"))
local Rewards = require(ReplicatedStorage:WaitForChild("Rewards"))
local Types = require(ReplicatedStorage:WaitForChild("Types"))
local Grants = require(script.Parent.Parent:WaitForChild("Grants"))
local RemoteGuard = require(script.Parent.Parent:WaitForChild("RemoteGuard"))

local NightPassService = {}

local ProgressService: any

-- Gives every reward up to `tier` that is reached, unlocked and not yet claimed.
function NightPassService.claim(profile: Types.Profile, tier: number, log: Grants.Log): number
	local pass = profile.pass
	local given = 0
	for index = 1, math.min(tier, Progression.passTier(pass.xp)) do
		for prefix, track in { f = Rewards.Season.free, p = Rewards.Season.premium } do
			local reward, id = track[index], prefix .. index
			if reward and not pass.claimed[id] and (prefix == "f" or pass.premium) then
				pass.claimed[id] = true
				given += 1
				table.insert(log.notices, `Tier {index}: {Grants.reward(profile, reward, "NightPass", log)}`)
			end
		end
	end
	return given
end

function NightPassService.Init(modules: { [string]: any })
	ProgressService = modules.ProgressService
end

function NightPassService.Start()
	RemoteGuard.listen("ClaimPassTier", function(player, tier: number)
		ProgressService.apply(player, "TimedReward", function(profile, log)
			NightPassService.claim(profile, tier, log)
		end, true)
	end)
end

return NightPassService
