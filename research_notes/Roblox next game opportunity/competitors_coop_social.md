# Roblox competition for co-op, physics and social game niches (as of 23 Dec 2026)

Method note: Live CCU figures below come from RoWatcher game pages fetched on **2026-12-23, snapshot time 14:15–14:20 UTC** (stated on each page) unless marked otherwise. RoWatcher says its peak records "may be incomplete". Fetching roblox.com game pages usually failed: they showed "There are currently no running experiences" and no stats. So for most small clones, current CCU, visits, last-update date and rating are **not verified**. Every RoWatcher "last update" field read "1–5 min ago", which is the tracker refresh time and not the developer's update date. Actual developer update dates are therefore a gap for every game. Rolimons and RoTrends numbers often disagreed with RoWatcher because they were taken at different times.

## Q1. Tethered/rope co-op climbing (Chained Together / PEAK-style)

### Takeaway
This niche is crowded with clones but has no strong leader any more. The original Roblox hit "Chained" peaked at about 41.8K CCU in March 2025 and now sits around 2K. Dozens of "Chained…" variants run at hundreds to low thousands of players. PEAK clones drew large audiences in 2025, then took public backlash. Rope physics between two player characters has a known, unsolved network-ownership lag problem on Roblox.

### Cited Findings
**Competitors (snapshot 2026-12-23 unless noted):**
- **[❄️UPD] Chained [2 Player Obby]**, by 1-Day, released July 2024: ~2K CCU at 2026-12-23 14:15 UTC. Peak 41.8K (March 2025). 457.5M visits, 11M favorites, 83.5% like ratio. Uses a "hold E to pull" mechanic and gives a free chain for liking the game or joining the group. — [RoWatcher](https://rowatcher.com/games/6215464786/upd-chained-2-player-obby)
- On RoWatcher's "dying" page, Chained is labelled "declining", -16% over 30 days. Its 7-day and 30-day averages are ~1K. A separate listing shows a 5K peak on 2026-05-04, which conflicts with the 41.8K peak; that may be a different tracking record. — [RoWatcher dying page](https://rowatcher.com/games/6215464786/upd-chained-2-player-obby/dying), [RoWatcher alt page](https://rowatcher.com/games/6215464786/chained-2-player-obby)
- **Chained Together [2-3-4-5 PLAYER]**: ~735 CCU (snapshot date unclear in the search excerpt). — [RoWatcher](https://rowatcher.com/games/6153964325/chained-together-2-3-4-5-player)
- **Chained in Backrooms**: ~1K CCU (date unclear). — [RoWatcher](https://rowatcher.com/games/7577791613)
- **chained cars 2 player obby**: 122 CCU at 2026-12-20 05:30 UTC. — [RoWatcher](https://rowatcher.com/games/6623153829/chained-cars-2-player-obby)
- **Chained Together in Hell! (2-8 Player)**, by GymBro Studios: an "impossible obby with friends" where G pulls and double-tapping Space climbs. The roblox.com page showed no live stats when fetched. — [Roblox](https://www.roblox.com/games/18661010137)
- Other rope/tied games found by search but with no stats verified: "Ball Together" (two players chained by a rope) and elastic-rope 2-player obbies. — [Search results incl. Roblox pages](https://www.roblox.com/games/14086581572/p), [Playgama](https://playgama.com/blog/game-faqs/what-is-the-roblox-obby-where-players-are-tied/)
- A Superjump review called one Roblox "Chained Together" a "carbon copy" of the Steam game. — [Superjump Magazine](https://www.superjumpmagazine.com/roblox-chained-together-2-5-players-review/)
- **PEAK clones:** CLIFF (PewStudio, launched around July 2025) peaked at ~114,492 CCU around July 6, 2025. After Aggro Crab and Landfall called it a "microtransaction Roblox slop ripoff", it was taken down and replaced by "RISE", which an Eneba piece updated June 2026 calls "still remarkably similar". CLIMB was reported at 13.9M visits in the same period. All of these figures are from 2025; I found no 2026 CCU. — [Eneba](https://www.eneba.com/hub/news/peak-dev-calls-out-roblox-slop-ripoff-cliff-clone-shuts-down/), [PC Gamer](https://www.pcgamer.com/games/action/peak-dev-would-rather-you-pirate-peak-than-play-a-microtransaction-roblox-slop-ripoff/), [Kotaku](https://kotaku.com/peak-roblox-cliff-knock-off-aggro-crab-2000614671)
- Related Obby genre CCU on 2026-12-23: "obby but you shrink every stage" 37.1K, Tower of Hell 24.3K, BARRY'S PRISON RUN 21.4K. — [RoWatcher (Chained page, related list)](https://rowatcher.com/games/6215464786/upd-chained-2-player-obby)

**Technical difficulty (ropes):**
- When two characters are joined by a RopeConstraint, Roblox treats them as one assembly and one player gets network ownership of both. That gives the other player input lag. — [DevForum: Rope Constraints causing input lag](https://devforum.roblox.com/t/rope-constraints-causing-input-lag-between-2-players/3045299), [DevForum: RopeConstraint between 2 players causes 1 player to lag](https://devforum.roblox.com/t/ropeconstraint-between-2-players-causes-1-player-to-lag/2519379)
- Reported workarounds:
  - A custom (non-Roblox) constraint, so the engine does not merge the two characters into one assembly. — [DevForum devlog "Chaining Players Together in 'Be a Cool Giraff'"](https://devforum.roblox.com/t/chaining-players-together-in-be-a-cool-giraff-devlog-1/4293450)
  - Tying the rope to a position instead of the character. This loses physical pulling. — same devlog
  - Client-side visual-only ropes. — [DevForum: Chained Players & RopeConstraint](https://devforum.roblox.com/t/chained-players-ropeconstraint/3619467)
  - No thread confirms a fix that keeps zero lag for both players and still lets them pull each other. — [DevForum: no input delay thread](https://devforum.roblox.com/t/connecting-two-players-by-a-rope-constraint-without-input-delay/687473)

### Inferences
- Demand was proven in 2024–25, with a 41.8K peak and 457M visits on Chained, but the format looks saturated and fading. Chained is declining and most clones are small. A plain chain-obby entrant would be one more clone.
- The only room is a clear mechanical twist, for example ropes used in a non-obby genre (delivery, heist, rescue). The developer would also need to solve the custom-constraint networking themselves. That is a real risk for a solo developer: custom rope simulation plus client prediction is advanced work.
- The PEAK/CLIFF backlash shows a reputational risk for anything that looks like a reskin of a Steam hit.

### Gaps
- Visits, ratings and update dates for most chain clones (roblox.com pages did not render stats).
- 2026 CCU for RISE and CLIMB.
- No Reddit or YouTube complaint data was collected for chain games in this pass.

## Q2. Co-op physics carrying/delivery (fragile or awkward object)

### Takeaway
I found no dominant Roblox game built around group carrying of one awkward or fragile object (the Moving Out / R.E.P.O.-piano fantasy). The closest titles are small 2-player "carry the glass" or "carry a friend" obbies with unverified traffic. Off Roblox, demand is proven: R.E.P.O.'s physics carrying was highlighted as its hook, and a physics "tidy up" clone (Clean the Library) reached an 83.6K peak on Roblox.

### Cited Findings
- **Carry the Glass Together** — [Roblox](https://www.roblox.com/games/81734857983173/Carry-the-Glass-Together); "Bring the Glass" (2-player co-op obby, carry a fragile pane); "Carry A Friend (Teamwork Obby)"; "Ragdoll with Friends". No CCU or visits verified. RoWatcher returned 404 for the Carry the Glass Together place ID. — [search results incl. Roblox](https://www.roblox.com/games/15084039360), [ProGameGuides co-op list](https://progameguides.com/roblox/best-18-co-op-games-on-roblox/)
- A search for "carry the sofa" on Roblox surfaced no sofa or furniture-moving title. — [search, 2026-12-23] (negative result; no URL)
- Lethal Company's creator, after trying to move a grand piano through a mansion in R.E.P.O., said it has "the most funny objective for a horror game". — [PC Gamer](https://pcgamer.com/games/horror/repo-is-fun-lethal-company-creator-recants-their-criticism-of-the-new-co-op-horror-game-after-trying-to-move-a-grand-piano-through-a-mansion), [GamesRadar](https://gamesradar.com/games/horror/lethal-company-creator-shouts-out-another-viral-co-op-hit-that-already-has-28-000-steam-reviews-says-it-has-the-most-funny-objective-for-a-horror-game)
- A PC Gamer headline: "never occurred to me Lethal Company was missing physics until I played this" (about R.E.P.O.). — [PC Gamer](https://www.pcgamer.com/games/horror/an-usd8-cooperative-horror-game-is-rocketing-up-steams-top-sellers-list-never-occurred-to-me-lethal-company-was-missing-physics-until-i-played-this)
- **Clean the Library**, a Roblox clone of the Steam physics-tidying game Librarian: Tidy Up the Arcane Library:
  - ~26K players on Roblox "this month", versus ~7K on Steam
  - peak of 83,591
  - ~70M visits
  - (Kotaku, July 15, 2026) — [Kotaku](https://kotaku.com/more-people-are-playing-meccha-chameleon-knock-offs-than-the-original-hit-steam-game-as-the-roblox-clone-machine-goes-into-overdrive-2000715371)
- Moving Out (non-Roblox) reviews stress that the sofa has to be lifted from each end and angled through doorways. Game Informer's review was titled "packed with frustration". — [OneEsports](https://www.oneesports.gg/headline/hands-on-put-your-friendships-to-the-test-with-moving-out/), [Game Informer](https://www.gameinformer.com/review/moving-out/moving-out-review-packed-with-frustration)

### Inferences
- This is the least crowded niche found, and it has strong off-platform proof (R.E.P.O., Moving Out, the Roblox tidy-physics clone). That points to a real gap, with my confidence moderate given how little the search covered.
- Technical risk: an object held by several players hits the same single-network-owner problem as ropes. One player owns the object's physics and the others see lag. The likely workaround is server-owned or custom-simulated carrying with tuned forces. That is simpler than full rope physics but still needs careful testing. This is inferred from the rope threads; no carry-specific DevForum source was fetched.
- Moving Out's "frustration" reviews warn that awkward-carry fun turns into tedium if precision is too strict.

### Gaps
- Real CCU or visits for any Roblox carry-together game.
- A DevForum source on multi-player carrying and network ownership (not fetched; inference only).
- Whether a "don't wake the creature" or stealth-carry variant exists on Roblox (not searched).

## Q3. Co-op extraction/scavenging with proximity voice (R.E.P.O. / Lethal Company-likes)

### Takeaway
Direct clones exist but are mostly small and short-lived. The REPO SANDBOX games peak in the hundreds to ~2K, and the 2024 Lethal clone Deadly Company is not visible in current charts. The breakout 2026 hit in the adjacent space is **DON'T TRUST YOUR FRIENDS [SKINWALKER]**: loot, descend by elevator, and a monster that imitates friends' voices. It had 46.8K CCU on 2026-12-23 with a 65.5K peak, and was released in October 2026. This is now the main competitor for any voice-horror co-op idea. Voice chat is gated behind Roblox age checks.

### Cited Findings
- **DON'T TRUST YOUR FRIENDS [SKINWALKER]**, by KAJA Survivals, released October 2026:
  - 46.8K CCU at 2026-12-23 14:20 UTC
  - peak 65.5K (December 2026)
  - 31.2M visits, 86.3% like ratio
  - Premise: grab loot, descend by elevator; "something" can imitate friends including their voices; headphones and voice recommended.
  - Same developer: "IS THAT YOU? [SKINWALKER]" has 66 CCU, and "Cook Pizzas [Anomaly]" has 4.5K.
  - — [RoWatcher](https://rowatcher.com/games/10773898062/don-t-trust-your-friends-skinwalker)
  - RoTrends lists 5.6M visits and a "Mild (9+)" rating. This conflicts with RoWatcher's 31.2M and is likely an older snapshot. — [RoTrends](https://www.rotrends.com/game/10773898062/DONT-TRUST-YOUR-FRIENDS-SKINWALKER)
- **REPO SANDBOX / REPO SANDBOX [FISHING]**, by NikkiDZN, published April 2025: one page showed 75 CCU, with a peak of 194 on 2026-07-22. The FISHING version peaked at 2K on 2026-11-09 and showed 510 CCU at its last refresh, labelled "surging". — [RoWatcher](https://rowatcher.com/games/7505220577/repo-sandbox-fishing), [RoWatcher dying page](https://rowatcher.com/games/7505220577/repo-sandbox/dying)
- **REPO Tower Defense**: a fan game that credits Semiwork's assets. No stats. — [Roblox](https://www.roblox.com/games/130618788254845/REPO-Tower-Defense)
- **Deadly Company** (HARD .. CODE), a Lethal Company clone: LevelUp (January 2024) said over 5M people had tried it. A user-posted Steam thread cited ~3.3K active players at the time. Other clones in that thread: "Harmful Company" ~3.5M visits and "Lethal Corporation" ~1.1M visits. All of these are 2024 figures with no current data. — [Dexerto](https://dexerto.com/roblox/lethal-company-recreations-continue-to-flood-roblox-with-deadly-company-2475271), [LevelUp](https://www.levelup.com/en/news/lethal-company-has-a-free-clone-on-roblox-how-to-play-it), [Steam discussion](https://steamcommunity.com/app/1966720/discussions/0/4034727918507297146)
- One quota-scavenging Roblox page (unnamed in the result) had "no running experiences" when checked. — [Roblox](https://www.roblox.com/games/15853961322)
- An October 2026 G2A guide says Steam's R.E.P.O. is still in Early Access, with its third major update in May 2026. — [G2A](https://www.g2a.com/news/features/games-like-repo/)
- R.E.P.O. (Steam) passed 50K CCU in its first weekend (Feb 2025). One less-established source gives an all-time peak of 271,571 on March 23, 2025. — [Gamepressure](https://www.gamepressure.com/newsroom/this-new-co-op-horror-game-went-from-unknown-to-50k-players-overn/z17a6c), [ActivePlayer.io](https://activeplayer.io/r-e-p-o/?chart_view=all) (lower reliability)
- Related Survival-genre CCU on 2026-12-23 14:20 UTC:

  | Game | CCU |
  |---|---|
  | 99 Nights in the Forest | 257.8K |
  | Dandy's World | 130.9K |
  | Evade | 81.4K |
  | Forsaken | 58.7K |
  | THE BLEAK | 58.7K |
  | Violence District | 56.4K |
  | untitled monkey game | 43.4K |

  — [RoWatcher (MM2 related list)](https://rowatcher.com/games/66654135/murder-mystery-2)

**Voice chat availability:**
- Since January 2026, Roblox requires an age check (Facial Age Estimation or ID) worldwide to access chat. The check unlocks "Experience, Voice, Party Chat". — [Roblox newsroom Jan 2026](https://about.roblox.com/newsroom/2026/01/roblox-age-checks-required-to-chat), [Roblox age estimation page](https://corp.roblox.com/age-estimation), [DevForum announcement](https://devforum.roblox.com/t/age-check-requirement-to-chat-now-live-globally/4226101)
- Users are put into six age bands (under 9, 9–12, 13–15, 16–17, 18–20, 21+) and can only chat with similar ages unless they are Trusted Connections. Chat is off by default for under-9s. — [Roblox newsroom Nov 2025](https://about.roblox.com/newsroom/2025/11/roblox-requires-age-checks-limits-minor-and-adult-chat), [TechCrunch](https://techcrunch.com/2026/01/07/roblox-now-requires-all-users-globally-to-complete-age-checks-to-access-chat/)

### Inferences
- Demand for voice-driven co-op horror is clearly strong in late 2026 (Skinwalker at 46.8K). But the newest, most viral take is now owned by a fast-moving developer, so a straight REPO/Lethal clone would arrive late into a crowded space.
- A design that **needs** proximity voice locks out many players: un-age-checked users, under-9s by default, and cross-age-band groups. Strangers in public servers may not be able to hear each other. A design that works with text, emotes or pings and gets **better** with voice is safer. This is an inference; the exact voice minimum age was not confirmed here.
- Monster AI with PathfindingService plus loot and quota systems is a moderately heavy solo build. Smaller clones mostly fade quickly (REPO SANDBOX peaks of 194 to 2K).

### Gaps
- Exact current minimum age or eligibility for Roblox **voice** specifically (as opposed to text). Not confirmed in sources fetched.
- Current CCU of Deadly Company and other Lethal clones (no 2026 data found).
- A noping.com blog listing REPO clones (e.g., "BEPO") returned 403, so it could not be verified.
- Player complaints about Skinwalker (no Reddit or DevForum review gathered).

## Q4. Social deduction / impostor with a twist (Among Us / MM2 / mimic)

### Takeaway
One game dominates. Murder Mystery 2 had 393.8K CCU on 2026-12-23, with a 2.2M peak in October 2026, 33B visits and a 90.8% rating. The "mimic/skinwalker" twist has just been taken by DON'T TRUST YOUR FRIENDS (46.8K CCU). A small entrant would need a very different hook and would compete for attention with the platform's #2-tier game.

### Cited Findings
- **Murder Mystery 2**, by Nikilis, released January 2014: 393.8K CCU at 2026-12-23 14:20 UTC. Peak 2.2M (October 2026). 33B visits, 90.8% like ratio, 25.2M favorites. — [RoWatcher](https://rowatcher.com/games/66654135/murder-mystery-2)
- A July 2026 report put MM2's summer event peak at ~1.1M. Other sources say 1.3–1.4M. A RoWatcher "dying" page showed -38% over 30 days at its last refresh (date unclear). — [StudioKrew July 2026](https://studiokrew.com/blog/top-roblox-games-july-2026/), [RoWatcher dying](https://rowatcher.com/games/66654135/murder-mystery-2/dying)
- MM2 uses Innocent, Sheriff and Murderer roles and adapts Garry's Mod's "Murder" mode. — [RoWatcher guide](https://rowatcher.com/news/what-is-murder-mystery-2-a-guide-to-roblox-s-legendary-social-deduction-game)
- **DON'T TRUST YOUR FRIENDS [SKINWALKER]**: 46.8K CCU, mimic or voice-imitation twist (see Q3). — [RoWatcher](https://rowatcher.com/games/10773898062/don-t-trust-your-friends-skinwalker)
- **Violence District**: 56.4K CCU on 2026-12-23. Genre is Survival; its exact mechanics were not checked. — [RoWatcher](https://rowatcher.com/games/66654135/murder-mystery-2)
- Kotaku (July 2026) lists Among Us among the Steam hits with Roblox clones but gives no numbers. — [Kotaku](https://kotaku.com/more-people-are-playing-meccha-chameleon-knock-offs-than-the-original-hit-steam-game-as-the-roblox-clone-machine-goes-into-overdrive-2000715371)

### Inferences
- The space is dominated by MM2, which has a huge trading/cosmetic economy, and the newest twist is already a hit. I rate this a poor niche for a solo newcomer unless the twist is mechanically new, not just a theme. Social deduction also needs 6+ players per server to work, which makes the cold-start problem severe for a new game.

### Gaps
- CCU for Among Us-style Roblox games (not searched individually).
- Player complaints about MM2, such as trading scams and teamers (not researched).

## Q5. Prop hunt / hide and seek with transformation

### Takeaway
Classic "transform into a prop" games on Roblox are small (Transform Hide & Seek has double-digit CCU). The 2026 surge came from **paint-to-camouflage** clones of Steam's Meccha Chameleon, several at tens of thousands of CCU in July 2026. Party-style hide and seek is also large ("Mouse Hide & Seek" 48.8K). Demand is high, but the current wave is a clone rush.

### Cited Findings
- **Transform Hide & Seek**, by Blob Bee Games, published October 2022: 18 CCU, all-time peak 61 (April 2026). Snapshot date unclear. — [RoWatcher](https://rowatcher.com/games/3993350901/transform-hide-seek)
- **Meccha Chameleon** (Steam, $6, two-person team): sold 15M copies in its first month, peaked at just over 340K CCU, and was ~100K at the time of writing. Roblox clones at that time (Kotaku, July 15, 2026):
  - "[BACKROOMS] Chameleon!": nearly 50K CCU
  - "Paint or Seek": 37K CCU
  - "Paint and Seek!", "Paint to Hide", "Paint or Die" and about a dozen others: tens of thousands down to 1–2K
  - — [Kotaku](https://kotaku.com/more-people-are-playing-meccha-chameleon-knock-offs-than-the-original-hit-steam-game-as-the-roblox-clone-machine-goes-into-overdrive-2000715371)
- **Mouse Hide & Seek**: 48.8K CCU at 2026-12-23 14:15 UTC (Party & Casual list). Mechanics not verified. — [RoWatcher (Regretevator related list)](https://rowatcher.com/games/1709917610/regretevator-elevator-simulator)
- **Cat VS Mouse**, by Wanderland, since Sep 2020: ~955 CCU, peak 2K (March 2026). **HIDE N' SEEK**, by MMH Games, July 2026: 283 CCU. Snapshot dates unclear. — [RoWatcher Cat VS Mouse](https://rowatcher.com/games/2026574412/cat-vs-mouse), [RoWatcher HIDE N' SEEK](https://rowatcher.com/games/10605079640/hide-n-seek)
- Other prop hunts found with no stats: "Hide or Die" (asymmetric prop hunt; source is a low-reliability free-Robux blog), "Hide and Seek Objects [CHAPTER 3]", and a "Prop Hunt!" devlog thread. — [Earnaldo (low reliability)](https://earnaldo.com/blog/hide-or-die-free-robux-guide), [RoWatcher](https://rowatcher.com/games/1646304110/hide-and-seek-objects-chapter-3), [DevForum](https://devforum.roblox.com/t/prop-hunt-update-notes-dev-notes/1627070)

### Inferences
- Hide-and-seek demand on Roblox is large and comes in waves tied to Steam trends. A new entrant would compete with dozens of fast-follow clones and would probably be late to the paint-camouflage wave (it peaked in July 2026). The current CCU of those paint clones was not verified for December.
- Technically, prop hunt is among the easier solo builds: swap the character model, add round logic, no complex physics.

### Gaps
- December 2026 CCU for Paint or Seek and [BACKROOMS] Chameleon!.
- Mechanics of Mouse Hide & Seek.

## Q6. Party minigame collections and "1 vs everyone"

### Takeaway
The category is large and established. Flee the Facility (1 vs all) had 19.1K CCU with a 90.7K peak in September 2026 and 6.2B visits. Gimmick party games like "50 Player Musical Chairs" (23K), "Timebomb Duels" (14.7K) and "portal tag" (14.6K) show that simple single-mechanic party games can reach 10K+ CCU in late 2026.

### Cited Findings
- **Flee the Facility**, by A.W. Apps, July 2017: 19.1K CCU at 2026-12-23 14:20 UTC. Peak 90.7K (September 2026). 6.2B visits, 92.1% like ratio. — [RoWatcher](https://rowatcher.com/games/372226183/flee-the-facility). Rolimons showed 14,616 at a different time. — [Rolimons](https://www.rolimons.com/game/893973440)
- Party & Casual CCU at 2026-12-23 14:15 UTC — [RoWatcher (Regretevator page related list)](https://rowatcher.com/games/1709917610/regretevator-elevator-simulator):

  | Game | CCU |
  |---|---|
  | Mouse Hide & Seek | 48.8K |
  | Squid Game X | 23.7K |
  | 50 Player Musical Chairs | 23K |
  | Ink Game | 17.3K |
  | Timebomb Duels [Alpha] | 14.7K |
  | portal tag | 14.6K |
  | Don't Press The Button 7 | 11.4K |
  | Survive the Liminal Train | 10.5K |

- **Epic Minigames** (TypicalType / Typical Games) is a Mario Party-inspired collection. Sources disagree on the developer name, and no current CCU was found. — [Wikipedia list of Roblox games](https://wikipedia.com/wiki/Tower_of_Hell)
- Asymmetric 1-vs-all horror is also large: Forsaken 58.7K, Evade 81.4K, Dandy's World 130.9K (Survival list, 2026-12-23). Their exact formats were not verified. — [RoWatcher](https://rowatcher.com/games/66654135/murder-mystery-2)

### Inferences
- Many small single-gimmick party games reach 10–25K CCU. That suggests a sharp, readable gimmick matters more than content volume, which favours a solo developer. Minigame collections, by contrast, need a lot of content.

### Gaps
- Epic Minigames current CCU. Visits and update dates for the gimmick party games listed.

## Q7. Shared-elevator / shared-vehicle randomized rooms (Regretevator / Normal Elevator)

### Takeaway
Regretevator, the leader, is mature and modest: 2.8K CCU on 2026-12-23, a 34.7K peak in March 2025, 274.9M visits and 90% likes. The "shared transport through random rooms" format survives in newer forms: "Survive the Liminal Train" had 10.5K, and Skinwalker uses elevator descents. Room for a newcomer depends on writing and humour quality, which is content-heavy.

### Cited Findings
- **Regretevator [ELEVATOR SIMULATOR]**, by The Axolotl Sun, released May 2020: 2.8K CCU at 2026-12-23 14:15 UTC. Peak 34.7K (March 2025). 274.9M visits, 1.1M favorites, 90.0% like ratio. — [RoWatcher](https://rowatcher.com/games/1709917610/regretevator-elevator-simulator). RoTrends shows the same game at 1,780–2,462 CCU, a 35.5K peak and 257–267M visits, from different snapshots. — [RoTrends](https://www.rotrends.com/game/1709917610/Regretevator-ELEVATOR-SIMULATOR)
- **The Normal Elevator**: a long-running "absolutely normal elevator" game. The roblox.com description cites 31 floors; no current stats. — [Roblox](https://web.roblox.com/games/230362888/The-Normal-Elevator)
- **[UPDATE] Survive the Liminal Train**: 10.5K CCU at 2026-12-23. — [RoWatcher related list](https://rowatcher.com/games/1709917610/regretevator-elevator-simulator)
- **DON'T TRUST YOUR FRIENDS**: elevator descent combined with mimic horror, 46.8K. — [RoWatcher](https://rowatcher.com/games/10773898062/don-t-trust-your-friends-skinwalker)

### Inferences
- The pure elevator-sim is past its peak. Shared transport works best as a frame for another hook (horror, mimic). The engineering is simple (teleport between room modules), but each room is hand-authored content, and that burden grows linearly for a solo developer.

### Gaps
- Normal Elevator current CCU and last update. Player complaints about Regretevator (not gathered).

## Cross-niche observations (Steam-to-Roblox clone dynamics)

### Takeaway
In 2025–2026 a "clone machine" pattern runs on Roblox: Steam co-op hits (PEAK, R.E.P.O., Lethal Company, Meccha Chameleon, Librarian, Chained Together) get Roblox knock-offs within weeks. Some knock-offs out-draw the originals. The pattern also draws press and developer backlash.

### Cited Findings
- Kotaku (July 15, 2026): Meccha Chameleon clones have more players than the original. Clean the Library (~26K vs ~7K on Steam). — [Kotaku](https://kotaku.com/more-people-are-playing-meccha-chameleon-knock-offs-than-the-original-hit-steam-game-as-the-roblox-clone-machine-goes-into-overdrive-2000715371)
- PEAK's developers said they would "rather you pirate" than play CLIFF. — [PC Gamer](https://www.pcgamer.com/games/action/peak-dev-would-rather-you-pirate-peak-than-play-a-microtransaction-roblox-slop-ripoff/), [GamesRadar](https://www.gamesradar.com/games/co-op/after-5-million-sales-dev-of-hit-underwater-soulslike-tells-people-to-just-pirate-its-new-viral-mounting-climbing-game-peak-instead-of-wasting-time-and-money-on-microtransaction-riddled-roblox-slop-ripoffs-where-you-can-buy-a-win)
- Windows Central's headline: "Roblox's 'AI Slop' Clones Are Exploiting Viral Indie Hits". The body could not be fetched. — [Windows Central](https://www.windowscentral.com/gaming/how-roblox-theft-is-becoming-a-big-problem)

### Inferences
- Fast followers capture most of the value of each Steam trend within weeks. By the time a solo developer ships a weeks-long project, a trend-chasing clone niche is usually saturated. Original mechanics in an **under-served** niche (co-op carrying looked emptiest) are more defensible than chasing the current trend.
- For each niche, demand vs. saturation, as judged from the data:

  | Niche | Demand | Saturation / leader |
  |---|---|---|
  | Chained | Proven but declining | Saturated |
  | Carrying | Proven off-platform | Under-served on Roblox |
  | Extraction / voice | Very high | New 46.8K leader; voice gating |
  | Social deduction | Huge | Dominated by MM2 |
  | Prop hunt | High | Clone-saturated |
  | Party / 1-vs-all | High | Gimmick-driven, many winners |
  | Elevator | Modest | Mature leader |

### Gaps
- No YouTube view counts, Google Trends or Reddit request threads were collected in this pass. The tool budget went to CCU verification. Treat the demand evidence above as CCU-based only.
