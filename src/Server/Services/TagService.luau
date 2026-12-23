--!strict
-- Sticky-note tags, pings and emotes: how guards talk without chat (GDD: Communication without
-- voice). Tags are broadcast as snapshots. Pings and emotes replicate as a part and an attribute.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Catalog = require(ReplicatedStorage:WaitForChild("Catalog"))
local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Net = require(ReplicatedStorage:WaitForChild("Net"))
local Activity = require(script.Parent.Parent:WaitForChild("Activity"))
local RemoteGuard = require(script.Parent.Parent:WaitForChild("RemoteGuard"))
local Sightline = require(script.Parent.Parent:WaitForChild("Sightline"))

local TagService = {}

export type Tag = { player: Player, exhibitId: string }

local AnomalyService: any
local ProgressService: any
local ShopService: any
local Telemetry: any

local tags: { Tag } = {} -- in placing order
local mayTag: (Player) -> boolean = function()
	return false
end

-- Pure rule: may this player add this tag to the list?
function TagService.fits(list: { Tag }, player: any, exhibitId: string): boolean
	local mine = 0
	for _, tag in list do
		if tag.player == player then
			mine += 1
			if tag.exhibitId == exhibitId then
				return false
			end
		end
	end
	return mine < Config.Tags.maxPerLoop
end

local function broadcast()
	local payload = {}
	for _, tag in tags do
		table.insert(payload, {
			exhibitId = tag.exhibitId,
			userId = tag.player.UserId,
			name = tag.player.DisplayName,
			slot = tag.player:GetAttribute(Config.Attribute.Slot),
			style = ShopService.worn(tag.player, "tag"),
		})
	end
	Net.get("TagsUpdate"):FireAllClients(payload)
end

function TagService.list(): { Tag }
	return table.clone(tags)
end

function TagService.clear()
	table.clear(tags)
	broadcast()
end

-- MatchController decides who may tag and ping right now.
function TagService.setRule(rule: (Player) -> boolean)
	mayTag = rule
end

local function headPosition(player: Player): Vector3?
	local head = player.Character and player.Character:FindFirstChild("Head")
	return if head then (head :: BasePart).Position else nil
end

function TagService.canReach(player: Player, exhibitId: string): boolean
	local model = AnomalyService.find(exhibitId)
	local from = headPosition(player)
	return model ~= nil
		and from ~= nil
		and Sightline.distance(from, model) <= Config.Tags.maxDistance
		and Sightline.isClear(from, model)
end

local function onTag(player: Player, exhibitId: string)
	Activity.touch(player)
	if mayTag(player) and TagService.fits(tags, player, exhibitId) and TagService.canReach(player, exhibitId) then
		table.insert(tags, { player = player, exhibitId = exhibitId })
		Telemetry.step(player, "First Tag")
		ProgressService.tagged(player)
		broadcast()
	end
end

local function onUntag(player: Player, exhibitId: string)
	Activity.touch(player)
	if not mayTag(player) then
		return
	end
	for index, tag in tags do
		if tag.player == player and tag.exhibitId == exhibitId then
			table.remove(tags, index)
			broadcast()
			return
		end
	end
end

local function pingsFolder(): Instance
	local folder = Workspace:FindFirstChild("Pings")
	if not folder then
		local created = Instance.new("Folder")
		created.Name = "Pings"
		created.Parent = Workspace
		folder = created
	end
	return folder :: Instance
end

local function onPing(player: Player, position: Vector3)
	Activity.touch(player)
	local from = headPosition(player)
	if not from or not mayTag(player) or (position - from).Magnitude > Config.Ping.maxDistance then
		return
	end
	local folder = pingsFolder()
	local name = "Ping" .. player.UserId
	local old = folder:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local marker = Instance.new("Part")
	marker.Name = name
	marker.Anchored, marker.CanCollide, marker.CanQuery, marker.CanTouch = true, false, false, false
	marker.Transparency = 1
	marker.Size = Vector3.one * 0.2
	marker.Position = position
	marker:SetAttribute("Slot", player:GetAttribute(Config.Attribute.Slot))
	marker:SetAttribute("From", player.DisplayName)
	marker.Parent = folder
	Debris:AddItem(marker, Config.Ping.seconds)
end

local emoteCount = 0

local function onEmote(player: Player, emoteId: string)
	Activity.touch(player)
	local item = Catalog.Cosmetics[emoteId]
	local allowed = item ~= nil and item.slot == "emote" and ShopService.owns(player, emoteId)
	for _, emote in Config.Emotes do -- everyone has the base four
		allowed = allowed or emote.id == emoteId
	end
	if allowed then
		emoteCount += 1 -- so repeating an emote still changes the attribute
		player:SetAttribute(Config.Attribute.Emote, `{emoteId}:{emoteCount}`)
	end
end

local function assignSlot(player: Player)
	local taken = {}
	for _, other in Players:GetPlayers() do
		local slot = other:GetAttribute(Config.Attribute.Slot)
		if other ~= player and type(slot) == "number" then
			taken[slot] = true
		end
	end
	for slot = 1, #Config.GuardColors do
		if not taken[slot] then
			player:SetAttribute(Config.Attribute.Slot, slot)
			return
		end
	end
end

function TagService.Init(modules: { [string]: any })
	AnomalyService = modules.AnomalyService
	ProgressService = modules.ProgressService
	ShopService = modules.ShopService
	Telemetry = modules.Telemetry
end

function TagService.Start()
	pingsFolder() -- clients wait for it
	RemoteGuard.listen("TagRequest", onTag)
	RemoteGuard.listen("UntagRequest", onUntag)
	RemoteGuard.listen("PingRequest", onPing)
	RemoteGuard.listen("EmoteRequest", onEmote)
	Players.PlayerAdded:Connect(assignSlot)
	for _, player in Players:GetPlayers() do
		assignSlot(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		for index = #tags, 1, -1 do
			if tags[index].player == player then
				table.remove(tags, index)
			end
		end
		broadcast()
	end)
end

return TagService
