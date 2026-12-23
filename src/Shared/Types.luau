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
	daily: { lastDate: string?, streak: number, freezeWeek: string?, todayResult: { [string]: any }? },
	pass: { season: number, premium: boolean, xp: number, claimed: { [string]: boolean } },
	starterPackBought: boolean,
	receipts: { [string]: number },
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
