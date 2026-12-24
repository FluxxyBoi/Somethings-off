# Development progress

Read this first when resuming, then check `git status` and the Studio place. Rules: `CLAUDE.md`. Design: `docs/GDD.md`.

| Milestone | State |
| --- | --- |
| M0 Setup | Done, 2026-12-23 |
| M1 Solo greybox | Built and self-tested, 2026-12-23. **Gate open: first-time human test, deferred with M3** (vote within 75 s, finish a shift) |
| M2 Multiplayer core | Done, 2026-12-23. Gate passed locally; see "Checked in M2" for what that covers |
| M3 Validation | **Deferred by the developer (2026-12-23): human testing happens after all milestones.** H1–H5 and the kill rule are unmeasured, not passed |
| M4 Content and art | Built 2026-12-23. Gate: every anomaly passes the visibility check; 60 fps holds on the phone simulator, real phone still to check |
| M5 Progression and monetization | Built 2026-12-24. Gate passed in Studio test mode: purchase flows work and receipts are idempotent. Real prompts need real product IDs |
| M6 | Not started |

## Where we stopped (2026-12-24)

M5 is finished and committed; the place is saved, not published. The horror relight covers every room and still needs people and a real phone (step 0). Next session:

0. **Horror relight: every room built, not proven (2026-12-24).** All in `tools/BuildGreybox.luau`: lamps and dead ceiling lights per room (`LOOK` table), gaunt dark-eyed portraits, blank stone statue eyes and brows, slow dust, low fog, a moonbeam, thicker air. No new sounds were made.
   Checked: 235 tests; all 40 anomalies pass `art/check_contrast.py` with the fog on and frozen (`TimeScale = 0`, so both shots share the same fog). `PH_frame_silver` first failed at 11.0, so its silver was brightened: 15.6, 14.1 and 13.3 in three other fog states. It has the thinnest margin; recheck it first if the fog gets thicker. Six client-animated anomalies are judged only by contrast inside the exhibit, not by their motion.
   Frame time on this PC: median 16.7 ms, 95th percentile 17.6 ms in six rooms. Lowest quality: dark and foggy but flatter, and the statues look paler; the contrast check was not run at that quality.
   Later the same day: darker overall, a real skylight opening with slanted moonlight, and wall lamps that sometimes flicker or sag with sound (`LampController`; three galleries only, off with Reduced motion). Checked: 238 tests; 39 of 40 anomalies passed, `SC_head_turned` failed at 11.1, so the lamp beside that bust was raised to 0.6 and the five anomalies in that view passed in two fog states (it scored 15.3 and 13.5; the pass mark is 12). The other views were not shot again after that change. `PH_frame_silver` is still thin at 12.8. Frame time 16.7 ms median, 17.6 ms 95th percentile. Not checked: lowest quality on this version, spotting anomalies during a flicker, and how the sounds feel to a person. The lamp sounds are the game's stamp and marble-step sounds at other pitches; purpose-made ones need approval to upload.
   Proof still missing: blind test with 6 people, 60 fps on a real phone, `PH_eyes_follow` watched in play (its travel was cut to 0.07 so pupils stay inside the new eyes; worked out by arithmetic only).
   Argon was disconnected for this work; Studio and disk were kept the same by hand. Keep two-way sync off. When reconnecting, refuse any change that removes `Kit` or `AnomalyProps`.
1. Get the developer's answer on Rewarded Video (open question 4). Until then it stays off and the GDD keeps its old text.
2. Quick rechecks of late M5 changes that were not tested again: a paid scare waits 3 s into the walk; the Curator countdown in the top box on a phone; the shop and logbook buttons hide on the results screen.
3. Start M6 (GDD milestones table): mobile UX pass, accessibility, thumbnails from real frames, badges, performance pass, launch checklist. Look at portrait for every menu page and at tablet sizes there.
4. Then the human tests for the M1 and M3 gates.
   Suggested, not decided: run a small human test early in M6, before final polish.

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
- Paintings are built from simple shapes instead of image textures: approved 2026-12-23, GDD updated.

## M4 part 3: audio (done, not judged by ear)

- `art/build_audio.py` makes 18 original sounds; `src/Shared/Sounds.luau` holds the ids of the uploaded group-owned copies. `AudioController` plays them: hum and pitch per room, score in the Staff Room, Break Room and results, footsteps per floor, reveal, strike, bell, sunrise and fired stings, tag and ping.
- Sounds from exhibits (clock, music box, snow globe, buzzing light) are 3D and carry a small "♪" caption over the exhibit that walls hide, except the clock, which always ticks. `GS_music_box` is on, so all 40 anomalies can appear.
- M5 added five sounds: creak, puff, scare, spring, pop. All 23 are unheard by a person; moderation of the newest still read "Reviewing" on 2026-12-24.

## M4 part 4: performance

- Simulated Galaxy A06, four directions in each of 8 rooms, lowest and highest quality: at most 114 draw calls and 92,541 triangles without shadows; median frame 16.7 ms, 95th percentile 17.7 ms. Budget: 400,000 triangles, 3,000 parts (711 at runtime).
- Highest quality adds up to 333 shadow draw calls from the moonlight; lowest quality has none.
- Our scripts use about 7.5 MB. Studio's own memory hides the client total, so the 1 GB budget is not confirmed.
- **The simulator uses this computer's processor. A real phone is still needed to confirm 60 fps.**

## M5: progression and monetization

- Server: `ProfileService` (session lock, saves), `ProgressService`, `DailyService`, `MonetizationService`, `ShopService`, `NightPassService`, `ScareService`. In Studio all stores are in memory (`MemoryData`), so tests never touch real data, and every purchase is simulated through the real receipt code.
- Screens: `MenuController` owns one window; each controller adds its page. `tools/BuildUI.luau` builds only the frames, pages are filled from data. `Ui`, `Price`, `CosmeticArt`, `ScareArt`, `ClientProfile` in `src/Client` are shared helpers.
- Scares: the trap twitches every 4–7 s, needs one twitch within a finder's tagging reach plus 0.8 s, fires within 7 studs, and any tag disarms it. Paid scares wait 3 s into the walk and spend the credit only when they play.
- Break Room: Night Pass and scare boards, mirror, VIP lounge (rope opens on the VIP's own client).
- Checked: 235 unit tests. Three clients: gifts, credits, paid scare, trap with scares on and off; trap disarm on simulated 3G. Galaxy A06: every page in landscape, shop in portrait, buying and wearing by touch, results, Curator menu with all 17 choices.
- Not checked: real purchase prompts and prices, Roblox Plus prompt, badges, ads, gamepad in the menu, tablet, real `DataStoreService`, friends board with real friends. The capture tool cannot draw always-on-top billboards, so the BOO! sticker and board prompts were confirmed in the instance tree, not by eye.
- Test helpers: `MultiTest.call`, `MultiTest.agent`, and the `BotFire` attribute, which makes a bot send any remote.

## Decisions already approved (in the GDD)

Walk limit 150 s; Logbook on DPad down; Daily difficulty by loop number; Curator capped at 4 fooled points per turn; Early Key on sale only once its wing ships.

## Open questions

1. "Future lighting" can no longer be chosen by scripts; `LightingStyle` replaced it. `Realistic` is in use, looks right and holds 60 fps on a simulated phone.
2. Remotes `SetSetting`, `BuyRequest`, `DailyBoard` and `Notice` were added in M5 and are in the GDD.
3. Jumpscare Trap (M5): answered 2026-12-23. The trap fires only after it has twitched at least once near that finder, as the GDD says.

4. **Rewarded Video.** The GDD's "double this shift's Tickets" conflicts with Roblox's rules (the reward must be a developer product normally on sale and must not inflate currency) and with our own rule that Tickets are never sold. Proposed: one scare credit per ad. Built that way in `Catalog.RewardedAd`, switched off.

## Waiting on the developer

- Creator Hub: IDs for passes, products, bundles, Robux cosmetics and badges, entered in `src/Shared/Catalog.luau`. Do not list the gift product for sale outside the game.
- Right-to-be-forgotten key template `player_<UserId>` for `PlayerData_v1`, `DailyScores_v1` and `Gifts_v1`.
- Season 1 end date. Listen to all sounds.

- First-time testers for the M1 and M3 gates, after all milestones.
- Nothing for max players: set to 6 live. Studio may still read 60.
- `PlayerScriptsUseInputActionSystem`: reported enabled; scripts cannot confirm it.

## Notes for later milestones

- Pure walking takes the bot 13–20 s per loop; the GDD expects 60–75 s with looking. Measure real pace at the gate.
- The GDD's "noisy reset" anti-diff measure is not built.
- ConfigService warns once per unpublished key; publishing configs is the developer's call.
