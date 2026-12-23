# Roblox Platform Rules, Discovery, Genre Landscape and Monetization (as of 23 Dec 2026)

Research date: 2026-12-23. Every statistic below carries the date of its source. Roblox changed discovery, audience gating, subscriptions and payouts several times in 2026, so a source more than about 3 months old may already be out of date.

---

## 1. How does Roblox discovery work in 2026, and which signals matter?

### Takeaway
Home "Recommended For You" (RFY) is the main discovery engine. Since **15 June 2026** it ranks games on 28-day retention (D1, D2–7, D8–28), play-through rate, first-play bounce rate and playtime per user. Qualified play-through rate (qPTR) was removed. Only players who arrived organically from RFY count toward ranking. A new game is tested on a small cohort first ("explore and expand"). Ads, search, friends and social traffic can speed up that test, but they do not count toward the ranking signals.

The biggest structural change for a solo developer: **since mid-June 2026 every new game is first shown only to age-checked players 16 and older.** It reaches the 9–15 (Select) and 5–8 (Kids) audiences only after passing an evaluation (see Q4/Q6).

### Cited Findings
**Official RFY algorithm (June 2026)**
- On 15 June 2026 Roblox moved RFY from a 7-day to a 28-day view. The goal is to "directly measure longer-term retention across Day 1, Day 2–7, and Day 8–28". Qualified play-through rate was removed and replaced by play-through rate (PTR) and first-play bounce rate — [DevForum, "Recommended For You Algorithm Improvements That Better Value Long-Term Retention", 15 Jun 2026](https://devforum.roblox.com/t/recommended-for-you-algorithm-improvements-that-better-value-long-term-retention/4684575)
- Roblox's stated reason: overvaluing short-term engagement let "games with exciting thumbnails" displace games players value over time. The post reports that the updated algorithm "did a significantly better job surfacing games that retain players over time", but gives no figures. Author: John Ciancutti, Chief Growth Officer — [Roblox Newsroom, "Optimizing discovery…", 15 Jun 2026](https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox)
- **Official signal tiers**, from the Creator Hub Discovery doc (last updated 18 Dec 2026):
  - **Most important:**
    - Play-through rate
    - First-play bounce rate. A negative signal, measured in two buckets: under 60 s and 61–180 s.
    - Play days per user, at D1, D2–7 and D8–28
    - Playtime per user, capped at 60 minutes per user, per game, per day
  - **Important:**
    - Intentional co-play days per user
    - Qualified play sessions per user
    - Spend days per user
    - Robux spent per user
  
  Source: [Roblox Creator Docs – Discovery](https://create.roblox.com/docs/en-us/discovery.md)
- The docs say: "Each signal is based on users who organically joined from the Recommended for You sort on Home". Engagement from users first acquired through ads, curation, friends, search or social media is not counted in the ranking stage — [Creator Docs – Discovery](https://create.roblox.com/docs/en-us/discovery.md)
- **New-game cold start:** the system works in "explore and expand" phases. It tests which users fit a game, and if that cohort engages and monetizes well, it recommends the game to more similar users. Ads, curation, search, charts, friends and social sharing "can speed up consideration". Even a small number of players can signal that a game is worth considering — [Creator Docs – Discovery](https://create.roblox.com/docs/en-us/discovery.md)
- **A custom thumbnail is required** to get Home recommendation impressions. If you use thumbnail personalization, every thumbnail must accurately reflect the game — [Creator Docs – Discovery](https://create.roblox.com/docs/en-us/discovery.md)
- Roblox said it would test using PTR for thumbnail personalization. Under the old qPTR-based system, thumbnail tests had raised qPTR by 8.5% on average (third-party summary of the Roblox post; not re-verified for PTR) — [DevForum 15 Jun 2026](https://devforum.roblox.com/t/recommended-for-you-algorithm-improvements-that-better-value-long-term-retention/4684575); [search summary of zehn-studio26 / third-party coverage](https://zehn-studio26.com/news/recommended-for-you-retention-update/)
- The June post does not explain how brand-new games are judged before 28-day data exists. Commenters asked and got no answer in the post — [DevForum 15 Jun 2026](https://devforum.roblox.com/t/recommended-for-you-algorithm-improvements-that-better-value-long-term-retention/4684575)

**Other surfaces (Dec 2026 docs)**
- Home also has:
  - Continue Playing
  - Friends list
  - Curated sorts
  - **Sponsored**: paid placement through Ads Manager
  - **Standout Games**: hand-curated, "often for novel mechanics, distinctive visuals, or underrepresented genres"
  - **Live Events**: games running limited-time events and quests
  
  Source: [Creator Docs – Discovery](https://create.roblox.com/docs/en-us/discovery.md)
- **Search now supports semantic search** in officially supported languages, so natural-language queries such as "food games" work. Before this, search matched mainly on titles and metadata — [Creator Docs – Discovery](https://create.roblox.com/docs/en-us/discovery.md)
- The Discover/Charts tab "showcases top-performing and trending content". The current docs do not define named charts such as "Up-and-Coming", so I could not confirm which named sorts exist in Dec 2026 — [Creator Docs – Discovery](https://create.roblox.com/docs/en-us/discovery.md)
- Experience notifications ("milestones, friend activity, events") are a discovery and re-engagement surface. RDC 2026 announced **push notifications** for opted-in players (Late 2026) — [Creator Docs – Discovery](https://create.roblox.com/docs/en-us/discovery.md); [DevForum RDC26: What We Announced](https://devforum.roblox.com/t/rdc26-what-we-announced/4865880)

**Later changes**
- At RDC 2026 (10–12 Sep 2026), Roblox said it is **testing** discovery optimized for "direct growth", measured by how many new players a game brings to the platform. I found no rollout date or weighting — [Roblox Newsroom, RDC 2026 "The World Needs More Play"](https://about.roblox.com/newsroom/2026/09/rdc-2026-the-world-needs-more-play) (via search summary)
- A **discovery measurement change** began 12 Oct 2026. Some Creator Analytics figures may rise without a matching rise in new players, so do not compare discovery metrics across that date (third-party coverage; I did not find the primary Roblox post) — [gamineai.com](https://gamineai.com/blog/stop-comparing-roblox-discovery-metrics-across-oct-12-without-a-measurement-note-2026); [mundobloxdicas](https://mundobloxdicas.com.br/en/mundoblox-2026-10-13-14-roblox-metricas/)
- **Evidence that new games can still break through:**
  - Q3 2026 shareholder letter: about **40% of the weekly RFY top 100 games (by impressions) were created in the last three months**. The letter also says the RFY refinements improved retention and monetization — [Roblox Q3 2026 Shareholder Letter (SEC 8-K Ex. 99.1), 30 Oct 2026](https://www.sec.gov/Archives/edgar/data/0001315098/000162828026068235/ex991-q32026earningsshar.htm)
  - RDC26 (Aug 2026 data): 28% of the top 100 games by hours and 33% of the top 1,000 launched in the prior 90 days — [DevForum RDC26](https://devforum.roblox.com/t/rdc26-what-we-announced/4865880)
  - About half of all Roblox revenue in 2025 came from games made in 2025 (Creator Games data cited by Naavik) — [Naavik, State of UGC Games 2026](https://naavik.co/deep-dives/the-state-of-ugc-games-2026/)

**Paid discovery (Sponsored ads)**
- Ads Manager cost per play fell about 40% from 2024 to late 2025. Benchmarks: $0.008 per play (maximize plays), $0.007 (drive retention), $0.011 (reactivate). Creators using ads rose 70% YoY to 45K (RDC 2025 figures cited by Naavik). Most creators use paid ads to kick-start organic recommendations — [Naavik, State of UGC Games 2026](https://naavik.co/deep-dives/the-state-of-ugc-games-2026/)
- Ads Manager recap (2 Oct 2026):
  - **Incrementality:** across 21 randomized campaigns, the median lift was +14% incremental play sessions and +10% D7 retained users
  - **ROAS attribution:** a 30-day window
  - **Sponsored Tiles:** now shown to users 13 and under, under age-appropriate guardrails
  - **Ad payment:** US 18+ DevEx-eligible Robux can be converted to Ad Credits at an enhanced value
  - **Retention:** highly retentive games get better ad distribution
  
  Source: [DevForum, "Ads Manager RDC Recap", 2 Oct 2026](https://devforum.roblox.com/t/ads-manager-rdc-recap-earnings-roas-reporting-incrementality/4909790)
- **More than 70% of the top 100 games by Robux spent ran Sponsored Ads** (Q3 2026) — [Q3 2026 Shareholder Letter](https://www.sec.gov/Archives/edgar/data/0001315098/000162828026068235/ex991-q32026earningsshar.htm)
- Off-platform discovery still dominates breakouts. Naavik calls word-of-mouth driven by YouTube and TikTok influencers the main engine of breakouts — [Naavik 2026](https://naavik.co/deep-dives/the-state-of-ugc-games-2026/). Newzoo survey: 50% of 10–15-year-old and 43% of 16+ Roblox players discover games via YouTube — [GameDev Reports summarizing Newzoo/GEEIQ, 26 Oct 2026](https://gamedevreports.substack.com/p/newzoo-and-geeiq-the-roblox-audience)

### Inferences
- **What matters most for a new game in 2026:**
  - The first 60–180 seconds (bounce rate)
  - Whether the click-through on the thumbnail turns into a real play (PTR)
  - Whether players come back across 28 days
  
  Clickbait thumbnails are now actively penalized through the bounce signal. Day-1 hooks and a reason to return on days 2–28 matter more than a long first session.
- Playtime is capped at 60 minutes per user per day. Endless AFK-grinding gets no ranking credit beyond that cap, so return days are worth more than long sessions.
- "Intentional co-play" is a named signal, so friend-group play has a direct ranking benefit.
- Paid traffic does not feed the ranking signals directly. Its value is to speed up the explore phase and to provide data, so a small, well-targeted ad test is better spent after D1 retention and bounce rate are healthy than before.
- New games clearly do reach top lists (about 40% of the weekly RFY top 100 by impressions were under 3 months old). But that set is dominated by studios and fast followers, not typical solo projects. I found no data on what share of solo-built games reach meaningful traffic.

### Gaps
- No numerical weights for the RFY signals; Roblox publishes only tiers.
- No official explanation of how a game is scored during its first 28 days.
- Status and weight of the "direct growth" test announced at RDC 2026 are unknown.
- I could not confirm which named Charts sorts ("Up-and-Coming", "Top Trending", etc.) exist as of Dec 2026.
- I could not find the primary Roblox post on the 12 Oct 2026 measurement change.

---

## 2. Official Roblox trend data: platform metrics, genre growth and payouts (2025–2026)

### Takeaway
Roblox grew sharply in 2025 (FY bookings $6.8B, +55%), driven by a few mega-hits (Grow a Garden, Steal a Brainrot, 99 Nights in the Forest). In 2026 the platform shrank year-over-year after mandatory age checks: Q3 2026 DAUs were 138M (−9% YoY) and bookings $1.697B (−12% YoY). The 18+ audience is the fastest-growing cohort, and Roblox is actively paying more for it. Roblox's official reports **do not break out genre growth**; genre data comes only from third parties.

### Cited Findings
**Q3 2026 (reported 30 Oct 2026)** — [Roblox Q3 2026 Shareholder Letter](https://www.sec.gov/Archives/edgar/data/0001315098/000162828026068235/ex991-q32026earningsshar.htm); [Motley Fool call transcript](https://www.fool.com/earnings/call-transcripts/2026/10/30/roblox-rblx-q3-2026-earnings-call-transcript/)
- **Users and engagement**
  - DAUs: 138M, −9% YoY, +12% QoQ. US and Canada DAUs: 24M, −10% YoY.
  - Fastest-growing markets on the call: Japan +33% YoY and India +37% YoY.
  - Hours: about 34B, −15% YoY.
- **Bookings and payers**
  - Bookings: $1.697B, −12% YoY (Q3 2025: $1.922B). This beat Roblox's guidance of −14% to −18%.
  - Bookings per hour: about +4% YoY.
  - Average monthly unique payers: 30M, −16% YoY. Bookings per payer: +5% YoY.
- **Creator payouts:** DevEx fees were $403M, −6% YoY, or 24% of bookings.
- **Age checks**
  - 64% of global DAUs were age-checked by the end of Q3, including more than 80% of 13–17 DAUs.
  - Age-check completion: 75% in the US and UK, 80% in Australia.
- **Over-18 users**
  - 29% of global age-checked DAUs and 37% of US age-checked DAUs.
  - US 18+ DAUs grew 18% YoY, and their hours 13% YoY.
- **AI-built hits:** "Break and Steal an Egg" and "Huss Valley" were built almost entirely with AI and both reached the top 20 by concurrent players.
- **Roblox Plus:** launched in April and has "millions of subscribers". Plus subscribers average 2x the playtime and spend 7x more Robux.
- **Q4 2026 guidance:** bookings of $1.89–2.00B, which is −15% to −10% YoY.

**Earlier 2026 data points**
- DAUs fell from 152M (Q3 2025) to 132M (Q1 2026) and 123M (Q2 2026). Roblox attributes the drop to age verification and to players shifting toward less-monetized experiences — [GameDev Reports / Newzoo-GEEIQ, 26 Oct 2026](https://gamedevreports.substack.com/p/newzoo-and-geeiq-the-roblox-audience)
- A plaintiff-side securities class-action press release alleges that age checks reduced app store ratings and possibly organic sign-ups, and that the stock fell about 18% the next day. These are allegations, not established facts — [PR Newswire](https://www.prnewswire.com/news-releases/roblox-corporation-rblx-faces-securities-class-action-amid-surprise-age-verification-impact-6-7-billion-market-cap-wiped-out--hbbs-302802277.html)
- RDC26 stats (Sep 2026): 123M daily users (+10% YoY), game visits +55%, and creators earned about $1.7B through DevEx (+about 50%) — [DevForum RDC26](https://devforum.roblox.com/t/rdc26-what-we-announced/4865880)

**2025 baseline (Naavik, citing Roblox and Rolimons)** — [Naavik, State of UGC Games 2026](https://naavik.co/deep-dives/the-state-of-ugc-games-2026/)
- **Financials and payers**
  - FY2025 bookings: $6.8B, +55% YoY.
  - Monthly unique payers: 36.7M, nearly double the prior year.
- **Mega-hits**
  - Grow a Garden peaked at 21.3M concurrent players (CCU) in June 2025.
  - Steal a Brainrot peaked at 25.4M CCU in October 2025.
  - The platform record was 47.4M CCU in August 2025.
- **Breadth of play:** the average user played about 24 unique experiences per month in 2025, up from about 21. Naavik credits RFY for the increase.
- **Creator earnings:** the top 1,000 creators averaged $1.3M in 2025, up from $735K. More than half of spending growth came from experiences outside the top 10.
- **Verified age split after mandatory checks:** under 13: 35%; 13–17: 38%; 18+: 27%.
- **Adults:** the 18+ cohort grows more than 50% YoY, and adults monetize about 40% higher on average.
- **Roblox strategy:** Roblox is prioritizing "Novel Games" — higher-fidelity titles in shooter, RPG and sports-action genres. Naavik calls the flagship example FRONTLINES' metrics "very modest" compared with the top 100 classic experiences.

**Concentration (GEEIQ, 2026)** — [GameDev Reports / Newzoo-GEEIQ, 26 Oct 2026](https://gamedevreports.substack.com/p/newzoo-and-geeiq-the-roblox-audience)
- About 14M average concurrent players across about 6.7M games. The top 50 games hold about 7M of them, so about 52% of players are in 0.0007% of games.
- **H1 2026 new visits**
  - Steal a Brainrot: 18.5B
  - Brookhaven RP: 7.7B
  - 99 Nights in the Forest: 6.3B
- **Q3 2026 visits (Aream & Co.):** "Steal an Egg" led with 6B; Steal a Brainrot fell to 5th with 3B.

**DevEx history**
- 5 Sep 2025: the standard DevEx rate rose 8.5%, from $0.0035 to $0.0038 per Robux ($3.80 per 1,000 Robux) — [DevForum, "Increasing DevEx — Creators Will Now Earn 8.5% More"](https://devforum.roblox.com/t/increasing-devex-%E2%80%94-creators-will-now-earn-85-more/3920159)
- 8 Jun 2026 (announced 30 Apr 2026): the DevEx rate is **42% higher ($0.54 per 100 Robux vs $0.38)** on spend from age-checked 18+ players located in the US.
  - Requirement: the game must use R15 avatars.
  - Covers: game passes, Robux subscriptions, select in-game items and private servers.
  - Applies automatically. It does not stack with the Plus incentive; the creator gets the higher of the two.
  
  Source: [Roblox Newsroom, 30 Apr 2026](https://about.roblox.com/newsroom/2026/04/roblox-fuels-high-fidelity-games-over-18-players-increases-qualifying-devex-rate-42); [DevForum, "Introducing the US 18+ DevEx Rate"](https://devforum.roblox.com/t/introducing-the-us-18-devex-rate-earn-42-more-on-spend-from-18-us-players/4607091)
- RDC 2026: **Roblox Wallet** (Late 2026) will pay earnings automatically each business day in USD. A forum reply quoting Roblox says: "We'll transition away from DevEx in mid-2027 in the US." Roblox Card is planned for 2027 — [DevForum RDC26](https://devforum.roblox.com/t/rdc26-what-we-announced/4865880)

### Inferences
- The platform is past its 2025 peak in raw users, but spend per payer and per hour is rising. A new game in 2026 competes for a smaller, more age-verified, more monetizable pool.
- Roblox's own incentives point toward three things: (a) long-term retention, (b) older (16+/18+) players, and (c) R15-avatar, higher-fidelity games. A solo developer whose game naturally appeals to 16+ players is aligned with both the default launch audience and the higher payout rate.
- Hits are fewer but still large and often new. Fast-follow clones are a dominant strategy among larger studios (see Q3).

### Gaps
- **No official Roblox genre growth data.** The Q3 2026 letter has no genre breakdown, and I found no Roblox "State of Play"/Culture report with 2026 genre rankings.
- I could not verify the Q4 2025 shareholder-letter genre commentary directly; Naavik summarized it.

---

## 3. Saturated vs. underserved genres

### Takeaway
Simulation-style "steal/collect/grow" games and their clones hold the largest share of players, but they are the most crowded and studio-dominated. Copies of a breakout appear within weeks. Tower defense, anime, obby, tycoon, survival and shooter are labeled saturated by third-party trackers. According to one third-party tracker (ROLearn), these grew fastest in May–Nov 2026, often with many mid-sized hits:
- Sports/racing
- Strategy
- Physics sandbox/ragdoll
- Sandbox building
- Board/card
- Quiz
- Colouring/drawing

Roblox itself curates for "novel mechanics… underrepresented genres", and it funds RPG, strategy and shooter work for older players. All genre data below is third-party and should be treated as directional.

### Cited Findings
**Third-party tracker data (ROLearn; data extracted 4 Dec 2026; based on concurrent players; methodology published)** — [ROLearn, Emerging Roblox Game Genres 2026](https://rolearn.dev/trend-reports/emerging-roblox-game-genres-q2-2026/)
- Games averaging 50+ CCU grew in total from 11.4M to 14.9M between May and Nov 2026.

**Large genres, share of CCU May → Nov 2026 (player change):**

| Genre | Share May → Nov | Player change |
|---|---|---|
| Simulation | 31.5% → 41.7% | +73% |
| Survival | 12.3% → 13.5% | +43% |
| Roleplay/avatar sim | 11.9% → 9.2% | +1% |
| Action | 8.0% → 7.9% | +30% |
| RPG | 7.8% → 4.5% | −26% |
| Obby/platformer | 5.7% → 4.4% | +2% |
| Shooter | 4.3% → 3.8% | +16% |
| Sports and racing | 1.7% → 3.4% | +161% |
| Party/casual | 3.1% → 3.3% | +40% |
| Strategy | 2.2% → 3.1% | +83% |

**Emerging sub-genres (May–Jun average → Nov 2026):**

| Sub-genre | CCU change | Growth | Share from games made since May | Largest game's share |
|---|---|---|---|---|
| Physics sandbox | 97K → 616K | 6.3x | 89% | 15% (Hyper Realistic Ragdoll) |
| Sandbox building | 118K → 304K | 2.6x | 77% | 8% |
| Colouring/drawing | 33K → 98K | 3.0x | 77% | 16% |
| Board/card | 7K → 33K | 4.9x | 69% | 21% (RoChess!) |
| Quiz | 12K → 37K | 3.1x | 91% | — |
| Runner | 18K → 79K | 4.3x | — | 61% (DONT SPLASH) |
| Showcase/hangout | 4K → 78K | 19.7x | 98% | 64% (The Hollow) |

- Runner and showcase/hangout growth each rests mostly on one game.
- Speed of copying: the count of new game names containing "ragdoll" rose 1 → 11 → 116 → 258 from Aug to Nov 2026. ROLearn says copies of breakouts appear within weeks, so uncrowded windows are short.
- **Declines:**
  - Scavenger hunts: 61K → 26K
  - Turn-based RPGs: 40K → 23K
  - Open-world survival RPGs: 17K → 6K
- **Limitations (ROLearn's own):** CCU only, with no retention or revenue data, six months of data, and its own genre classification.

**Other evidence of saturation and clones**
- 26 Roblox clones of MECCHA CHAMELEON (a June 2026 Steam hit) appeared within about 3 weeks, and their combined peak CCU exceeded the original's — [GameDev Reports / Newzoo-GEEIQ](https://gamedevreports.substack.com/p/newzoo-and-geeiq-the-roblox-audience)
- "Steal a …" formats still lead visits: "Steal an Egg" had 6B visits in Q3 2026, and "Break and Steal an Egg" reached the top 20 (AI-built) — [GameDev Reports](https://gamedevreports.substack.com/p/newzoo-and-geeiq-the-roblox-audience); [Q3 2026 letter](https://www.sec.gov/Archives/edgar/data/0001315098/000162828026068235/ex991-q32026earningsshar.htm)
- A December 2026 theme tracker labels these themes SATURATED (low-authority source; its counts do not match other trackers):
  - Tower Defense: 68 games, −2% trend
  - Anime: 126 games
  - Survival
  - Obby
  - Shooter
  - Tycoon
  
  It lists Battle Royale as "early". Source: [pretrend.app Roblox Trends, 13 Dec 2026](https://pretrend.app/roblox-trends/)
- Tower defense game-level churn: one title's 30-day peak was 1,595, down from a record of 30,391 in October 2026. Anime-licensed variants drive most of the genre — [adellion.com, Dec 2026](https://adellion.com/roblox-tower-defense); [creation.dev](https://www.creation.dev/genres/tower-defense) (low-authority sources)
- Naavik: in prior years growth was spread across many smaller obby and tycoon games, but in 2025 it was concentrated in a few viral hits. Viral, meme-driven successors replaced earlier hits as their audiences faded. Naavik expects hyper-competitive user acquisition to become standard — [Naavik 2026](https://naavik.co/deep-dives/the-state-of-ugc-games-2026/)

**Demand signals with weak supply**
- Realistic shooters are nearly absent on Roblox; analysts attribute this to supply (engine limits), not demand. Stylized PvP shooter Rivals ranks #4 by visits — [GameDev Reports / Newzoo](https://gamedevreports.substack.com/p/newzoo-and-geeiq-the-roblox-audience)
- Roblox players over-index on arcade, co-op and survival-horror games on console and PC. Examples by overlap index: Descenders 3.12x, Escape the Backrooms 2.79x, Stumble Guys 2.74x — [GameDev Reports / Newzoo](https://gamedevreports.substack.com/p/newzoo-and-geeiq-the-roblox-audience)
- Player motivations (Newzoo survey):
  - Cosmetics and avatar customization: 65% of 10–15s and 58% of 16+
  - Complex mechanics: 57% in both groups
  
  Source: [GameDev Reports / Newzoo](https://gamedevreports.substack.com/p/newzoo-and-geeiq-the-roblox-audience)
- Roblox curates "Standout Games" for novel mechanics, distinctive visuals or underrepresented genres — [Creator Docs – Discovery](https://create.roblox.com/docs/en-us/discovery.md)
- **New audience restrictions** (Kids/Select, June 2026; affect genre choice):
  - Games with social hangout or free-form drawing features, or with sensitive issues, are **not allowed** for Kids/Select (under-16) accounts.
  - Since May 2026, age verification is required for Social Hangouts.
  
  Source: [Roblox Newsroom, 16 Jun 2026](https://about.roblox.com/newsroom/2026/06/age-based-roblox-kids-and-select-accounts-now-globally-available); [GameDev Reports](https://gamedevreports.substack.com/p/newzoo-and-geeiq-the-roblox-audience)

### Inferences
- **Saturated for a solo developer:**
  - "Steal a …" / brainrot / pet-egg simulators. They are dominated by studios with ad budgets, and clones appear within days to weeks.
  - Tower defense, unless it uses licensed IP
  - Anime fighting
  - Classic tycoons and obbies
  - Generic survival
- **Possibly underserved, as directional third-party evidence only:**
  - Sports/racing and strategy: these grew broadly with no single dominant game.
  - Board/card, quiz and drawing games. Caution: drawing games are excluded from under-16 accounts, which matters for audience size.
  - Physics sandbox: it is growing fast, but the ragdoll window looks like it is already closing, with 258 new "ragdoll" names in November alone.
  - Co-op arcade or "party" games with strong friend co-play, which lines up with the co-play ranking signal.
  - Skill-based games that appeal to 16+ players, which benefit from the 16+ launch audience and the 18+ US DevEx premium.
- Free-form drawing and social-hangout games lose the under-16 audience entirely, which is a major consideration for any creative or social concept.
- Any trend a solo developer can see today is probably weeks from being cloned. Defensibility has to come from execution or a mechanic that is hard to copy, not from picking a trending tag.

### Gaps
- No Roblox-official genre saturation or supply/demand data.
- I found no 2026 analysis from Naavik, Konvoy, Gamefam, GameRefinery or Super League/Bloxbiz with genre-level supply/demand figures. Naavik's 2026 report has none.
- I found no data on revenue per genre or on retention per genre.

---

## 4. Monetization rules and features (Dec 2026)

### Takeaway
**Available tools:**
- Game passes and developer products
- In-game Robux subscriptions
- Private servers
- Managed Pricing: regional pricing plus price optimization, merged in 2026
- Roblox Plus subscription prompts: 250 Robux per month to the creator for up to 3 months per new subscriber
- Creator Rewards (daily engagement and audience expansion)
- Rewarded Video ads: native only; the eligibility bar is now low
- Pre-roll ads (coming soon)
- The 42% higher DevEx rate on US 18+ spend

**Paid random items:**
- Allowed only with numeric odds shown before purchase.
- Every outcome must provide a benefit.
- Access must go through the PolicyService gate. They are banned for some users in the UK, Australia, Belgium, the Netherlands and Brazil.

**Age and audience gating:**
- All games now need a maturity rating.
- New games are 16+ only until they pass the Kids/Select evaluation.
- Parents can cap spending for under-13s.

### Cited Findings
**Paid random items (policy clarified 26 May 2026)** — [DevForum, "Clarifying Requirements for Paid Random Items", 26 May 2026](https://devforum.roblox.com/t/clarifying-requirements-for-paid-random-items/4654622)
- **Definition:** items "purchased directly with Robux, or indirectly via in-game currencies purchased with Robux, that yield a random outcome". This includes capsule, enhancement, combination and probability-adjustment items. Bundling a random item into a paid pack makes the whole bundle a paid random item. Items that can only be earned through play are exempt.
- **Odds disclosure**
  - "Odds disclosures must be shown for each possible item prior to purchase."
  - Odds must be numerical percentages that sum to 100%.
  - Odds-modifiers must disclose their effect numerically and update the displayed odds.
  - A standalone (i) icon is not sufficient.
- "All possible outcomes of a Paid Random Item must provide some benefit."
- **Regional restrictions:** prohibited for certain users in Australia, Belgium, the Netherlands, the UK and Brazil. Developers must check `ArePaidRandomItemsRestricted` (via `PolicyService:GetPolicyInfoForPlayerAsync`) and either hide the item or offer a compliant alternative.
- **Trading:** peer trading of paid items must check `IsPaidItemTradingAllowed`.
- **Enforcement:** non-compliant games are removed and accounts can be suspended. The Content Maturity questionnaire must declare paid random items.
- **Brazil:** paid random items are blocked for under-18s since 17 Mar 2026, and from 31 Mar 2026 adults must be age-checked as 18+ to access them. Games that declare them without using the API become unplayable for under-18s in Brazil — [Roblox Help, Brazil Digital ECA Updates](https://en.help.roblox.com/hc/en-us/articles/48706630819476-Brazil-Digital-ECA-Updates); [Bloxy News](https://x.com/Bloxy_News/status/2034153291899408514)
- **Earlier rollouts:** UK under-18 restriction ([DevForum](https://devforum.roblox.com/t/update-on-paid-random-items-restriction-for-uk-users-under-18/3072183)) and Australia, Sep 2024 ([DevForum](https://devforum.roblox.com/t/update-on-paid-random-items-restriction-for-australian-users/3153602))

**Roblox Plus (launched 30 Apr 2026, replaces Premium)**
- **Price and perks:** $4.99/month. Subscribers get a 10% Robux discount, rising to 20% after three months; Roblox covers the discount, so creators earn the same per purchase. There is no monthly Robux stipend — [PC Gamer](https://www.pcgamer.com/software/platforms/roblox-unveils-new-roblox-plus-monthly-subscription-that-pays-creators-who-get-players-to-sign-up-for-the-new-roblox-plus-monthly-subscription/); [games.gg](https://games.gg/news/roblox-plus-subscription-replaces-premium/)
- **Creator incentive:** a game that uses `PromptRobloxSubscriptionPurchase` earns **250 Robux per month for the subscriber's first 3 consecutive months (up to 750 Robux)** per new subscriber acquired in-game.
  - Free trials don't count.
  - Earnings have a 60-day hold.
  - Verify the subscription server-side with `HasRobloxSubscription` before granting rewards.
  
  Source: [Roblox Newsroom, Introducing Roblox Plus](https://about.roblox.com/newsroom/2026/04/introducing-roblox-plus-subscription); [DevForum, Introducing Roblox Plus](https://devforum.roblox.com/t/introducing-roblox-plus/4567894); [Creator Docs – Roblox Plus](https://create.roblox.com/docs/production/monetization/roblox-plus)
- Plus subscribers average 2x the playtime and 7x the Robux spend (Q3 2026) — [Q3 2026 letter](https://www.sec.gov/Archives/edgar/data/0001315098/000162828026068235/ex991-q32026earningsshar.htm)
- Plus subscribers won't see pre-roll ads — [DevForum RDC26](https://devforum.roblox.com/t/rdc26-what-we-announced/4865880)

**Creator Rewards (replaced Premium engagement payouts on 24 Jul 2025)**
- **Daily engagement:** 5 Robux per Active Spender per day, if your game is one of the first three that spender plays for 10+ minutes that day. An Active Spender is a user who spent at least $9.99 in the past 60 days. Roblox says "this payout may change in the future."
- **Audience expansion:** a revenue share on spend by new or returning users you bring to Roblox.
  - Third-party reports put it at 35% on up to the first $100 those users spend in their first two months.
  - The Roblox wiki lists a condition of 100+ average DAU for 60 days.
- Payouts carry a 60-day hold.

Sources: [Creator Docs – Creator Rewards](https://create.roblox.com/docs/creator-rewards); [DevForum, Introducing Creator Rewards](https://devforum.roblox.com/t/introducing-creator-rewards-earn-more-by-growing-the-community/3777628); [Roblox Wiki](https://roblox.fandom.com/wiki/Creator_Rewards)
- Creators earning 5+ Robux rose 171% after Creator Rewards launched (RDC 2025) — [Roblox Newsroom RDC 2025](https://about.roblox.com/newsroom/2025/09/roblox-rdc-2025) (via search summary)

**Managed Pricing (2026)**
- Regional Pricing and Price Optimization are merged into one "Managed Pricing" system with its own tab in Creator Hub. It uses your game's demand, conversion, spend and spender penetration by country. Subscriptions, private servers and developer servers are regionalized automatically — [DevForum, Managed Pricing](https://devforum.roblox.com/t/managed-pricing-one-system-for-better-pricing-and-earnings-growth/4684738); [Creator Docs – Managed pricing](https://create.roblox.com/docs/production/monetization/managed-pricing)
- Price Optimization's earlier result: a median earnings increase of 4% for eligible creators who ran a test (2025) — [Roblox Newsroom, regional pricing, Apr 2025](https://about.roblox.com/newsroom/2025/04/roblox-launches-regional-pricing-for-in-experience-items)
- Eligibility was historically tied to transaction volume (one DevForum post cites 60,000 transactions in 30 days). I did not verify the current Managed Pricing threshold — [DevForum, Price Optimization item-level](https://devforum.roblox.com/t/price-optimization-now-includes-item-level-price-recommendations/3894427)
- Regional pricing for passes: the developer sets a default price and Roblox sets regional prices. VPN users see the default (highest) price — [DevForum, Regional Pricing for Passes](https://devforum.roblox.com/t/introducing-regional-pricing-for-passes/3621382)

**Ads monetization**
- **Rewarded Video**
  - As of 18 Feb 2026, any public, unrestricted experience with **over 2,000 unique monthly visitors** can integrate it, if it has no free-form user creation or AI interaction and has completed the Maturity & Compliance Questionnaire. Enable it under Game Settings > Monetization.
  - Earlier rules (Aug 2025) required 100K+ DAU, and only users aged 13+ could see Rewarded Video.
  - The 2,000-visitor figure comes from a search snippet of the DevForum post; I did not open the full post.
  
  Source: [DevForum, "Rewarded Video ads are now available to all ads eligible creators"](https://devforum.roblox.com/t/rewarded-video-ads-are-now-available-to-all-ads-eligible-creators/4063278); [DevForum, More Creators Can Now Use Rewarded Video Ads (Aug 2025)](https://devforum.roblox.com/t/more-creators-can-now-use-rewarded-video-ads/3838678); [Creator Docs – Rewarded video ads](https://create.roblox.com/docs/production/promotion/rewarded-video-ads)
- **Independent rewarded-video implementations had to migrate to native Rewarded Video by 4 May 2026**; after that they are not permitted — [DevForum, New Advertising Policies & Standards](https://devforum.roblox.com/t/new-advertising-policies-standards/4527365) (via search summary)
- A DevForum bug thread reports the API returning "ExperienceIneligible" while Creator Hub shows the game as eligible — [DevForum thread](https://devforum.roblox.com/t/rewarded-video-ads-cannot-be-shown-in-my-live-experience-the-api-returns-experienceineligible-but-the-creator-hub-says-it-is-eligible/4763102)
- **Pre-roll video ads** ("coming soon" at RDC 2026): skippable, mobile-first, shown while a game loads, with no integration needed and revenue shared with the creator.
  - One outlet reports a 70% creator share; I could not confirm this from Roblox — [DevForum RDC26](https://devforum.roblox.com/t/rdc26-what-we-announced/4865880); [Outlook Respawn](https://respawn.outlookindia.com/gaming/gaming-news/roblox-introduces-pre-roll-ads-with-70-creator-revenue-share)
  - Q3 2026 letter: Roblox "plans to launch skippable pre-roll video ads" — [Q3 2026 letter](https://www.sec.gov/Archives/edgar/data/0001315098/000162828026068235/ex991-q32026earningsshar.htm)
- Naavik: ad CPMs are "reportedly low" because few creators have added rewarded ad placements — [Naavik 2026](https://naavik.co/deep-dives/the-state-of-ugc-games-2026/)

**Other monetization context (2025)** — [Naavik 2026](https://naavik.co/deep-dives/the-state-of-ugc-games-2026/)
- Paid Access (a 50–70% revenue share) has "much softer adoption"; most games remain free-to-play.
- Web Robux purchases get a 25% bonus.

**DevEx rates** (see Q2)
- Standard rate: $0.0038 per Robux since 5 Sep 2025.
- US 18+ age-checked spend in R15 games: $0.0054 per Robux since 8 Jun 2026.
- Roblox Wallet launches Late 2026, and US DevEx is to be phased out in mid-2027.

**Age checks and audience gating**
- **Chat age checks**
  - Mandatory facial age estimation (via Persona) or ID to access chat, rolled out globally from 7 Jan 2026.
  - Users are placed in six age groups, and chat is limited to the same or adjacent groups.
  - Chat is off by default for under-9s unless a parent consents.
  
  Source: [Roblox/Business Wire, 7 Jan 2026](https://secure.businesswire.com/news/home/20260107986568/en/Roblox-Requires-Users-Worldwide-to-Age-Check-to-Access-Chat); [DevForum, Age Check Requirement to Chat Now Live Globally](https://devforum.roblox.com/t/age-check-requirement-to-chat-now-live-globally/4226101); [Roblox Newsroom, Nov 2025](https://about.roblox.com/newsroom/2025/11/roblox-requires-age-checks-limits-minor-and-adult-chat)
- **Kids (5–8) / Select (9–15) / Roblox (16+) accounts**
  - Announced 13 Apr 2026; global launch 16 Jun 2026.
  - Users who haven't completed an age check can play only Minimal or Mild games and have no communication.
  
  Source: [Roblox Newsroom, Introducing Kids and Select, Apr 2026](https://about.roblox.com/newsroom/2026/04/introducing-roblox-kids-and-select-accounts); [Roblox Newsroom, Now globally available, 16 Jun 2026](https://about.roblox.com/newsroom/2026/06/age-based-roblox-kids-and-select-accounts-now-globally-available)
- **The path for a new game** — [Creator Docs – Roblox Kids and Select](https://create.roblox.com/docs/production/publishing/kids-and-select)
  1. **16+ only at first.** "The game is first made available only to age-checked users 16 and older."
  2. **Creator requirements** for Kids/Select eligibility:
     - An age-checked, ID-verified creator account (government ID if 18+) with 2-Step Verification
     - **Either a one-time refundable publishing fee or a Roblox Plus/Premium subscription held for 2+ consecutive months**. Publishing to the 16+ audience is free.
     - A content rating of Minimal, Mild or Moderate (9+)
  3. **Evaluation:** 100 unique plays from "highly engaged", age-checked players within a 60-day window.
     - Highly engaged means meeting thresholds on account tenure, playtime in your game, and platform spend (any purchase on Roblox in the last 60 days).
     - The threshold was lowered from 250 to 100 on 19 Nov 2026, with hourly updates — [DevForum, "A Simpler Path to Publish, Plus Invite Early Testers", 12 Oct 2026, updated 19 Nov 2026](https://devforum.roblox.com/t/a-simpler-path-to-publish-plus-invite-early-testers/4930524)
  4. **Optional:** a 50,000 Robux refundable fee buys an expedited review.
  
  The refundable publishing fee is returned 90 days after the game becomes eligible, or 90 days after payment if it never does.
- **Single-question publishing (Oct 2026)**
  - If a game has no age-restricted content, the creator answers one question instead of the full questionnaire (up to 30 questions). This reaches 16+ players in most regions, and the game is labeled "Content May Vary".
  - The full questionnaire is still required for Kids/Select, restricted content and certain regions.
  - Publish options are now Playtest and Public.
  
  Source: [DevForum, 12 Oct 2026](https://devforum.roblox.com/t/a-simpler-path-to-publish-plus-invite-early-testers/4930524)
- **Unrated experiences:** an unrated game is visible only to its developer and collaborators and does not appear in charts or search. Developers must complete the Maturity & Compliance Questionnaire — [DevForum, Important Updates: Unrated Experiences](https://devforum.roblox.com/t/important-updates-unrated-experiences-and-changes-to-experience-pages/3899317)
- **Restricted (18+) content** is limited to age-checked 18+ users — [Creator Docs – Kids and Select](https://create.roblox.com/docs/production/publishing/kids-and-select); [DevForum, Updating Age Requirements for Restricted](https://devforum.roblox.com/t/updating-age-requirements-for-experiences-with-%E2%80%98restricted%E2%80%99-content-maturity-label/3905863)
- **Parental spending controls**
  - Parents can set a monthly spending limit for under-13s; it resets monthly and doesn't roll over. High-spend notifications are on by default for linked parents.
  - Gift cards are not subject to the limit.
  - Limits lapse at 13, though parents can keep receiving notifications.
  
  Source: [Roblox Newsroom, How to set up spending limits, Nov 2025](https://about.roblox.com/newsroom/2025/11/how-to-set-up-spending-limits-and-notifications-on-roblox); [Roblox Help – Parental Controls](https://help.roblox.com/hc/articles/30428248050068)
  
  Under the June 2026 account structure:
  - Until 13, parents can set spending and screen-time limits.
  - Until 16, they can allow or block specific games.
  - From 16 to 18, they keep visibility only.
  
  Source: [Roblox Newsroom, 16 Jun 2026](https://about.roblox.com/newsroom/2026/06/age-based-roblox-kids-and-select-accounts-now-globally-available)
- **Community Standards** also state that paid random item outcomes must all provide benefit — [Roblox Community Standards](https://about.roblox.com/community-standards)

### Inferences
- **The most age-appropriate, policy-safe and well-incentivized stack for a solo developer in 2026:**
  - Cosmetic game passes and developer products
  - Small convenience passes
  - An in-game Robux subscription
  - Private servers
  - A Roblox Plus prompt, worth up to 750 Robux per subscriber acquired
  - Opt-in Rewarded Video, offered as a voluntary bonus and never a gate
  - Managed Pricing, once there is volume
- **Avoid paid random items entirely.** They add compliance work (odds UI, PolicyService gating, regional alternatives, questionnaire disclosure), lock out players in five regulated markets, carry removal and suspension risk, and fit badly with age-appropriate design.
- **Because new games launch to 16+ only**, the first 60 days of a game's life are shaped by older players, and so are the RFY signals gathered then. A concept that appeals to 16+ players and plays well co-op gets better launch data. Reaching under-16 players requires an ID-verified, 2FA account plus either a refundable fee or 2 months of Plus. Budget for this before launch.
- **Social-hangout and drawing mechanics bar a game from Kids/Select.** Avoid them as core mechanics if the under-16 audience matters.
- **"Pay-to-win":** I found no specific 2026 Roblox policy banning pay-to-win, beyond the random-item rules and general deceptive-design rules. The ranking now rewards 28-day retention, which indirectly penalizes monetization that drives players away.

### Gaps
- Exact current Rewarded Video eligibility (the 2,000 MAU figure is from a search snippet) and eCPM or revenue share — no published figure found.
- The pre-roll ad revenue share is not confirmed by a Roblox primary source.
- The size of the Kids/Select refundable publishing fee in Robux or USD was not stated on the page I read.
- I found no 2026 Roblox policy that specifically targets "pay-to-win".
- Whether Creator Rewards values changed in 2026 — none found.
- Belgium and the Netherlands are named in the May 2026 post as regulated markets, but which age groups there are affected was not detailed.

---

## 5. What do good D1/D7 retention, session length and payer conversion look like?

### Takeaway
Roblox shows 50th–90th percentile benchmarks for similar games inside Creator Analytics, but it publishes no fixed table. Independent data from GameAnalytics (2025, large games) gives these rough targets:

| Metric | Median | Top 10% |
|---|---|---|
| D1 retention | about 8–11% | 12–19% |
| D7 retention | about 1–2% | 2–6% |
| D30 retention | under 0.5% | 0.6–1.5% |

Platform median session length is about 6.6 minutes. Retention rises with session length up to about 25 minutes.

### Cited Findings
**Official Roblox analytics**
- The analytics dashboard shows "similar experience benchmarks in the 50th–90th percentile range for per user metrics". These cover:
  - D1, D7 and D30 retention
  - Average session time
  - Payer conversion rate, ARPPU and ARPDAU
  
  Source: [DevForum, Analytics: Similar Experience Benchmarks](https://devforum.roblox.com/t/analytics-similar-experience-benchmarks-broader-access/2210285); [Creator Docs – Analytics](https://create.roblox.com/docs/production/analytics)
- An illustrative example from the Roblox docs: "50% of similar experiences have a Day 1 Retention of 12.4% or lower… 10% of similar experiences have a Day 1 Retention of 24.1% or higher." This is an example, not a standing benchmark — [Creator Docs – Retention](https://create.roblox.com/docs/production/analytics/retention.md)
- Roblox advises getting D1 retention and average session time to or above similar-game benchmarks before driving many new users to a game. Retention is cohort-based day-N — [Creator Docs – Analytics/Retention](https://create.roblox.com/docs/production/analytics/retention.md)
- Analytics can show retention by acquisition source, and you can choose your benchmark set (2025) — [DevForum, Analytics: View retention by acquisition source](https://devforum.roblox.com/t/analytics-view-retention-by-acquisition-source-and-select-your-benchmark-set/4010157)

**GameAnalytics 2025 Roblox report** (games with more than 1M MAU integrated with GameAnalytics, about 47% of platform engagement; 2025 data) — [GameAnalytics 2025 Roblox Report](https://www.gameanalytics.com/cn/reports/2025-roblox-report)

Retention by average session-length bucket (median / P75 / P90):

| Session length | D1 | D7 | D30 |
|---|---|---|---|
| 7–12 min | 7.91% / 9.82% / 11.55% | 0.90% / 1.46% / 2.04% | — |
| 13–18 min | 10.24% / 12.16% / 14.96% | 1.20% / 1.80% / 2.70% | — |
| 19–24 min | 11.46% / 13.55% / 18.20% | 1.61% / 2.79% / 5.15% | — |
| 25+ min | 10.76% / 12.32% / 18.86% | 1.82% / 2.91% / 5.86% | 0.50% / 1.20% / 1.45% |
| 0–3 min | 4.31% D1 median | 0.41% D7 median | — |

- **Platform session length per user (minutes):** P25 2.36, median 6.62, P75 14.53, P90 26.38.
- **Total daily playtime per user (minutes):** median 16.77, P75 34.6, P90 64.91.
- **ARPPU per paying user per day:** median $0.72, P75 $3.00, P90 $9.91.
- **Game-level ARPPU (25+ minute sessions):** median $2.12, P90 $6.40.
- **Payer conversion:** not reported.
- **Third-party blog:** a median D1 of 10.3% and median D7 of 1.6%. I could not verify these figures — [earnaldo.com](https://earnaldo.com/blog/roblox-day-1-day-7-retention)

### Inferences
- **Practical targets for a solo MVP playtest** (my synthesis; not official):

| Level | D1 | D7 | Session length |
|---|---|---|---|
| Healthy | at least about 10–12% | at least about 1.5–2% | 13+ min |
| Strong | at least about 15–18% | at least about 3–5% | — |

  Use Roblox's in-dashboard benchmark for your genre as the real yardstick.
- Benchmarks were measured before the June 2026 algorithm change. Under the new ranking, first-play bounce under 60 s and 61–180 s and D2–7 / D8–28 return days matter directly, so track them too.
- Playtime above 60 minutes per day earns no ranking credit, so the median session in the 13–25 minute range is the sweet spot.

### Gaps
- No public payer conversion benchmark; it is visible only inside the creator's own dashboard.
- No genre-specific public benchmarks.
- GameAnalytics data covers large games (more than 1M MAU) and predates the 2026 changes, so small new games may look different.

---

## 6. Features that help virality (Moments, sharing, invites, notifications, Party, voice)

### Takeaway
Roblox has invested in sharing, but several features are age-gated:
- Moments (in-app short clips with a join button) is 13+ beta and unavailable to Kids/Select accounts.
- Social links are visible only to age-checked 16+ users.
- Chat, voice and Party require age checks.
- New in late 2026: browser "Play on the Web" share links, push notifications and early-tester invites.

Off-platform video (YouTube/TikTok) remains the dominant breakout channel.

### Cited Findings
- **Roblox Moments** (announced RDC 2025, 5 Sep 2025, beta, users 13+): capture, trim (up to 30 s) and share gameplay clips in an in-app feed, with emoji reactions and the ability to jump straight into the game from a clip. Creator APIs were "coming soon" at launch — [Roblox Newsroom, Moments](https://about.roblox.com/newsroom/2025/09/roblox-moments-user-generated-discovery); [DevForum, Roblox Moments](https://devforum.roblox.com/t/roblox-moments-a-new-era-of-user-generated-discovery-for-experiences-and-gameplay-is-here/3919813); [TechCrunch, 5 Sep 2025](https://techcrunch.com/2025/09/05/roblox-announces-short-form-video-feed-for-gameplay-clips-new-ai-tools-for-creators-and-more)
- Naavik (2026): Moments' performance is unknown — [Naavik 2026](https://naavik.co/deep-dives/the-state-of-ugc-games-2026/)
- **Moments is unavailable to Kids and Select accounts.** Social media links are viewable or shareable only by age-checked users 16+ — [Roblox Newsroom, 16 Jun 2026](https://about.roblox.com/newsroom/2026/06/age-based-roblox-kids-and-select-accounts-now-globally-available)
- **Play on the Web** (Late 2026, RDC26): share a game's Details Page URL on YouTube, X or Discord, and players start immediately in Chrome with no install. **Roblox Everywhere** (late 2026) lets you distribute a game as a standalone app and on the web — [DevForum RDC26](https://devforum.roblox.com/t/rdc26-what-we-announced/4865880); [digitalreviews.net](https://www.digitalreviews.net/news/industry-news/roblox-rdc-2026-standalone-apps-browser-offline-ai/)
- **Push notifications** (Late 2026) for opted-in players, for example for async turn-based play. Also **Pre-Set Quick Words**: pre-approved chat phrases, useful where chat is gated — [DevForum RDC26](https://devforum.roblox.com/t/rdc26-what-we-announced/4865880)
- **Early testers** (from Oct 2026): invite up to 10 age-checked friends or group members to preview a game before it is public. Parents of under-16s can block this — [DevForum, 12 Oct 2026](https://devforum.roblox.com/t/a-simpler-path-to-publish-plus-invite-early-testers/4930524)
- **Chat and voice gating**
  - Chat requires an age check globally since January 2026.
  - At 13, voice chat and Party chat open up after an age check unless a parent restricts them.
  - Some regions require ID verification or an age check for voice.
  
  Source: [DevForum, Age Check Requirement to Chat](https://devforum.roblox.com/t/age-check-requirement-to-chat-now-live-globally/4226101); [PlayStation Parent's Guide to Roblox](https://www.playstation.com/en-us/games/roblox/parents-guide-to-roblox/)
- Q3 2026: DAUs who sent a chat message or connected to voice grew 24% QoQ, to an average of 1.6B in-game chat messages per day — [Q3 2026 letter](https://www.sec.gov/Archives/edgar/data/0001315098/000162828026068235/ex991-q32026earningsshar.htm)
- **"Intentional co-play days per user"** is an official RFY ranking signal (Important tier) — [Creator Docs – Discovery](https://create.roblox.com/docs/en-us/discovery.md)
- **Live Events** are a Home section for games running limited-time events and quests — [Creator Docs – Discovery](https://create.roblox.com/docs/en-us/discovery.md). Steal a Brainrot's success was tied to its meme-driven, unscripted "Admin Abuse" events — [Naavik 2026](https://naavik.co/deep-dives/the-state-of-ugc-games-2026/)
- **Discovery via YouTube:** 50% of 10–15-year-old and 43% of 16+ Roblox players use it, more than non-Roblox gamers — [GameDev Reports / Newzoo](https://gamedevreports.substack.com/p/newzoo-and-geeiq-the-roblox-audience)

### Inferences
- **Build for clips that work off-platform (YouTube Shorts/TikTok).** That is where young Roblox players actually find games. Moments is a bonus, but it cannot reach under-13 or Kids/Select users.
- **Design for friends joining.** Co-play is a ranking signal, and Party/voice usage is growing among age-checked users. Don't rely on chat for core gameplay, because many younger players can't chat. Use pings, emotes or pre-set quick words instead.
- **Use the new sharing tools:**
  - Play on the Web links lower the barrier for viewers coming from YouTube or Discord.
  - Push and experience notifications support return days, the D2–28 signal.
  - Early testers enable a cheap pre-launch playtest with up to 10 friends.
- **Live events** get their own Home surface and a proven virality pattern. A scheduled weekly event is cheap and well aligned with the ranking.

### Gaps
- No 2026 data on Moments' reach or whether its creator APIs shipped.
- Exact ship dates for Play on the Web, Roblox Everywhere and push notifications ("Late 2026") are unconfirmed as of 23 Dec 2026.
- I did not find current documentation of friend-invite prompt APIs, "join friends" notifications or Party mechanics changes in 2026.
