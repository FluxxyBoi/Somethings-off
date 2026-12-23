# Development progress

Read this first when resuming, then check `git status` and the Studio place. Rules: `CLAUDE.md`. Design: `docs/GDD.md`.

| Milestone | State |
| --- | --- |
| M0 Setup | Done, 2026-12-23 |
| M1 Solo greybox | Built and self-tested, 2026-12-23. **Gate open: first-time human test, deferred with M3** (vote within 75 s, finish a shift) |
| M2 Multiplayer core | Done, 2026-12-23. Gate passed locally; see "Checked in M2" for what that covers |
| M3 Validation | **Deferred by the developer (2026-12-23): human testing happens after all milestones.** H1–H5 and the kill rule are unmeasured, not passed |
| M4 Content and art | In progress: part 1 (gameplay) done 2026-12-23; next art and lighting, then audio, then performance |
| M5 – M6 | Not started |

## How to run things

- Sync: `argon serve .`, with the Argon plugin connected in Studio. If Studio stops matching the files, open the Argon window: it may be waiting for "Accept". New top-level folders must exist before they are mapped in `default.project.json`.
- Tests: start a playtest, then on the server run `require(game.ServerStorage.UnitTest.RunUnitTest)()`. Pass a name to filter.
- Map and UI: edit `tools/BuildGreybox.luau` or `tools/BuildUI.luau`, then in Edit mode run `require(game.ServerStorage.DevTools.BuildGreybox:Clone())()` (same for `BuildUI`). Do not hand-edit what they build.
- Automatic playthrough: `tools/PlaytestBot.luau`, instructions at the top.
- Several clients: `tools/MultiTest.luau`, instructions at the top. It opens one Studio window per client (about 2 GB of memory each). `list_roblox_studios` shows them without names; only the server one answers with datamodel "Server". `MultiTest.config` shortens shifts for the test, `MultiTest.telemetry` lists the analytics calls.

## What works after M1

- Solo Night Shift end to end: tutorial card, floor arrows, 12 anomalies, door-zone votes, reveal with before and after, strikes, clock, win, "You're fired!", Play again.
- 150 s walk limit, respawn mid-shift, vote doors that stay shut until the airlock is empty.
- 92 unit tests, including exact undo and path visibility for every anomaly.

## Checked in M1

- Win, loss, Play again, walk limit and respawn, all played through the real client.
- Phone layout: Galaxy A06, landscape and portrait. Not checked: tablet, console, gamepad navigation.
- Simulated bad 3G (about 400 ms ping): four loops, all correct.
- Two or more players: not tested. The code handles groups in part, but M2 owns that.

## What works after M2

- Tags, pings and emotes; group voting with a 20 s timer; lone wolf; reveal with points and who tagged it; results with awards; mode vote.
- Swap Shift: 40 s curating, 7 changes from 3 transforms (rotate, scale, hide), one bluff per match, ghost Curator, forced random change if time runs out and no bluff is left.
- Joining mid-shift (gallery cameras, or the Break Room in Swap Shift), leaving at any point, benching after 3 idle loops.
- Onboarding funnel and custom events (`mode_selected`, `anomaly_result`, `curator_change`).

## Checked in M2

- Real local clients: 2, 3 and 4 players. Covered: late joiners, wrong majority, lone wolf, early voters, abstaining, idle benching and return, leaving mid-vote, the Curator leaving, a newcomer in Swap Shift, bluff, forced change, requests a player may not make, respawn mid-loop.
- Mouse and keyboard by real input; touch tap on the Curator menu; Galaxy A06 in both orientations; bad 3G solo (about 400 ms).
- Not checked: gamepad (the tools cannot emulate one), long-press ping on touch, tablet, 5 and 6 players, lag with several clients.
- Analytics: the calls are made in the right order, but Roblox drops Studio events, so arrival is unproven until a published build.
- Seen once, not reproduced: a client in the Break Room still had a scripted camera. CCTV now restores the camera at once; watch for it.

## M4 part 1: gameplay content

- All 40 anomalies (10 per room). `GS_music_box` stays `enabled = false` until its sound exists (audio part).
- `tools/FairnessCheck.luau` applies each anomaly to the real map and measures the changed parts from the walking path. All 40 are visible within 25 studs; the smallest is `PH_eyes_closed` at 6.9 degrees. The unit tests run it. Rerun it after every art change.
- Swap Shift has all six transforms: Swap picks a partner exhibit, Paint opens a palette of eight named colours, Stare turns statues toward the nearest player.
- Checked: 196 unit tests; 3 real clients (swap, paint, stare, invalid swaps refused); menu by touch on a Galaxy A06 in both orientations. Not checked by touch: choosing the swap partner and applying a colour (the bots send those requests directly).
- Fixed: taps on the lower left of a phone screen were lost for tagging and curating, because Roblox lays an inactive button there. Fixed: spinning and staring exhibits did not return exactly to their place.

## M4 part 2: art and lighting (in progress)

- `art/build_kit.py` writes 72 original meshes (29,672 triangles) to `art/export/kit.obj`; Blender smooths them and exports `art/export/kit.glb`. The Blender add-on's safe mode is on and stays on, so scripts there import files instead of running them.
- **Not uploaded: needs the developer's approval.** Once in the place they go in `ServerStorage.Kit`, named `Kit_<Piece>`. `BuildGreybox` then uses them; without them it falls back to plain parts. The mesh branch of the builder is therefore untested.
- Done with parts: materials, trim, columns, wall lamps, skylight with moonlight, Staff Room and Break Room furniture, `LightingStyle = Realistic`. The template's blur and sun-ray effects are off, because blur hides anomalies. 1 shadow-casting light, 30 lights, 659 parts.
- Checked: 196 unit tests, all 40 anomalies visible, Galaxy A06 at lowest quality stays bright and readable. Frame rate is not measured yet (part 4).
- After the upload: rebuild, unit tests, screenshots of every room, then the phone look.
- Proposed GDD change: paintings built from flat meshes and parts instead of image textures.

## Decisions already approved (in the GDD)

Walk limit 150 s; Logbook on DPad down; Daily difficulty by loop number; Curator capped at 4 fooled points per turn; Early Key on sale only once its wing ships.

## Open questions

1. "Future lighting" can no longer be chosen by scripts; `LightingStyle` replaced it. `Realistic` is in use and looks right on a simulated phone; frame rate still to check.
2. The remotes table lacks events for: settings changes, choosing a gift recipient, starting a Daily Shift. Proposed: add each in its milestone. (Curator Done reuses `CuratorApply`; the tutorial card counts as closed at the first walk.)
3. Jumpscare Trap (M5): tell and disarm are approved and in the GDD. The "must have twitched once near the finder" rule is an interpretation, to confirm.

## Waiting on the developer

- First-time testers for the M1 and M3 gates, after all milestones.
- Nothing for max players: set to 6 live. Studio may still read 60.
- `PlayerScriptsUseInputActionSystem`: reported enabled; scripts cannot confirm it.

## Notes for later milestones

- Pure walking takes the bot 13–20 s per loop; the GDD expects 60–75 s with looking. Measure real pace at the gate.
- Skill guides still to read in full before first use: profiling (M4). Device and network guides were read as far as their workflow sections.
- The GDD's "noisy reset" anti-diff measure is not built.
- ConfigService warns once per unpublished key; publishing configs is the developer's call.
