--!strict
-- The latest copy of this player's own profile from the server. Read only.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage:WaitForChild("Catalog"))
local Net = require(ReplicatedStorage:WaitForChild("Net"))

local ClientProfile = {}

local profile: any = nil
local listening = false

-- Calls back now, if the profile is here, and after every change.
function ClientProfile.onChange(callback: (any) -> ())
	if not listening then
		listening = true
		Net.onClient("ProfileUpdate", function(new)
			profile = new
		end)
	end
	Net.onClient("ProfileUpdate", callback)
end

function ClientProfile.get(): any
	return profile
end

function ClientProfile.hasPass(key: string): boolean
	return Players.LocalPlayer:GetAttribute("Pass_" .. key) == true
end

function ClientProfile.owns(id: string): boolean
	local item = Catalog.Cosmetics[id]
	return profile ~= nil and (profile.owned[id] == true or (item.pass ~= nil and ClientProfile.hasPass(item.pass)))
end

return ClientProfile
