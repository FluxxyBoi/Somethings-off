# Roblox competition: anomaly, night-shift, disaster, co-op chaos, dig/fish, grow/steal, comedy/troll, survive-the-night (as of 23 Dec 2026)

**How the data was collected (read this first)**
- Every CCU, visit count, favourite count, created date and last-updated date in the tables below comes from **Roblox's own public web APIs**, captured on **2026-12-23 at about 14:20 UTC** (a Wednesday morning in the US, during the school holidays in many regions).
  - The search endpoint was `https://apis.roblox.com/search-api/omni-search?searchQuery=<term>`. It returns CCU (`playerCount`), up-votes, down-votes, universe ID and root place ID.
  - The details endpoint was `https://games.roblox.com/v1/games?universeIds=<ids>`. It returns visits, favourites, created date and updated date.
  - The game links below are `https://www.roblox.com/games/<rootPlaceId>`.
- **CCU is a single snapshot.** It changes by time of day and day of week, so treat it as an order of magnitude, not an average.
- **"Rating"** is up-votes ÷ (up + down) from the same API. It is the like ratio shown on the Roblox game page.
- **Peak CCU** is not exposed by Roblox's API. Where a peak is given, it comes from the third-party tracker Rotrends, with the URL cited. Rotrends shows peaks without dates.
- **"Updated"** is Roblox's last-publish timestamp. A publish can be a tiny change, so a recent date does not prove meaningful content updates.
- Search results only return about 8–12 games per query. Clone counts below are therefore **lower bounds** taken from search samples, not full censuses.

---

## 0. Cross-cutting: how clones and late entrants perform on Roblox in 2026

### Takeaway
Clone saturation is extreme and follows a power law. In mature templates ("Steal a ___"), the first mover held about 92% of all players across 105 clones. In a *hot, still-forming* template (anomaly in Dec 2026), several new entrants are still reaching thousands to tens of thousands of CCU. Timing and a real twist matter more than the theme.

### Cited Findings
- RoWatcher counted **105 live "Steal a ___" games** with about **110,000 combined CCU**. **Steal a Brainrot held ~92%**. The #2 game had "slightly over 1,000" players, #3 "a few hundred", and #10 "double digits". This was a single snapshot taken on 9 Jun 2026. The article attributes part of the gap to Roblox discovery demoting experiences whose names, thumbnails and place files closely resemble existing ones, and it recommends a new fantasy or real twist over reskins — [RoWatcher](https://rowatcher.com/news/105-games-cloned-steal-a-one-holds-92-of-the-players)
- Roblox clones of Steam indie hits can out-draw the originals (Kotaku, 15 Jul 2026):
  - Meccha Chameleon (Steam) peaked at just over 340k CCU and was at about 100k at the time.
  - Its Roblox clones included "[BACKROOMS] Chameleon!" (~50k CCU) and "Paint or Seek" (~37k). Most other clones sat at 1–2k each.
  - "Clean the Library" (~26k CCU, peak 83,591, 70M visits) out-drew its original, which had about 7k players.
  - Source: [Kotaku](https://kotaku.com/more-people-are-playing-meccha-chameleon-knock-offs-than-the-original-hit-steam-game-as-the-roblox-clone-machine-goes-into-overdrive-2000715371)
- Steal a Brainrot's developers have filed at least four lawsuits against alleged imitators. Grow a Garden's publisher holds the position that copyright doesn't protect "game concepts or genres", only the expression of them — [Bloomberg via The Star, Mar 2026](https://www.thestar.com.my/tech/tech-news/2026/03/25/robloxs-hit-game-steal-a-brainrot-battles-its-many-imitators)
- Roblox 2026 Replay (published 16 Dec 2026):
  - Top 10 by hours: Brookhaven, Steal An Egg, 99 Nights in the Forest, Blox Fruits, Adopt Me!, Steal a Brainrot, MM2, Fish It!, RIVALS, +1 Speed Keyboard Escape.
  - Peak CCU: Steal An Egg 14M+ (19 Sep 2026, about 8 weeks after its 25 Jul launch); Steal a Brainrot 13M+; 99 Nights 7M+; Escape Tsunami for Brainrots 5M+.
  - Source: [Beebom](https://beebom.com/roblox-2026-replay-stats-revealed/)
- Roblox Replay 2026 also reports:
  - "Shawarma" searches rose from about 240k to over 56M.
  - 85% of those searchers played Scary Shawarma Kiosk.
  - "Horror" was the 7th most-searched query, up 24% year on year.
  - Source: [t2online](https://t2online.in/tech/tech-news/roblox-replay-2026-shows-shawarma-searches-top-56-million/2009879); [Alvinology](https://alvinology.com/2026/12/18/roblox-2026-replay-reveals-top-games-viral-searches-and-trends-set-to-shape-2027/) (secondary write-ups of Roblox's Replay)

### Inferences
- A clone of a dominant, mature template (Steal a / Grow a) is close to the worst bet for a solo developer.
- A fresh twist inside a *currently hot* theme (anomaly/horror-job) still has room. However, the theme's window can close within months, as "Steal a" did.
- Roblox discovery reportedly penalises lookalike metadata, so original names and thumbnails matter even inside a trend.

### Gaps
- No systematic D1/D7 retention data for clones vs originals was found. RoWatcher's numbers are one snapshot.
- Roblox's demotion of lookalike content is RoWatcher's interpretation; I did not find official Roblox documentation confirming it.

---

## 1. Anomaly / "spot what changed" loop games (Exit 8 / Observation Duty style)

### Takeaway
This is the hottest niche in this set right now, and no single game dominates it.
- At least 34 anomaly-titled games appeared in search samples, together holding about **123k CCU**.
- Many of the top performers launched between Oct and Dec 2026 (The Last Train 41k, Pump Lot 10k, Find The Anomaly 9k).
- Pure Exit 8 corridor clones are now small (Exit 8! at ~250 CCU).
- The wins come from **anomaly + a job/role fantasy** (kiosk, animal hospital, airport security, train).
- I found **no game built around friends *voting* on whether something changed**. Multiplayer exists, but mostly as shared co-op watching.

### Closest competitors (snapshot 2026-12-23 ~14:20 UTC, Roblox API)
| Game | CCU | Visits | Favs | Rating | Created | Updated |
|---|---|---|---|---|---|---|
| [[👽] The Last Train [Anomaly]](https://www.roblox.com/games/135410206508285) | 41,393 | 14.7M | 335k | 76% | 2026-11-23 | 2026-12-23 |
| [[🎄] Animal Hospital (Anomaly) 🧪](https://www.roblox.com/games/78515283254292) | 20,474 | 2.60B | 3.36M | 93% | 2026-05-10 | 2026-12-22 |
| [Pump Lot Anomaly](https://www.roblox.com/games/70980777393906) | 10,091 | 6.4M | 14.6k | 96% | 2026-10-20 | 2026-12-23 |
| [Scary Shawarma Kiosk: the ANOMALY](https://www.roblox.com/games/137826330724902) | 9,321 | 1.36B | 1.95M | 90% | 2025-08-25 | 2026-12-17 |
| [[❄️] Find The Anomaly](https://www.roblox.com/games/104950695908342) | 9,310 | 67.6M | 1.77M | 89% | 2026-11-01 | 2026-12-20 |
| [Anomalies During The Test](https://www.roblox.com/games/79598072574330) | 4,395 | 0.84M | 3.9k | 66% | 2026-10-12 | 2026-12-22 |
| [Anomaly Airlines ✈️](https://www.roblox.com/games/89331312018785) | 2,961 | 6.7M | 74.7k | 96% | 2026-12-03 | 2026-12-23 |
| [[NIGHT 3] Home Alone: Anomalies](https://www.roblox.com/games/87468080405188) | 1,442 | 254.6M | 676k | 95% | 2026-05-04 | 2026-12-22 |
| [[🎄] Airport Security (Anomaly)](https://www.roblox.com/games/108334808788078) (description/search surfaced it as multiplayer) | 1,054 | 14.3M | 179k | 93% | 2026-09-30 | 2026-12-22 |
| [The Exit 8!](https://www.roblox.com/games/16894230496) (classic corridor clone) | ~255 | 168.1M | 655k | 77% | 2024-03-27 | 2025-01-19 |
| [CORRIDOR](https://www.roblox.com/games/16825633506) | ~225 | 49.4M | 463k | 90% | 2024-03-22 | 2026-12-01 |
| [The Exit 8 for Roblox](https://www.roblox.com/games/125217949484410) | ~42 | 11.5M | 26k | 80% | 2025-08-20 | 2026-12-14 |
| [Observation Duty [5 PLAYERS SUPPORT]](https://www.roblox.com/games/7316593979) | 5 | 5.4M | 68.5k | 81% | 2021-08-24 | 2026-01-11 |
| [[❄️Winter] Anomaly Detected](https://www.roblox.com/games/126096010539917) | ~405 | 12.6M | 231k | 88% | 2026-06-25 | 2026-12-17 |

### Cited Findings
- **The Last Train [Anomaly]** (creator TRAINWRECK COWBOYS) is the clearest current example of a fast-rising anomaly game. Rotrends shows:
  - Release 23 Nov 2026, peak CCU 42.3k.
  - 7-day average CCU about 17,984, up 1,770%.
  - Average session 14.0 min; rating 76%.
  - Source: [Rotrends](https://rotrends.com/game/10778675848)
- **Find The Anomaly** (creator Rick X Coda) is the opposite case, a quick fade after launch. Rotrends shows:
  - Release 1 Nov 2026, peak 31.5k, current about 9.3k.
  - 7-day average CCU down 34.2%; average session 8.2 min.
  - Source: [Rotrends](https://rotrends.com/game/10774254581)
- **Scary Shawarma Kiosk** has kept a large audience for over a year. Rotrends shows:
  - Peak CCU 192k (undated); 7-day average about 7,065.
  - Average session 10.6 min.
  - Favourites per 1,000 visits down 40.7% (7-day).
  - Source: [Rotrends](https://rotrends.com/game/8539298853)
  - Separately, one outlet found that more than 20 of the first 40 search results for its name were food-stall horror imitators, e.g. "Shawarma Truck: ANOMALIES" — [search summary of talkesport/t2online coverage](https://www.talkesport.com/news/gaming/roblox/roblox-wrapped-2026-shawarma/)
- In my search sample, low-quality late imitators are near zero:
  - Find The Supermarket Anomaly: 3 CCU (created 2026-12-02).
  - Shave The Anomaly!: 5 CCU.
  - Spot the Anomaly: 0 CCU.
  - Scary Dondurma Kiosk: 1 CCU, despite 1.58M favourites. It peaked and died within the year (created 2026-01-04).
  - Source: Roblox API snapshot, e.g. [Scary Dondurma Kiosk](https://www.roblox.com/games/123561720575575)
- **Exit 8 got an official Roblox version** tied to the film. It launched shortly before the film's 10 Apr 2026 theatrical debut. The article doesn't name the Roblox game or mention multiplayer — [Outlook Respawn](https://respawn.outlookindia.com/gaming/gaming-news/exit-8-expands-to-roblox-ahead-of-theatrical-debut)
  - I could not confirm which Roblox listing is the official one. Neither "The Exit 8!" (created 2024) nor "The Exit 8 for Roblox" (created Aug 2025) clearly matches, and both are small today.
- Many Roblox anomaly listings openly cite Exit 8, Observation Duty, Project 13 and Stairway 7 as inspiration. The core rule (go back if you see an anomaly, otherwise continue; missing one resets you) is shared across them — [search summary of listings + Sportskeeda guide](https://sportskeeda.com/roblox-news/how-play-roblox-the-exit-8)
- **Spot-the-difference** is a separate but related casual niche. It is moderate in size, with low ratings on the newest entries:
  - [Spot and Mark!](https://www.roblox.com/games/114122724051462): 5,131 CCU, 93.4M visits, 93%, created 2026-07-18.
  - [Find or Die!](https://www.roblox.com/games/73760625480506): 1,523 CCU, 96%.
  - [2 Player Spot The Differences](https://www.roblox.com/games/81834887643726): 56 CCU, 73%.
  - Several Nov–Dec 2026 spot-the-difference entries rate only 41–47%.
  - Source: Roblox API snapshot

### Inferences
- Demand is clearly present and rising.
  - Anomaly games occupy several of the top new-launch slots in Nov–Dec 2026.
  - "Horror" searches are up 24%, and "shawarma" became a top search.
- **No dominant incumbent** exists. The largest is about 41k CCU and only a month old, versus 100k–800k for the leaders of mature genres.
- **The niche is also very fast-churning.** Find The Anomaly lost a third of its weekly average within weeks, and Dondurma Kiosk died.
- **The gap a newcomer could fill:** a *social* anomaly game where the group must agree, vote, or one player secretly *places* anomalies (an Among Us/Spyfall-style twist). Nothing in the samples does this explicitly. Most "multiplayer" anomaly games are just co-op spectating of a single-player loop.
- **Risk:** a Roblox studio can copy any twist within weeks (see the Kotaku evidence above).
- **Solo-dev difficulty: low–medium.**
  - A loop corridor plus anomaly toggles is technically simple.
  - The real cost is **content**: dozens of hand-authored anomalies.
  - Anomaly quality (subtle but fair) determines retention.
  - A multiplayer vote layer adds UI, server state and edge cases (AFK, leavers), but these are standard Roblox systems.

### Gaps
- Peak dates and retention (D1/D7) for most anomaly games are unavailable. Rotrends shows peaks without dates.
- I could not find Reddit or DevForum threads with specific player complaints about anomaly games. Search returned nothing usable, so complaints like "too short" or "anomalies too obvious" are **not verified**.
- I could not confirm whether any existing game uses a friends-vote mechanic. The search samples suggest none, but the search API returns only about 10 games per query.

---

## 2. Night-shift / job simulation with something wrong (incl. gas station / convenience store)

### Takeaway
This is the most crowded part of the horror boom. It merges heavily with niche 1: the biggest "night shift" games are anomaly-job games (Shawarma Kiosk, Animal Hospital, Pump Lot).
- Pure night-shift horror titles from 2023–25 have mostly faded to the hundreds of CCU.
- Gas-station sims are a dead legacy genre unless combined with anomaly. "Pump Lot Anomaly", at 10k, is the exception.
- New job settings (911 operator, Mall Cop, Korean apartment guard) still launch to 2k–7k CCU.

### Closest competitors (snapshot 2026-12-23 ~14:20 UTC, Roblox API)
| Game | CCU | Visits | Favs | Rating | Created | Updated |
|---|---|---|---|---|---|---|
| [Scary Shawarma Kiosk: the ANOMALY](https://www.roblox.com/games/137826330724902) | 9,321 | 1.36B | 1.95M | 90% | 2025-08-25 | 2026-12-17 |
| [Pump Lot Anomaly](https://www.roblox.com/games/70980777393906) | 10,091 | 6.4M | 14.6k | 96% | 2026-10-20 | 2026-12-23 |
| [Mall Cop Sim](https://www.roblox.com/games/125208899573310) | 6,759 | 1.56M | 78.7k | 83% | 2026-12-03 | 2026-12-23 |
| [Survive Overnight in a Mega Store](https://www.roblox.com/games/127380660530951) | ~5,000 | 692.9M | 1.17M | 95% | 2025-01-09 | 2026-12-18 |
| [911 operator simulator](https://www.roblox.com/games/115015965869678) | 2,948 | 10.6M | 100k | 93% | 2026-11-05 | 2026-12-23 |
| [[🎄Update] Korean Apartment Night Guard](https://www.roblox.com/games/77963428918263) | 1,946 | 2.3M | 28k | 86% | 2026-11-04 | 2026-12-23 |
| [The Morgue Shift](https://www.roblox.com/games/122093998639862) | 1,329 | 194.7M | 565k | 71% | 2026-02-25 | 2026-12-22 |
| [Scary Grocery: The Night Shift](https://www.roblox.com/games/96153864779911) | 1,080 | 110.7M | 315k | 88% | 2025-11-22 | 2026-12-10 |
| [[🎙️] Closing Shift](https://www.roblox.com/games/118297934142609) | 782 | 20.9M | 342k | 88% | 2026-09-21 | 2026-12-23 |
| [Night Shift at Paulie's](https://www.roblox.com/games/82075856475941) | 460 | 136.1M | 431k | 90% | 2025-09-20 | 2026-12-19 |
| [Zach's Service Station [1.5]](https://www.roblox.com/games/9359839118) (gas station sim) | 459 | 195.9M | 739k | 92% | 2022-04-13 | 2026-12-23 |
| [Gas Station [ANOMALY] ⛽](https://www.roblox.com/games/107891748573281) | 653 | 4.65M | 43.7k | 84% | 2026-10-25 | 2026-12-20 |
| [[P2] The Night Shift Experience](https://www.roblox.com/games/12877981041) | 62 | 145.0M | 433k | 90% | 2023-03-24 | 2025-12-31 |

### Cited Findings
- Story-horror "Fears to Fathom"-style episodic games are large *right now* but are a different format (narrative chapters):
  - [Horror Stories [The Hob]](https://www.roblox.com/games/122110802796804): ~62k CCU, 130M visits, 7.0M favourites, 97%, created 2026-11-06.
  - [(CHP 3) he ate them.](https://www.roblox.com/games/127877871885165): 13.8k CCU, 97%.
  - [GOOF [HORROR]](https://www.roblox.com/games/115294138309655): 31.5k CCU, created 2026-11-28.
  - The actual "Fears to Fathom: Home Alone" fan game has 4 CCU.
  - Source: Roblox API snapshot
- Older food-stall horror games have mostly decayed:
  - Midnight Kiosk: 0 CCU despite 578k favourites.
  - Hot Dog Cart: 7 CCU.
  - Scary Ice Cream Truck: 36.
  - Late Night Ramen: 439.
  - Source: Roblox API snapshot, e.g. [Midnight Kiosk](https://www.roblox.com/games/136176114081275)
- Classic gas-station simulators are legacy:
  - 🔥🚘Gas Station Simulator: 4 CCU, 68.7M visits, last updated 2023-09-19.
  - Gas Station Tycoon: 81 CCU.
  - New "Own a Gas Station" (created 2026-12-15): 390 CCU.
  - Source: [Roblox API snapshot](https://www.roblox.com/games/2473334918)
- Horror is the 7th most-searched query on Roblox in 2026, up 24% year on year — [t2online on Roblox Replay](https://t2online.in/tech/tech-news/roblox-replay-2026-shows-shawarma-searches-top-56-million/2009879)

### Inferences
- Setting novelty still sells: an emergency dispatcher, mall cop or apartment guard can launch to thousands of CCU.
- But the "job + something wrong" template is now the dominant clone pattern of late 2026, and most stall-horror clones from 2025 are already dead.
- A newcomer needs either:
  - an unusual setting with built-in comedic or meme potential (as shawarma proved), or
  - a social mechanic: co-workers who might be the anomaly, or a shared shift with split roles.
- **Solo-dev difficulty: low–medium.** A small interior map, NPC customers with variant states, and one interaction loop. NPC animation and scare timing are the main craft costs.

### Gaps
- No player-complaint data was found specifically for night-shift games.
- I didn't verify whether Pump Lot Anomaly's 10k CCU (with only 14.6k favourites) is organic or ad-driven. A low favourite-to-CCU ratio may indicate a sponsored or ad surge, but that is unverified.

---

## 3. Natural-disaster / escalating-hazard survival rounds

### Takeaway
This niche is dominated by a 2008 legacy title, **Natural Disaster Survival** (~10.9k CCU, 4.6B visits, 91%). There is also a big "floor is lava"/tsunami cluster that has been absorbed into brainrot/lucky-block reward loops (Escape Tsunami for Brainrots peaked at 5M+).
- Straight disaster-round clones mostly sit at 30–1,500 CCU.
- New *twists* did better: "Flood a House" at 10.7k CCU (created Nov 2026), "Survive Your Ideas" at 6.2k, and "What If Disasters" at 1.5k.

### Closest competitors (snapshot 2026-12-23 ~14:20 UTC, Roblox API)
| Game | CCU | Visits | Favs | Rating | Created | Updated |
|---|---|---|---|---|---|---|
| [Natural Disaster Survival](https://www.roblox.com/games/189707) | 10,916 | 4.60B | 12.0M | 91% | 2008-03-28 | 2026-11-24 |
| [[🎄] Flood a House](https://www.roblox.com/games/137903283126131) | 10,665 | 38.6M | 748k | 96% | 2026-11-06 | 2026-12-19 |
| [🎄 Survive Your Ideas](https://www.roblox.com/games/77900175935766) | 6,222 | 237.9M | 343k | 88% | 2026-10-06 | 2026-12-21 |
| [The Floor Is LAVA!🔥](https://www.roblox.com/games/815405518) | 5,493 | 3.24B | 5.45M | 77% | 2017-05-15 | 2026-12-23 |
| [[🌊] Escape Tsunami For Brainrots!](https://www.roblox.com/games/131623223084840) | 4,325 | 5.77B | 2.09M | 83% | 2025-12-15 | 2026-12-21 |
| [The Ground is LAVA 🔥](https://www.roblox.com/games/16446142514) | 3,576 | 171.7M | 19.2M | 83% | 2024-02-20 | 2026-11-25 |
| [Lava Rising Tower](https://www.roblox.com/games/116466173719997) | 1,605 | 13.5M | 19.7k | 62% | 2026-10-05 | 2026-12-23 |
| [[❄️] What If Disasters](https://www.roblox.com/games/109440485612336) | 1,486 | 30.5M | 159k | 91% | 2026-10-05 | 2026-12-17 |
| [[❄️EVENT!] Disaster Island Survival](https://www.roblox.com/games/14833592591) | 1,015 | 162.6M | 7.89M | 92% | 2023-09-20 | 2026-12-20 |
| [Survive the TSUNAMI 🌊](https://www.roblox.com/games/119550312788661) | 717 | 16.5M | 1.83M | 92% | 2026-07-22 | 2026-08-14 |
| [FD6 Skyview Natural Disaster Tower](https://www.roblox.com/games/78745457755718) | 539 | 33.2M | 46.7k | 70% | 2025-06-12 | 2026-12-18 |
| [🎄Realistic Disaster Survival](https://www.roblox.com/games/105469825924038) | 310 | 7.75M | 171k | 86% | 2026-07-03 | 2026-12-22 |
| [Be a Natural Disaster](https://www.roblox.com/games/140538924317051) | ~325 | 3.9M | 9.5k | 66% | 2026-09-26 | 2026-12-23 |

### Cited Findings
- NDS on Rotrends: peak CCU 98.7k (undated); 7-day average about 9,611, up 10.2%; average session 8.9 min — [Rotrends](https://rotrends.com/game/65241)
- Escape Tsunami for Brainrots reached a **5M+ peak CCU** in 2026 (Roblox Replay) — [Beebom](https://beebom.com/roblox-2026-replay-stats-revealed/)
  - The same template spawned "Escape Waves For Lucky Blocks" (7.7k CCU, 466M visits) and "Survive LAVA for Brainrots!" (1.4k CCU, 760M visits) — [Roblox API snapshot](https://www.roblox.com/games/119579217517090)
- Several older disaster/flood titles have very large lifetime visits but tiny CCU now:
  - Survive The Disasters!: 8 CCU, 225M visits.
  - Flood Escape: Classic: 42 CCU, 584M visits.
  - Tsunami Disaster Survival: 17 CCU, 330M visits.
  - Source: [Roblox API snapshot](https://www.roblox.com/games/18540115)
- Tornado/weather niche games are all small:
  - TwisterX: 633 CCU.
  - Tornado Alley Ultimate: 67.
  - Tornado Survival 2: 41.
  - Survive A Hurricane (created 2026-11-24): 176.
  - Source: [Roblox API snapshot](https://www.roblox.com/games/137775739066479)

### Inferences
- The classic "random disaster each round" format is owned by NDS and not growing fast. A straight competitor would fight 18 years of favourites.
- Growth has come from two directions:
  - **Disaster + reward-collection** (tsunami/brainrots). This is saturated and brainrot-dependent.
  - **Inverted or player-driven framing**: Flood a House (you cause it), Survive Your Ideas (player-authored hazards), What If Disasters.
- **Gap:** player-authored or player-voted hazards. The "Survive Your Ideas" style looks like the most promising direction; social chaos (one player is the disaster) is another.
  - "Be a Natural Disaster" tried the role-swap and sits at ~325 CCU with a 66% rating, so execution matters.
- **Solo-dev difficulty: medium.** Round systems are easy. Physics destruction, water/lava volumes and mobile performance are the hard parts.

### Gaps
- No complaint data was gathered for NDS (e.g. staleness, map repetition).
- Peak dates for Flood a House and What If Disasters weren't fetched.

---

## 4. Co-op cooking / restaurant chaos (Overcooked-like) and other co-op job chaos

### Takeaway
The Overcooked-like co-op niche on Roblox is **small and under-served but well-rated**.
- The purest example, **Cooking Chaos** (Hot Wok Studios), has a 98% rating but only ~250 CCU (peak 2.1k).
- **Diner Chaos** (Sep 2026) is at ~1k CCU.
- Big CCU in "cooking" belongs to casual/idle formats instead: Build a Bakery 50.6k, Mukbang Game 24k, Restaurant Tycoon 2 at 2k.
- Moving/cleaning co-op exists but is small, except the "Clean the X" boom, which is single-player-ish and satisfying rather than chaotic.

### Closest competitors (snapshot 2026-12-23 ~14:20 UTC, Roblox API)
| Game | CCU | Visits | Favs | Rating | Created | Updated |
|---|---|---|---|---|---|---|
| [[⛄ XMAS] Cooking Chaos](https://www.roblox.com/games/115585193927985) | 249 | 26.1M | 196k | 98% | 2025-07-06 | 2026-12-22 |
| [[🎄] Diner Chaos 🍔](https://www.roblox.com/games/73993068533278) | 966 | 8.0M | 48k | 93% | 2026-09-24 | 2026-12-22 |
| [[🎄UPD] Generic Cooking Game [BETA]](https://www.roblox.com/games/13118814103) | 2,009 | 200.8M | 1.12M | 92% | 2023-04-13 | 2026-12-20 |
| [CRAZY CHEFS! 👨‍🍳](https://www.roblox.com/games/18102078939) | 972 | 316.4M | 224k | 67% | 2024-06-18 | 2026-12-22 |
| [[❄️] Restaurant Together](https://www.roblox.com/games/128007320294623) | 241 | 6.0M | 63k | 85% | 2026-06-08 | 2026-12-10 |
| [Cook Burgers](https://www.roblox.com/games/2971329387) | 608 | 667.7M | 1.73M | 82% | 2019-03-17 | 2026-12-15 |
| [2 Player Fast Food Tycoon](https://www.roblox.com/games/118022306740532) | 171 | 37.3M | 122k | 99% | 2025-06-20 | 2026-09-26 |
| [Build a Bakery 🥐](https://www.roblox.com/games/113450637321433) (not chaos co-op; casual build) | 50,580 | 56.8M | 1.85M | 98% | 2025-12-30 | 2026-12-22 |
| [[1-4 Players] Clear The House 📦 [CHAOS MODE]](https://www.roblox.com/games/92796422438315) | 1,354 | 6.4M | 22k | 76% | 2026-10-28 | 2026-12-12 |
| [📦 Moving Out!](https://www.roblox.com/games/79948106719663) | 36 | 6.3M | 30k | 85% | 2026-07-10 | 2026-12-17 |
| [Clean a Pool!💦](https://www.roblox.com/games/105806886567421) (cleaning, not chaos) | 27,079 | 42.3M | 1.15M | 85% | 2026-11-03 | 2026-12-22 |
| [Clean The Ballpit!](https://www.roblox.com/games/126221718321318) | 14,042 | 69.4M | 858k | 92% | 2026-10-31 | 2026-12-19 |

### Cited Findings
- Cooking Chaos on Rotrends: peak CCU 2.1k; average session 10.0 min; rating 98.4%; 7-day average CCU about 160 (-1.6%) — [Rotrends](https://rotrends.com/game/8086280655)
- "Clean the Library" (Roblox) hit an 83,591 peak, and copies set in supermarkets, toy stores, museums and bakeries followed — [Kotaku](https://kotaku.com/more-people-are-playing-meccha-chameleon-knock-offs-than-the-original-hit-steam-game-as-the-roblox-clone-machine-goes-into-overdrive-2000715371)
  - The Dec 2026 snapshot shows the cleaning trend still alive: Clean a Pool 27k, Clean The Ballpit 14k, PowerWash Everything 3.4k (created 2026-11-25), Clean the Graveyard 2k — Roblox API snapshot
- Plumbing/trade sims are tiny:
  - Plumbing Empire: 0 CCU, 37%.
  - Electrician Simulator: 54.
  - Drain Simulator: 20, 53%.
  - Source: [Roblox API snapshot](https://www.roblox.com/games/71933140945968)

### Inferences
- Co-op chaos rates very highly but has not broken out on Roblox. Likely reasons:
  - It needs coordinated groups.
  - It is hard on mobile/touch controls.
  - Its time-pressure frustration doesn't suit the young Roblox audience as well as idle or satisfying formats do.
- The **gap** is real: no Overcooked-scale hit exists on Roblox. But the evidence suggests a *ceiling*, not just an opening (the best pure example peaks at 2.1k).
- Hybrid "satisfying + chaos" formats (Clear The House [CHAOS MODE], 1.35k) may be the more reachable middle.
- **Solo-dev difficulty: medium–high.**
  - Item carry/handoff physics, station state machines and recipe queues are doable.
  - Making them feel good with network latency on mobile is the hard part.
  - Many levels are needed for replay.

### Gaps
- No player complaint data was found for Roblox cooking-chaos games.
- I could not verify why Cooking Chaos (98%) has low reach: algorithm, mobile UX or session design.

---

## 5. Dig / mine-down and fishing / collect progression games

### Takeaway
**Heavily saturated at the top; avoid for a solo first project.**
- Fishing has two giants: Fisch at ~195k CCU and Fish It! at ~90k (top 10 by hours in 2026).
- The Forge (~18k) leads craft/mine.
- Fishing variants still launch to 2k–13k (Fish for Secret Animals 13.2k, Fish Evolve 9.5k, Fishing Universe 4.1k, all created Nov 2026). Those are likely studio projects with ad spend (unverified).
- Dig games are fragmented: Dig to Escape at 6.8k; most others are in the hundreds.

### Closest competitors (snapshot 2026-12-23 ~14:20 UTC, Roblox API)
| Game | CCU | Visits | Favs | Rating | Created | Updated |
|---|---|---|---|---|---|---|
| [Fisch🎄❄️[NORTHERN]](https://www.roblox.com/games/16732694052) | 195,359 | 5.35B | 3.84M | 91% | 2024-03-13 | 2026-12-22 |
| [[🍬UPD] Fish It! 🐟](https://www.roblox.com/games/121864768012064) | 89,973 | 4.88B | 1.31M | 83% | 2024-10-21 | 2026-12-23 |
| [The Forge [🎄]](https://www.roblox.com/games/76558904092080) | 18,447 | 1.08B | 1.11M | 94% | 2025-05-10 | 2026-12-19 |
| [[UPD] Fish for Secret Animals!](https://www.roblox.com/games/107192230357786) | 13,205 | 44.4M | 71k | 91% | 2026-11-02 | 2026-12-21 |
| [[🎄] Fish Evolve](https://www.roblox.com/games/139928235401175) | 9,541 | 7.4M | 125k | 82% | 2026-11-09 | 2026-12-23 |
| [⛏️Dig to Escape](https://www.roblox.com/games/92122513197996) | 6,834 | 640.3M | 685k | 98% | 2025-11-10 | 2026-12-20 |
| [Fishing Universe 🎣](https://www.roblox.com/games/104499608142331) | 4,088 | 6.0M | 24k | 96% | 2026-11-19 | 2026-12-19 |
| [[🎄EVENT] Prospecting! 💎](https://www.roblox.com/games/129827112113663) | 2,282 | 280.1M | 505k | 96% | 2025-05-02 | 2026-12-15 |
| [[XMAS🎅] GO FISHING 🐟](https://www.roblox.com/games/116605585218149) | 1,404 | 252.2M | 197k | 93% | 2024-11-06 | 2026-12-21 |
| [DigCrew-UNDERGROUND](https://www.roblox.com/games/121026651633542) | 740 | 6.5M | 156k | 86% | 2026-10-11 | 2026-12-23 |
| [Dig it!](https://www.roblox.com/games/76455837887178) | 14 | 73.7M | 922k | 97% | 2024-10-22 | 2026-12-22 |
| [⛏️ Dig to Earth's CORE!](https://www.roblox.com/games/81440632616906) | 134 | 345.8M | 2.57M | 96% | 2025-03-31 | 2026-12-20 |
| [[🎃] Mining Simulator](https://www.roblox.com/games/1417427737) | 73 | 833.6M | 4.32M | 93% | 2018-02-10 | 2026-11-21 |

### Cited Findings
- Fish It! was #8 by hours played and had a peak of 1M+ CCU in Roblox's 2026 Replay — [Beebom](https://beebom.com/roblox-2026-replay-stats-revealed/)
- Former dig/mine hits decay hard:
  - Dig it!: 922k favourites, 14 CCU.
  - Dig to Earth's CORE: 2.57M favourites, 134 CCU.
  - Mining Simulator: 833M visits, 73 CCU.
  - Source: Roblox API snapshot

### Inferences
- These are content- and economy-heavy grinders. Incumbents ship weekly updates with large teams.
- A solo developer can't compete on content volume. The niches only pay off with heavy live-ops and possibly ad spend.
- Late dig clones collapse to double or triple digits.
- **Solo-dev difficulty:**
  - Core systems are easy: a fishing minigame, a dig grid, a sell loop.
  - Competitive *content and economy depth* is very hard.

### Gaps
- I couldn't identify the specific 2025 hit titled "DIG". The search returned "DIG 🧡" (9 CCU, 56.5M visits), which may or may not be it.
- Fisch's and Fish It's peak CCUs weren't fetched.

---

## 6. Grow / steal / brainrot collection games

### Takeaway
**The most saturated category on Roblox; a late clone is close to a guaranteed fail.**
- Leaders:
  - Steal An Egg: ~787k CCU, 13.8B visits, launched 25 Jul 2026, 14M+ peak.
  - Steal a Brainrot: ~111k CCU now, 75B visits, 13M+ peak in 2026.
  - Grow a Garden: ~56k CCU, 36B visits.
- In a census of 105 "Steal a" clones, #2 had about 1k CCU.
- A few twists still break through, e.g. Grow A Concert (14.6k, created 7 Dec 2026). The template is still evolving.

### Closest competitors (snapshot 2026-12-23 ~14:20 UTC, Roblox API)
| Game | CCU | Visits | Favs | Rating | Created | Updated |
|---|---|---|---|---|---|---|
| [Steal An Egg](https://www.roblox.com/games/107778070777162) | 787,586 | 13.77B | 11.3M | 91% | 2026-07-25 | 2026-12-22 |
| [Steal a Brainrot](https://www.roblox.com/games/109983668079237) | 110,781 | 74.95B | 30.0M | 85% | 2025-05-16 | 2026-12-23 |
| [[🎄] Grow a Garden 🌶️](https://www.roblox.com/games/126884695634066) | 55,861 | 36.08B | 11.5M | 90% | 2025-03-25 | 2026-12-21 |
| [Grow A Concert](https://www.roblox.com/games/88980472967773) | 14,601 | 3.8M | 243k | 88% | 2026-12-07 | 2026-12-23 |
| [Escape Waves For Lucky Blocks](https://www.roblox.com/games/119579217517090) | 7,739 | 466M | 15.6M | 74% | 2026-01-06 | 2026-12-23 |
| [Brainrot Evolution](https://www.roblox.com/games/111989938562194) | 3,797 | 1.90B | 2.49M | 97% | 2025-03-05 | 2026-12-23 |
| [Steal A Lucky Block!](https://www.roblox.com/games/88713109088064) | 3,807 | 6.8M | 12.7k | 94% | 2026-01-27 | 2026-12-23 |
| [[🎄]Steal A Dumpling](https://www.roblox.com/games/106848769832476) | 3,087 | 22.6M | 35.7k | 97% | 2026-10-10 | 2026-12-22 |
| [[🎅] Plants & Brainrots 🌻](https://www.roblox.com/games/127742093697776) | 2,904 | 4.74B | 2.02M | 95% | 2025-08-01 | 2026-12-22 |
| [Steal The Brainrot Base🧠](https://www.roblox.com/games/103050497819513) | 2,549 | 139.3M | 7.16M | 86% | 2026-02-19 | 2026-12-12 |
| [Italian Brainrot Thieves 🧠](https://www.roblox.com/games/98789889906928) | 468 | 147.6M | 9.23M | 81% | 2025-06-03 | 2025-10-26 |
| [Grow Plants 🌻](https://www.roblox.com/games/99864067603811) | 457 | 44.8M | 40k | 91% | 2025-05-03 | 2026-12-15 |
| [Grow A Forest 🌲](https://www.roblox.com/games/98842088254794) | 38 | 28.4M | 997k | 97% | 2025-04-17 | 2026-12-13 |
| [Grow A Candy Garden 🍭](https://www.roblox.com/games/101302080977584) | 29 | 28.0M | 76k | 98% | 2025-04-11 | 2026-12-15 |

### Cited Findings
- About 92% of "Steal a" CCU went to Steal a Brainrot, out of 105 clones, on 9 Jun 2026 — [RoWatcher](https://rowatcher.com/news/105-games-cloned-steal-a-one-holds-92-of-the-players)
  - That was before Steal An Egg launched (25 Jul 2026). Steal An Egg is now about 7× Steal a Brainrot's CCU in my snapshot, which shows a *differentiated* late entrant can still topple a leader.
- Steal An Egg peaked at 14M+ CCU on 19 Sep 2026, and Steal a Brainrot at 13M+ — [Beebom (Roblox Replay 2026)](https://beebom.com/roblox-2026-replay-stats-revealed/)
- Historical peaks (2025): Grow a Garden about 22M, Steal a Brainrot about 25.8M per one source — [PocketGamer.biz](https://www.pocketgamer.biz/robloxs-peak-concurrent-user-count-hits-record-474m-as-steal-a-brainrot-and-grow-a-garden-compete); [HostingAdvice](https://www.hostingadvice.com/studies/roblox-statistics/)
  - These peak figures conflict between sources and are approximate.
- Early Grow-a clones are dead despite huge favourite counts: Grow A Forest (997k favourites, 38 CCU) and Grow A Candy Garden (29 CCU) — Roblox API snapshot
- "Plants & Brainrots" (created 2025-08-01, 4.74B visits) is **likely** the renamed "Plants vs Brainrots", but this is **unverified**.

### Inferences
- For a solo developer this niche is effectively closed:
  - Leaders run large live-ops teams and a lawsuit-backed IP posture.
  - The only breakouts are well-funded twists from established groups.
- **Solo-dev difficulty:** low technically (plots, timers, a stealing system). The *competitive* difficulty is extreme.

### Gaps
- No revenue data was verified.
- Steal An Egg's developer and team size were not researched.

---

## 7. Comedy / troll-friendly games (rage obbies, difficulty charts, ragdoll/physics, push-friends, slap/fling)

### Takeaway
**Ragdoll physics is the breakout comedy format of Q4 2026.**
- Hyper Realistic Ragdoll: ~117k CCU, created 29 Oct 2026.
- Ragdoll Soccer: 47k. Ragdoll Prison: 44k, created 2 Dec 2026.
- Fling Things and People is still at 52k despite no update since Oct 2025.
- Slap Battles (7.9k) is mature.
- Difficulty-chart and troll obbies are a crowded long tail (hundreds to low thousands) with many sub-60% ratings.
- 2-player "carry/push your friend" obbies are a steady niche (2k–4k each).

### Closest competitors (snapshot 2026-12-23 ~14:20 UTC, Roblox API)
| Game | CCU | Visits | Favs | Rating | Created | Updated |
|---|---|---|---|---|---|---|
| [Hyper Realistic Ragdoll](https://www.roblox.com/games/101277003916102) | 117,089 | 288.7M | 704k | 92% | 2026-10-29 | 2026-12-22 |
| [Fling Things and People](https://www.roblox.com/games/6961824067) | 52,417 | 3.88B | 2.73M | 81% | 2021-06-16 | 2025-10-29 |
| [[❄️] Ragdoll Soccer](https://www.roblox.com/games/106931373443671) | 47,484 | 232.0M | 197k | 79% | 2026-10-13 | 2026-12-23 |
| [Ragdoll Prison (MULTIPLAYER)](https://www.roblox.com/games/92528719214375) | 44,331 | 27.9M | 90k | 63% | 2026-12-02 | 2026-12-23 |
| [TROLL Hug Tower](https://www.roblox.com/games/103037106396302) | 10,029 | 321.3M | 343k | 85% | 2026-07-07 | 2026-12-01 |
| [[UPDATE🍬] Slap Battles👏](https://www.roblox.com/games/6403373529) | 7,862 | 3.72B | 4.74M | 86% | 2021-02-16 | 2026-12-22 |
| [[🔥AURA] Phonk Edit Tower](https://www.roblox.com/games/101480963912212) | 7,519 | 320.7M | 19.1M | 95% | 2025-12-04 | 2026-11-12 |
| [[UPD] Ragdoll Streets](https://www.roblox.com/games/138682348616613) | 6,122 | 23.8M | 519k | 64% | 2026-11-12 | 2026-12-22 |
| [Guess the Slapper](https://www.roblox.com/games/106683702021527) | 5,136 | 73.9M | 102k | 69% | 2025-12-28 | 2026-12-17 |
| [Spiral Difficulty Chart Obby](https://www.roblox.com/games/123847390309161) | 5,093 | 112.9M | 314k | 80% | 2026-01-20 | 2026-12-15 |
| [Fling Things and People: Modded](https://www.roblox.com/games/80832373975734) | 4,845 | 1.4M | 3.9k | 67% | 2026-11-18 | 2026-12-23 |
| [Bibi & Didi Obby [1-2-3 Player]](https://www.roblox.com/games/127211126316775) | 4,246 | 43.4M | 1.14M | 89% | 2026-10-03 | 2026-12-23 |
| [[🌋] Monke Duo (1-2 Player Obby)](https://www.roblox.com/games/140191011329149) | 3,172 | 3.5M | 14k | 90% | 2026-12-03 | 2026-12-22 |
| [Teamwork Puzzles (Obby)](https://www.roblox.com/games/13184713709) | 3,145 | 758.7M | 319k | 52% | 2023-04-19 | 2026-11-25 |
| [Push the Patient [1-2 PLAYER OBBY]](https://www.roblox.com/games/94227180343187) | 2,743 | 38.8M | 88k | 88% | 2026-09-20 | 2026-12-22 |
| [Think Twice](https://www.roblox.com/games/71376979720403) (rage obby) | 1,481 | 52.5M | 1.67M | 73% | 2026-07-06 | 2026-12-06 |
| [Troll Obby](https://www.roblox.com/games/13189735542) | 933 | 114.7M | 9.14M | 86% | 2023-04-20 | 2026-10-08 |

### Cited Findings
- Difficulty-chart obby clones are numerous and often poorly rated:
  - Rainbow DCO: 47%, created 2026-11-30.
  - Master's DCO: 52%.
  - Builder's DCO: 61%, 13 CCU.
  - Galaxy DCO: 60%, 49 CCU.
  - Source: Roblox API snapshot, e.g. [Rainbow Difficulty Chart Obby](https://www.roblox.com/games/90445665600483)
- Rage obbies with intentionally unfair design rate badly:
  - I Wanna Test The Game: 32% despite 434M visits.
  - steamhappy: 38%.
  - Banana: 35%.
  - Source: [Roblox API snapshot](https://www.roblox.com/games/11684369582)
- New ragdoll clones split by quality:
  - Ragdoll Prison: 44k CCU but 63%.
  - Ragdoll Streets: 64%.
  - Extreme Ragdoll Sandbox: 1.1k, 64%.
  - Ragdoll Frenzy: 1.7k, 81%.
  - Source: Roblox API snapshot

### Inferences
- **Ragdoll is a hot, forming trend** (Oct–Dec 2026). Like the anomaly boom it is spawning many clones, and late ragdoll clones already show weaker ratings.
- Physics comedy is inherently clip-friendly. It is the strongest "viral clip" format in this set.
- Rage/difficulty-chart obbies are cheap to make but saturated and rating-poor. Ratings suggest players punish unfair "troll" design.
- 2-player co-op obbies (Bibi & Didi, Monke Duo, Push the Patient) consistently reach 2–4k CCU with high ratings.
  - That makes them a realistic, lower-variance solo-dev target.
  - Their ceiling is moderate.
- **Solo-dev difficulty:**
  - Obbies are low.
  - Ragdoll is medium: Roblox physics, network ownership, exploit/fling abuse and server performance with many ragdolls.
  - Fling sandboxes are medium–high.

### Gaps
- Hyper Realistic Ragdoll's peak CCU and developer weren't fetched. I don't know whether the 117k is organic or sponsored.
- No complaint threads were gathered (e.g. griefing/fling abuse).

---

## 8. Survive-the-night co-op in a small area (99 Nights style) and wave defense with friends

### Takeaway
**99 Nights in the Forest** is extremely dominant: ~258k CCU, 31.1B visits, #3 by hours in 2026, peak 7M–14M (sources conflict).
- Its direct "99 Nights in X" clones are tiny: Arctic 315, Bunker 215, North Pole 18.
- Differentiated survive-the-N-days games still work:
  - 100 Days at Sea: 17.4k.
  - Stay the Night: 12.4k (created Oct 2026).
  - 100 Nights in Dino World: 10.8k (created Sep 2026).
  - Survive the Apocalypse: 10.3k.
  - Zombie Rush Survival: 9k.
- Tower defense is mature and dominated (Toilet TD 55k, TDS 18k), though "Reverse Tower Defense" (47.9k, created 1 Dec 2026) shows inverted twists break through.

### Closest competitors (snapshot 2026-12-23 ~14:20 UTC, Roblox API)
| Game | CCU | Visits | Favs | Rating | Created | Updated |
|---|---|---|---|---|---|---|
| [99 Nights in the Forest 🔦](https://www.roblox.com/games/79546208627805) | 257,796 | 31.12B | 10.7M | 91% | 2025-03-04 | 2026-12-22 |
| [[👻] Reverse Tower Defense](https://www.roblox.com/games/97517793711454) | 47,872 | 24.6M | 62k | 92% | 2026-12-01 | 2026-12-23 |
| [100 Days at Sea](https://www.roblox.com/games/70411440483149) | 17,443 | 491.6M | 11.2M | 97% | 2025-11-14 | 2026-12-20 |
| [Stay the Night](https://www.roblox.com/games/93349291960708) | 12,431 | 55.3M | 171k | 96% | 2026-10-17 | 2026-12-23 |
| [[🎄] 100 Nights in Dino World](https://www.roblox.com/games/109267765515166) | 10,759 | 6.2M | 96k | 83% | 2026-09-10 | 2026-12-23 |
| [[🎄EVENT] 🧟 Survive the Apocalypse](https://www.roblox.com/games/90148635862803) | 10,324 | 303.1M | 515k | 94% | 2025-11-04 | 2026-12-22 |
| [[🎄] Zombie Rush Survival](https://www.roblox.com/games/82457571485380) | 9,022 | 185.5M | 238k | 97% | 2026-05-08 | 2026-12-20 |
| [Survive Overnight in a Mega Store](https://www.roblox.com/games/127380660530951) | ~5,000 | 692.9M | 1.17M | 95% | 2025-01-09 | 2026-12-18 |
| [[❄️ CHRISTMAS] Survive Zombie Arena](https://www.roblox.com/games/114204398207377) | 4,379 | 781.0M | 717k | 95% | 2025-12-13 | 2026-12-12 |
| [STAY INSIDE! [🎄CHRISTMAS]](https://www.roblox.com/games/94495283121683) | 3,306 | 48.8M | 438k | 94% | 2025-11-28 | 2026-12-22 |
| [DANGEROUS NIGHT [FURNISH THE BUNKER]](https://www.roblox.com/games/109686116036889) | 1,162 | 218.4M | 385k | 81% | 2025-03-29 | 2026-11-20 |
| [[🦖] 99 Nights in the Arctic](https://www.roblox.com/games/104524602549480) | ~320 | 49.6M | 303k | 96% | 2025-07-20 | 2026-06-24 |
| [[❄️] 99 Nights in the Bunker](https://www.roblox.com/games/73398239244597) | 215 | 81.0M | 127k | 81% | 2025-07-29 | 2026-12-23 |
| [99 Nights in the North Pole](https://www.roblox.com/games/125250747971160) | 18 | 0.10M | 1.6k | 78% | 2026-11-16 | 2026-12-23 |
| [[💥EP 83] Toilet Tower Defense](https://www.roblox.com/games/13775256536) | 54,960 | 6.42B | 2.71M | 87% | 2023-06-17 | 2026-12-21 |
| [Tower Defense Simulator](https://www.roblox.com/games/3260590327) | 18,221 | 5.15B | 3.57M | 94% | 2019-06-05 | 2026-12-22 |

### Cited Findings
- 99 Nights on Rotrends: peak 14.1M (undated); 7-day average CCU about 184,657 (-2.6%); average session 16.5 min — [Rotrends](https://rotrends.com/game/7326934954)
  - This conflicts with Roblox Replay 2026's "7M+" peak — [Beebom](https://beebom.com/roblox-2026-replay-stats-revealed/)
  - PC Gamer reports a 14.2M peak — [PC Gamer](https://www.pcgamer.com/games/survival-crafting/with-a-peak-player-count-of-14-2-million-99-nights-in-the-forest-has-an-audience-other-multiplayer-games-would-kill-for-to-find-these-behemoth-playerbases-you-need-to-be-on-a-platform-like-roblox/)
  - The Replay figure may be a 2026-only peak, but that is not confirmed.
- Roblox Creator Spotlight (31 Oct 2025) on 99 Nights — [DevForum](https://devforum.roblox.com/t/creator-spotlight-the-story-behind-99-nights-in-the-forest/4036940):
  - **Team:** a 5-person team (3 co-creators plus an artist and an animator).
  - **Timeline:** started as a week-long game jam; about 3 months of work (Mar → Jun 2025 release).
  - **Inspirations:** the "survive N days" trend and Dead Rails.
  - **Design priorities:** co-op, a scary-but-kid-accessible mascot, client-side responsive combat with server verification, and low part counts for mobile.
  - **What the creators credit:** community "Update Parties" and fast iteration.
- Off-platform, 99 Nights is being imitated (fan Unity recreations). A secondary report says 20th Century Studios acquired film rights, citing Deadline — [search summary; Gaming.net / vidaextra](https://www.gaming.net/best-roblox-games-like-99-nights-in-the-forest/). Not verified at the primary source.

### Inferences
- **Direct 99 Nights clones fail badly**: Arctic, Bunker and North Pole sit at 18–320 CCU.
- **Re-themed or re-framed survive-N-days games with their own hook succeed** in the 9k–17k range (sea, dino, apocalypse, "Stay the Night").
- The format's appeal (co-op, short-ish nights, shared panic) is proven.
- **Solo-dev difficulty: high** for a 99-Nights-scale game: a large map, AI enemies, a crafting economy, classes and mobile optimisation. That took 5 people 3 months.
- A **small-area, single-night** version (one house/store, one night, ~10-minute rounds) is the feasible solo scope. It overlaps with niche 2, e.g. Survive Overnight in a Mega Store at 5k CCU with a 95% rating.
- Wave/tower defense is dominated except for inverted twists (Reverse TD at 47.9k). An inversion is again the pattern that breaks through.

### Gaps
- Stay the Night's and 100 Nights in Dino World's developers, peaks and ad spend weren't researched.
- No complaint data was gathered for 99 Nights (e.g. grind, late-game emptiness).

---

## Summary comparison table (interpretation, not measured)

| Niche | Dominant incumbent? | Late-clone outcome | Current momentum (Dec 2026) | Solo feasibility | Room for small entrant with twist |
|---|---|---|---|---|---|
| 1. Anomaly / spot-the-change | No (top ~41k, new) | Bare corridor clones 0–250 CCU; job-themed and new twists 1k–41k | **Hot / rising** | High (content-heavy) | **Yes, especially social/vote/saboteur twist (none found)** |
| 2. Night-shift job horror | Partly (Shawarma Kiosk) | 2025 stall clones mostly dead (0–450) | Hot but crowded | High | Yes, with novel setting or social mechanic |
| 3. Disaster rounds | Yes (NDS, 2008) | Straight clones 8–700 | Flat; twists rising | Medium | Moderate (player-authored/inverted hazards) |
| 4. Co-op cooking/chaos | No | n/a; best pure example ~250 CCU (peak 2.1k) | Low ceiling, high ratings | Medium–hard | Gap exists but ceiling looks low |
| 5. Dig/fish/forge | Yes (Fisch, Fish It, Forge) | Dig clones 9–700 | Saturated | Easy core, very hard depth | Poor |
| 6. Grow/steal/brainrot | Yes (Steal An Egg, SaB, GaG) | #2 of 105 "Steal a" clones about 1k | Saturated | Easy core, impossible competition | Very poor |
| 7. Comedy/ragdoll/troll | Ragdoll: new leaders; Fling: yes | DCO/rage clones poorly rated; ragdoll clones 1k–44k | **Ragdoll hot** | Obby easy; ragdoll medium | Yes (ragdoll + social game mode); 2P obbies steady |
| 8. Survive-the-night / waves | Yes (99 Nights) | Direct clones 18–320 | Re-themes strong (9–17k) | Hard at scale; feasible small-area | Yes if small-scope and re-framed |
