# Development progress

Read this first when resuming, then check `git status` and the Studio place. Rules: `CLAUDE.md`. Design: `docs/GDD.md`.

| Milestone | State |
| --- | --- |
| M0 Setup | Done, 2026-12-23 |
| M1 Solo greybox | Built and self-tested, 2026-12-23. **Gate open: needs a first-time human tester** (vote within 75 s, finish a shift) |
| M2 Multiplayer core | Done, 2026-12-23. Gate passed locally; see "Checked in M2" for what that covers |
| M3 – M6 | Not started. **Stop at the M3 gate for the developer** |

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

## Decisions already approved (in the GDD)

Walk limit 150 s; Logbook on DPad down; Daily difficulty by loop number; Curator capped at 4 fooled points per turn; Early Key on sale only once its wing ships.

## Open questions

1. Funnel order: the code logs first vote, first reveal, loop 1 done, then first tag. The GDD lists the tag earlier, but Roblox marks all earlier steps done when a later one is logged, so its order would report tags that never happened. GDD text not changed yet.
2. "Future lighting" can no longer be chosen by scripts; `LightingStyle` replaced it. Proposed: `Realistic`, checked on mobile in M4.
3. The remotes table lacks events for: settings changes, choosing a gift recipient, starting a Daily Shift. Proposed: add each in its milestone. (Curator Done reuses `CuratorApply`; the tutorial card counts as closed at the first walk.)
4. Jumpscare Trap (M5): tell and disarm are approved and in the GDD. The "must have twitched once near the finder" rule is an interpretation, to confirm.

## Waiting on the developer

- A first-time tester for the M1 gate.
- Max players: the developer set 6, but Studio still reads 60. Check Creator Hub.
- `PlayerScriptsUseInputActionSystem`: reported enabled; scripts cannot confirm it.

## Notes for later milestones

- Pure walking takes the bot 13–20 s per loop; the GDD expects 60–75 s with looking. Measure real pace at the gate.
- Skill guides still to read in full before first use: profiling (M4). Device and network guides were read as far as their workflow sections.
- The GDD's "noisy reset" anti-diff measure is not built.
- ConfigService warns once per unpublished key; publishing configs is the developer's call.
