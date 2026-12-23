# Build the anomaly game friends argue over

*Research cut-off: 23 December 2026. Live player counts are single snapshots taken 23 Dec 2026 at about 14:00–14:20 UTC, during school holidays, which likely flatters them.*

## Executive summary

**Build a small, social "spot what changed" game.** Working title: **Something's Off**. It runs on one museum night shift. The group walks a four-room gallery loop and tags anything that looks wrong. Then each player votes with their feet, through a red "report" door or a green "all clear" door. In a second mode, **Swap Shift**, players take turns secretly altering the room for their friends. This concept scored **75/100**, the highest of ten. The runner-up is a co-op fragile-object moving game (**71**). A player-drafted hazard party game came third (**66**).

**Why this concept wins:**
- **The anomaly genre is in demand.** "Horror" was Roblox's 7th most-searched query in 2026, up 24% year on year, and searches for "shawarma" (an anomaly game) rose from about 240,000 to 56 million ([Roblox Replay 2026](https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next)).
- **No game dominates the genre.** The largest anomaly game on 23 Dec 2026 had 41,393 players online and was one month old ([The Last Train](https://www.roblox.com/games/135410206508285)).
- **The social twist appears to be open.** The research team found no anomaly game where friends vote together or where one player plants the anomaly. Treat this as unconfirmed, because the search samples were small.
- **Players supply new content, which is the genre's weak point.** Anomaly games die when players run out of new anomalies; Animal Hospital (Anomaly) fell to under 4% of its July average by November ([ROLearn](https://rolearn.dev/case-studies/horror-multiplayer-viral-loop/)). In Swap Shift, players create the anomalies for each other.
- **It fits Roblox's June 2026 rules.** New games are shown first only to age-checked players aged 16 and over ([Creator Docs](https://create.roblox.com/docs/production/publishing/kids-and-select)). Home now ranks games on play-through rate, first-play bounce, return days over 28 days, and "intentional co-play days" ([Creator Docs – Discovery](https://create.roblox.com/docs/en-us/discovery.md)). Chat and voice sit behind age checks ([DevForum](https://devforum.roblox.com/t/age-check-requirement-to-chat-now-live-globally/4226101)). The design needs neither chat nor voice, because votes are physical, and it can stay at a "Mild" rating so it can later reach under-16 accounts.

**The case against:**
- You would enter a fast-churning genre more than two months into its boom.
- Fast-follow studios clone mechanics within weeks. Kotaku documented this "clone machine" with Steam hits in July 2026 ([Kotaku](https://kotaku.com/more-people-are-playing-meccha-chameleon-knock-offs-than-the-original-hit-steam-game-as-the-roblox-clone-machine-goes-into-overdrive-2000715371)).
- No idea here is likely to go viral. The median new game that reached 10,000+ players kept only **8% of its peak after 30 days** ([ROLearn](https://rolearn.dev/case-studies/tiktok-roblox-viral-growth-case-study/)).

**The plan:**
- Build a greybox in 3–4 days.
- Test it with Roblox's early-tester invites.
- Run a $50–150 sponsored-ads test with clear kill criteria.
- Only then commit to the rest of the 4-week MVP.

## Market findings

### The 2026 mega-hits were collect-and-steal loops built by teams that scaled up

**Observed.** The four biggest breakouts of 2025–26 each peaked above roughly 14M concurrent users (CCU):

| Game | Peak CCU |
|---|---|
| Grow a Garden | ≈21–22M |
| Steal a Brainrot | 25.4M |
| 99 Nights in the Forest | ≈14.2M |
| Steal An Egg | 14M+ on 19 Sep 2026, eight weeks after launch |

Sources: [Wikipedia](https://en.wikipedia.org/wiki/Grow_a_Garden), [PocketGamer.biz](https://www.pocketgamer.biz/robloxs-steal-a-brainrot-becomes-first-game-to-surpass-25m-concurrent-players), [PC Gamer](https://www.pcgamer.com/games/survival-crafting/with-a-peak-player-count-of-14-2-million-99-nights-in-the-forest-has-an-audience-other-multiplayer-games-would-kill-for-to-find-these-behemoth-playerbases-you-need-to-be-on-a-platform-like-roblox/), [Roblox Replay](https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next).

Each is a simple social loop on a small map: collect, steal or defend, or survive together. Their peaks were driven by events and updates. Grow a Garden's peak climbed step by step with weekend updates, from about 5M to 21.3M over May–June 2025. It fell to 7.6M within an hour of the 21 June peak ([Wikipedia](https://en.wikipedia.org/wiki/Grow_a_Garden)).

The "solo teen" origin stories are real but incomplete:
- Grow a Garden's first version reportedly took about three days. A studio bought in when it had about 1,000 CCU ([Wikipedia](https://en.wikipedia.org/wiki/Grow_a_Garden)).
- 99 Nights was built by a five-person team over about three months, starting from a game jam ([Creator Spotlight](https://devforum.roblox.com/t/creator-spotlight-the-story-behind-99-nights-in-the-forest/4036940)).

*Interpretation:* a solo developer can make the prototype that breaks out. The evidence does not show a solo developer sustaining a mega-hit's live operations.

### Platform context: a smaller, older, better-monetizing audience

**Observed.** The platform shrank after mandatory age checks. In Q3 2026 ([shareholder letter](https://www.sec.gov/Archives/edgar/data/0001315098/000162828026068235/ex991-q32026earningsshar.htm)):
- Daily active users were **138M, down 9% year on year**.
- Bookings were $1.697B, down 12%.
- Bookings per payer rose 5%.
- US daily users aged 18+ grew 18%.

Roblox blamed part of the drop on players moving away from the high-spending 2025 viral games ([Yahoo/IGN](https://finance.yahoo.com/technology/articles/roblox-blames-falling-player-numbers-104902706.html)). New games still break through: about **40% of the weekly Recommended For You top 100 by impressions were under three months old** in Q3 ([shareholder letter](https://www.sec.gov/Archives/edgar/data/0001315098/000162828026068235/ex991-q32026earningsshar.htm)).

### Sustained versus faded: almost everything collapses, but formats fail at very different rates

The table separates peak, current CCU and visits. All "now" figures are 23 Dec 2026.

| Game (link) | Peak CCU (date, source) | CCU now | Visits | Why it worked / what happened (interpretation) |
|---|---|---|---|---|
| [Steal An Egg](https://www.roblox.com/games/107778070777162) | 14M+ (19 Sep 2026, [Replay](https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next)) | 787,586 | 13.77B | Reskin of the steal-and-defend loop with pets. Sticky: Nov average was 44% of Sept ([ROLearn](https://rolearn.dev/case-studies/tiktok-roblox-viral-growth-case-study/)) |
| [Steal a Brainrot](https://www.roblox.com/games/109983668079237) | 25.4M (Oct 2025, [PocketGamer.biz](https://www.pocketgamer.biz/robloxs-steal-a-brainrot-becomes-first-game-to-surpass-25m-concurrent-players)) | 110,781 (~0.45% of peak) | 74.95B | Theft creates reaction clips ("kids crying over stolen characters") ([The Star](https://www.thestar.com.my/tech/tech-news/2026/03/25/robloxs-hit-game-steal-a-brainrot-battles-its-many-imitators)). Admin-abuse events and a concert drove peaks |
| [99 Nights in the Forest](https://www.roblox.com/games/79546208627805) | ≈14.2M (Oct 2025, [PC Gamer](https://www.pcgamer.com/games/survival-crafting/with-a-peak-player-count-of-14-2-million-99-nights-in-the-forest-has-an-audience-other-multiplayer-games-would-kill-for-to-find-these-behemoth-playerbases-you-need-to-be-on-a-platform-like-roblox/)) | 257,796 | 31.12B | Co-op survival with shared panic. Best-sustained 2025 hit in absolute terms; #3 by hours in 2026 |
| [Grow a Garden](https://www.roblox.com/games/126884695634066) | ≈21.3–22.3M (2025, [Wikipedia](https://en.wikipedia.org/wiki/Grow_a_Garden)) | 55,861 | 36.08B | Weekly online-only exclusives. Monthly average CCU fell every month of 2026, ending 78% below May ([ROLearn](https://rolearn.dev/case-studies/idle-garden-zero-to-20m-ccu/)) |
| [Fish It!](https://www.roblox.com/games/121864768012064) | 1M+ in 2026 ([Beebom](https://beebom.com/roblox-2026-replay-stats-revealed/)) | 89,973 | 4.88B | Chill collecting. Still setting short-term records ([LiveCounts](https://livecounts.nl/roblox-player-records/)) |
| +1 Speed Keyboard Escape | 7M+ in 2026 ([Beebom](https://beebom.com/roblox-2026-replay-stats-revealed/)) | ≈20,000 | not found | "+1 stat per step" format. Collapsed to ≈0.3% of peak and was cloned many times ([rblxstat](https://rblxstat.com/lists/record-breaking-roblox-games)) |
| Throw Food For Animals | 2.5M (rblxstat window) | 19,266 | not found | "Verb + object + for animals" trend format. 0.8% of peak within about three months ([rblxstat](https://rblxstat.com/lists/record-breaking-roblox-games)) |
| [Animal Hospital (Anomaly)](https://www.roblox.com/games/78515283254292) | ≈737K–1.27M (Jul 2026; sources conflict, [GosuGamers](https://www.gosugamers.net/entertainment/news/78741-animal-hospital-becomes-roblox-s-latest-horror-sensation-here-s-everything-you-need-to-know), [ROLearn](https://rolearn.dev/case-studies/horror-multiplayer-viral-loop/)) | 20,474 | 2.60B | Anomaly job plus a four-player party. Faded as players exhausted the anomalies; updates still bring it back on to trending lists |
| [Scary Shawarma Kiosk: the ANOMALY](https://www.roblox.com/games/137826330724902) | 192K (undated, [Rotrends](https://rotrends.com/game/8539298853)) | 9,321 | 1.36B | Meme setting plus anomaly. 85% of "shawarma" searchers played it ([Replay](https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next)) |
| [The Last Train [Anomaly]](https://www.roblox.com/games/135410206508285) | 42.3K ([Rotrends](https://rotrends.com/game/10778675848)) | 41,393 | 14.7M | Launched 23 Nov 2026. 14-minute average session, 76% rating |
| [Find The Anomaly](https://www.roblox.com/games/104950695908342) | 31.5K ([Rotrends](https://rotrends.com/game/10774254581)) | 9,310 | 67.6M | Seven-day average down 34% within weeks of its 1 Nov launch. 8.2-minute sessions |
| DONT SPLASH | 167K ([rblxstat](https://rblxstat.com/lists/record-breaking-roblox-games)) | 10.6K (6.3%) | 161.9M in about 17 days ([GGRecon](https://www.ggrecon.com/articles/fastest-growing-new-roblox-games-november-2026/)) | Monster hunts by noise, so every splash brings danger and blame. A novelty spike, then fast fade |
| [Hyper Realistic Ragdoll](https://www.roblox.com/games/101277003916102) | not fetched | 117,089 | 288.7M | Physics comedy. Created 29 Oct 2026 |
| [Ragdoll Soccer](https://www.roblox.com/games/106931373443671) | 87.9K ([rblxstat](https://rblxstat.com/lists/record-breaking-roblox-games)) | 47,484 (54%) | 232.0M | Physics sport with round-based replay. Held up for 10 weeks |
| Illegal Soccer / Roburbia | 77.2K / 154K ([rblxstat](https://rblxstat.com/lists/record-breaking-roblox-games)) | 34.6K / 130.1K | not found | Sport and roleplay. Held 45–84% of their record for 6–7 months |
| [DON'T TRUST YOUR FRIENDS [SKINWALKER]](https://rowatcher.com/games/10773898062/don-t-trust-your-friends-skinwalker) | 65.5K (Dec 2026) | 46.8K | 31.2M | A monster imitates friends' voices. It already owns the "mimic" twist |

**Observed.** Measured by rblxstat in its own tracking window, about 30 of the roughly 50 games launched in 2026 that reached its top 100 are now **below 5% of their record**. The ones holding 45–85% for two months or more are roleplay, physics sports, and a few social or comedy titles ([rblxstat](https://rblxstat.com/lists/record-breaking-roblox-games)).

ROLearn tracked new games that peaked above 10,000 CCU. Their median kept **34% / 8% / 3%** of peak after 14, 30 and 60 days ([ROLearn](https://rolearn.dev/case-studies/tiktok-roblox-viral-growth-case-study/)).

*Interpretation:*
- "Verb + object + for animals/eggs" spike machines are a lottery ticket, not a business.
- Session-based social formats (rounds, co-op, sport, roleplay) hold far better at lower peaks.
- Survivorship caveat: games that never reached about 75,000 CCU are invisible in these lists, so the real failure rate is higher.

**Revenue: modelled only.** No developer of these hits has published revenue. The third-party estimates for Steal a Brainrot today are $1.4M–$4.4M a month and disagree by about 3x ([GreyJournal](https://greyjournal.net/hustle/how-much-does-steal-a-brainrot-make/)). The research found no credible revenue estimate for any 2026 indie game.

### Saturated versus underserved: where a small developer can still win

| Niche | Demand evidence | Saturation | Verdict |
|---|---|---|---|
| Steal / grow / brainrot | Largest on the platform | In 105 "Steal a ___" games, the leader held about 92% of players; #2 had about 1,000 (9 Jun 2026, [RoWatcher](https://rowatcher.com/news/105-games-cloned-steal-a-one-holds-92-of-the-players)). Lawsuits against imitators ([The Star](https://www.thestar.com.my/tech/tech-news/2026/03/25/robloxs-hit-game-steal-a-brainrot-battles-its-many-imitators)) | Closed |
| Fishing / digging | Fisch about 195K, Fish It! about 90K | Late dig clones sit in double or triple digits | Closed for solo developers |
| Anomaly / spot-the-change | Horror searches +24%; anomaly games in top launch slots for Nov–Dec 2026 | ≥34 anomaly-titled games holding about 123K CCU in a search sample ([Roblox search API](https://apis.roblox.com/search-api/omni-search?searchQuery=anomaly)). Leader is about 41K and new; bare corridor clones have about 250 CCU | **Hot, no leader; needs a real twist** |
| Ragdoll / physics comedy | Physics sandbox grew 6.3x May→Nov ([ROLearn](https://rolearn.dev/trend-reports/emerging-roblox-game-genres-q2-2026/)) | New game names containing "ragdoll" went 1 → 258 from Aug to Nov 2026 | Window closing |
| Co-op carrying / moving | R.E.P.O.'s piano moment ([PC Gamer](https://pcgamer.com/games/horror/repo-is-fun-lethal-company-creator-recants-their-criticism-of-the-new-co-op-horror-game-after-trying-to-move-a-grand-piano-through-a-mansion)); Clean the Library peaked at 83.6K ([Kotaku](https://kotaku.com/more-people-are-playing-meccha-chameleon-knock-offs-than-the-original-hit-steam-game-as-the-roblox-clone-machine-goes-into-overdrive-2000715371)) | No leader; existing attempts are tiny | Open, but unproven on Roblox |
| Co-op cooking chaos | Cooking Chaos rated 98% ([Roblox](https://www.roblox.com/games/115585193927985)) | Best pure example has 249 CCU (peak 2.1K) | Open but low ceiling |
| Social deduction | MM2 at 393.8K ([RoWatcher](https://rowatcher.com/games/66654135/murder-mystery-2)) | Dominated by MM2 | Closed |
| Prop hunt / paint-and-hide | Paint clones reached tens of thousands of players in July 2026 ([Kotaku](https://kotaku.com/more-people-are-playing-meccha-chameleon-knock-offs-than-the-original-hit-steam-game-as-the-roblox-clone-machine-goes-into-overdrive-2000715371)) | Clone rush already passed | Late |
| Sports / racing, strategy, board, quiz | Sports +161%, strategy +83%, quiz 3.1x ([ROLearn](https://rolearn.dev/trend-reports/emerging-roblox-game-genres-q2-2026/)) | No single dominant game | Directional opening |
| Disaster rounds | Natural Disaster Survival at 10.9K | Straight clones sit at 8–700. Twists do better: Flood a House 10.7K ([Roblox](https://www.roblox.com/games/137903283126131)), Reverse Tower Defense 47.9K ([Roblox](https://www.roblox.com/games/97517793711454)) | Only inverted or player-driven twists |

Two constraints shape every genre choice:
- **Drawing and hangout games lose young players.** Games with free-form drawing or social-hangout features are barred from Roblox's Kids (5–8) and Select (9–15) accounts ([Roblox Newsroom](https://about.roblox.com/newsroom/2026/06/age-based-roblox-kids-and-select-accounts-now-globally-available)).
- **Steam-hit copies attract backlash.** Copies of Steam hits arrive within weeks. Copying PEAK produced a public backlash from its developers ([PC Gamer](https://www.pcgamer.com/games/action/peak-dev-would-rather-you-pirate-peak-than-play-a-microtransaction-roblox-slop-ripoff/)).

*Interpretation:* defensibility has to come from a mechanic that produces its own content and its own social moments, not from picking a trending tag.

### Discovery rewards first-minute clarity, return days and friends, not long sessions

**Observed.** Since 15 June 2026, Recommended For You ranks games using these signals ([Creator Docs – Discovery](https://create.roblox.com/docs/en-us/discovery.md)):
- **Most important:** play-through rate; first-play bounce, measured in under-60-second and 61–180-second buckets; play days per user at day 1, days 2–7 and days 8–28; and playtime, **capped at 60 minutes per user per day**.
- **Important:** intentional co-play days, qualified sessions, spend days and Robux spent.

Only players who arrived from Recommended For You count toward ranking. Traffic from ads, search, friends and social media can only speed up the initial test cohort. Every Home thumbnail must accurately reflect the game ([Creator Docs – Discovery](https://create.roblox.com/docs/en-us/discovery.md)).

**New games launch to 16+ only.** To unlock Kids/Select accounts, a game needs ([Creator Docs](https://create.roblox.com/docs/production/publishing/kids-and-select); [DevForum](https://devforum.roblox.com/t/a-simpler-path-to-publish-plus-invite-early-testers/4930524)):
- **100 unique plays from "highly engaged" age-checked players within 60 days.** The threshold was lowered from 250 on 19 Nov 2026.
- An ID-verified creator account with two-step verification.
- Either a refundable fee or two consecutive months of Roblox Plus.
- A rating of Minimal, Mild or Moderate.

**Benchmarks.** GameAnalytics' 2025 data for large games puts day-1 retention at a median of about 8–11% (top 10%: 12–19%) and day-7 at about 1–2% (top 10%: 2–6%). Retention rises with session length up to about 25 minutes ([GameAnalytics](https://www.gameanalytics.com/cn/reports/2025-roblox-report)).

*Interpretation:* the winning design must do three things:
- Make sense in under 60 seconds.
- Give a reason to return on days 2–28.
- Be visibly better with friends.

A 60-minute grind earns no ranking credit beyond the cap.

### Multiplayer clip engines: blame, reveal and shared panic

**Observed.**
- **Theft and visible loss** drove Steal a Brainrot's clips ([The Star](https://www.thestar.com.my/tech/tech-news/2026/03/25/robloxs-hit-game-steal-a-brainrot-battles-its-many-imitators)).
- **Co-op anomaly games** let friends "debate suspicious changes together" ([ComicBook.com](https://comicbook.com/gaming/news/robloxs-next-big-horror-trend-has-players-searching-for-anomalies-and-some-are-seriously-scary/)).
- **Noise-as-threat** (DONT SPLASH) makes one player's mistake everyone's problem ([RoTrends](https://www.rotrends.com/game/10771421858/DONT-SPLASH)).
- **Off-Roblox "friendslop" hits** rely on physics, proximity voice and being worse alone ([Wikipedia](https://en.wikipedia.org/wiki/Friendslop)).

**Voice is gated.** Chat and voice require an age check. Users are placed in six age bands and can mostly only talk within or next to their own band ([Roblox Newsroom](https://about.roblox.com/newsroom/2025/11/roblox-requires-age-checks-limits-minor-and-adult-chat)). Moments (in-app clips) is restricted to age-checked 16+ users ([Roblox Newsroom](https://about.roblox.com/newsroom/2026/07/moments-new-homepage-unlocks-gaming-for-all)).

**YouTube is the main discovery channel.** It is used for discovery by 50% of Roblox players aged 10–15 and 43% of those 16+ ([GameDev Reports/Newzoo](https://gamedevreports.substack.com/p/newzoo-and-geeiq-the-roblox-audience)). The research found **no documented 2026 case of a single video making a small game a hit** ([ROLearn](https://rolearn.dev/case-studies/tiktok-roblox-viral-growth-case-study/)).

*Interpretation:* the best clip is a **reveal with a scoreboard of who was wrong**. It reads without sound, works without voice, and doubles as a "can you spot it?" challenge for viewers.

### Monetization that fits the 2026 rules

**Observed.**
- **Paid random items** need numeric odds shown before purchase, a benefit from every outcome, and PolicyService gating. They are restricted in the UK, Australia, Belgium, the Netherlands and Brazil ([DevForum](https://devforum.roblox.com/t/clarifying-requirements-for-paid-random-items/4654622)).
- **Feed-and-reward loops are blocked for young accounts.** After the Steal An Egg "Reels" backlash, Roblox blocked games that combine a media feed or autoplay with rewards for watching from Kids/Select accounts ([Tweaktown](https://www.tweaktown.com/news/113316/roblox-cracks-down-on-games-that-reward-players-for-doomscrolling/index.html)).
- **Roblox Plus prompts pay creators.** A game earns 250 Robux a month for up to three months per subscriber it acquires ([Creator Docs](https://create.roblox.com/docs/production/monetization/roblox-plus)). Plus subscribers average 7x the Robux spend ([shareholder letter](https://www.sec.gov/Archives/edgar/data/0001315098/000162828026068235/ex991-q32026earningsshar.htm)).
- **US 18+ spend pays 42% more,** at $0.0054 per Robux, in R15-avatar games ([Roblox Newsroom](https://about.roblox.com/newsroom/2026/04/roblox-fuels-high-fidelity-games-over-18-players-increases-qualifying-devex-rate-42)).
- **Rewarded Video is native-only** and reportedly open to games with 2,000+ monthly visitors, excluding games with free-form user creation. The threshold is unverified, from a search snippet ([DevForum](https://devforum.roblox.com/t/rewarded-video-ads-are-now-available-to-all-ads-eligible-creators/4063278)).
- **Pay-to-win launches get punished.** Bizarre Lineage's 100,000-Robux pass drew backlash ([Sixstoreys](https://sixstoreys.com/bizarre-lineage-roblox-drama-explained/)).

*Interpretation:* the safe stack for a solo developer is:
- cosmetic passes and developer products;
- private servers;
- a Plus prompt;
- opt-in Rewarded Video that is never a gate;
- no paid random items at all.

## Ten concepts and scores

**Scoring method.** Weights: viral 20, replayability/retention 20, development feasibility 20, market opportunity 15, monetization 15, multiplayer 10. These are judgment-based estimates against the evidence above, not measured probabilities.

| Rank | Concept | Viral /20 | Replay /20 | Feasibility /20 | Market /15 | Monetization /15 | Multiplayer /10 | **Total /100** |
|---|---|---|---|---|---|---|---|---|
| 1 | Something's Off (social anomaly + Swap Shift) | 16 | 15 | 15 | 11 | 9 | 9 | **75** |
| 2 | Handle With Care (co-op fragile-object moving) | 17 | 13 | 10 | 12 | 9 | 10 | **71** |
| 3 | Pick Your Doom (player-drafted hazard rounds) | 14 | 14 | 12 | 9 | 9 | 8 | **66** |
| 4 | Launch Lane (ragdoll human bowling) | 17 | 10 | 13 | 7 | 10 | 8 | **65** |
| 5 | Quiet Hours (shared-noise stealth co-op) | 15 | 11 | 12 | 8 | 8 | 9 | **63** |
| 6 | Be the Haunt (1-vs-all night shift) | 14 | 13 | 9 | 6 | 11 | 7 | **60** |
| 7 | Lock Up Before Dark (one-night cabin defence) | 12 | 12 | 9 | 8 | 9 | 9 | **59** |
| 8 | Two Brains, One Body (shared-control duo obby) | 14 | 8 | 12 | 9 | 7 | 8 | **58** |
| 9 | Fact or Cap (bluff-quiz party) | 8 | 10 | 17 | 10 | 5 | 7 | **57** |
| 10 | Kick a Present for Pets (trend-chaser) | 15 | 4 | 17 | 3 | 10 | 4 | **53** |

### 1. Something's Off — 75/100

**The game**
- **Pitch:** a museum night-shift anomaly game where your group votes with its feet, through a red or green door, on whether anything changed. In Swap Shift, the change was made by one of your friends.
- **Core loop:**
  - Walk a four-room gallery loop (about 60–75 seconds).
  - Tap any exhibit you suspect to place a sticky-note tag everyone can see.
  - Walk through the RED "report" or GREEN "all clear" door; the majority decides.
  - A reveal shows what changed and who tagged it.
  - Six correct loops reach 6 AM; three wrong calls end the shift.
  - Results screen, then "Play again" or Swap Shift.
- **First 30 seconds:** a single card ("Something changed? RED. Nothing changed? GREEN. Six right = sunrise"). Then a guided walk through the normal gallery, and a deliberately obvious anomaly on loop 2 so every player gets an early "I saw it".
- **Why session 2 differs:**
  - The server favours anomalies nobody in the lobby has logged yet.
  - A daily seeded shift lets you compare results with friends.
  - Swap Shift makes the content human-made and different every time.
- **Memorable moments:** a 3–1 vote where the lone dissenter was right; a curator flipping the skeleton to face the wall and three friends walking past it twice; a whole lobby tagging the wrong vase.
- **Friends:** votes turn into arguments, and Swap Shift needs at least two players. Solo play still works, so there is no cold-start dead lobby.
- **Progression:**
  - Guard rank unlocks cosmetics and new gallery wings.
  - A logbook of discovered anomalies shows silhouettes of ones you haven't found.
- **Launch content:** one wing of four rooms, 40 anomalies built from about 25 props, 6 Swap Shift transforms and 10 cosmetics.
- **Monetization:** cosmetic uniforms, tag and stamp styles, private servers, a Plus prompt, and opt-in Rewarded Video for a cosmetic token.

**Competition and feasibility**
- **Closest competitors:**
  - [The Last Train](https://www.roblox.com/games/135410206508285), 41K CCU
  - [Animal Hospital (Anomaly)](https://www.roblox.com/games/78515283254292), 20K CCU, four-player party
  - [Find The Anomaly](https://www.roblox.com/games/104950695908342), 9.3K CCU
  - [Spot and Mark!](https://www.roblox.com/games/114122724051462), 5.1K CCU, spot-the-difference
  - [Airport Security (Anomaly)](https://www.roblox.com/games/108334808788078), multiplayer
  - [Observation Duty [5 PLAYERS]](https://www.roblox.com/games/7316593979), 5 CCU
- **Premise exists:** yes, widely.
- **Dominated:** no. The leader is a month old.
- **Differentiator substantial:** yes. Group voting plus player-planted anomalies changes who creates the content. The team found none in its samples, but the search API returns only about 10 games per query.
- **Demand evidence:** strong (horror searches +24%, shawarma's 56M searches).
- **Small map and few assets:** yes.
- **Expensive systems:** none. A data-driven anomaly registry, vote triggers and a round state machine are standard work.
- **Specific reason to choose it:** it is the only concept that pairs a hot, leaderless niche with a renewable content source. It also suits the 16+ launch audience, needs no voice, and can stay "Mild".
- **Difficulty:** low–medium.
- **Major risks:**
  - Genre churn.
  - Copying of the twist.
  - Anomalies that are unfair or too obscure. Several Nov–Dec 2026 spot-the-difference entries rate only 41–47% (Roblox search-API snapshot, 23 Dec 2026, e.g. [2 Player Spot The Differences](https://www.roblox.com/games/81834887643726) at 73%).
  - Voting slowing down the tension.

**Score:** viral 16, because the reveal is a natural clip and a "can you spot it?" challenge for viewers. Replay 15, because players generate content, which offsets the genre's exhaustion problem. Feasibility 15. Market 11: open but crowded and fast-copied. Monetization 9: cosmetic-only in a non-economy game is moderate. Multiplayer 9.

### 2. Handle With Care — 71/100

**The game**
- **Pitch:** one to four movers have three minutes to get a grand piano, a sloshing aquarium or a five-tier cake out of a randomly assembled house and into the truck.
- **Core loop:**
  - Pick a job.
  - Grab the item's handles and steer it round stairs, doors and hazards.
  - Load the truck. Pay depends on damage.
  - Unlock new items and districts.
- **First 30 seconds:** you spawn at the truck, a prompt says "Hold E / tap to grab", and you carry a small box. Then the piano appears.
- **Why session 2 differs:** houses are assembled from room modules, and each item behaves differently (wobble, slosh, weight).
- **Memorable moments:** the piano tobogganing down the stairs; a cake toppling at the truck ramp; carrying the couch through a window because the door was too narrow.
- **Friends:** each handle is one person. A solo hand-truck keeps it playable alone.
- **Progression:** crew rank, item roster and house districts.
- **Launch content:** six room modules, five items, three hazards (pet, sprinkler, wet floor) and one truck.
- **Monetization:** cosmetic overalls, truck paint, dolly skins and private servers.

**Competition and feasibility**
- **Closest competitors:**
  - [Moving Out!](https://www.roblox.com/games/79948106719663), 36 CCU
  - [Clear The House [CHAOS MODE]](https://www.roblox.com/games/92796422438315), 1,354 CCU
  - [Carry the Glass Together](https://www.roblox.com/games/81734857983173), stats unverified
  - [Cooking Chaos](https://www.roblox.com/games/115585193927985), 249 CCU, a co-op chaos analogue
- **Premise exists:** in small forms.
- **Dominated:** no.
- **Differentiator substantial:** moderately. Comedy physics on one heavy hero object is the twist.
- **Demand evidence:** strong off Roblox (R.E.P.O.'s piano moment, Moving Out). Weak on Roblox.
- **Small map:** yes.
- **Expensive systems:** several players holding one physics object. On Roblox, one player's client controls a joined assembly's physics, so the other players get input lag ([DevForum](https://devforum.roblox.com/t/rope-constraints-causing-input-lag-between-2-players/3045299)). Server-simulated carrying is the likely workaround; that is an inference.
- **Specific reason to choose it:** it is the emptiest niche found, with a universally readable clip.
- **Risks:**
  - Networking feel.
  - Mobile controls.
  - "Packed with frustration" precision design, as Game Informer described Moving Out ([Game Informer](https://www.gameinformer.com/review/moving-out/moving-out-review-packed-with-frustration)).
  - The fact that every Roblox attempt so far is small.

**Score:** viral 17, the best clip of the ten. Feasibility only 10. Market 12, because emptiness might mean there is a ceiling rather than an opportunity.

### 3. Pick Your Doom — 66/100

**The game**
- **Pitch:** each round, every player secretly plays one hazard card, then everyone has to survive the combination together.
- **Core loop:**
  - Get dealt three cards and choose one in secret.
  - A slot-machine-style reveal shows the combined round, for example "Floor is soap + bouncing cows + gravity flips every 10 s". This is a visual reveal, not a purchase.
  - Survive 60 seconds.
  - Card owners earn points for every player their card eliminates; survivors earn points for staying alive.
  - Five rounds make a match.
- **First 30 seconds:** you join a round already running as a survivor. The draft starts at the next round, so new players learn by dodging first.
- **Why session 2 differs:** 30 cards produce thousands of combinations. Unlocking new cards changes the meta.
- **Memorable moments:** someone's own card killing them; three "low gravity" cards stacking into players floating off the map.
- **Friends:** you can scheme against each other. The game needs about six or more players for good chaos.
- **Progression:** a collection of unlockable cards (earned in play only, never paid random packs) and card mastery.
- **Launch content:** one arena of a back garden plus a house, 25 cards and a round system.
- **Monetization:** cosmetic card backs, elimination effects and private servers. Never sell cards, which would be pay-to-win.

**Competition and feasibility**
- **Closest competitors:**
  - [Survive Your Ideas](https://www.roblox.com/games/77900175935766), 6.2K CCU, now 5.7% of its 108K record
  - [Natural Disaster Survival](https://www.roblox.com/games/189707), 10.9K CCU
  - [Flood a House](https://www.roblox.com/games/137903283126131), 10.7K CCU
  - [What If Disasters](https://www.roblox.com/games/109440485612336), 1.5K CCU
  - [Be a Natural Disaster](https://www.roblox.com/games/140538924317051), 325 CCU, 66% rating
- **Premise exists:** yes.
- **Dominated:** the classic format is owned by NDS. Player-authored hazards are contested by Survive Your Ideas.
- **Differentiator substantial:** the secret draft and the owner-scoring are new, but close to Survive Your Ideas.
- **Demand evidence:** moderate. Twists do launch to thousands of players.
- **Small map:** yes.
- **Expensive systems:** hazard interactions, physics load on mobile, and testing every combination.

**Score:** replay is strong at 14. Market is weak at 9, because the closest analogue spiked and collapsed.

### 4. Launch Lane — 65/100

**The game**
- **Pitch:** a team party sport. You slingshot a ragdolled teammate down a bowling lane full of giant pins, ramps and fans.
- **Core loop:** pick the launcher and the "ball" → aim and set power → ragdoll flight → score pins and style → two teams play five frames.
- **First 30 seconds:** you get launched first. The game shows the fun before asking you to understand anything.
- **Why session 2 differs:** rotating lane layouts and modifiers. The game is thin beyond that.
- **Memorable moments:** a strike achieved by bouncing off the ceiling fan; launching your friend into the void.
- **Friends:** team rivalry. Solo players queue into public teams.
- **Progression:** cosmetic trails, ball suits and lane unlocks.
- **Launch content:** three lanes, a launcher, ragdoll setup and scoring.
- **Monetization:** cosmetic trails, impact effects and private servers. This suits cosmetics because the player avatar is the object being watched.

**Competition and feasibility**
- **Closest competitors:**
  - [Hyper Realistic Ragdoll](https://www.roblox.com/games/101277003916102), 117K CCU
  - [Fling Things and People](https://www.roblox.com/games/6961824067), 52K CCU
  - [Ragdoll Soccer](https://www.roblox.com/games/106931373443671), 47K CCU
  - [Slap Battles](https://www.roblox.com/games/6403373529), 7.9K CCU
- **Premise exists:** the ragdoll part does.
- **Dominated:** being crowded fast; "ragdoll" game names went from 1 to 258 between Aug and Nov 2026 ([ROLearn](https://rolearn.dev/trend-reports/emerging-roblox-game-genres-q2-2026/)).
- **Differentiator substantial:** modest.
- **Demand evidence:** strong.
- **Expensive systems:** ragdoll replication, preventing fling abuse, and server load.
- **Risk:** physics sports do hold players (Ragdoll Soccer is at 54% of its record), but this game lands at the tail end of a clone wave.

**Score:** viral 17, but replay 10 and market 7.

### 5. Quiet Hours — 63/100

**The game**
- **Pitch:** two to six friends sneak through a sleeping giant's house to take back their shrunken belongings. Every bump fills one shared noise meter, and a "who made that noise" ticker names the culprit.
- **Core loop:** route through rooms → grab items → avoid squeaky floors and wobbly stacks → escape before the meter fills. If it fills, the giant wakes and there is a simple scripted chase.
- **First 30 seconds:** you knock over a cup in a tutorial room and watch the meter jump.
- **Why session 2 differs:** item positions and squeak tiles are randomised.
- **Memorable moments:** the ticker reading "[friend] knocked over the lamp" right before the giant wakes.
- **Friends:** blame and comedy. Solo is tense but quieter.
- **Progression:** heist tiers and cosmetic hats.
- **Launch content:** one house of four rooms, a noise system and a basic giant routine.
- **Monetization:** cosmetics and private servers.

**Competition and feasibility**
- **Closest competitors:**
  - [DONT SPLASH](https://www.rotrends.com/game/10771421858/DONT-SPLASH), from 167K down to 10.6K CCU
  - [Survive Overnight in a Mega Store](https://www.roblox.com/games/127380660530951), about 5K CCU
- **Premise exists:** yes. DONT SPLASH made noise the threat, and its lookalikes followed.
- **Dominated:** no, but faded quickly.
- **Differentiator substantial:** the blame ticker is small.
- **Demand evidence:** a sharp spike, then decay.
- **Expensive systems:** a chase AI, even a simple one.
- **Risk:** this is DONT SPLASH's arc with less novelty.

**Score:** good on co-op (9), weak on market (8) and retention (11).

### 6. Be the Haunt — 60/100

**The game**
- **Pitch:** a 1-vs-all game. One player is the ghost possessing objects in a closing-time shop; the rest must finish closing tasks and get out.
- **Core loop:** the crew does tasks while the ghost spends "fright energy" to possess objects. Rounds last 5 minutes and the ghost role rotates.
- **First 30 seconds:** new players always start as crew.
- **Why session 2 differs:** you play the other role. There is also a set of ghost kits.
- **Memorable moments:** a possessed mannequin following a crew member.
- **Friends:** needs five or more players, which is a cold-start risk.
- **Progression:** ghost kits and crew perks (keep them cosmetic or sidegrade only).
- **Launch content:** one shop, 8 tasks, 1 ghost kit.
- **Monetization:** monster and ghost skins. These are proven sellers in asymmetric games, hence monetization 11.

**Competition and feasibility**
- **Closest competitors:**
  - [Flee the Facility](https://rowatcher.com/games/372226183/flee-the-facility), 19.1K CCU
  - Forsaken, Evade and Dandy's World, 58.7K–130.9K CCU ([RoWatcher list](https://rowatcher.com/games/66654135/murder-mystery-2))
  - [Be a Natural Disaster](https://www.roblox.com/games/140538924317051), a failed role-swap at 325 CCU
- **Premise exists:** yes.
- **Dominated:** yes, by mature incumbents.
- **Differentiator substantial:** possessing objects is thin.
- **Expensive systems:** balancing and matchmaking.

**Score:** market 6. This lane is owned.

### 7. Lock Up Before Dark — 59/100

**The game**
- **Pitch:** five minutes of daylight to barricade a randomised cabin, then one night of something trying to get in.
- **Core loop:** gather planks → board windows → fix the generator → defend weak points as the night escalates. Rounds last about 10 minutes.
- **First 30 seconds:** you board up one window with a prompt.
- **Why session 2 differs:** cabin layout and the night's threat pattern are randomised.
- **Memorable moments:** the last plank going up as a hand comes through the window.
- **Friends:** a natural division of labour.
- **Progression:** tools and cabins.
- **Launch content:** one cabin kit, one threat, a repair system.
- **Monetization:** cosmetics and private servers.

**Competition and feasibility**
- **Closest competitors:**
  - [Stay the Night](https://www.roblox.com/games/93349291960708), 12.4K CCU
  - [STAY INSIDE!](https://www.roblox.com/games/94495283121683), 3.3K CCU
  - [99 Nights in the Forest](https://www.roblox.com/games/79546208627805), 258K CCU
- **Premise exists:** yes.
- **Dominated:** by 99 Nights. Direct clones of it sit at 18–320 CCU.
- **Differentiator substantial:** single-night scope only.
- **Expensive systems:** enemy AI plus a building system. This is the most systems-heavy concept for a solo developer.

**Score:** feasibility 9, market 8.

### 8. Two Brains, One Body — 58/100

**The game**
- **Pitch:** two players share one character, one steering the legs and one jumping and grabbing, through a 20-stage comedy obby.
- **Core loop:** stage → fail → swap roles → checkpoint.
- **First 30 seconds:** the split is shown with two coloured halves of the body.
- **Why session 2 differs:** barely. Stages are hand-authored and finite.
- **Memorable moments:** blame-falls.
- **Friends:** required. Random pairing has to fill in for solo players.
- **Progression:** stage count and skins.
- **Launch content:** 20 stages.
- **Monetization:** skips (which edge towards selling relief from frustration) and cosmetics.

**Competition and feasibility**
- **Closest competitors:**
  - [Bibi & Didi Obby](https://www.roblox.com/games/127211126316775), 4.2K CCU
  - [Monke Duo](https://www.roblox.com/games/140191011329149), 3.2K CCU
  - [Push the Patient](https://www.roblox.com/games/94227180343187), 2.7K CCU
  - [Teamwork Puzzles](https://www.roblox.com/games/13184713709), 52% rating
  - [Chained](https://rowatcher.com/games/6215464786/upd-chained-2-player-obby), from 41.8K down to about 2K CCU
- **Market:** duo obbies are a steady 2–4K CCU niche, a low-variance but low-ceiling option.
- **Expensive systems:** the second player's input reaches the character through the server, the same latency problem the rope-constraint threads describe ([DevForum](https://devforum.roblox.com/t/chaining-players-together-in-be-a-cool-giraff-devlog-1/4293450)).

**Score:** replay 8 is fatal.

### 9. Fact or Cap — 57/100

**The game**
- **Pitch:** a six-player quiz. Each question shows four statements and one is false ("cap"). Each round a rotating "Capper" chooses which of three pre-written fakes to slip in, and players bet confidence chips.
- **Core loop:** question → pick → bet → reveal, over 10 questions.
- **First 30 seconds:** instantly clear.
- **Why session 2 differs:** new question packs.
- **Memorable moments:** small and private. The clips are weak.
- **Friends:** bluffing against people you know.
- **Progression:** titles.
- **Launch content:** 300 questions.
- **Monetization:** cosmetic podiums. Weak.

**Competition and feasibility**
- **Closest competitors:** no specific quiz competitor was verified. The quiz sub-genre grew 12K → 37K CCU and board/card 7K → 33K ([ROLearn](https://rolearn.dev/trend-reports/emerging-roblox-game-genres-q2-2026/)). [Guess the Slapper](https://www.roblox.com/games/106683702021527), 5.1K CCU at a 69% rating, shows guessing party games can draw a crowd.
- **Feasibility:** the easiest build (17), with no free-text input, avoiding moderation and free-form-creation issues.
- **Risks:** viral 8; question writing is constant labour; it is easy to clone.

**Score:** rejected despite feasibility.

### 10. Kick a Present for Pets — 53/100

**The game**
- **Pitch:** kick presents across a field; they land and hatch a pet; collect pets, rebirth, repeat.
- **Core loop:** kick → land → collect → upgrade kick power.
- **First 30 seconds:** perfect clarity.
- **Why session 2 differs:** it doesn't, beyond bigger numbers.
- **Memorable moments:** none.
- **Friends:** don't matter.
- **Progression:** stat inflation.
- **Launch content:** small.
- **Monetization:** high per-hour spend in this format. Any hatch purchased with Robux would be a paid random item, with all the compliance work that brings.

**Competition and feasibility**
- **Closest competitors:** Kick a Lucky Block, 1M+ peak down to 7.3K CCU; Throw Food For Animals, 2.5M down to 19.3K ([rblxstat](https://rblxstat.com/lists/record-breaking-roblox-games)); [Steal An Egg](https://www.roblox.com/games/107778070777162).
- **Premise exists:** in dozens of clones, roughly 30 of which collapsed below 5% of their record.
- **Specific reason to choose it:** only as a cheap lottery ticket.
- **Verdict:** rejected outright. It has the worst retention and market scores, and it fights studios with ad budgets plus the AI-built clones that reached the top 20 in Q3 ([shareholder letter](https://www.sec.gov/Archives/edgar/data/0001315098/000162828026068235/ex991-q32026earningsshar.htm)).

## Top three deep dives

### Something's Off (75)

**1. A 10-minute session**
- **0:00–0:15:** A 17-year-old player clicks a thumbnail showing a gallery with a statue looking over its shoulder and a red sticky note on it. They spawn in a staff room. One card explains the doors. Two big doors glow ahead.
- **0:15–0:45:** Loop 1 is the guided "baseline" walk through four rooms: portraits, sculpture court, natural history, gift shop. Nothing has changed. An arrow leads to the GREEN door, and the reveal says "All clear — correct."
- **0:45–1:30:** Loop 2 has a giant rubber duck on a pedestal. The player taps it, a sticky note appears, and they walk RED. The reveal stamps "Sharp Eye +2".
- **1:30–2:00:** The server is a public six-slot lobby. Three others are mid-shift, so the player joins them at the next loop boundary.
- **2:00–6:30:**
  - Loops 3–8 get steadily more subtle: a portrait's eyes are closed; the clock runs backwards; a bust has swapped places with its neighbour.
  - One loop splits 2–2. The tie goes to whoever tagged first, and the group is wrong: "Strike 1 of 3".
  - The reveal camera highlights the backwards clock that nobody tagged.
  - At 6 AM the shift is complete.
- **6:30–7:00:** Results show each player's Sharp Eye score, a "Walked right past it" award for the most-missed anomaly, and "+5 new logbook entries". The default button is "Play again".
- **7:00–10:00:** The lobby votes for Swap Shift. Each player gets 40 seconds alone in the gallery as Curator. Our player rotates a landscape painting 180° and swaps two fossils. The others walk through; two find the painting and nobody finds the fossils. The Curator scores 4. On exit, the Daily Shift card reads "Tonight: 4/6 — your friend got 5/6."

**2. Clip moment.** In Swap Shift, the Curator turns the dinosaur skeleton to face the wall. Three friends walk past it twice and vote GREEN both times. The reveal zooms in to a record-scratch sound with a tally reading "0/3 noticed".

**3. A 15-second Short**
- **0–2 s:** caption "my friends walked past THIS twice" over a first-person gallery walk.
- **2–9 s:** fast cuts of three avatars strolling past the skeleton.
- **9–12 s:** the reveal zoom and the 0/3 tally.
- **12–15 s:** freeze-frame on the "before" shot with "spot the other change? 👀". The second, unrevealed change makes the clip a comment-bait challenge.

The Short works muted, needs no voice, and the thumbnail reuses its frame, which matters because Home thumbnails must reflect the real game ([Creator Docs](https://create.roblox.com/docs/en-us/discovery.md)).

**4. Why players return tomorrow**
- **Daily Shift:** the same seeded anomalies for everyone that day, with a shareable result grid, giving a day-2 to day-28 reason to come back.
- **The logbook:** "47/60 found", with silhouettes of the missing ones.
- **Rank unlocks.**
- **Swap Shift rematches with the same friends.** Roblox says people come back "to connect and play with friends" ([Roblox Newsroom](https://about.roblox.com/newsroom/2026/07/moments-new-homepage-unlocks-gaming-for-all)).

**5. What makes it boring after 30 minutes**
- The same anomalies repeating.
- Memorising the baseline room.
- Voting becoming rote.
- Strangers making trivial or zero changes as Curator.
- AFK players stalling votes.

**6. How to prevent tedium**
- **Variety:**
  - Build anomalies from parameters (prop × transform × intensity) rather than one-off hand-built scenes.
  - Weight picks towards anomalies no one in the lobby has logged.
  - Run an hour-by-hour difficulty curve.
  - Rotate mutators such as "Blackout wing", "Fog" and "Mirror rooms".
- **Pacing:**
  - Cap the vote timer at 20 seconds once any player has voted, so AFK players can't stall it.
  - Keep shifts to 6–8 minutes so they end before fatigue.
- **Swap Shift rules:** require at least one change from the Curator, and allow the "no change" bluff once per match.
- **Content cadence:** a new wing every two weeks. Players accept chaptered content; Animal Hospital's update cadence was credited for its pull ([GosuGamers](https://www.gosugamers.net/entertainment/news/78741-animal-hospital-becomes-roblox-s-latest-horror-sensation-here-s-everything-you-need-to-know)).

**7. Minimal launch version**
- One wing (four rooms).
- 40 anomalies.
- Co-op shift for 1–6 players.
- Swap Shift with six transforms: rotate, swap, scale, recolour, hide, "face the player".
- Logbook, rank 1–20 and 10 cosmetics.
- Daily Shift.
- Private servers, two cosmetic passes and a Plus prompt.

**8. Realistic four-week feature list**

| Week | Features |
|---|---|
| 1 | Greybox loop, door votes, 15 anomalies, solo play |
| 2 | Multiplayer tags, reveal and scoring; analytics funnel; early-tester sessions |
| 3 | Swap Shift, art pass, 40 anomalies, logbook and rank |
| 4 | Daily Shift, monetization, thumbnails, public launch on a Friday, ads test |

**9. Reusable systems and assets**
- **Reused as-is:** the round state machine, vote doors, tag raycast, the data-driven anomaly registry, and profile data.
- **Re-skinned:** new wings (hotel, office, aquarium) re-skin the modular kit and add data rows.
- **Portable:** the same framework could power a later spin-off.

**10. Monetization with genuine value**
- **What to sell:**
  - Cosmetic guard uniforms (R15, to qualify for the higher payout on US 18+ spend).
  - Sticky-note and reveal-stamp styles that other players see.
  - Curator reveal effects.
  - Private servers for friend groups.
  - A Plus prompt.
  - Opt-in Rewarded Video for one cosmetic token a day.
- **What never to sell:**
  - Hints, which would undermine both co-op honesty and the Daily Shift leaderboard.
  - Paid wings in the MVP, which would split lobbies.
  - Random items.
  - Energy timers.
- **Rewarded Video check:** confirm that Swap Shift's fixed menu of transforms does not count as "free-form user creation" before enabling it. *Interpretation:* it should not.

**11. Bottlenecks**
- Tuning anomaly fairness: each anomaly's detection rate should sit between 25% and 85%.
- Keeping players in sync. The fix is to treat the door airlock as the sync point and reset the gallery only while it is empty.
- Tag precision on mobile.
- Making the Swap Shift UI usable on touch screens.
- The 100-engaged-plays evaluation for Kids/Select.

**12. Strongest argument against.** You would enter the hottest, fastest-churning horror sub-genre well into its boom. Animal Hospital lost over 96% of its July average in four months ([ROLearn](https://rolearn.dev/case-studies/horror-multiplayer-viral-loop/)). A studio can copy "vote doors plus friend curator" within weeks of it showing up in charts.

### Handle With Care (71)

**1. A 10-minute session**
- **0:00–0:30:** spawn at the truck and carry a box. A teammate joins the piano.
- **0:30–3:30:** Job 1, a two-storey house. The piano jams in a doorframe; you tilt it and it scrapes the wall (damage 12%). Down the stairs it gets away from you, slides and dents the floor (damage 40%). You load it at 2:58 and earn a two-star payout.
- **3:30–7:00:** Job 2 is a sloshing aquarium. Water spills when you turn too fast. The house's dog (a hazard) runs between your legs. You lose a fish and get three stars anyway.
- **7:00–10:00:** You unlock the cake. Two random players join. Four people on one cake makes a perfect, panicked ramp moment.

**2. Clip moment.** The piano rides the staircase like a sled, takes out the banister and stops one stud before the front door. "Damage 99%".

**3. A 15-second Short.** Slow-motion piano descent (0–8 s), the damage meter ticking up with each bump (8–12 s), and the payout screen reading "$3 tip" (12–15 s).

**4. Why return tomorrow.** A daily "client" with a special item, new districts, item mastery stars, and friends' crews.

**5. Boring after 30 minutes.** Houses feel samey, and the strict damage scoring turns into tedium.

**6. Prevent tedium.** Make it forgiving (damage only reduces the payout and never fails the job), and add a new item physics type each week.

**7. Minimal launch version.** Six room modules, five items, three hazards, a solo hand-truck, and crew rank.

**8. Four-week feature list**

| Week | Features |
|---|---|
| 1 | **Kill test:** multi-player carrying that feels good at 150 ms latency |
| 2 | House generator and damage model |
| 3 | Items, hazards and progression |
| 4 | Monetization and launch |

**9. Reusable.** The grab-and-carry physics system and the room generator.

**10. Monetization.** Cosmetic overalls, truck paints, dolly skins and private servers. Never sell "damage shields" or faster carrying.

**11. Bottlenecks**
- **Networking:** one client controls the physics of any joined assembly, so other carriers lag ([DevForum](https://devforum.roblox.com/t/rope-constraints-causing-input-lag-between-2-players/3045299)). No source confirms a lag-free fix for players pulling on each other ([DevForum](https://devforum.roblox.com/t/connecting-two-players-by-a-rope-constraint-without-input-delay/687473)).
- **Mobile:** steering on touch screens.

**12. Strongest argument against.** Every Roblox attempt at this format is small. The co-op chaos game with the best rating found tops out at 249 CCU (peak 2.1K), which suggests a ceiling rather than an opening.

### Pick Your Doom (66)

**1. A 10-minute session**
- **0:00–1:00:** You join mid-match as a survivor and dodge "rolling cheese wheels + low gravity".
- **1:00–1:20:** Round 2 is your first draft. You pick "Sticky floor" from three cards.
- **1:20–2:20:** The reveal combines your sticky floor with someone else's "Trampoline rain". Players get stuck, then launched. Your card eliminates four players: +4.
- **2:20–8:00:** Rounds 3–5 escalate. In round 5, "The floor is soup" combines with "Everyone is tiny".
- **8:00–10:00:** Results, a new card unlocked, and an immediate next match.

**2. Clip moment.** Three players all draft "low gravity", stack it to triple, and the whole lobby floats off the map while the card owners celebrate.

**3. A 15-second Short.** Fast reveal of three cards (0–3 s), the chaos (3–12 s), "who picked this?? 💀" (12–15 s).

**4. Why return tomorrow.** Card unlocks, a weekly "featured card", and leaderboards by card.

**5. Boring after 30 minutes.** Combinations that are visually similar, and dominant "safe" cards.

**6. Prevent tedium.** Ban dominant combinations, rotate the card pool weekly, and give cards rarity tiers (earned, never bought).

**7. Minimal launch version.** One arena, 25 cards, a five-round match.

**8. Four-week feature list**

| Week | Features |
|---|---|
| 1 | Round system plus 10 hazards |
| 2 | Draft and reveal UI, scoring |
| 3 | 25 cards, combination testing, unlock track |
| 4 | Monetization, mobile performance, launch |

**9. Reusable.** The hazard modules and the round system.

**10. Monetization.** Card-back skins, elimination emotes and private servers. Cards themselves stay play-earned.

**11. Bottlenecks.** Combinatorial bugs, physics performance with 12 players on phones, and balance.

**12. Strongest argument against.** Survive Your Ideas, the closest analogue, reached 108K and fell to 5.7% of that ([rblxstat](https://rblxstat.com/lists/record-breaking-roblox-games)). The "player-authored hazard" fantasy seems to burn out fast.

## Final recommendation

### Build Something's Off

**Concept.** A voice-free, chat-free social anomaly game set on a museum night shift:
- **Shift mode:** a co-op loop that works for one to six players.
- **Swap Shift:** friends take turns planting the anomalies.
- **Daily Shift:** a seeded run that gives everyone a reason to come back.

The tone is "eerie-funny" rather than gory. That keeps a Mild rating for later Kids/Select eligibility, and it matches Roblox's stated 2027 bet on "family game night" games ([Roblox Replay](https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next)).

**Name options:** Something's Off; Who Moved That?; After Hours Audit; Night Curator; Odd Exhibit. Search Roblox for collisions before choosing one. Avoid "Exit"/"8" naming and the "[Anomaly]" title template, because discovery reportedly penalises lookalike metadata ([RoWatcher](https://rowatcher.com/news/105-games-cloned-steal-a-one-holds-92-of-the-players)). Use a distinct name and put "anomaly" in the description, where semantic search can still find it.

**Core mechanics**
- **Door voting:** passing through a door is your vote. No vote UI is needed and it reads instantly.
- **Tagging:** tap an exhibit to drop a sticky note that everyone can see.
- **Reveal and score:** each reveal shows who was right.
- **Six correct loops win;** three strikes end the shift.
- **Swap Shift:** turn-based. The Curator gets 40 seconds and up to two changes from a fixed menu; finders score for correct doors and exact tags.

**Example loop.** Walk (60–75 s) → tag → vote at the door → reveal in the airlock corridor (5 s) → next loop. A shift is 6–8 minutes and a Swap Shift match is about 6–8 minutes for four players.

**Multiplayer design**
- **Lobbies:** six-player servers. Solo play is fully supported.
- **Joining mid-shift:** players join at the next loop boundary.
- **Friends:** an invite prompt after every result screen, plus cheap private servers.
- **Communication:** tags, door positions and four emotes ("point", "shrug", "no way", "I told you"). Add Roblox's pre-set Quick Words if and when they ship ([DevForum RDC26](https://devforum.roblox.com/t/rdc26-what-we-announced/4865880)).
- **No voice dependency at all.**
- **Friends in the same server unlock content together:** if any one of them has unlocked a wing, everyone in that server can play it. This pushes intentional co-play days, which is a named ranking signal.

**Progression**
- **Guard rank 1–30,** from XP for correct calls, exact tags and fooling others as Curator. It unlocks cosmetics and wings at a pace of about one wing per five ranks.
- **Logbook** of 60+ anomaly types with silhouettes.
- **Daily Shift streak.** Show it, but never punish a broken streak.

**Monetization (starting hypotheses; let Managed Pricing adjust)**

| Item | Starting price (Robux) |
|---|---|
| Cosmetic uniform bundles | 99–249 |
| Tag/stamp style pack | 79 |
| Curator reveal effects | 99 |
| Private server | Low monthly price |
| Roblox Plus prompt | — (250 Robux/month to the creator for up to three months per subscriber) |
| Opt-in Rewarded Video | Free (one cosmetic token a day) |

Later, consider an in-game Robux subscription ("Night Crew": monthly cosmetic rotation). No random items, hints, revives or paid wings.

**Minimal map layout**

| Area | Size (studs) | Contents |
|---|---|---|
| Staff room / spawn | ≈20×20 | Spawn point |
| Portrait Hall | ≈40×30 | 12 frames |
| Sculpture Court | ≈40×30 | 8 pedestals |
| Natural History | ≈40×30 | Skeleton, 3 cases, 1 diorama |
| Gift Shop corridor | ≈40×30 | Shelves, till |
| Decision Hall | — | RED and GREEN doors |
| Airlock corridor | — | Reveal screen; loops back to Portrait Hall |

The gallery is reset only while the airlock is occupied and the gallery is empty.

### Where this recommendation could be wrong

**The steelman for Handle With Care:**
- It has the better clip (viral 17 vs 16).
- It sits in a genuinely empty niche.
- It is not riding a hype cycle that may peak before launch.

If the anomaly genre visibly saturates before launch, the runner-up becomes the better bet, despite its networking risk. Saturation would show as a "vote" or "curator" anomaly game appearing in the charts, or as anomaly titles' 7-day averages falling across the board.

**Two other ways this could be wrong:**
- **Audience fit.** Roblox lists 18+ players' favourite genres as simulation, roleplay, survival, RPG, action and shooter, not puzzles ([Roblox Replay](https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next)). Anomaly games' recent hits do have teen appeal, but how they perform with the 16–17 launch cohort specifically is unverified.
- **Voting may kill tension.** If the playtest shows that voting makes loops feel slower than solo anomaly games, cut it to "any player can call RED" with a team-wide penalty.

The validation gates below exist to catch these failures cheaply.

## MVP development plan

### Required models, animations, UI and scripts

| Category | MVP items |
|---|---|
| Models | Modular museum kit (≈25 pieces: walls, arches, floors, benches, ropes, signage); ≈25 exhibit props (paintings as original image textures, 8 busts/statues, skeleton, 3 display cases, clock, vases, gift-shop items); 2 vote doors; airlock screen. Check the licence of any Creator Store asset |
| Animations and tweens | Point/tag, door "stamp", shrug, celebrate, 4 emotes; tweened anomaly motions (statue head turn, light flicker, painting texture swap); reveal camera path |
| UI | One-card onboarding; strike clock (12–6 AM); tag markers; vote countdown; reveal panel ("who tagged what"); results screen with **Play again** as the default button; Daily Shift card with shareable grid; Swap Shift menu (6 large touch buttons); logbook; rank bar; shop; invite prompt |
| Server scripts | MatchController (lobby → shift → results state machine); ShiftDirector (anomaly selection, unseen weighting, difficulty curve, daily seed); AnomalyService (apply/revert data-driven transforms); VoteService (door triggers, tally, tie-break, AFK timer); TagService (validate client raycasts); CuratorService (turn order, change limits, timer); ScoreService; profile/DataStore (rank, logbook, cosmetics, daily result); MonetizationService (passes, products, Plus prompt with server-side `HasRobloxSubscription` check, per [Creator Docs](https://create.roblox.com/docs/production/monetization/roblox-plus)); analytics funnel events |
| Client scripts | TutorialController; TagController (mobile-friendly tap radius); CuratorUI; RevealController; HUD; Results/Shop/Logbook UI |
| Data modules | AnomalyDefs (prop, transform, intensity, difficulty, room); TransformTypes; Config |

### Prioritized plan with gates

| Days | Build | Gate before continuing |
|---|---|---|
| 1–3 | Greybox four rooms, airlock, doors, 12 anomalies, solo shift, one-card tutorial | 5 friends unprompted: do they understand within the first loop? |
| 4–7 | Multiplayer votes, tags, reveal, scoring; analytics funnel (spawn → first loop → first vote → first reveal → shift end → play again); Swap Shift with 3 transforms | Early-tester sessions (up to 10 age-checked testers, [DevForum](https://devforum.roblox.com/t/a-simpler-path-to-publish-plus-invite-early-testers/4930524)) pass H1–H3 below |
| 8–12 | Public "playtest" release, 2 thumbnails taken from real gameplay, $50–150 sponsored-ads test Fri–Sun | **Validation gate** (see below) |
| 13–18 | Art pass, 40 anomalies, 6 transforms, fairness tuning from per-anomaly detection data, logbook, rank | Each anomaly's detection rate is 25–85% |
| 19–24 | Daily Shift, cosmetics, private servers, Plus prompt, mobile UX pass, R15 check | Mobile completion rate within 10 points of desktop |
| 25–28 | Full Mild maturity questionnaire, launch on a Friday, Short clips, second wing ready to ship in week 2 | — |

Launch on a weekend. Games averaging 2,000+ players ran 1.18–1.20x their average on Saturdays and Sundays ([ROLearn](https://rolearn.dev/case-studies/tiktok-roblox-viral-growth-case-study/)).

**Kids/Select:** apply for evaluation after launch. Budget for the ID-verified creator account with two-step verification, plus either the refundable fee or two months of Plus ([Creator Docs](https://create.roblox.com/docs/production/publishing/kids-and-select)).

### Deliberately leave out of the MVP

- **Hidden-traitor roles.** Social deduction needs 6+ players and runs into MM2.
- **Monsters, chase AI and gore.** These would break the Mild rating.
- **Voice-based mechanics.**
- **Trading, pets and currencies.**
- **Shared player-made anomaly galleries.** These raise moderation and free-form-creation issues.
- **Paid wings.**
- **Lore and cutscenes.**
- **Global leaderboards.** Friends-only is enough.
- **A second map.** It ships in week 2 after launch.

### Low-cost demand validation before committing weeks

**Step 0 — half a day, free.** Search Roblox for "vote", "curator" and "multiplayer spot the change" anomaly games to confirm the twist is still unclaimed. Check name collisions.

**Step 1 — days 1–7, free.** Greybox and early-tester sessions. Run three groups of 2–4 people, aged 16+ to match the launch audience, and watch silently.

**Step 2 — free.** Record three Swap Shift reveals. Post them as "can you spot it?" Shorts and TikToks, and on Moments if your account is 16+. Note: there is no external benchmark for view counts. Compare the reveal clips with your own non-reveal control clip, and count comments that contain guesses.

**Step 3 — $50–150.** Run sponsored ads Friday to Sunday on the public playtest build. Documented costs:
- Benchmarks of $0.007–0.011 per play ([Naavik](https://naavik.co/deep-dives/the-state-of-ugc-games-2026/)).
- One DevForum developer's $86 test bought about 7,100 visits ([DevForum](https://devforum.roblox.com/t/sponsored-ads-feedback/4805628)).

Aim for at least 1,000 first-time players, which gives about ±3-point precision on 50% rates. Ad-acquired players do not feed Recommended For You ranking, but they give real funnel data. While the game is unevaluated it is shown only to 16+ players, so expect the ad audience to come from that pool too. *Interpretation:* confirm the targeting in Ads Manager.

**Kill or pivot rule:**
- If, after two rounds of iteration, fewer than 50% of players finish a first shift or fewer than 30% press "Play again", stop.
- Spend two days on a Handle With Care carrying kill test instead.

### Playtest plan

**Session format.** Three in-person or Discord sessions of 30 minutes each:
1. One solo player.
2. Two friends.
3. Four mixed players, at least one on a phone.

Give no instructions. Note four timestamps:
- first tag;
- first correct vote;
- first verbal "wait, what changed?";
- first time a player asks to play Swap Shift again.

**Exit questions:**
1. "What's the goal?" (comprehension)
2. "Which change was unfair?" (fairness)
3. "Would you invite someone? Who?" (social pull)

### Test hypotheses and early success metrics

| # | Hypothesis / metric | Target | Why / benchmark |
|---|---|---|---|
| H1 | New players understand the goal: correct door on the obvious loop-2 anomaly | ≥75% | Confusion at the first interaction drives early drop-off ([DevForum](https://devforum.roblox.com/t/sponsored-ads-feedback/4805628)) |
| H2 | First-play bounce under 60 s / 61–180 s | ≤25% / ≤15% (own targets) | Bounce is a "most important" ranking signal. Example of failure: about 50% leaving within a minute ([DevForum](https://devforum.roblox.com/t/looking-for-feedback-50-of-players-leave-within-the-first-minute/4852812)) |
| H3 | Median time to first vote | ≤75 s | First-minute hook |
| H4 | Players who start a shift and finish it | ≥60% | Completion drives play-through rate and session quality |
| H5 | Finishers who start another round within 60 s | ≥50% | The "one more" test |
| H6 | Lobbies of 2+ players that choose Swap Shift at least once | ≥40% | Validates the differentiator |
| H7 | Groups vs solo players: round-2 start rate | Groups ≥20% higher | Co-play is a ranking signal |
| H8 | Average session length | 13–25 min | Retention rises up to about 25 min ([GameAnalytics](https://www.gameanalytics.com/cn/reports/2025-roblox-report)); playtime is capped at 60 min/day for ranking |
| H9 | Day-1 / day-7 retention | ≥12% / ≥2% (stretch 15–18% / 3–5%) | Above the ≈8–11% / 1–2% medians |
| H10 | Day-1 returners who play Daily Shift | ≥50% | Validates the return mechanic for days 2–28 |
| H11 | Per-anomaly detection rate | 25–85% | Fairness. Poorly rated spot-the-difference games are the warning |
| H12 | Payer conversion / ARPPU | Use Roblox's in-dashboard benchmarks for similar games | No public payer-conversion benchmark exists ([Creator Docs](https://create.roblox.com/docs/production/analytics/retention.md)) |

**Reading the metrics:**
- Do not compare discovery metrics across Roblox's 12 Oct 2026 measurement change ([gamineai](https://gamineai.com/blog/stop-comparing-roblox-discovery-metrics-across-oct-12-without-a-measurement-note-2026)).
- Track retention separately for players acquired by ads and by organic discovery, because only organic players train the recommender.

## Sources

**Official Roblox (docs, newsroom, DevForum, SEC)** — observed 23 Dec 2026
- [Creator Docs – Discovery (updated 18 Dec 2026)](https://create.roblox.com/docs/en-us/discovery.md)
- [Creator Docs – Roblox Kids and Select](https://create.roblox.com/docs/production/publishing/kids-and-select)
- [Creator Docs – Roblox Plus](https://create.roblox.com/docs/production/monetization/roblox-plus)
- [Creator Docs – Retention analytics](https://create.roblox.com/docs/production/analytics/retention.md)
- [Roblox Newsroom – 2026 Replay (15 Dec 2026)](https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next)
- [Roblox Newsroom – Kids and Select globally available (16 Jun 2026)](https://about.roblox.com/newsroom/2026/06/age-based-roblox-kids-and-select-accounts-now-globally-available)
- [Roblox Newsroom – Moments homepage (28 Jul 2026)](https://about.roblox.com/newsroom/2026/07/moments-new-homepage-unlocks-gaming-for-all)
- [Roblox Newsroom – US 18+ DevEx rate (30 Apr 2026)](https://about.roblox.com/newsroom/2026/04/roblox-fuels-high-fidelity-games-over-18-players-increases-qualifying-devex-rate-42)
- [Roblox Newsroom – Age checks and chat limits (Nov 2025)](https://about.roblox.com/newsroom/2025/11/roblox-requires-age-checks-limits-minor-and-adult-chat)
- [Roblox Q3 2026 Shareholder Letter (30 Oct 2026)](https://www.sec.gov/Archives/edgar/data/0001315098/000162828026068235/ex991-q32026earningsshar.htm)
- [DevForum – Paid random items clarification (26 May 2026)](https://devforum.roblox.com/t/clarifying-requirements-for-paid-random-items/4654622)
- [DevForum – Simpler path to publish / early testers (12 Oct, updated 19 Nov 2026)](https://devforum.roblox.com/t/a-simpler-path-to-publish-plus-invite-early-testers/4930524)
- [DevForum – Age check requirement to chat](https://devforum.roblox.com/t/age-check-requirement-to-chat-now-live-globally/4226101)
- [DevForum – RDC26: What We Announced](https://devforum.roblox.com/t/rdc26-what-we-announced/4865880)
- [DevForum – Rewarded Video availability](https://devforum.roblox.com/t/rewarded-video-ads-are-now-available-to-all-ads-eligible-creators/4063278)
- [DevForum – Sponsored ads feedback (Aug 2026)](https://devforum.roblox.com/t/sponsored-ads-feedback/4805628)
- [DevForum – 50% of players leave within the first minute (Sep 2026)](https://devforum.roblox.com/t/looking-for-feedback-50-of-players-leave-within-the-first-minute/4852812)
- [DevForum – Creator Spotlight: 99 Nights in the Forest](https://devforum.roblox.com/t/creator-spotlight-the-story-behind-99-nights-in-the-forest/4036940)
- [DevForum – Rope constraints causing input lag](https://devforum.roblox.com/t/rope-constraints-causing-input-lag-between-2-players/3045299)
- [DevForum – Rope constraint without input delay](https://devforum.roblox.com/t/connecting-two-players-by-a-rope-constraint-without-input-delay/687473)
- [DevForum – Chaining players devlog](https://devforum.roblox.com/t/chaining-players-together-in-be-a-cool-giraff-devlog-1/4293450)

**Trackers and data analyses** — CCU snapshots observed 23 Dec 2026 unless noted
- [Roblox search API, "anomaly" query (23 Dec 2026)](https://apis.roblox.com/search-api/omni-search?searchQuery=anomaly)
- [rblxstat – record-breaking games](https://rblxstat.com/lists/record-breaking-roblox-games)
- [LiveCounts – player records](https://livecounts.nl/roblox-player-records/)
- [RoWatcher – 105 "Steal a" clones (9 Jun 2026)](https://rowatcher.com/news/105-games-cloned-steal-a-one-holds-92-of-the-players)
- [RoWatcher – Murder Mystery 2](https://rowatcher.com/games/66654135/murder-mystery-2)
- [RoWatcher – DON'T TRUST YOUR FRIENDS](https://rowatcher.com/games/10773898062/don-t-trust-your-friends-skinwalker)
- [RoWatcher – Flee the Facility](https://rowatcher.com/games/372226183/flee-the-facility)
- [RoWatcher – Chained](https://rowatcher.com/games/6215464786/upd-chained-2-player-obby)
- [Rotrends – The Last Train](https://rotrends.com/game/10778675848)
- [Rotrends – Find The Anomaly](https://rotrends.com/game/10774254581)
- [Rotrends – Scary Shawarma Kiosk](https://rotrends.com/game/8539298853)
- [Rotrends – DONT SPLASH](https://www.rotrends.com/game/10771421858/DONT-SPLASH)
- [ROLearn – Emerging genres 2026 (data 4 Dec 2026)](https://rolearn.dev/trend-reports/emerging-roblox-game-genres-q2-2026/)
- [ROLearn – Viral growth case study (4 Dec 2026)](https://rolearn.dev/case-studies/tiktok-roblox-viral-growth-case-study/)
- [ROLearn – Multiplayer horror case study](https://rolearn.dev/case-studies/horror-multiplayer-viral-loop/)
- [ROLearn – Grow a Garden case study (28 Oct 2026)](https://rolearn.dev/case-studies/idle-garden-zero-to-20m-ccu/)
- [GameAnalytics – 2025 Roblox Report](https://www.gameanalytics.com/cn/reports/2025-roblox-report)
- [Naavik – State of UGC Games 2026](https://naavik.co/deep-dives/the-state-of-ugc-games-2026/)
- [GameDev Reports – Newzoo/GEEIQ Roblox audience (26 Oct 2026)](https://gamedevreports.substack.com/p/newzoo-and-geeiq-the-roblox-audience)
- [GreyJournal – Steal a Brainrot revenue estimates (Oct–Dec 2026)](https://greyjournal.net/hustle/how-much-does-steal-a-brainrot-make/)
- [gamineai – 12 Oct 2026 discovery measurement note](https://gamineai.com/blog/stop-comparing-roblox-discovery-metrics-across-oct-12-without-a-measurement-note-2026)

**Press and commentary**
- [Beebom – Roblox 2026 Replay stats (16 Dec 2026)](https://beebom.com/roblox-2026-replay-stats-revealed/)
- [PocketGamer.biz – Steal a Brainrot passes 25M](https://www.pocketgamer.biz/robloxs-steal-a-brainrot-becomes-first-game-to-surpass-25m-concurrent-players)
- [Wikipedia – Grow a Garden](https://en.wikipedia.org/wiki/Grow_a_Garden)
- [Wikipedia – Friendslop](https://en.wikipedia.org/wiki/Friendslop)
- [PC Gamer – 99 Nights peak (7 May 2026)](https://www.pcgamer.com/games/survival-crafting/with-a-peak-player-count-of-14-2-million-99-nights-in-the-forest-has-an-audience-other-multiplayer-games-would-kill-for-to-find-these-behemoth-playerbases-you-need-to-be-on-a-platform-like-roblox/)
- [PC Gamer – R.E.P.O. piano](https://pcgamer.com/games/horror/repo-is-fun-lethal-company-creator-recants-their-criticism-of-the-new-co-op-horror-game-after-trying-to-move-a-grand-piano-through-a-mansion)
- [PC Gamer – PEAK developers on Roblox clone](https://www.pcgamer.com/games/action/peak-dev-would-rather-you-pirate-peak-than-play-a-microtransaction-roblox-slop-ripoff/)
- [Game Informer – Moving Out review](https://www.gameinformer.com/review/moving-out/moving-out-review-packed-with-frustration)
- [Yahoo/IGN – Roblox blames falling player numbers (6 Aug 2026)](https://finance.yahoo.com/technology/articles/roblox-blames-falling-player-numbers-104902706.html)
- [GGRecon – Fastest-growing new games (2 Nov 2026)](https://www.ggrecon.com/articles/fastest-growing-new-roblox-games-november-2026/)
- [Kotaku – Roblox clone machine (15 Jul 2026)](https://kotaku.com/more-people-are-playing-meccha-chameleon-knock-offs-than-the-original-hit-steam-game-as-the-roblox-clone-machine-goes-into-overdrive-2000715371)
- [The Star / Bloomberg – Steal a Brainrot vs imitators (25 Mar 2026)](https://www.thestar.com.my/tech/tech-news/2026/03/25/robloxs-hit-game-steal-a-brainrot-battles-its-many-imitators)
- [ComicBook.com – Anomaly horror trend (5 Aug 2026)](https://comicbook.com/gaming/news/robloxs-next-big-horror-trend-has-players-searching-for-anomalies-and-some-are-seriously-scary/)
- [GosuGamers – Animal Hospital](https://www.gosugamers.net/entertainment/news/78741-animal-hospital-becomes-roblox-s-latest-horror-sensation-here-s-everything-you-need-to-know)
- [Tweaktown – Roblox crackdown on doomscroll rewards (Aug 2026)](https://www.tweaktown.com/news/113316/roblox-cracks-down-on-games-that-reward-players-for-doomscrolling/index.html)
- [Sixstoreys – Bizarre Lineage drama](https://sixstoreys.com/bizarre-lineage-roblox-drama-explained/)

**Roblox game pages** (stats from Roblox's public APIs, 23 Dec 2026)
- [Steal An Egg](https://www.roblox.com/games/107778070777162)
- [Steal a Brainrot](https://www.roblox.com/games/109983668079237)
- [Grow a Garden](https://www.roblox.com/games/126884695634066)
- [99 Nights in the Forest](https://www.roblox.com/games/79546208627805)
- [Fish It!](https://www.roblox.com/games/121864768012064)
- [Animal Hospital (Anomaly)](https://www.roblox.com/games/78515283254292)
- [Scary Shawarma Kiosk](https://www.roblox.com/games/137826330724902)
- [The Last Train](https://www.roblox.com/games/135410206508285)
- [Find The Anomaly](https://www.roblox.com/games/104950695908342)
- [Spot and Mark!](https://www.roblox.com/games/114122724051462)
- [2 Player Spot The Differences](https://www.roblox.com/games/81834887643726)
- [Airport Security (Anomaly)](https://www.roblox.com/games/108334808788078)
- [Observation Duty](https://www.roblox.com/games/7316593979)
- [Hyper Realistic Ragdoll](https://www.roblox.com/games/101277003916102)
- [Fling Things and People](https://www.roblox.com/games/6961824067)
- [Ragdoll Soccer](https://www.roblox.com/games/106931373443671)
- [Slap Battles](https://www.roblox.com/games/6403373529)
- [Moving Out!](https://www.roblox.com/games/79948106719663)
- [Clear The House](https://www.roblox.com/games/92796422438315)
- [Carry the Glass Together](https://www.roblox.com/games/81734857983173)
- [Cooking Chaos](https://www.roblox.com/games/115585193927985)
- [Survive Your Ideas](https://www.roblox.com/games/77900175935766)
- [Natural Disaster Survival](https://www.roblox.com/games/189707)
- [Flood a House](https://www.roblox.com/games/137903283126131)
- [What If Disasters](https://www.roblox.com/games/109440485612336)
- [Be a Natural Disaster](https://www.roblox.com/games/140538924317051)
- [Reverse Tower Defense](https://www.roblox.com/games/97517793711454)
- [Survive Overnight in a Mega Store](https://www.roblox.com/games/127380660530951)
- [Stay the Night](https://www.roblox.com/games/93349291960708)
- [STAY INSIDE!](https://www.roblox.com/games/94495283121683)
- [Bibi & Didi Obby](https://www.roblox.com/games/127211126316775)
- [Monke Duo](https://www.roblox.com/games/140191011329149)
- [Push the Patient](https://www.roblox.com/games/94227180343187)
- [Teamwork Puzzles](https://www.roblox.com/games/13184713709)
- [Guess the Slapper](https://www.roblox.com/games/106683702021527)
