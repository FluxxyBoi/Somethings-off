--!strict
-- Loads, holds and saves every player's profile. Other services read it with get() and change it
-- with update(). A profile that is still loading keeps its changes waiting instead of losing them,
-- and one that could not be loaded is never saved over the real one.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = require(ReplicatedStorage:WaitForChild("Net"))
local RemoteGuard = require(script.Parent.Parent:WaitForChild("RemoteGuard"))
local Types = require(ReplicatedStorage:WaitForChild("Types"))
local MemoryData = require(script.Parent.Parent:WaitForChild("MemoryData"))
local ProfileData = require(script.Parent.Parent:WaitForChild("ProfileData"))
local ProfileStore = require(script.Parent.Parent:WaitForChild("ProfileStore"))

local ProfileService = {}

type Session = {
	profile: Types.Profile?,
	waiting: { (Types.Profile) -> () }, -- changes made before the profile arrived
	joinedAt: number,
	sending: boolean, -- a ProfileUpdate is already on its way
	closing: boolean, -- leaving; the last changes are still welcome
	closed: boolean,
	lost: boolean, -- another server owns the saved copy now
}

local STORE_NAME = "PlayerData_v1"
local SAVE_SECONDS = 60
local RETRY_SECONDS = { 1, 2, 4, 8, 15 }
local SETTLE_SECONDS = 10 -- play starts without the profile after this long

local serverId = if game.JobId ~= "" then game.JobId else "studio"
local sessions: { [Player]: Session } = {}
local busy: { [number]: boolean } = {} -- one request at a time per user, in order
local loadedCallbacks: { (Player, Types.Profile) -> () } = {}
local closesRunning = 0
local store: any

-- A data store by name; in Studio always the in-memory stand-in.
function ProfileService.dataStore(name: string, ordered: boolean?): any
	if RunService:IsStudio() then
		return MemoryData.get(name)
	elseif ordered then
		return DataStoreService:GetOrderedDataStore(name)
	end
	return DataStoreService:GetDataStore(name)
end

local function inOrder<T>(userId: number, request: () -> T): T
	while busy[userId] do
		task.wait()
	end
	busy[userId] = true
	local ok, result = pcall(request)
	busy[userId] = nil
	if not ok then
		error(result, 0)
	end
	return result
end

local function send(player: Player, session: Session)
	if session.sending then
		return
	end
	session.sending = true
	task.defer(function() -- several changes in one frame make one message
		session.sending = false
		if session.profile and player.Parent == Players then
			Net.get("ProfileUpdate"):FireClient(player, ProfileData.forClient(session.profile))
		end
	end)
end

-- The live profile, or nil while it is loading. Read only: change it through update().
function ProfileService.get(player: Player): Types.Profile?
	local session = sessions[player]
	return session and session.profile
end

-- Runs `change` on the profile now, or as soon as it has loaded. It must not yield.
function ProfileService.update(player: Player, change: (Types.Profile) -> ())
	local session = sessions[player]
	if not session or session.closed then
		return
	elseif session.profile then
		change(session.profile)
		send(player, session)
	else
		table.insert(session.waiting, change)
	end
end

-- True once the profile is here, or has taken so long that the player should not wait any more.
function ProfileService.isSettled(player: Player): boolean
	local session = sessions[player]
	return session ~= nil and (session.profile ~= nil or os.clock() - session.joinedAt > SETTLE_SECONDS)
end

-- Can purchases be kept? Not while loading, and not after losing the lock.
function ProfileService.canSave(player: Player): boolean
	local session = sessions[player]
	return session ~= nil and session.profile ~= nil and not session.lost and not session.closed
end

function ProfileService.onLoaded(callback: (Player, Types.Profile) -> ())
	table.insert(loadedCallbacks, callback)
	for player, session in sessions do
		if session.profile then
			task.spawn(callback, player, session.profile)
		end
	end
end

local function write(player: Player, session: Session, release: boolean): boolean
	return inOrder(player.UserId, function()
		for attempt = 1, #RETRY_SECONDS do
			if not session.profile or session.lost then
				return false
			end
			-- Copied, so the profile can keep changing while the request runs.
			local copy = ProfileData.copy(session.profile)
			local status = ProfileStore.save(store, player.UserId, serverId, os.time(), copy, release)
			if status == "ok" then
				return true
			elseif status == "lost" then
				session.lost = true
				warn(`[ProfileService] another server holds the profile of {player.UserId}; not saving here`)
				return false
			end
			if attempt < #RETRY_SECONDS then
				task.wait(RETRY_SECONDS[attempt])
			end
		end
		return false
	end)
end

-- Saves now and returns whether it worked. For purchases.
function ProfileService.saveNow(player: Player): boolean
	local session = sessions[player]
	return session ~= nil and not session.closed and write(player, session, false)
end

local function load(player: Player, session: Session)
	local attempt = 0
	while player.Parent == Players and not session.closed do
		local status, saved = "error", nil :: any
		inOrder(player.UserId, function()
			status, saved = ProfileStore.load(store, player.UserId, serverId, os.time())
			return nil
		end)
		if status == "ok" then
			local profile = ProfileData.prepare(saved)
			if not profile then
				-- The lock is left to expire; saving is impossible because the profile stays nil.
				warn(`[ProfileService] the profile of {player.UserId} is from a newer version; not loading it`)
				return
			end
			session.profile = profile
			for _, change in session.waiting do
				change(profile)
			end
			table.clear(session.waiting)
			if session.closed then -- left while it was loading; open() saves and unlocks it
				return
			end
			for _, callback in loadedCallbacks do
				task.spawn(callback, player, profile)
			end
			send(player, session)
			return
		end
		attempt += 1
		task.wait(RETRY_SECONDS[math.min(attempt, #RETRY_SECONDS)])
	end
end

local function autosave(player: Player, session: Session)
	task.wait(math.random() * SAVE_SECONDS) -- so servers do not all save at once
	while not session.closed do
		if session.profile then
			write(player, session, false) -- also renews the lock, so it runs even without changes
		end
		task.wait(SAVE_SECONDS)
	end
end

local function open(player: Player)
	if sessions[player] then
		return
	end
	local session: Session = {
		profile = nil, waiting = {}, joinedAt = os.clock(), sending = false, closing = false, closed = false, lost = false,
	}
	sessions[player] = session
	task.spawn(autosave, player, session)
	load(player, session)
	if session.closed and session.profile then
		closesRunning += 1
		write(player, session, true)
		closesRunning -= 1
	end
end

local function close(player: Player)
	local session = sessions[player]
	if session and not session.closing then
		session.closing = true
		closesRunning += 1
		task.wait() -- let other services make their last changes for this player
		session.closed = true
		sessions[player] = nil
		if session.profile then
			write(player, session, true)
		end
		closesRunning -= 1
	end
end

-- Settings ------------------------------------------------------------------------------------

local function onSetting(player: Player, name: string, value: any)
	ProfileService.update(player, function(profile)
		local settings = profile.settings :: any
		if type(settings[name]) == type(value) then
			settings[name] = value
		end
	end)
end

function ProfileService.Init(_modules: { [string]: any })
	store = ProfileService.dataStore(STORE_NAME)
end

function ProfileService.Start()
	RemoteGuard.listen("SetSetting", onSetting)
	Players.PlayerAdded:Connect(open)
	for _, player in Players:GetPlayers() do
		task.spawn(open, player)
	end
	Players.PlayerRemoving:Connect(close)
	game:BindToClose(function()
		for player in table.clone(sessions) do
			task.spawn(close, player)
		end
		while closesRunning > 0 do
			task.wait()
		end
	end)
end

return ProfileService
