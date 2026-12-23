--!strict
-- Reads and writes one saved profile under a session lock, so two servers never write the same one.
-- Works on anything with UpdateAsync. Every call is a single attempt; ProfileService retries.
--
-- Saved value: { lock = { server, at }?, data = profile }

local ProfileStore = {}

export type Store = { UpdateAsync: (self: any, key: string, transform: (any) -> any) -> any }
export type Status = "ok" | "locked" | "lost" | "newer" | "error"

-- Two missed autosaves and a bit: after that the other server has crashed.
ProfileStore.LOCK_SECONDS = 150

local function key(userId: number): string
	return `player_{userId}`
end

local function heldByOther(value: any, serverId: string, now: number): boolean
	local lock = value and value.lock
	return lock ~= nil and lock.server ~= serverId and now - lock.at < ProfileStore.LOCK_SECONDS
end

-- Takes the lock and returns the raw saved profile; nil means a first visit.
function ProfileStore.load(store: Store, userId: number, serverId: string, now: number): (Status, any)
	local locked = false
	local data: any = nil
	local ok, err = pcall(function()
		store:UpdateAsync(key(userId), function(value)
			locked = heldByOther(value, serverId, now)
			if locked then
				return nil -- cancels the write
			end
			data = value and value.data
			return { lock = { server = serverId, at = now }, data = data }, { userId }
		end)
	end)
	if not ok then
		warn(`[ProfileStore] load failed: {err}`)
		return "error", nil
	end
	return if locked then "locked" else "ok", data
end

-- Writes the profile and renews the lock, or gives it up when `release` is true. "lost" means
-- another server has taken over, so nothing was written and this copy must not be saved again.
function ProfileStore.save(store: Store, userId: number, serverId: string, now: number, data: any, release: boolean): Status
	local lost = false
	local ok, err = pcall(function()
		store:UpdateAsync(key(userId), function(value)
			local lock = value and value.lock
			lost = lock == nil or lock.server ~= serverId
			if lost then
				return nil
			end
			return { lock = if release then nil else { server = serverId, at = now }, data = data }, { userId }
		end)
	end)
	if not ok then
		warn(`[ProfileStore] save failed: {err}`)
		return "error"
	end
	return if lost then "lost" else "ok"
end

return ProfileStore
