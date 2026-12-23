--!strict
-- Every tunable number in the game, with safe defaults (GDD: Core gameplay, Live config).
-- Config.Live keys can be overridden without a release through ConfigService. Read those on the
-- server with LiveConfig.get(key), never directly, so an override is not missed.

local Config = {}

Config.Live = {
	normalLoopChance = 0.35,
	voteTimerSeconds = 20,
	walkHintDelay = 15,
	rewardedVideoDailyCap = 3,
	-- { [anomalyId] = { enabled: boolean?, difficulty: number? } }
	anomalyOverrides = {} :: { [string]: { enabled: boolean?, difficulty: number? } },
	-- Item ids pinned to the Featured row; empty means use the daily rotation.
	featuredRotation = {} :: { string },
}

-- Inclusive limits for live numbers. A published value outside them is ignored.
Config.LiveRanges = {
	normalLoopChance = { min = 0, max = 0.9 },
	voteTimerSeconds = { min = 5, max = 60 },
	walkHintDelay = { min = 0, max = 60 },
	rewardedVideoDailyCap = { min = 0, max = 10 },
} :: { [string]: { min: number, max: number } }

Config.Server = {
	maxPlayers = 6,
}

Config.Shift = {
	hoursToWin = 6,
	maxStrikes = 3,
	maxNormalStreak = 2, -- "never three normal loops in a row"
	maxAnomalyStreak = 3, -- "never more than three anomaly loops in a row"
	revealSeconds = 5,
	modeVoteSeconds = 10,
	walkLimitSeconds = 150, -- nobody voted: restart the loop, no strike
	airlockLeaveSeconds = 15, -- then stragglers are moved into Portrait Hall
	tutorialAnomaly = "PH_rubber_duck", -- loop 2 of a player's first shift
	-- Allowed difficulty by number of correct loops so far (index 1 = zero correct).
	difficultyBands = {
		{ min = 1, max = 1 },
		{ min = 1, max = 2 },
		{ min = 1, max = 3 },
		{ min = 2, max = 3 },
		{ min = 2, max = 4 },
		{ min = 3, max = 5 },
	},
}

Config.Selection = {
	unseenWeight = 3, -- no current lobby member has it in their logbook
	recentWeight = 0.3, -- used on this server recently
	recentSeconds = 30 * 60,
}

Config.Tags = {
	maxPerLoop = 2,
	maxDistance = 14,
}

Config.Ping = {
	seconds = 4,
	maxDistance = 60,
}

Config.Afk = {
	idleSeconds = 90,
	idleLoopsToBreakRoom = 3,
}

Config.Curator = {
	curateSeconds = 40,
	minChanges = 1,
	maxChanges = 2,
	bluffsPerMatch = 1,
	maxFooledPointsPerTurn = 4,
	visibleWithin = 25, -- studs from the walking path
	pathClearance = 1.5, -- studs a swapped exhibit must stay away from the walking path
	swapSizeRatio = 1.6, -- two exhibits can swap if no side differs by more than this
	minPaintChange = 0.2, -- see CuratorService.paintChange
}

Config.Scares = {
	maxSeconds = 1.5,
	maxPaidPerTargetPerShift = 2,
	targetCooldownSeconds = 180,
	newPlayerSafeLoops = 2,
	-- Jumpscare Trap tell: a twitch and a quiet creak at random intervals.
	trapTwitchMinSeconds = 4,
	trapTwitchMaxSeconds = 7,
	trapRadius = 7, -- studs; tags reach 14, so a careful guard can always disarm it first
	trapGraceSeconds = 0.8, -- after the first twitch near a finder
	-- A paid scare springs from an exhibit this far ahead of its target.
	paidAfterSeconds = 3, -- into the walk
	aheadMin = 3,
	aheadMax = 13,
}

-- CollectionService tags and attribute names shared by the place and the code.
Config.Tag = {
	Exhibit = "Exhibit",
	DoorZone = "DoorZone",
	PathNode = "PathNode",
}

Config.Points = {
	correctVote = 1,
	exactTag = 2,
	firstTag = 1,
	loneWolf = 3,
	shiftCompleted = 5,
	swapCorrectVote = 2,
	swapExactTag = 2,
	swapFooled = 1, -- per finder per missed change
	swapBluff = 3,
}

-- The base emote wheel. More are cosmetics (M5).
Config.Emotes = {
	{ id = "Point", text = "Look there!" },
	{ id = "Shrug", text = "No idea..." },
	{ id = "NoWay", text = "No way!" },
	{ id = "ToldYou", text = "I told you!" },
}
Config.EmoteSeconds = 3

-- One colour per player slot; the Okabe-Ito colour-blind safe set.
Config.GuardColors = {
	Color3.fromRGB(240, 228, 66),
	Color3.fromRGB(86, 180, 233),
	Color3.fromRGB(230, 159, 0),
	Color3.fromRGB(204, 121, 167),
	Color3.fromRGB(0, 158, 115),
	Color3.fromRGB(235, 235, 235),
}

Config.Attribute = {
	-- On exhibits, set by the server: Curator menu ids that are fair here, comma separated.
	CuratorOptions = "CuratorOptions",
	SwapWith = "SwapWith", -- exhibit ids it may swap with, comma separated
	-- On players, set by the server.
	Slot = "Slot", -- 1 to 6, picks the guard colour
	Held = "Held", -- must stay in the airlock (voted, or waiting to join)
	Ghost = "Ghost", -- the Curator while others search
	Emote = "Emote", -- "EmoteId:counter"
	ExhibitId = "ExhibitId",
	Room = "Room",
	SizeClass = "SizeClass",
	AllowedTransforms = "AllowedTransforms",
}

return Config
