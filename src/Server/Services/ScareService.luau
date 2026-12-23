--!strict
-- Pranks: the Curator's Jumpscare Trap and the paid Scare a Guard (GDD: Monetization, section 5).
-- Scares are only ever a picture and a sound on the target's own screen. MatchController calls
-- update() while finders are out, so nothing can fire in any other phase.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Net = require(ReplicatedStorage:WaitForChild("Net"))
local RemoteGuard = require(script.Parent.Parent:WaitForChild("RemoteGuard"))
local Sightline = require(script.Parent.Parent:WaitForChild("Sightline"))
local Zones = require(script.Parent.Parent:WaitForChild("Zones"))

local ScareService = {}

local AnomalyService: any
local ProfileService: any
local ShopService: any
local TagService: any
local Telemetry: any

local TWITCH, DISARMED = "Twitch", "Disarmed" -- on the trapped exhibit
local BLOCKED = "ScareBlocked" -- on players: why nobody can pay to scare them now
local LOOK_EVERY = 0.4
local GAP_SECONDS = 5 -- between two scares of any kind on one player

type Trap = {
	model: Model,
	exhibitId: string,
	nextTwitch: number,
	twitches: number,
	seenAt: { [Player]: number }, -- first twitch while close enough to tag
	fired: { [Player]: boolean },
}
export type Target = { hits: number, lastHit: number?, buyer: Player? }

local traps: { Trap } = {}
local targets: { [Player]: Target } = {}
local lastScare: { [Player]: number } = {}
local lastLook = 0
local walkBegan: number? = nil
local mayBeScared: (Player) -> boolean = function()
	return false
end

-- Rules ---------------------------------------------------------------------------------------

-- Why a paid scare on this player would not land soon, or nil. Shown greyed out in the picker, so
-- nobody pays for one that cannot.
function ScareService.blockedReason(target: Target, isProtected: boolean, now: number): string?
	if isProtected then
		return "New guard"
	elseif target.buyer then
		return "Already in for it"
	elseif target.hits >= Config.Scares.maxPaidPerTargetPerShift then
		return "Enough for this shift"
	elseif target.lastHit and now - target.lastHit < Config.Scares.targetCooldownSeconds then
		return "Still recovering"
	end
	return nil
end

-- A trap needs a fair warning: it must have twitched while this finder was near enough to tag it.
function ScareService.trapFires(seenAt: number?, now: number, distance: number, fired: boolean): boolean
	return not fired
		and seenAt ~= nil
		and now - seenAt >= Config.Scares.trapGraceSeconds
		and distance <= Config.Scares.trapRadius
end

-- Playing one ---------------------------------------------------------------------------------

local function headOf(player: Player): BasePart?
	local character = player.Character
	return character and character:FindFirstChild("Head") :: BasePart?
end

-- Returns whether the target has scares on; if not, they see the BOO! sticker instead.
local function play(target: Player, from: Player, exhibitId: string, kind: string): boolean
	local profile = ProfileService.get(target)
	local on = profile == nil or profile.settings.scares
	lastScare[target] = os.clock()
	Net.get("ScarePlay"):FireClient(target, {
		skin = ShopService.worn(from, "scare") or "SK_Lunge",
		exhibitId = exhibitId,
		fromUserId = from.UserId,
		fromName = from.DisplayName,
		boo = not on,
	})
	Telemetry.event(target, "scare_fired", 1, { `Kind - {kind}`, `Full - {on}` })
	return on
end

local function landed(from: Player, target: Player, full: boolean, text: string)
	Net.get("Notice"):FireClient(from, if full then text else `{text} (as a BOO! sticker)`)
end

-- The Curator's trap --------------------------------------------------------------------------

local function armTraps()
	for _, change in AnomalyService.changes() do
		if change.transform.params.behaviour ~= "Trap" then
			continue
		end
		local known = false
		for _, trap in traps do
			known = known or trap.exhibitId == change.exhibit
		end
		local model = if known then nil else AnomalyService.find(change.exhibit)
		if model then
			table.insert(traps, {
				model = model, exhibitId = change.exhibit, nextTwitch = os.clock() + 2, twitches = 0, seenAt = {}, fired = {},
			})
		end
	end
end

local function isTagged(exhibitId: string): boolean
	for _, tag in TagService.list() do
		if tag.exhibitId == exhibitId then
			return true
		end
	end
	return false
end

local function updateTrap(trap: Trap, walking: boolean, finders: { Player }, curator: Player?, now: number)
	if trap.model:GetAttribute(DISARMED) then
		return
	elseif isTagged(trap.exhibitId) then
		trap.model:SetAttribute(DISARMED, true) -- clients play the dust puff
		return
	end
	if now >= trap.nextTwitch then
		trap.twitches += 1
		trap.nextTwitch = now + Config.Scares.trapTwitchMinSeconds
			+ math.random() * (Config.Scares.trapTwitchMaxSeconds - Config.Scares.trapTwitchMinSeconds)
		trap.model:SetAttribute(TWITCH, trap.twitches)
		for _, player in finders do
			if not trap.seenAt[player] and TagService.canReach(player, trap.exhibitId) then
				trap.seenAt[player] = now
			end
		end
	end
	if not walking or not curator then
		return
	end
	for _, player in finders do
		local head = headOf(player)
		if
			head
			and Zones.isInGallery(player)
			and ScareService.trapFires(trap.seenAt[player], now, Sightline.distance(head.Position, trap.model), trap.fired[player] == true)
		then
			trap.fired[player] = true
			landed(curator, player, play(player, curator, trap.exhibitId, "Trap"), `{player.DisplayName} walked into your trap!`)
		end
	end
end

-- Paid scares ---------------------------------------------------------------------------------

local function record(player: Player): Target
	targets[player] = targets[player] or { hits = 0 }
	return targets[player]
end

-- An exhibit just ahead of a walking guard, in plain sight.
local function exhibitAhead(player: Player): string?
	local head = headOf(player)
	if not head then
		return nil
	end
	local best: string?, bestDistance = nil, Config.Scares.aheadMax
	for _, model in CollectionService:GetTagged(Config.Tag.Exhibit) do
		if model:IsDescendantOf(workspace) then
			local toward = (model :: Model):GetBoundingBox().Position - head.Position
			local flat = Vector3.new(toward.X, 0, toward.Z)
			local ahead = flat.Magnitude > 1 and flat.Unit:Dot(head.CFrame.LookVector) > 0.6
			local distance = if ahead then Sightline.distance(head.Position, model) else math.huge
			if distance < bestDistance and distance >= Config.Scares.aheadMin and Sightline.isClear(head.Position, model) then
				best, bestDistance = model:GetAttribute(Config.Attribute.ExhibitId) :: string, distance
			end
		end
	end
	return best
end

-- The credit is spent here, when the scare plays, and not before.
local function updatePaid(player: Player, now: number)
	local target = targets[player]
	local buyer = target and target.buyer
	if not target or not buyer or not mayBeScared(player) or not Zones.isInGallery(player) then
		return
	elseif lastScare[player] and now - lastScare[player] < GAP_SECONDS then
		return
	end
	local exhibitId = exhibitAhead(player)
	local profile = ProfileService.get(buyer)
	if not exhibitId or not profile then
		return
	end
	target.buyer = nil
	if profile.scareCredits < 1 then
		return
	end
	ProfileService.update(buyer, function(current)
		current.scareCredits -= 1
	end)
	target.hits += 1
	target.lastHit = now
	landed(buyer, player, play(player, buyer, exhibitId, "Paid"), `Scare landed on {player.DisplayName}!`)
end

local function reservedBy(buyer: Player): number
	local count = 0
	for _, target in targets do
		count += if target.buyer == buyer then 1 else 0
	end
	return count
end

local function onRequest(buyer: Player, targetUserId: number)
	local target = Players:GetPlayerByUserId(targetUserId)
	local profile = ProfileService.get(buyer)
	if not target or target == buyer or not profile then
		return
	end
	local entry = record(target)
	local reason = ScareService.blockedReason(entry, not mayBeScared(target), os.clock())
	if reason then
		Net.get("Notice"):FireClient(buyer, `{target.DisplayName}: {reason}`)
	elseif profile.scareCredits - reservedBy(buyer) < 1 then
		Net.get("Notice"):FireClient(buyer, "You need a scare credit first")
	else
		entry.buyer = buyer
		target:SetAttribute(BLOCKED, "Already in for it")
		Net.get("Notice"):FireClient(buyer, `{target.DisplayName} is in for a scare on their next walk...`)
	end
end

-- For MatchController -------------------------------------------------------------------------

-- `canScare` says whether a player is past the tutorial and their first two loops.
function ScareService.setRule(canScare: (Player) -> boolean)
	mayBeScared = canScare
end

function ScareService.beginMatch()
	for _, target in targets do
		target.hits = 0
	end
end

-- Called 10 times a second while finders are out. `walking` is false once the vote timer runs.
function ScareService.update(walking: boolean, finders: { Player }, curator: Player?)
	local now = os.clock()
	armTraps()
	for _, trap in traps do
		updateTrap(trap, walking, finders, curator, now)
	end
	walkBegan = if walking then walkBegan or now else nil
	if walkBegan and now - walkBegan >= Config.Scares.paidAfterSeconds and now - lastLook >= LOOK_EVERY then
		lastLook = now
		for _, player in finders do
			updatePaid(player, now)
		end
	end
end

function ScareService.endLoop()
	walkBegan = nil
	for _, trap in traps do
		trap.model:SetAttribute(TWITCH, nil)
		trap.model:SetAttribute(DISARMED, nil)
	end
	table.clear(traps)
end

function ScareService.Init(modules: { [string]: any })
	AnomalyService = modules.AnomalyService
	ProfileService = modules.ProfileService
	ShopService = modules.ShopService
	TagService = modules.TagService
	Telemetry = modules.Telemetry
end

function ScareService.Start()
	RemoteGuard.listen("ScareRequest", onRequest)
	Players.PlayerRemoving:Connect(function(player)
		local mine = targets[player]
		if mine and mine.buyer then
			Net.get("Notice"):FireClient(mine.buyer, `{player.DisplayName} left. You keep your scare credit.`)
		end
		targets[player] = nil
		lastScare[player] = nil
		for _, target in targets do
			if target.buyer == player then
				target.buyer = nil
			end
		end
		for _, trap in traps do
			trap.seenAt[player], trap.fired[player] = nil, nil
		end
	end)
	while true do
		for _, player in Players:GetPlayers() do
			player:SetAttribute(BLOCKED, ScareService.blockedReason(record(player), not mayBeScared(player), os.clock()))
		end
		task.wait(1)
	end
end

return ScareService
