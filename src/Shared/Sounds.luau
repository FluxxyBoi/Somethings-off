--!strict
-- The game's original sounds, made by art/build_audio.py and owned by the group.
-- volume is a base level; group is the settings slider it follows. Nothing plays above MAX_VOLUME.

export type Info = { asset: string, volume: number, group: "music" | "sfx", loop: boolean? }

local function sound(id: number, volume: number, loop: boolean?, group: ("music" | "sfx")?): Info
	return { asset = `rbxassetid://{id}`, volume = volume, group = group or "sfx", loop = loop }
end

return {
	MAX_VOLUME = 1,
	info = {
		BedGallery = sound(117640039202681, 0.5, true),
		ClockTick = sound(72680419863757, 0.5, true),
		StepMarble = sound(76686898779839, 0.45),
		StepWood = sound(131706482136080, 0.45),
		StepCarpet = sound(88188778736495, 0.35),
		RevealCorrect = sound(85909944747862, 0.7),
		RevealMissed = sound(93316736529305, 0.6),
		Strike = sound(137805304323861, 0.5),
		Boss = sound(98558660825120, 0.7),
		HourBell = sound(93674701190697, 0.6),
		Sunrise = sound(111721976493781, 0.7),
		Fired = sound(118887813819813, 0.7),
		MusicBox = sound(110564661408248, 0.7, true),
		GlobeChime = sound(74599035433979, 0.6),
		LightBuzz = sound(107999116474125, 0.5, true),
		Score = sound(118216115337749, 0.45, true, "music"),
		Tag = sound(88863146139904, 0.5),
		Ping = sound(94826730201250, 0.5),
	} :: { [string]: Info },
}
