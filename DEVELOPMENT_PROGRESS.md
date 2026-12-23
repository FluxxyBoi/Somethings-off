# Development progress

Read this first when resuming, then check `git status` and the Studio place. Rules: `CLAUDE.md`. Design: `docs/GDD.md`.

| Milestone | State |
| --- | --- |
| M0 Setup | Done, 2026-12-23 |
| M1 Solo greybox | Built and self-tested, 2026-12-23. **Gate open: first-time human test, deferred with M3** (vote within 75 s, finish a shift) |
| M2 Multiplayer core | Done, 2026-12-23. Gate passed locally; see "Checked in M2" for what that covers |
| M3 Validation | **Deferred by the developer (2026-12-23): human testing happens after all milestones.** H1–H5 and the kill rule are unmeasured, not passed |
| M4 Content and art | Built 2026-12-23. Gate: every anomaly passes the visibility check; 60 fps holds on the phone simulator, real phone still to check |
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

## M4 part 2: art and lighting (done)

- `art/build_kit.py` writes 72 original meshes (29,672 triangles) to `art/export/kit.obj`; Blender smooths them and exports `art/export/kit.glb`. The Blender add-on's safe mode is on and stays on, so scripts there import files instead of running them.
- Uploaded with the developer's approval as model 93394015702641 (group-owned, approved). It sits unpacked in `ServerStorage.Kit` as `Kit_<Piece>`; `BuildGreybox` clones from there and falls back to plain parts if one is missing. The importer turns every mesh half a turn; `mesh()` undoes that.
- Materials, trim, columns, wall lamps, skylight with moonlight, Staff Room and Break Room furniture, `LightingStyle = Realistic`. The template's blur and sun-ray effects are off, because blur hides anomalies. Statues are plain stone, not veined marble: the veins hid their faces.
- Proposed GDD change, not answered yet: paintings built from flat meshes and parts instead of image textures.

## M4 part 3: audio (done, not judged by ear)

- `art/build_audio.py` makes 18 original sounds; `src/Shared/Sounds.luau` holds the ids of the uploaded group-owned copies. `AudioController` plays them: hum and pitch per room, score in the Staff Room, Break Room and results, footsteps per floor, reveal, strike, bell, sunrise and fired stings, tag and ping.
- Sounds from exhibits (clock, music box, snow globe, buzzing light) are 3D and carry a small "♪" caption over the exhibit that walls hide, except the clock, which always ticks. `GS_music_box` is on, so all 40 anomalies can appear.
- Not built until M5: volume sliders (`AudioController.setLevel` is ready), turning captions off, scare sounds.

## M4 part 4: performance

- Simulated Galaxy A06, four directions in each of 8 rooms, lowest and highest quality: at most 114 draw calls and 92,541 triangles without shadows; median frame 16.7 ms, 95th percentile 17.7 ms. Budget: 400,000 triangles, 3,000 parts (711 at runtime).
- Highest quality adds up to 333 shadow draw calls from the moonlight; lowest quality has none.
- Our scripts use about 7.5 MB. Studio's own memory hides the client total, so the 1 GB budget is not confirmed.
- **The simulator uses this computer's processor. A real phone is still needed to confirm 60 fps.**

## Decisions already approved (in the GDD)

Walk limit 150 s; Logbook on DPad down; Daily difficulty by loop number; Curator capped at 4 fooled points per turn; Early Key on sale only once its wing ships.

## Open questions

1. "Future lighting" can no longer be chosen by scripts; `LightingStyle` replaced it. `Realistic` is in use, looks right and holds 60 fps on a simulated phone.
2. The remotes table lacks events for: settings changes, choosing a gift recipient, starting a Daily Shift. Proposed: add each in its milestone. (Curator Done reuses `CuratorApply`; the tutorial card counts as closed at the first walk.)
3. Jumpscare Trap (M5): tell and disarm are approved and in the GDD. The "must have twitched once near the finder" rule is an interpretation, to confirm.

## Waiting on the developer

- First-time testers for the M1 and M3 gates, after all milestones.
- Nothing for max players: set to 6 live. Studio may still read 60.
- `PlayerScriptsUseInputActionSystem`: reported enabled; scripts cannot confirm it.

## Notes for later milestones

- Pure walking takes the bot 13–20 s per loop; the GDD expects 60–75 s with looking. Measure real pace at the gate.
- The GDD's "noisy reset" anti-diff measure is not built.
- ConfigService warns once per unpublished key; publishing configs is the developer's call.
