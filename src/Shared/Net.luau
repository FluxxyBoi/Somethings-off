--!strict
-- The single definition of every remote (GDD: Remotes). Votes are deliberately absent: the server
-- reads door zones. Shape checks live here; game-rule checks live in the owning service.
-- Server code must listen through RemoteGuard, which applies `rate` and `check`.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = {}

local FOLDER_NAME = "Remotes"
local MAX_ID_LENGTH = 64
local MAX_COORDINATE = 10000

export type ClientRemote = {
	rate: number, -- sustained requests per second, per player
	burst: number, -- requests allowed at once
	check: (...any) -> boolean,
}

local function isId(value: any): boolean
	return type(value) == "string" and #value <= MAX_ID_LENGTH and string.match(value, "^[%w_%-]+$") ~= nil
end

local function isInteger(value: any, min: number, max: number): boolean
	return type(value) == "number" and value >= min and value <= max and value % 1 == 0
end

-- Studio's test players have negative ids. The services look the player up, so any number is safe.
local function isUserId(value: any): boolean
	return isInteger(value, -2 ^ 53, 2 ^ 53)
end

-- NaN fails every comparison, so it is rejected along with out-of-range values.
local function isPosition(value: any): boolean
	return typeof(value) == "Vector3"
		and math.abs(value.X) <= MAX_COORDINATE
		and math.abs(value.Y) <= MAX_COORDINATE
		and math.abs(value.Z) <= MAX_COORDINATE
end

-- One exhibit, or two for Swap, as a plain array.
local function isExhibitList(value: any): boolean
	if type(value) ~= "table" then
		return false
	end
	local count = 0
	for key, id in value do
		count += 1
		if count > 2 or not isInteger(key, 1, 2) or not isId(id) then
			return false
		end
	end
	return count >= 1 and value[1] ~= nil and value[1] ~= value[2]
end

Net.ClientToServer = {
	TagRequest = { rate = 4, burst = 4, check = isId },
	UntagRequest = { rate = 4, burst = 4, check = isId },
	PingRequest = { rate = 1, burst = 2, check = isPosition },
	EmoteRequest = { rate = 1, burst = 2, check = isId },
	CuratorApply = {
		rate = 4,
		burst = 4,
		-- transformId is a CuratorMenu id. "Done" with an empty list ends the turn.
		check = function(transformId, exhibitIds)
			if transformId == "Done" then
				return type(exhibitIds) == "table" and next(exhibitIds) == nil
			end
			return isId(transformId) and isExhibitList(exhibitIds)
		end,
	},
	ModeVote = { rate = 2, burst = 3, check = isId },
	ShopBuyWithTickets = { rate = 1, burst = 2, check = isId },
	Equip = {
		rate = 4,
		burst = 6,
		check = function(slot, itemId)
			return isId(slot) and isId(itemId)
		end,
	},
	ClaimPassTier = {
		rate = 4,
		burst = 10,
		check = function(tier)
			return isInteger(tier, 1, 50)
		end,
	},
	SetSetting = {
		rate = 5,
		burst = 10,
		check = function(name, value)
			return isId(name) and (type(value) == "boolean" or (type(value) == "number" and value >= 0 and value <= 1))
		end,
	},
	-- Opens a Robux purchase prompt. targetUserId is set when it is a gift.
	BuyRequest = {
		rate = 1,
		burst = 3,
		check = function(key, targetUserId)
			return isId(key) and (targetUserId == nil or isUserId(targetUserId))
		end,
	},
	ScareRequest = {
		rate = 1,
		burst = 2,
		check = function(targetUserId)
			return isUserId(targetUserId)
		end,
	},
} :: { [string]: ClientRemote }

Net.ServerToClient = { "StateUpdate", "TagsUpdate", "RevealData", "ResultsData", "ProfileUpdate", "ScarePlay", "DailyBoard", "Notice" }

-- Server only: creates the RemoteEvents. Safe to call twice.
function Net.createRemotes()
	assert(RunService:IsServer(), "Net.createRemotes is server only")
	local folder = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
	if folder then
		return
	end
	local newFolder = Instance.new("Folder")
	newFolder.Name = FOLDER_NAME
	local function add(name: string)
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = newFolder
	end
	for name in Net.ClientToServer do
		add(name)
	end
	for _, name in Net.ServerToClient do
		add(name)
	end
	newFolder.Parent = ReplicatedStorage
end

-- Works on both sides; on the client it waits for the server to create the remotes.
function Net.get(name: string): RemoteEvent
	assert(
		Net.ClientToServer[name] ~= nil or table.find(Net.ServerToClient, name) ~= nil,
		`Unknown remote "{name}"`
	)
	local folder = ReplicatedStorage:WaitForChild(FOLDER_NAME)
	return folder:WaitForChild(name) :: RemoteEvent
end

local dispatchers: { [string]: { callbacks: { (any) -> () }, last: any } } = {}

-- Client only: listens to a server message. A RemoteEvent hands queued messages to its first
-- listener only, so all listeners share one connection, and late ones get the latest message.
function Net.onClient(name: string, callback: (any) -> ())
	local dispatcher = dispatchers[name]
	if dispatcher then
		table.insert(dispatcher.callbacks, callback)
		if dispatcher.last ~= nil then
			task.spawn(callback, dispatcher.last)
		end
		return
	end
	local created = { callbacks = { callback }, last = nil :: any }
	dispatchers[name] = created
	Net.get(name).OnClientEvent:Connect(function(payload)
		created.last = payload
		for _, listener in created.callbacks do
			task.spawn(listener, payload)
		end
	end)
end

return Net
