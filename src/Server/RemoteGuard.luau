--!strict
-- The only way server code listens to a client. Applies the rate limit and shape check from Net
-- before the handler runs. Rejected requests are dropped silently; nobody is kicked.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage:WaitForChild("Net"))

local RemoteGuard = {}

export type Bucket = { allow: (key: any, now: number) -> boolean, forget: (key: any) -> () }

-- Token bucket per key: holds up to `burst`, refills at `rate` per second.
function RemoteGuard.newBucket(rate: number, burst: number): Bucket
	local entries: { [any]: { tokens: number, at: number } } = {}
	return {
		allow = function(key, now)
			local entry = entries[key]
			if not entry then
				entry = { tokens = burst, at = now }
				entries[key] = entry
			end
			entry.tokens = math.min(burst, entry.tokens + math.max(now - entry.at, 0) * rate)
			entry.at = now
			if entry.tokens < 1 then
				return false
			end
			entry.tokens -= 1
			return true
		end,
		forget = function(key)
			entries[key] = nil
		end,
	}
end

function RemoteGuard.listen(name: string, handler: (player: Player, ...any) -> ())
	local spec = assert(Net.ClientToServer[name], `"{name}" is not a client-to-server remote`)
	local bucket = RemoteGuard.newBucket(spec.rate, spec.burst)
	Net.get(name).OnServerEvent:Connect(function(player: Player, ...: any)
		if bucket.allow(player, os.clock()) and spec.check(...) then
			handler(player, ...)
		end
	end)
	Players.PlayerRemoving:Connect(bucket.forget)
end

return RemoteGuard
