--!strict
-- Shared Luau types (GDD: Data model, Player data).

export type Room = "PortraitHall" | "SculptureCourt" | "NaturalHistory" | "GiftShop"
export type ModeId = "NightShift" | "SwapShift" | "DailyShift"
export type Phase = "Lobby" | "Walk" | "Vote" | "Reveal" | "Results" | "ModeVote" | "Curate"
export type Door = "Red" | "Green"

export type AnomalyDef = {
	id: string, -- unique, never reused
	wing: string,
	room: Room,
	exhibit: string, -- ExhibitId attribute on the model
	category: string,
	transform: { type: string, params: { [string]: any } },
	difficulty: number, -- 1 obvious .. 5 subtle
	logName: string,
	reveal: string,
	enabled: boolean,
}

export type ShiftState = {
	mode: ModeId,
	phase: Phase,
	loop: number,
	correctLoops: number, -- also the clock hour: 0 = 12 AM, 6 = 6 AM
	strikes: number,
	timerEndsAt: number?, -- workspace:GetServerTimeNow() timestamp
}

export type Profile = {
	schema: number,
	rank: number,
	xp: number,
	tickets: number,
	logbook: { [string]: number },
	owned: { [string]: boolean },
	equipped: {
		uniform: string?,
		hat: string?,
		tag: string?,
		stamp: string?,
		reveal: string?,
		title: string?,
		flashlight: string?,
		scare: string?,
		emotes: { string },
	},
	stats: {
		shifts: number,
		wins: number,
		perfect: number,
		tags: number,
		exactTags: number,
		loneWolf: number,
		curatorFools: number,
	},
	-- Days are whole UTC days since 1970. startedDay uses up the scored attempt; lastDay finished one.
	daily: {
		startedDay: number?,
		lastDay: number?,
		streak: number,
		freezeWeek: number?,
		todayResult: { day: number, points: number, grid: string }?,
	},
	weekly: { week: number, counts: { [string]: number }, done: { [string]: boolean } },
	pass: { season: number, premium: boolean, xp: number, claimed: { [string]: boolean } },
	starterPackBought: boolean,
	starterPackOffered: boolean,
	ads: { day: number, count: number }, -- rewarded ads watched that day
	milestones: { [string]: boolean }, -- logbook and streak rewards already given
	receipts: { [string]: number }, -- purchaseId -> when; the last 100
	pendingGifts: { [string]: number }, -- product id -> who the next purchase of it is for
	scareCredits: number,
	settings: {
		scares: boolean,
		captions: boolean,
		colourBlind: boolean,
		reducedMotion: boolean,
		music: number,
		sfx: number,
	},
}

return nil
