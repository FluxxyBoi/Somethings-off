# Something’s Off: game design document

Dec 23, 2026 · @GibbleLab

## Overview

**Something’s Off** is a social anomaly game on a museum night shift: walk the gallery, tag what changed, and vote by walking through a red or green door. Friends then take turns secretly changing the room for each other.

| Item | Decision |
| --- | --- |
| Genre | Social observation / anomaly party game |
| One-line pitch | Something in the museum changed. Did you notice? Did your friends? |
| Players | 1–6 per server; fully playable solo |
| Session | 6–8 minute shifts; 15–25 minute target play session |
| Platforms | Mobile first, then PC and console (gamepad). No VR |
| Launch audience | Age-checked players 16+ (Roblox’s default for new games since June 2026) |
| Later audience | Roblox Select accounts (9–15) after the Kids/Select evaluation |
| Content maturity | **Mild**: eerie and funny, mild fear, short comic jumpscares players can turn off, no blood, no gore, no chase monsters |
| Communication | No voice or chat dependency. Tags, door votes, pings and emotes carry all play |
| Monetization stance | Cosmetics, a seasonal pass, permanent passes, prank jumpscares, subscriptions. Nothing sold changes score or outcome |

### Design pillars

1. **Readable in 5 seconds.** RED door = something changed. GREEN door = nothing changed. Every screen, thumbnail and tutorial reinforces that one rule.
2. **The argument is the fun.** Majority votes, visible tags and a reveal that shows who was right turn every loop into a small social moment.
3. **Players make the content.** Swap Shift lets friends plant anomalies for each other, so the game does not run out of surprises.
4. **Eerie, never gross.** The museum is beautiful and slightly wrong. Scares are short comic jumpscares and stingers, never violence, and anyone can turn them off.
5. **Fair and generous.** Every purchase is visible, cosmetic or a content sidegrade. No hints, revives or score boosts for Robux.

### Why this game, why now

The December 2026 market research found that anomaly games are in demand, with Roblox “horror” searches up 24% in 2026, but no game leads the genre. The largest had about 41K concurrent players and was one month old on 23 Dec 2026. Group voting plus player-planted anomalies was not found in any existing game. The full evidence is in the market research doc: [What Roblox game to build next](https://claude.ai/artifact/7B3oQjDAjgPcveFygpmqMr).

### Thumbnail and icon promise

A gallery with one statue looking over its shoulder, a red sticky note on it, and the words “SOMETHING’S OFF”. Home thumbnails must show real gameplay, so every marketing image is a captured in-game frame.

## Core gameplay

A shift runs from 12 AM to 6 AM. Each correct loop advances the clock one hour; six correct loops win, three wrong calls end the shift.

### The loop

1. **Walk (60–75 s).** The group walks the four-room gallery: Portrait Hall → Sculpture Court → Natural History → Gift Shop corridor.
2. **Tag (optional).** Tap or click an exhibit to place a sticky note everyone sees. Maximum 2 active tags per player per loop; tapping your own tag removes it.
3. **Vote.** In the Decision Hall, walk through the RED “REPORT” door or the GREEN “ALL CLEAR” door. Passing through locks your vote.
4. **Reveal (5 s).** In the airlock corridor a screen shows what changed (before/after snapshot), who tagged it, and the vote tally.
5. **Next loop.** The corridor leads back to Portrait Hall. The server resets the gallery only while it is empty.

### Rules

- **Anomaly count.** Each Night Shift loop has 0 or 1 anomaly. RED is correct when one exists.
- **Normal-loop odds.** About 35% of loops are normal (tunable). Never three normal loops in a row; never more than three anomaly loops in a row.
- **Loop 1 is always normal** and guided (the “baseline walk”). **Loop 2 is always an obvious anomaly** (difficulty 1), so every new player gets an early “I saw it”.
- **Majority decides.** Votes from players who walked through a door count. Ties go to the door chosen by the first voter.
- **Vote timer.** When the first player votes, everyone else has 20 seconds. Players who don’t vote abstain and are moved to the airlock.
- **Walk limit.** If nobody has voted 150 seconds after a loop starts, everyone is moved to the airlock and the loop restarts with no strike.
- **Solo.** A solo player is the whole majority.
- **Strikes are shared.** A wrong group call is one strike for everyone.
- **Losing.** Three strikes end the shift with a comic “You’re fired!” screen. Players keep all XP and logbook entries earned.
- **Winning.** At 6 AM, sunrise floods the skylights and the results screen opens.

### Scoring (Sharp Eye points)

| Event | Points |
| --- | --- |
| Your vote matched the correct door | +1 |
| Your tag is on the anomaly object | +2 |
| You were the first to tag it | +1 |
| You voted correctly while in the minority (“Lone Wolf”) | +3 |
| Shift completed (6 AM) | +5 |
| Wrong vote or wrong tag | 0 (shown as accuracy %, never subtracted) |

Individual points feed XP and the results screen. Group success is strikes and the clock.

### Controls

| Action | Keyboard and mouse | Touch | Gamepad |
| --- | --- | --- | --- |
| Move / look | WASD + mouse | Thumbstick + drag | Left / right stick |
| Tag exhibit | Left click on exhibit | Tap exhibit (enlarged hit radius) | ButtonX at a centre-screen reticle |
| Ping a spot (“look here”) | Middle click or Q | Long-press | ButtonY |
| Emote wheel (4 emotes) | E | Emote button | DPad up |
| Logbook | L | Book button | DPad down |

Tag on gamepad never shares a button with jump. All actions use the Input Action System, so one binding table covers every device.

### Results screen

Shows the clock outcome, each player’s Sharp Eye points, accuracy, awards (“Eagle Eye”, “Lone Wolf”, “Walked Right Past It” for the most-missed anomaly), new logbook entries and XP gained. **Play again** is the default, focused button. Secondary buttons: Swap Shift, Invite friends, Shop.

## Game modes

Three modes ship at launch: Night Shift (co-op), Swap Shift (friends plant anomalies) and Daily Shift (one seeded run per day). Four more are post-launch.

| Mode | Players | Length | Purpose | Ships |
| --- | --- | --- | --- | --- |
| Night Shift | 1–6 | 6–8 min | Core co-op loop, default mode | Launch |
| Swap Shift | 2–6 | 5–8 min | The differentiator: players create anomalies | Launch |
| Daily Shift | 1–6 | 6–8 min | Reason to return every day; friends compare results | Launch |
| Blackout | 1–6 | 6–8 min | Lights out, flashlight only, harder anomalies | Week 3 after launch |
| Double Trouble | 1–6 | 7–9 min | Up to 2 anomalies per loop; must tag both for bonus | Week 4 |
| Speed Shift | 1–6 | 4–5 min | 35-second loops, score attack | Week 6 |
| Event Shifts | 1–6 | 6–8 min | Seasonal anomaly sets in a themed wing | Each season |

### Night Shift

The loop described in Core gameplay. Lobby members vote on the next mode at the results screen; Night Shift is the default if nobody votes.

### Swap Shift

Each player takes one turn as **Curator**, in join order. A match ends when everyone has curated once (2–6 turns).

1. **Curate (40 s).** The Curator is alone in the gallery. Everyone else waits in the Break Room, which has no view of the gallery.
2. **Change.** The Curator applies 1–2 changes from a fixed menu of transforms to exhibits marked eligible. A change must be visible from the walking path; ineligible targets are greyed out.
3. **Bluff option.** Once per match, a Curator may make zero changes (“Nothing changed... or did it?”).
4. **Find (one loop).** Finders walk the gallery, tag and vote. The Curator follows as a ghost-tinted spectator who cannot tag.
5. **Reveal.** The replay shows each change and who found it.

**Base transforms (free):** Rotate (90°/180°), Swap (two props of the same size class), Scale (±25% or ±50%), Recolour (8-colour palette), Hide (remove), Face the Player (statues turn toward the nearest finder).

**Curator’s Toolkit transforms (pass):** Flicker light, Follow-gaze portrait, Duplicate prop, Painting swap, Tilt, Slow drift. Every player can see and find these; only Curators who own the pass can place them.

**Scare Kit transform (pass):** Jumpscare Trap. It counts as one of the Curator’s changes and scores like any other change; tagging it first disarms it. Full rules are in Monetization, section 5.

| Swap Shift event | Points |
| --- | --- |
| Finder votes the correct door | +2 |
| Finder tags a change exactly | +2 per change |
| Curator: each finder who misses a change | +1 per finder per change, up to 4 per turn |
| Curator: bluff that fools the majority | +3 |
| Curator: “Too obvious” (every finder found every change) | 0 |

Finders score more for finding than Curators score for hiding, so making impossible changes is never worth it. The eligibility rules in Anomaly system keep changes fair.

### Daily Shift

- **Seed.** One seed per UTC day. Everyone gets the same anomaly sequence, in the same order. Difficulty follows the loop number instead of correct loops, so a wrong call never changes what comes next.
- **Attempts.** One scored attempt per day; unlimited unscored practice runs after it.
- **Result card.** A 6-hour grid (correct / wrong per hour) plus total Sharp Eye points, formatted to screenshot and share.
- **Friends board.** The Daily Shift card lists friends’ scores for today, read with GetFriendsWhoPlayedAsync and BatchGetAsync. No global board for Daily Shift, which removes most of the incentive to cheat.
- **Groups.** A group can play Daily Shift together; each member’s result counts.

### Post-launch modes

- **Blackout:** gallery lights off; each guard has a flashlight cone; anomalies weighted toward light, shadow and sound categories.
- **Double Trouble:** 0–2 anomalies per loop. RED is correct if any exist; tagging both earns a +3 bonus.
- **Speed Shift:** shortened route and 35-second loops; score attack against friends.
- **Event Shifts:** a limited themed wing and anomaly set tied to the current Night Pass season (Halloween, Winter, Spring Fair).

## Anomaly system

Anomalies are data, not hand-built scenes: each is a row of exhibit + transform + intensity, applied by generic transform code. That keeps 40 launch anomalies cheap and lets every new wing add rows instead of scripts.

### Categories

| Category | What changes | Example |
| --- | --- | --- |
| Position | Exhibit moved | Bench pushed against the wall |
| Rotation | Exhibit turned | Statue facing the wall |
| Swap | Two same-size exhibits trade places | Two busts swapped |
| Scale | Bigger or smaller | Plush 3x size |
| Recolour / material | Colour or material changed | Gold frame turned silver |
| Missing | Exhibit removed | Empty fossil case |
| Extra | New object appears | Traffic cone in a statue’s hand |
| Count | One more or fewer of a repeated item | 13 frames instead of 12 |
| Texture | Image content changes | Portrait’s eyes closed |
| Pose | Statue or mannequin pose changes | Arm raised |
| Behaviour | Something moves or animates | Clock running backwards |
| Light | Lighting changes | One ceiling light flickering |
| Sound | A sound that should not be there (always captioned) | Music box playing |
| Text (fixed) | Designer-written sign text changes | EXIT sign reads “EXIT?” |

There is no player-written text anywhere in the game, so no text filtering is needed.

### Data model

Each anomaly is one entry in `AnomalyDefs` (a ModuleScript in ReplicatedStorage):

```
{
  id = "PH_eyes_closed",        -- unique, never reused
  wing = "main", room = "PortraitHall",
  exhibit = "PH_Portrait_04",   -- ExhibitId attribute on the model
  category = "Texture",
  transform = { type = "TextureSwap", params = { decal = "rbxassetid://..." } },
  difficulty = 3,               -- 1 obvious .. 5 subtle
  logName = "The Sleeper",      -- logbook title
  reveal = "The portrait closed its eyes.",
  enabled = true,               -- live-tunable kill switch
}
```

- **Exhibits** are Models tagged `Exhibit` with attributes: `ExhibitId`, `Room`, `SizeClass` (S/M/L), `AllowedTransforms` (comma list for Swap Shift).
- **Transforms** are modules with `apply(model, params)` and `revert(model)`. Each stores the original state on apply so revert is exact.
- **Behaviour, Light and Sound** anomalies are set by the server as an attribute (for example `Behaviour = "ClockReverse"`); clients animate them locally. Replication stays cheap and timing stays smooth.

### Selection (ShiftDirector)

1. Decide normal vs anomaly loop (rules in Core gameplay).
2. Filter by wing, `enabled`, and the difficulty band for the current hour.
3. Weight each candidate: base 1; x3 if no current lobby member has it in their logbook; x0.3 if this server used it in the last 30 minutes; 0 if it shares a category with the previous anomaly.
4. Pick by weighted random. Daily Shift uses the date seed instead, so the sequence is identical for everyone.

| Correct loops so far | Clock shown | Allowed difficulty |
| --- | --- | --- |
| 0 | 12 AM | Loop 1 always normal; loop 2 forced difficulty 1 |
| 1 | 1 AM | 1–2 |
| 2 | 2 AM | 1–3 |
| 3 | 3 AM | 2–3 |
| 4 | 4 AM | 2–4 |
| 5 | 5 AM | 3–5 |

### Fairness rules

- **Visible from the path.** Every anomaly must be visible within 25 studs of the walking path. An editor check raycasts from path nodes and fails any anomaly no node can see.
- **Bright enough to see.** In a relit room, each anomaly must also pass the on-screen contrast check (`art/check_contrast.py`), measured on captures before and after the change.
- **Minimum change.** Scale changes at least 25%; rotations at least 45°; recolours must change hue clearly (not two shades of grey); moves at least 3 studs.
- **Colour-blind safe.** Recolour anomalies never rely on red/green alone.
- **Sound has a caption.** Every sound anomaly also shows a subtle caption icon when captions are on.
- **Measured fairness.** The server logs detection rate per anomaly (share of loops where the group voted RED). Below 25% or above 85% flags it for retuning; the `enabled` flag and difficulty can be changed live through ConfigService without a release.

### Launch anomaly list (Wing 1, 40 anomalies)

| # | Room | Anomaly | Category | Difficulty |
| --- | --- | --- | --- | --- |
| 1 | Portrait Hall | Giant rubber duck on the bench (tutorial) | Extra | 1 |
| 2 | Portrait Hall | Painting hung upside down | Rotation | 1 |
| 3 | Portrait Hall | One portrait missing, empty frame | Missing | 2 |
| 4 | Portrait Hall | Bench moved against the wall | Position | 2 |
| 5 | Portrait Hall | Portrait’s eyes closed | Texture | 3 |
| 6 | Portrait Hall | Portrait’s eyes follow the player | Behaviour | 3 |
| 7 | Portrait Hall | One frame gold to silver | Recolour | 3 |
| 8 | Portrait Hall | Two paintings swapped | Swap | 4 |
| 9 | Portrait Hall | Wall clock running backwards | Behaviour | 4 |
| 10 | Portrait Hall | A 13th painting on the wall | Count | 4 |
| 11 | Sculpture Court | Statue holding a traffic cone | Extra | 1 |
| 12 | Sculpture Court | Statue facing the wall | Rotation | 1 |
| 13 | Sculpture Court | Statue 50% larger | Scale | 2 |
| 14 | Sculpture Court | Head turned toward the visitor | Rotation | 2 |
| 15 | Sculpture Court | Extra statue on the empty pedestal | Extra | 2 |
| 16 | Sculpture Court | Bust swapped with its neighbour | Swap | 3 |
| 17 | Sculpture Court | Velvet rope missing | Missing | 3 |
| 18 | Sculpture Court | Statue’s arm raised | Pose | 4 |
| 19 | Sculpture Court | Statue 25% smaller | Scale | 4 |
| 20 | Sculpture Court | Plinth plaque colour changed | Recolour | 5 |
| 21 | Natural History | Dinosaur skull facing backwards | Rotation | 2 |
| 22 | Natural History | Fossil case empty | Missing | 2 |
| 23 | Natural History | Footprints in the dust leading into the diorama | Extra | 2 |
| 24 | Natural History | Skeleton’s tail missing | Missing | 3 |
| 25 | Natural History | Diorama moon replaced by a sun | Texture | 3 |
| 26 | Natural History | Display case glass cracked | Recolour / material | 3 |
| 27 | Natural History | Butterfly specimens all one colour | Recolour | 3 |
| 28 | Natural History | Stuffed bird on a different branch | Position | 4 |
| 29 | Natural History | Two fossils swapped | Swap | 4 |
| 30 | Natural History | Globe slowly spinning | Behaviour | 4 |
| 31 | Gift Shop | One plush is huge | Scale | 1 |
| 32 | Gift Shop | Ceiling light flickering | Light | 2 |
| 33 | Gift Shop | Mannequin wearing a guard uniform | Extra | 2 |
| 34 | Gift Shop | Till drawer open and glowing | Light | 3 |
| 35 | Gift Shop | EXIT sign reads “EXIT?” | Text (fixed) | 3 |
| 36 | Gift Shop | Snow globe snowing on its own | Behaviour | 3 |
| 37 | Gift Shop | Music box playing softly (captioned) | Sound | 3 |
| 38 | Gift Shop | Postcard rack turned 90° | Rotation | 4 |
| 39 | Gift Shop | Mug pyramid missing one mug | Count | 5 |
| 40 | Gift Shop | Price tags changed colour | Recolour | 5 |

The list has 5 anomalies at difficulty 1, 10 at 2, 13 at 3, 9 at 4 and 3 at 5, which fills every hour’s band at launch.

## Multiplayer and social design

Every feature should make playing with friends visibly better than playing alone, because Roblox ranks games on intentional co-play days. Solo play must still work, so a new server is never a dead lobby.

### Servers and joining

- **Server size:** 6 players, one shift group per server.
- **Joining mid-shift:** new players wait in the airlock and watch the current loop on CCTV monitors, then join at the next loop boundary. They inherit the group’s clock and strikes.
- **Start gate:** a player’s tutorial and shift only start once `Player.Presence` is `Connected` (mobile pre-roll ads delay loading).
- **Parties:** players in the same Roblox Party (`Player.PartyId`) are kept in the same server.
- **Private servers:** cheap “Shift Rooms” for friend groups (see Monetization).
- **Leaving:** if a player leaves mid-vote, their vote is dropped. If only one player is left, the shift continues solo.

### Communication without voice

Chat and voice need an age check, so the game never requires them.

- **Tags:** sticky notes on exhibits, coloured per player, visible to all.
- **Pings:** a “look here” marker on any surface for 4 seconds. Maximum one active ping per player.
- **Emotes:** a four-slot wheel: Point, Shrug, “No way”, “I told you”. Extra emotes are cosmetic purchases.
- **Door positions:** standing near a door before walking through is itself a signal.
- **Text chat** works wherever Roblox allows it, but no mechanic depends on it.

### Social features

- **Shared unlocks:** if anyone in the server has unlocked a wing, everyone in that server can play it. Owning a wing makes you a good person to play with, not a gatekeeper.
- **Invite prompt:** after every results screen, “Invite a friend to the next shift” (`SocialService:PromptGameInvite`).
- **Bring a Guard badge:** a cosmetic name-tag badge for playing a shift with a friend you invited.
- **Friends on the Daily Shift card:** today’s results of friends who played.
- **Visible cosmetics:** tag styles, door stamps and reveal effects are seen by everyone, so cosmetics also show what is for sale without any pop-ups.

### Griefing and AFK protection

- **AFK:** a player idle for 90 seconds abstains from votes and is skipped as Curator. After 3 idle loops they are moved to the Break Room until they move.
- **Tag spam:** a 2-tag limit per loop, plus a server-side rate limit of 4 tag requests per second.
- **Curator griefing:** minimum one change per turn, except the single bluff; only eligible, visible targets can be changed.
- **No player punishment systems.** There is no vote-kick, no reporting UI beyond Roblox’s own, and nothing that bans players.

## Progression and retention

Progression gives players reasons to return on days 2, 7 and 28, the windows Roblox’s recommender measures. Nothing in it makes a player better at spotting anomalies.

### Systems

| System | What it is | Return driver |
| --- | --- | --- |
| Guard Rank | Rank 1–30 at launch (50 later) from XP | Steady unlocks every session |
| Logbook | Every anomaly ever found, with silhouettes of missing ones | Completion: “38/40 found” |
| Wings | New gallery areas unlocked at ranks 8, 15 and 22, or early with a pass | Fresh content and a new baseline to learn |
| Daily Shift | One seeded scored run per day | Daily habit, compare with friends |
| Streak | Consecutive Daily Shift days | Rewards at 3, 7, 14 and 30 days; never punished |
| Weekly challenges | 3 per week, e.g. “Find 10 rotation anomalies” | Mid-week return |
| Night Pass | 6-week season with 50 tiers, free and premium tracks | Season goal (see Monetization) |
| Overtime Tickets | Soft currency, earned only by playing | Saving up for shop cosmetics |
| Badges | Roblox badges for milestones | Profile showcase |

### XP

| Source | XP |
| --- | --- |
| Correct vote | 10 |
| Exact tag on an anomaly | 15 |
| First to tag | +5 |
| Lone Wolf (correct in the minority) | 20 |
| Shift completed | 50 |
| Shift failed (fired) | 15 consolation |
| Swap Shift: each finder fooled as Curator | 10 |
| First Daily Shift of the day | 100 |
| Playing with a friend (per shift) | +20% |
| New logbook entry | 25 |

- **Rank cost:** rank n to n+1 costs `100 + 50 × (n − 1)` XP. Rank 20 takes about 10,450 XP, roughly 70–80 good shifts or about 9 hours of play.
- **Rank rewards:** every rank gives a cosmetic or Overtime Tickets; every 5th rank gives a uniform and a title.

### Overtime Tickets

- **Earned:** about 25–40 per completed shift, 10 per failed shift, 60 for the first Daily Shift each day, plus challenge and pass rewards.
- **Spent:** standard cosmetics in the shop at 150–600 tickets.
- **Never sold for Robux.** Tickets are earn-only, so prices stay transparent and there is no premium-currency conversion (see Monetization).

### Logbook milestones (per wing)

| Found | Reward |
| --- | --- |
| 25% | Tag style “Inkblot” + badge |
| 50% | Uniform patch + 200 Tickets |
| 75% | Title “Night Archivist” |
| 100% | Golden lanyard + badge |

### Streak rewards

3 days: tag style. 7 days: emote. 14 days: uniform. 30 days: animated title. One free streak freeze each week is applied automatically; streak freezes are never sold.

### Launch badges

First Shift Survived; First Anomaly Tagged; Lone Wolf; Fooled Everyone (Curator); Perfect Shift (no strikes); Daily Shift x7; Logbook 100% (Wing 1).

## Monetization

Revenue comes from eight stacked streams, led by a seasonal Night Pass and a cosmetic shop whose items everyone in the server sees. Nothing sold changes a vote, a score, a strike or a hint. That rule protects retention, which is what Roblox’s recommender and long-term revenue both depend on.

### Why players will pay

- **Their cosmetics are seen at the best moment.** Tag styles sit on exhibits, door stamps play as you vote, and Curator reveal effects play on the big screen while the whole lobby watches. Every reveal works as an ad for the shop, with no pop-ups.
- **Identity on a guard.** Uniforms, lanyards, flashlights and titles make a player’s guard recognisable in clips.
- **Creative power, not winning power.** The Curator’s Toolkit gives more ways to prank friends, and everyone can still find what it places.
- **A season goal.** The Night Pass gives a visible 6-week track that pays back part of its price in Tickets.
- **Friend groups.** Shift Rooms (private servers) and gifting are bought for groups, not individuals.

### Revenue streams

| # | Stream | Type | Expected share | Ships |
| --- | --- | --- | --- | --- |
| 1 | Night Pass (premium track) | Developer product per season | Largest | Season 1 at launch |
| 2 | Cosmetic shop (direct Robux) | Developer products + saved entitlements | Large | Launch |
| 3 | Permanent passes | Game passes | Medium | Launch |
| 4 | Shift Rooms | Private servers | Small, steady | Launch |
| 5 | Night Crew subscription | Roblox experience subscription | Medium once live | Month 2 |
| 6 | Roblox Plus prompt | Platform bounty | Small | Launch |
| 7 | Rewarded Video, Creator Rewards | Platform payouts | Small | When eligible / automatic |
| 8 | Scares (Scare Kit, Scare a Guard, scare skins) | Game pass + repeatable developer product + shop cosmetics | Medium to large | Launch |

The shares are design estimates, to be replaced with real data from the Creator Dashboard after launch.

### 1. Night Pass (seasonal pass)

- **Season length:** 6 weeks, themed to the wing or event released with it (Season 1: “Opening Night”).
- **Tiers:** 50. Pass XP comes from normal play (all XP sources also fill the pass) plus weekly challenges. A regular player (4 sessions a week) finishes the free track and about 80% of the premium track by the season’s end.
- **Free track:** about 20 rewards: Tickets, tag styles, 1 emote, 1 uniform.
- **Premium track:** about 30 extra rewards: 3 uniforms, 2 flashlight skins, 4 tag styles, 2 door stamps, 2 Curator reveal effects, 2 emotes, an animated title, and 600 Tickets in total.
- **Exclusivity:** premium uniforms and reveal effects are season-exclusive; tag styles may return in the shop a year later.
- **No tier pressure:** the pass never expires mid-season, there is no “buy before it’s gone” countdown on purchase screens, and late buyers get every tier already reached.

| Product | Price (Robux) | Contents |
| --- | --- | --- |
| Night Pass Premium | 399 | Premium track for the current season |
| Night Pass Premium + 10 tiers | 799 | Premium track and 10 tiers unlocked at once |
| Tier skip | 49 | One tier (cosmetic progress only) |
| Gift Night Pass | 399 | Premium track for a friend in the same server |

### 2. Cosmetic shop

- **Layout:** a permanent catalog plus a **Featured** row of 4 items that rotates daily and a **Weekly Bundle**. Every rotating item returns later; nothing is “never again”.
- **Pricing:** every Robux item shows its Robux price directly. Ticket items show their Ticket price. No item can be bought with a mix.
- **Try before buying:** every item previews on the player’s own guard or on a sample exhibit.

| Category | Robux price | Ticket price (standard items) | Seen by |
| --- | --- | --- | --- |
| Guard uniforms | 149–349 | 400–600 | Everyone |
| Hats and lanyards | 79–149 | 200–350 | Everyone |
| Flashlight skins (Blackout mode) | 79–199 | 250 | Everyone |
| Tag styles (sticky-note designs) | 49–129 | 150–300 | Everyone, on exhibits |
| Door stamps (vote effects) | 79–149 | 250 | Everyone in the Decision Hall |
| Curator reveal effects | 99–249 | Not sold for Tickets | Whole lobby, on the reveal screen |
| Emotes | 49–99 | 200 | Everyone |
| Name-tag frames and titles | 49–99 | 150 | Everyone |
| Weekly Bundle (3–4 themed items) | 299–499 | Not sold for Tickets | Everyone |

Premium items (Robux only) are the animated and themed versions. Standard items can be earned with Tickets, so non-payers still progress visibly.

### 3. Permanent passes (game passes)

| Pass | Price (Robux) | What it gives | Why it is fair |
| --- | --- | --- | --- |
| Curator’s Toolkit | 299 | 6 extra Swap Shift transforms (Flicker, Follow-gaze, Duplicate, Painting swap, Tilt, Slow drift) | Everyone can find them; it adds content to friends’ matches |
| VIP Night Guard | 499 | Gold VIP lanyard and uniform, VIP name-tag colour, VIP lounge area in the Break Room, +25% Tickets | Cosmetic and soft currency only |
| Double Tickets | 249 | 2x Overtime Tickets | Tickets buy cosmetics only |
| Early Key: Wing 2 (one per wing; on sale only once that wing has shipped) | 149 | Unlock a wing now instead of at its rank | Shared unlock: friends in the server play it free |
| Emote Pack: Drama | 99 | 6 dramatic emotes | Cosmetic |

Price note: Robux prices above are launch hypotheses. Use Roblox’s Managed Pricing to tune them after launch rather than hand-testing.

### 4. One-time and social products (developer products)

| Product | Price (Robux) | Contents |
| --- | --- | --- |
| Starter Pack (once per account) | 99 | Uniform, tag style, door stamp and 300 Tickets; offered once, after the first completed shift, then stays in the shop until bought |
| Gift a cosmetic | Item price | Buy any shop item for a friend in the same server; the friend gets a notification and the item |
| Shift Room (private server) | 99 per month | Private server for friend groups; all modes available |

### 5. Scares (jumpscare products)

Jumpscares are sold as pranks between players: short, comic, and never able to cost anyone a vote, a point or a strike. A cheap, repeatable prank is the most likely source of frequent small purchases in a cosmetic-only game (an assumption to verify with launch data).

| Product | Type | Price (Robux) | What it does |
| --- | --- | --- | --- |
| Scare Kit | Game pass | 249 | Adds the **Jumpscare Trap** to the Curator menu in Swap Shift. A finder who walks into the trapped exhibit’s trigger radius gets a scare |
| Scare a Guard | Developer product, repeatable | 25 each, or 5 for 99 | Pick a player in the server; during their next walk, an exhibit just ahead of them springs a scare |
| Scare effect skins | Shop cosmetics | 79–199 | Change how your scares look and sound: Lights-Out Face, Jack-in-the-Box, Screaming Bust, Portrait Pop-Out, Confetti Ghost. Mannequin Lunge is the free default |

**Jumpscare Trap rules**

- The trap counts as one of the Curator’s 1–2 changes and scores exactly like any other change: found or missed. The scare itself earns no points, so owning the Scare Kit gives no scoring advantage.
- A finder who tags the trapped exhibit before entering its trigger radius disarms it and gets the normal exact-tag points.
- The trap fires once per finder per loop.
- **The tell:** every 4–7 seconds the trapped exhibit briefly twitches or shifts, with a quiet spatial creak. Both are slightly stronger at close range. No outlines or glow.
- **Fair warning:** the trap cannot fire on a finder until it has twitched at least once while that finder was close enough to tag it.
- **Disarmed:** a small dust puff plays and the twitching and creaking stop.

**Scare a Guard rules**

- **Targeting:** the buyer picks a target from the server’s player list (Break Room board or the player-list button).
- **Credits:** each purchase adds scare credits to the buyer’s profile. A credit is spent only when the scare actually fires. If the target leaves first, the credit is returned.
- **Limits:** each player can be hit by at most 2 paid scares per shift, with a 3-minute cooldown per target. When a target is at the limit, they are greyed out in the picker, so nobody pays for a scare that can’t land.
- **Timing:** scares fire only during the Walk phase. Never during Vote, Reveal or Curate phases, the tutorial, or a new player’s first two loops.
- **Feedback:** the target sees “Scared by \[name\]” afterwards; the buyer gets a “Scare landed!” notice.

**Content rules for every scare**

- At most 1.5 seconds long; a cartoon or uncanny face, lunge or pop-out. No blood, gore, injury or death imagery.
- Sound volume is capped; reduced-motion turns off camera shake during scares.
- **Scares setting (on by default):** players who turn it off see a cartoon “BOO!” sticker pop on the exhibit instead. The buyer’s credit is still spent and they are told it landed in BOO mode.
- **Rating:** keep scares short, comic and possible to turn off, to stay at Mild. Answer the maturity questionnaire honestly about them; a Moderate rating would affect later Kids/Select eligibility.

### 6. Night Crew subscription (month 2)

- **Price:** the lowest Roblox experience-subscription tier (about US$4.99/month; check current tiers and revenue share in Creator Hub before setting it up).
- **Benefits:** one exclusive uniform each month (kept forever, known in advance, never random); 2x Tickets while subscribed; crew name-tag colour; access to each new wing 3 days early.
- **Not included:** the Night Pass, so the subscription adds to pass revenue instead of replacing it.

### 7. Platform revenue

- **Roblox Plus prompt:** prompt players to subscribe to Roblox Plus from the shop’s “Free stuff” tab. The game earns 250 Robux a month for up to three months per subscriber it brings in. Check subscription status on the server before granting any perk.
- **Rewarded Video (opt-in):** on the results screen, “Watch an ad to double this shift’s Tickets”, capped at 3 per day. Never required, never on the purchase path. Uses Roblox’s native Rewarded Video only, once the game is eligible (the reported threshold is 2,000+ monthly visitors, unverified).
- **Creator Rewards:** automatic engagement payouts from Roblox (reported as 5 Robux a day per active spender who plays the game among their first three games for 10+ minutes). Nothing to build; good retention earns it.
- **Higher DevEx rate:** spend from age-checked US players 18+ in R15-avatar games pays $0.0054 per Robux instead of $0.0038. Keep the game R15.

### Where offers appear

| Placement | What | Frequency |
| --- | --- | --- |
| Results screen | One “featured” card (pass progress or a shop item) beside Play again | Every results screen, never a modal |
| After first completed shift | Starter Pack offer | Once per account |
| Shop button on the HUD | Full shop | Always available |
| Reveal screen | Small “Get this effect” link when someone else’s reveal effect plays | At most once per match |
| Break Room | Night Pass board and a mirror to try uniforms | Always |
| Break Room board and player-list button | Scare a Guard target picker | Always available; opened only by the player |

No purchase prompt ever interrupts a loop, a vote or a reveal. Maximum one prompt opened by the game per session; every other purchase starts with a player tap.

### Rules the game never breaks

- No hints, revives, strike removals, extra time or score boosts for Robux. Paid scares never change votes, points or strikes.
- No paid random items (no crates, eggs or mystery boxes). This avoids Roblox’s odds-disclosure and regional restrictions entirely.
- No selling Tickets for Robux, so there is no hidden premium-currency conversion.
- No media feed or “watch to earn” loops beyond the opt-in Rewarded Video, which Roblox restricts for young accounts.
- No paid content that splits lobbies: anyone with access shares it with the whole server.
- No external links to payments; all purchases go through MarketplaceService.
- Every receipt is processed exactly once (idempotent `ProcessReceipt` with a saved receipt log), and entitlements are saved before the purchase is confirmed.

### Revenue model

This is a planning model with assumptions, not a forecast. Most new Roblox games never reach 500 average concurrent players.

```latex
\text{Monthly USD} = \text{CCU}_{avg} \times \frac{1440}{\text{minutes per DAU}} \times p_{payer} \times \text{Robux per payer-day} \times 0.7 \times 0.0038 \times 30
```

Assumptions: 20 minutes of play per daily user; 120 Robux spent per paying user per day; creator keeps 70% of pass and product sales; standard DevEx rate of $0.0038 per Robux. Daily payer rate: 0.6% (low), 1.2% (base), 2.0% (high).

| Average CCU | Daily users | Low | Base | High |
| --- | --- | --- | --- | --- |
| 500 | 36,000 | ≈ $2,100/mo | ≈ $4,100/mo | ≈ $6,900/mo |
| 2,000 | 144,000 | ≈ $8,300/mo | ≈ $16,500/mo | ≈ $27,600/mo |
| 10,000 | 720,000 | ≈ $41,400/mo | ≈ $82,700/mo | ≈ $137,900/mo |

Not included: subscription, Plus bounties, Rewarded Video, Creator Rewards and the higher 18+ DevEx rate, all of which add to these figures. Replace each assumption with real values from the Creator Dashboard (payer conversion, ARPPU, session length) in the first two weeks after launch.

### Metrics to watch

Daily payer conversion; ARPPU; Night Pass attach rate (target 4–8% of weekly players, a design assumption); Starter Pack take rate (target 3–6% of first-shift finishers, a design assumption); share of revenue from cosmetics seen by others; and refunds or support complaints mentioning “pay to win” (target zero).

## World and art direction

The setting is the fictional **Ashcombe Museum** after closing: warm, beautiful and slightly wrong. Art must be readable before it is detailed, because players can only spot a change in something they can clearly see.

### Art style

- **Stylised, soft PBR.** Chunky, clear silhouettes; no tiny detail that hides changes. Lighting is the exception: it aims for realistic horror (see Night mood).
- **One accent colour per room** for orientation: Portrait Hall burgundy, Sculpture Court cool marble blue, Natural History moss green, Gift Shop warm amber.
- **Night mood (changed 2026-12-24):** realistic dread, measured against Phasmophobia and Resident Evil 2 frames: about half the screen near black, about 2% bright. Failing warm wall lamps, dead ceiling lights, cold moonlight, dark doorways; the Staff Room is the only room that feels safe. Every light has a visible source. Old wall lamps in the three galleries sometimes flicker, and now and then a whole gallery sags dark for about two seconds, always with a sound. This never means an anomaly: ceiling lights, the Gift Shop and the Staff Room never do it, it never uses the light anomaly’s buzz, and the tutorial card says so. Under three flashes a second; Reduced motion turns it off. Sculpture Court’s skylight is a real opening: slanted moonlight throws the window’s shape on the floor. Slow dust, low fog and one moonbeam fill the air; they must never hide an anomaly. Sunrise floods the skylights at 6 AM.
- **Rating watch:** dark, tense lighting has no blood, gore or threat of its own, but it makes the scares hit harder. Answer the maturity questionnaire on the relit build; it may no longer be Mild, which would affect the later 9–15 audience.
- **Lighting tech:** Future lighting, with a few shadow-casting lights per room only (mobile budget).
- **Tone:** comic jumpscares and stingers, never gore. No chase monsters in the MVP.
- **All assets original.** Models are built in Blender or Studio. Free Creator Store assets only after checking their licence; nothing is ever purchased. No names, layouts or signature content from Exit 8, Observation Duty or other anomaly games.

### Wing 1 map layout (Main Gallery)

The route is one loop. Players always walk the rooms in the same order, so the baseline is learnable.

| Order | Area | Size (studs) | Contents | Notes |
| --- | --- | --- | --- | --- |
| 0 | Staff Room (spawn) | 20×20 | Lockers, rules poster, CCTV monitors | Tutorial card shown here |
| 0b | Break Room | 20×20 | Vending machine, sofa, Night Pass board, mirror, VIP lounge corner | Swap Shift waiting area; no view of gallery |
| 1 | Portrait Hall | 40×30 | 12 frames, bench, wall clock, velvet rope | Long sight lines |
| 2 | Sculpture Court | 40×30 | 8 pedestals (7 statues, 1 empty), plaques, ropes | Skylight overhead |
| 3 | Natural History | 40×30 | Dinosaur skeleton, 3 fossil cases, bird diorama with moon, butterfly case, globe | Largest exhibit set |
| 4 | Gift Shop corridor | 40×30 | Plush shelf, mug pyramid, postcard rack, till, snow globe, music box, mannequin, EXIT sign | Brightest room |
| 5 | Decision Hall | 30×20 | RED “REPORT” door (✕ icon) and GREEN “ALL CLEAR” door (✓ icon) | Doors labelled with text and shape, not colour alone |
| 6 | Airlock corridor | 40×12 | Reveal screen, CCTV view for late joiners | Gallery resets while everyone is here |
| → | Back to Portrait Hall | — | — | Loop closes |

The whole map fits in about 200×120 studs. Exhibit models use `ModelStreamingMode = Persistent` so every client always has every exhibit loaded.

### Wing roadmap

| Wing | Theme | Unlock | Ships |
| --- | --- | --- | --- |
| 1 Main Gallery | Portraits, sculpture, natural history, gift shop | Free | Launch |
| 2 Space & Science | Planets, rockets, robots, pendulums | Rank 8 or Early Key | Season 2 (about week 6) |
| 3 Ancient Worlds | Temples, urns, mosaics, a sarcophagus | Rank 15 or Early Key | Season 3 |
| 4 Ocean Hall | Aquarium tanks, whale skeleton, ship models | Rank 22 or Early Key | Season 4 |
| Event: Haunted Manor exhibit | Halloween anomaly set | Free during the event | October |
| Event: Winter Lights | Holiday anomaly set | Free during the event | December |

Each wing reuses the same modular kit (walls, arches, floors, cases, pedestals) with new exhibit props, a new accent colour and 30–40 new anomaly rows.

### Wing 1 asset list

| Group | Items | Count |
| --- | --- | --- |
| Modular kit | Wall straight, wall corner, arch, doorway, floor tile, skylight, ceiling, baseboard, column, velvet rope post and rope, bench, sign plate | ≈ 25 pieces |
| Portrait Hall | 12 framed paintings (original low-relief models built from simple shapes, each with alternate parts for anomalies; no image textures; gaunt faces with sunken dark eyes, unsettling but never gory), wall clock | 13 + alternates |
| Sculpture Court | 7 statues and busts (one riggable for pose changes), 8 pedestals, plaques | ≈ 16 |
| Natural History | Dinosaur skeleton (tail and skull separable), 3 fossil cases with 6 fossils, bird diorama, stuffed bird, butterfly case, globe | ≈ 14 |
| Gift Shop | Plush (3 types), mug, postcard rack, till, snow globe, music box, mannequin, shelves, EXIT sign | ≈ 12 |
| Anomaly extras | Rubber duck, traffic cone, footprints decal, crack decal, guard uniform for mannequin | 5 |
| Rooms | Staff Room and Break Room props: lockers, CCTV monitors, sofa, vending machine, mirror, Night Pass board | ≈ 10 |
| Doors | RED and GREEN vote doors with stamp effect, airlock reveal screen frame | 3 |
| Characters | Guard uniform (R15 layered clothing or accessory set) | 1 base + cosmetics |
| Scares | Mannequin Lunge (free default) plus 5 scare skins: Lights-Out Face, Jack-in-the-Box, Screaming Bust, Portrait Pop-Out, Confetti Ghost; BOO! sticker | 7 |

Pipeline: model in Blender, keep each prop under about 2,000 triangles (hero pieces such as the skeleton under 8,000), export FBX, and import through the Studio import flow.

### Audio

Built on Roblox’s Audio API (`AudioPlayer`, `AudioEmitter`, `AudioListener`, `Wire`).

| Sound | Where |
| --- | --- |
| Building hum, distant HVAC, clock ticks | Ambient bed per room |
| Footstep echo on marble and wood | Per floor material |
| Soft chime | Correct call on reveal |
| Record scratch | Group missed an anomaly |
| “Strike” buzzer and boss voice line (“Again?!”) | Wrong call |
| Hourly bell | Each correct loop |
| Sunrise sting | 6 AM win |
| “You’re fired!” jingle | Three strikes |
| Music box, snow globe chime, light buzz | Sound anomalies (captioned) |
| Quiet ambient score | Staff Room, Break Room, results |
| Scare sounds, one per scare skin, volume-capped | Jumpscares (Trap and Scare a Guard) |

Audio must be original, made with tools whose terms allow commercial use, or free Creator Store audio with a confirmed licence.

## UX and UI

The first minute decides ranking: Roblox measures bounce under 60 seconds and at 61–180 seconds. A new player must make a vote within about 75 seconds of spawning, with one card of text at most.

### First-time experience

1. **0–5 s:** spawn in the Staff Room. One card: “Something changed? RED. Nothing changed? GREEN. Six right = sunrise.” Tap anywhere to close; it also closes when the player moves.
2. **5–45 s:** loop 1, the baseline walk. Floor arrows lead the route; a soft voice-free caption says “Remember how it looks.” An arrow leads to the GREEN door.
3. **45–90 s:** loop 2, the rubber duck. A pulsing hint shows how to tag only if the player hasn’t tagged within 15 seconds of entering Portrait Hall. RED door arrow appears after a tag.
4. **Reveal:** “You spotted it! +2”. From loop 3 the arrows and hints disappear.
5. **Joining a group mid-shift:** the same card, then the CCTV wait. Tutorial hints still trigger on the player’s first two loops.

### Screens

| Screen | Contents | Notes |
| --- | --- | --- |
| HUD | Clock (12–6 AM), 3 strike lamps, tags left (2), mode name, shop and logbook buttons | Top centre clock; minimal elsewhere |
| Tag marker | Sticky note on the exhibit in the player’s colour, with their avatar head | Cosmetic tag styles replace the note |
| Vote countdown | Ring timer above the Decision Hall doors after the first vote | 20 s |
| Reveal panel | Before/after snapshot, anomaly name, who tagged it, vote tally, points | 5 s; skippable by nobody |
| Results | Outcome, per-player points and awards, new logbook entries, XP bar, **Play again** (focused), Swap Shift, Invite, one featured offer card | Default focus on Play again |
| Mode vote | Three cards: Night Shift, Swap Shift, Daily Shift | 10 s, majority |
| Curator menu | Exhibit highlight, 6 large transform buttons (+6 with Toolkit), change counter, 40 s timer, Done | Touch-first sizing |
| Break Room CCTV | Timer and “The Curator is working...” with idle animations | No gallery view |
| Daily Shift card | Today’s grid, points, streak, friends’ results | Screenshot-friendly layout |
| Logbook | Grid per wing, silhouettes for missing, milestone rewards |  |
| Shop | Featured row, Weekly Bundle, catalog tabs, Night Pass, Passes, Free stuff (Plus, Rewarded Video) | Try-on preview |
| Night Pass | 50-tier track, free and premium rows, current tier, buy button |  |
| Settings | Scares on/off, captions, colour-blind palette, reduced motion (no camera shake), music and effects volume |  |
| Scare picker | Server player list with who can be scared now, scare credits left, Buy 1 / Buy 5 | Opened only by the player |

### Input

- **Input Action System only.** One `InputContext` for gameplay (Tag, Ping, Emote, Logbook) and one higher-priority context for menus that sinks gameplay keys.
- **Prompts follow `UserInputService.PreferredInput`**, so key and button icons switch when the player swaps device.
- **Touch:** tag by tapping an exhibit, with a hit radius about 1.5x the model’s screen size; buttons at least 44 px; no action needs two thumbs at once.
- **Gamepad:** centre reticle for tagging; full menu navigation with the D-pad.

### Accessibility

- Doors are labelled with text and shape (✕ REPORT, ✓ ALL CLEAR), not colour alone.
- Colour-blind palette for tags and UI.
- Captions for every sound anomaly and voice line.
- Reduced-motion setting disables camera shake and fast zooms on reveals and scares. Turning Scares off replaces every jumpscare with a cartoon BOO! sticker.

## Technical design

The server owns all game state: the shift, anomalies, votes, scores and purchases. Clients only render, animate and send input requests the server validates. Code lives in the Argon/Rojo project; the map and models live in the Studio place.

### Project layout

The existing `default.project.json` maps `src/Shared` to ReplicatedStorage, `src/Server` to ServerScriptService and `src/Client` to StarterPlayer.StarterPlayerScripts. Proposed structure:

| Path | Contents |
| --- | --- |
| `src/Shared/Config.luau` | Tunables with defaults (overridable live through ConfigService) |
| `src/Shared/Net.luau` | Single definition of every RemoteEvent and RemoteFunction |
| `src/Shared/Types.luau` | Shared Luau types (Profile, AnomalyDef, ShiftState) |
| `src/Shared/AnomalyDefs/Wing1.luau` | The 40 launch anomaly rows |
| `src/Shared/Transforms/*.luau` | Rotate, Swap, Scale, Recolour, Hide, FacePlayer, TextureSwap, Extra, Behaviour, Light, Sound |
| `src/Shared/Catalog.luau` | Cosmetics, passes and developer products, with IDs and prices |
| `src/Shared/Seed.luau` | Deterministic random for Daily Shift |
| `src/Server/Main.server.luau` | Boots services in order |
| `src/Server/Services/*.luau` | One ModuleScript per service (table below) |
| `src/Client/Main.client.luau` | Boots controllers |
| `src/Client/Controllers/*.luau` | One ModuleScript per controller (table below) |
| `tests/` | Unit tests for pure modules |

Map, exhibits, rooms, doors and lighting are built in the place (Workspace), with `Exhibit` tags and attributes set as in Anomaly system. The existing `ArgonTest.server.lua` and `Hello.luau` are setup placeholders and can be removed once real code exists.

### Server services

| Service | Responsibility |
| --- | --- |
| MatchController | State machine: Lobby → Shift (Walk → Vote → Reveal) → Results → ModeVote; Swap Shift turn order |
| ShiftDirector | Normal vs anomaly loop, difficulty band, weighted pick, Daily seed |
| AnomalyService | Apply and revert transforms; resets only when the gallery is empty |
| VoteService | Door zones, vote lock, tally, tie-break, 20 s timer, abstains |
| TagService | Validate tag requests (distance, line of sight, limit, rate), broadcast tags |
| CuratorService | Curator timer, eligible targets, change limits, bluff rule |
| ScoreService | Sharp Eye points, XP, Tickets, awards |
| ProfileService | Session-locked DataStore load and save, migrations |
| MonetizationService | Game pass checks, `ProcessReceipt`, Plus status, gifting, Rewarded Video hooks |
| ShopService | Catalog, rotation (daily seed), Ticket purchases, equip |
| NightPassService | Season definition, pass XP, tier claims |
| ProgressService | Turns finished loops and shifts into XP, Tickets, logbook entries, challenges and badges |
| DailyService | Daily attempt state, streaks, friends’ results |
| SocialService wrapper | Invites, party grouping, Bring a Guard badge |
| Telemetry | AnalyticsService funnel, economy and custom events |
| LiveConfig | ConfigService reads with safe defaults |
| ScareService | Scare credits, target limits and cooldowns, Jumpscare Trap triggers, Scares-setting check, credit refunds when a target leaves |

### Client controllers

TutorialController, InputController (InputContexts), TagController, HUDController, RevealController, CuratorController, ResultsController, ShopController, NightPassController, LogbookController, AnomalyFXController (local animation of behaviour, light and sound anomalies), LampController (mood flicker of old wall lamps, never an anomaly), AudioController, ScareController (plays the scare or the BOO sticker, target picker), MenuController (the one window for shop, Night Pass, Daily Shift, logbook, scares and settings), CosmeticsController (door stamps, reveal effects, animated titles), SettingsController.

### Remotes

| Remote | Direction | Payload | Server checks |
| --- | --- | --- | --- |
| `TagRequest` | Client → Server | exhibitId | In Walk phase; within 14 studs; line of sight; under 2 tags; 4 per second max |
| `UntagRequest` | Client → Server | exhibitId | Owns that tag |
| `PingRequest` | Client → Server | position | Near the player; 1 active; rate limit |
| `EmoteRequest` | Client → Server | emoteId | Owned; rate limit |
| `CuratorApply` | Client → Server | transformId, exhibitId(s) | Is Curator; in Curate phase; target eligible; under change limit; Toolkit owned for extra transforms |
| `ModeVote` | Client → Server | modeId | In ModeVote phase |
| `ShopBuyWithTickets` | Client → Server | itemId | Exists; affordable; not owned |
| `Equip` | Client → Server | slot, itemId | Owned |
| `ClaimPassTier` | Client → Server | tier | Claims every unclaimed reward up to that tier; reached; premium owned if premium tier |
| `SetSetting` | Client → Server | name, value | Known setting; right type and range |
| `BuyRequest` | Client → Server | key, targetUserId for gifts | On sale; not owned; receiver is in the server; opens Roblox’s own purchase prompt |
| `DailyBoard`, `Notice` | Server → Client | friends’ scores for today; a short message | — |
| `StateUpdate` | Server → Client | phase, clock, strikes, timer | — |
| `TagsUpdate`, `RevealData`, `ResultsData`, `ProfileUpdate` | Server → Client | snapshots | — |
| `ScareRequest` | Client → Server | targetUserId | Buyer has a credit; target is in the server, is not the buyer, is under 2 paid scares this shift and off cooldown; scare queued for the target’s next Walk phase |
| `ScarePlay` | Server → Client | scareSkinId, exhibitId, fromUserId | — |

Votes are not a remote: the server detects which door zone each character entered.

### Player data

DataStore `PlayerData_v1`, key `player_<UserId>` (UserId keys support Roblox’s automated right-to-be-forgotten handling).

```
{
  schema = 1,
  rank = 1, xp = 0, tickets = 0,
  logbook = { [anomalyId] = firstFoundUnix },
  owned = { [itemId] = true },
  equipped = { uniform, hat, tag, stamp, reveal, title, flashlight, scare, emotes = {} },
  stats = { shifts, wins, perfect, tags, exactTags, loneWolf, curatorFools },
  daily = { startedDay, lastDay, streak, freezeWeek, todayResult },
  weekly = { week, counts = {} },          -- challenges
  milestones = { [milestoneId] = true },   -- each paid once
  pass = { season, premium, xp, claimed = {} },
  starterPackBought = false, starterPackOffered = false,
  pendingGifts = { [productKey] = userId }, ads = { ... },
  receipts = { [purchaseId] = unix },   -- last 100, for idempotency
  scareCredits = 0,
  settings = { scares, captions, colourBlind, reducedMotion, music, sfx },
}
```

- **Session locking** with `UpdateAsync` and a lock timestamp, so two servers never write the same profile.
- **Saves:** every 60 seconds if changed, on leave, and in `BindToClose`.
- **Migrations:** `schema` number with ordered migration functions; never wipe data.
- **Purchases:** `ProcessReceipt` loads the profile, returns `PurchaseGranted` only after the grant is saved, and ignores purchase IDs already in `receipts`. A stray duplicate of something already owned is made good at 1 Ticket per Robux of list price.
- **Friends’ Daily scores:** ordered store `DailyScores_v1`. **Gifts waiting for a player:** `Gifts_v1`. Both use `player_<UserId>` keys.

### Anti-exploit

- Server-authoritative state for everything that scores; all remote input is validated and rate-limited.
- Votes come from server-side zone checks, never from a client message.
- **Known limit:** anomaly changes replicate to clients, so an exploiter could diff the world. Damage is limited because there is no global Daily Shift board (friends only) and no purchasable advantage. The reset touches every exhibit’s properties so a simple “what changed” diff is noisier.
- Server Authority mode is not needed for the MVP (no competitive physics). Re-evaluate if speed exploits become a problem.

### Analytics (AnalyticsService)

- **Onboarding funnel:** spawned, card closed, first vote, first reveal, loop 1 done, first tag, shift ended, play again. Logging a step marks all earlier ones as done, so a tag made before loop 1 ends is logged when it ends.
- **Economy events:** every Ticket source and sink.
- **Custom events:** `anomaly_result` (anomalyId, detected, mode, groupSize), `mode_selected`, `curator_change`, `offer_shown`, `offer_clicked`, scare\_fired.
- Purchases are already tracked by Roblox; don’t double-count them.

### Live config (ConfigService)

`normalLoopChance` (0.35), `voteTimerSeconds` (20), `walkHintDelay` (15), per-anomaly `enabled` and `difficulty` overrides, `featuredRotation`, `rewardedVideoDailyCap` (3). Every key has a safe default in `Config.luau`.

### Performance budgets

- 60 fps on mid-range phones; under about 3,000 parts and about 400,000 triangles in Wing 1.
- Client memory under about 1 GB on mobile.
- At most 6–8 shadow-casting lights visible at once.
- No per-frame server loops beyond the match state machine; client effects in RenderStepped.

### Settings only the developer can change

These need the developer in Studio or Creator Hub, not a script: Workspace `PlayerScriptsUseInputActionSystem` = Enabled; game passes and developer products created in Creator Hub (IDs then go into `Catalog.luau`); private server price; experience subscription; maturity questionnaire; publishing.

## Production plan

Seven milestones take the game from greybox to launch-ready in about 28 working days, with a playtest gate before art and monetization get serious time. Publishing, store products and ads are always the developer’s call.

### Milestones

| Milestone | Days | Build | Gate to continue |
| --- | --- | --- | --- |
| M0 Setup | 1 | Project structure, Net, Config, Types, unit-test harness, place scaffolding (folders, tags) | Argon sync works; tests run |
| M1 Solo greybox | 1–3 | Greybox rooms, door zones, airlock, 12 anomalies, MatchController, ShiftDirector, AnomalyService, solo shift end to end, one-card tutorial | A first-time tester votes within 75 s and finishes a shift |
| M2 Multiplayer core | 4–7 | Tags, pings, emotes, VoteService, reveal, scoring, results, Play again, mid-shift join, Swap Shift with 3 transforms, analytics funnel | Local multi-client test (2–4 players) passes; funnel events fire |
| M3 Validation | 8–12 | Bug fixing; local and private playtests; the developer decides on a playtest release and any ads test | Hypotheses H1–H5 pass, or the design is revised (kill rule below) |
| M4 Content and art | 13–18 | Blender props and modular kit, lighting, audio, all 40 anomalies, 6 Swap Shift transforms, fairness check tool | Every anomaly passes the visibility check; 60 fps on a phone emulator |
| M5 Progression and monetization | 19–24 | Profiles, rank, logbook, Daily Shift, Tickets, shop, passes, products, scares (Scare Kit, Scare a Guard, scare skins), Night Pass Season 1, Plus prompt, Rewarded Video hook, receipts | Purchase flows pass in Studio test mode; receipts are idempotent |
| M6 Polish and launch prep | 25–28 | Mobile UX pass, accessibility settings, thumbnails from real frames, badges, performance pass, launch checklist | Launch checklist complete; developer approves publishing |

**Kill rule (M3):** if after two rounds of changes fewer than 50% of testers finish a first shift, or fewer than 30% press Play again, stop and re-plan before spending time on art.

### Launch scope

Wing 1 (6 areas + Staff Room and Break Room); 40 anomalies; Night Shift, Swap Shift and Daily Shift; tags, pings, 4 emotes; rank 1–30; logbook; Tickets; shop with about 30 items plus 5 scare skins; 6 passes including the Scare Kit; Scare a Guard; Starter Pack; gifting; Shift Rooms; Night Pass Season 1; Plus prompt; 7 badges; settings and accessibility; analytics and live config.

### Deliberately not in the launch

- Hidden-traitor roles or social deduction (needs 6+ players; Murder Mystery 2 owns it).
- Monsters, chase AI, gore or violent jumpscares. Only short, comic scares that players can turn off, to keep the Mild rating.
- Any voice-based mechanic.
- Trading, pets, crates or any paid random item.
- Player-written text or player-shared custom galleries (moderation and Rewarded Video eligibility).
- Global leaderboards (friends only).
- Wings 2–4 and the post-launch modes (scheduled below).
- Night Crew subscription (month 2).

### Live-ops roadmap

| Week after launch | Release |
| --- | --- |
| 1 | Fixes; anomaly retuning from detection data; Shop rotation live |
| 2 | 10 new Wing 1 anomalies; Weekly Bundle |
| 3 | Blackout mode; flashlight cosmetics |
| 4 | Double Trouble mode |
| 6 | Season 2: Wing 2 Space & Science, 35 anomalies, new Night Pass |
| 6 | Speed Shift mode |
| 8 | Night Crew subscription (if eligible) |
| 12 | Season 3: Wing 3 Ancient Worlds |

Ship updates on Fridays so the weekend lift (about 1.2x weekday players on Roblox) lands on new content.

### Approval checkpoints (developer only)

Publishing any version; making the game public; creating or pricing game passes, developer products, private servers or subscriptions; running sponsored ads; filling in the maturity questionnaire; applying for the Kids/Select evaluation; changing Workspace or Avatar settings that scripts can’t set; any purchase.

## Metrics, playtesting and risks

The game succeeds early if new players understand it in the first loop, finish a shift and immediately start another. Each hypothesis below has a target and the funnel event that measures it.

### Test hypotheses

| # | Hypothesis | Target | Measured by |
| --- | --- | --- | --- |
| H1 | New players vote the correct door on the loop-2 tutorial anomaly | ≥75% | Funnel: first reveal, correct flag |
| H2 | First-play bounce under 60 s / at 61–180 s | ≤25% / ≤15% | Creator Dashboard discovery metrics |
| H3 | Median time from spawn to first vote | ≤75 s | Funnel timestamps |
| H4 | Players who start a shift and finish it | ≥60% | Funnel: shift ended |
| H5 | Finishers who start another round within 60 s | ≥50% | Funnel: play again |
| H6 | Lobbies of 2+ that play Swap Shift at least once | ≥40% | `mode_selected` |
| H7 | Round-2 start rate, groups vs solo | Groups ≥20% higher | Funnel split by group size |
| H8 | Average session length | 13–25 min | Creator Dashboard |
| H9 | Day-1 / day-7 retention | ≥12% / ≥2% | Creator Dashboard retention |
| H10 | Day-1 returners who play Daily Shift | ≥50% | DailyService + funnel |
| H11 | Detection rate per anomaly | 25–85% | `anomaly_result` |
| H12 | Payer conversion and ARPPU | At or above Roblox’s similar-game benchmark in the dashboard | Creator Dashboard |

The day-1 and day-7 targets sit above the 2025 GameAnalytics medians (about 8–11% and 1–2%). Other targets are design assumptions. Track ad-acquired and organic players separately; only organic players train Roblox’s recommender.

### Playtest plan

1. **Solo:** one person new to the game, no instructions, 30 minutes.
2. **Pair:** two friends together, 30 minutes.
3. **Group:** four mixed players, at least one on a phone, 30 minutes.

Record four timestamps per tester: first tag, first correct vote, first spoken “wait, what changed?”, and the first time someone asks for Swap Shift again. Ask three exit questions: “What’s the goal?”, “Which change felt unfair?”, “Who would you invite?” Match testers to the launch audience (16+) where possible.

### Risks

| Risk | Likelihood | Impact | Mitigation |
| --- | --- | --- | --- |
| Anomaly genre cools before launch | Medium | High | Launch fast; Swap Shift and Daily Shift give reasons to stay beyond novelty; watch anomaly games’ 7-day averages |
| A studio copies voting plus Curator | High once visible | Medium | Ship content every week; build friend groups and a logbook players don’t want to abandon |
| Anomalies feel unfair or too obscure | Medium | High | Visibility check, minimum-change rules, live detection-rate tuning |
| Voting makes loops feel slow | Medium | Medium | 20 s timer after the first vote; fall back to “any player can call RED” with a team penalty |
| Curators make boring or no changes | Medium | Medium | Minimum one change, scoring that rewards fooling people |
| 16+ launch audience doesn’t like puzzles | Unknown | High | Comedy tone, social reveals, quick sessions; measure in M3 |
| Mobile tagging is fiddly | Medium | High | Enlarged hit radius, test on phone emulators every milestone |
| Revenue below plan | Medium | Medium | Visible cosmetics at reveal moments; Night Pass; tune prices with Managed Pricing; never add pay-to-win |
| World-diff exploits | Low | Low | No global boards, nothing to gain for Robux, noisy reset |
| Name collision with an existing game | Unknown | Low | Search Roblox before publishing; alternatives: Who Moved That?, Night Curator, Odd Exhibit |
| Jumpscares push the rating to Moderate or annoy players | Medium | Medium | Scares at most 1.5 s and comic; at most 2 paid scares per player per shift; Scares setting with BOO! fallback; honest maturity questionnaire |
