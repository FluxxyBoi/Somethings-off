# Development progress

Read this first when resuming, then check `git status` and the Studio place. Rules: `CLAUDE.md`. Design: `docs/GDD.md`.

| Milestone | State |
| --- | --- |
| M0 Setup | Done, 2026-12-23. Gate passed: Argon syncs, 31/31 unit tests pass |
| M1 Solo greybox | Planned, not started |
| M2 – M6 | Not started. **Stop at the M3 gate for the developer** |

## How to run things

- Sync: `argon serve .` in the project folder, with the Argon plugin connected in Studio.
- Tests: start a playtest, then on the server run `require(game.ServerStorage.UnitTest.RunUnitTest)()`. Pass a name to filter.
- `tests/` maps to `ServerStorage.UnitTest`, which clients cannot see.

## What exists after M0

- Working and tested: `Config`, `Net`, `Seed`, `Loader`, `RemoteGuard`, `LiveConfig`, `Catalog` (IDs are placeholders, cosmetics empty).
- Skeletons only (empty `Init` and `Start`): the other 14 services and all 13 controllers. Each file says which milestone builds it.
- Place: empty folders under `Workspace.Map` and `ServerStorage.AnomalyProps`. The default Baseplate and SpawnLocation are still there.
- Additions to the GDD layout: `Shared/Loader.luau` (boot order) and `Server/RemoteGuard.luau` (rate limits and payload checks).

## Open GDD questions (developer decides)

1. Gamepad Logbook is on the Menu button, which Roblox reserves. Proposed: DPad down.
2. Nothing ends a loop if nobody votes. Proposed: a walk limit of 150 s, after which the loop restarts with no strike.
3. Daily Shift "same sequence for everyone" conflicts with difficulty depending on correct loops. Proposed: fix the sequence by loop number.
4. In Swap Shift, a Curator can score up to 10 with 5 finders, but a finder at most 6. This contradicts "finders score more". Proposed: cap Curator points per turn at 4.
5. Early Key: Wing 2 would be sold about 6 weeks before Wing 2 exists. `Catalog` keeps it off sale until then.
6. "Future lighting" can no longer be chosen by scripts; `LightingStyle` replaced it. Proposed: `Realistic`, checked on mobile in M4.
7. The remotes table lacks events for: tutorial card closed, Curator Done, settings changes, choosing a gift recipient, starting a Daily Shift. Proposed: add each in its milestone with the same checks.

## Waiting on the developer

- `Workspace.PlayerScriptsUseInputActionSystem` = Enabled (scripts cannot read or set it). Needed for M1.
- Max players is 60 in the place; the GDD says 6. Needed before M2 multiplayer tests.

## Known issues

- Deleted research files (`reports/`, `research_notes/`) are uncommitted. They were deleted outside this work, so they were left alone.
- The analytics, device simulator, network simulator and profiling skill guides were loaded but not read in full. Read each before its first use (device: M1; analytics and network: M2; profiling: M4).
