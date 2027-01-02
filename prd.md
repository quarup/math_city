# Math City — Product Requirements Document

**Math City** is a mobile game for Android and iOS that makes math practice fun for kids. Multiple players can share a single device, each with their own profile and progress.

**Target audience:** Kids ages 6–14, with math content spanning grades K–8.

**Platform:** Cross-platform mobile (iOS + Android), built with Flutter and the Flame game engine.

**Business model:** Completely free — no ads, no in-app purchases, no subscriptions. All content, assets, and libraries used must be compatible with free, non-commercial educational use (open licenses preferred).

**Compliance:** Designed for ages 6–14, the app must satisfy children's-app requirements on both stores: no third-party tracking, no data collection beyond local profiles, no behavioral advertising. Privacy policy required. Apple "Made for Kids" and Google "Designed for Families" guidelines apply.

**Accessibility:** Baseline a11y is in scope from the start — color-blind-safe palette (the wheel relies heavily on color, so segments must also be distinguishable by shape/icon), readable type at small sizes, audio cues for key feedback (so a 6-year-old who isn't yet reading fluently can play), respect for OS-level text-size settings. Optional dyslexia-friendly font (e.g. OpenDyslexic) toggle is a stretch goal for Phase 12 (polish).

**Localization:** v1 ships English-only. All user-facing strings must be externalized (no hardcoded text in widgets) so future translation is mechanical, not a rewrite.

---

## Success Metrics

These focus on learning outcomes, not time-on-app:

- **Concept progression:** % of players who advance at least one concept from "challenging" to "comfortable" within their first 5 sessions
- **Accuracy improvement:** wrong-answer rate per concept decreases over successive attempts (player is actually learning, not just guessing)
- **Breadth of practice:** average number of distinct concept categories practiced per week (kids are exploring, not grinding one concept)
- **Challenge engagement:** % of correct answers that are challenging-band questions — higher = player is being appropriately stretched
- **Retention through learning:** D14 retention among players who advanced at least one concept level (learning = reason to return)

---

## Player Creation & Profile

When the app opens, the player selects their profile or creates a new one.

**Creating a new player:**
- Enter a name
- Select starting school grade (K–8)
- Customize an avatar: pick from a curated set of slot options (hair style/color, skin tone, eyes, mouth, glasses, earrings, optional features like blush/freckles). The avatar is a 2D illustrated character rendered by the [DiceBear](https://www.dicebear.com/) Adventurer style — see [plan.md](plan.md) Locked Decisions for details.

The avatar is **free to customize and re-edit at any time** from the profile picker — it is not tied to the in-game economy.

Multiple player profiles can exist on one device with no login required. [Assumption: no account/auth on first version; cloud save is opt-in — see *Saving User Data*]

---

## Gameplay Loop

Each **round** follows this sequence:

1. **Player select** — The current player can hand the device to another player at the start of any round.
2. **Pick a construction site** *(revised 2026-09-19 — see City Builder › Construction)* — the player taps one of their open construction sites (or places a new one). The camera zooms in on it, the city dims, and the wheel appears above the site. Every coin earned in the steps below pays into that site.
3. **Spin the wheel** — A colorful wheel displays 8 math concepts: mostly concepts the player is still learning, plus up to 2 *review* slots drawn from concepts they've already mastered (concepts far below the player's grade retire from the wheel instead). The line-up changes from one spin to the next — at least 3 segments rotate out, and the concept just played always sits the next spin out — so the wheel never feels like the same four choices. Never-played concepts wear a "NEW" sticker, and the first time the wheel lands on one the player gets a small celebration before the questions start. Player flings to spin.
4. **Answer a block of questions** — The landed concept yields a short block of questions (enough to add up to ~25 seconds of expected work — five quick kindergarten sums, or a single long-division problem). Questions appear at the player's current level for that concept.
5. **Per question:**
   - **Correct answer:** earns coins (see *Cosmetics System* for the amounts — pay scales with how long the question is expected to take, boosted by the player's answer streak). A quick coin animation plays and the next question appears immediately — no interstitial screen, so fast accurate play feels fast.
   - **Wrong answer:** where the question has a **walk-through** (added 2027-01-01; nearly every question has one), a miss does not end the problem. The game asks a few much smaller questions about the same problem with the same numbers, answered on the diagram itself, then hands the whole problem back to solve alone. A kid with a good record on the concept gets one more try first. A problem solved this way pays the normal coins once and the streak holds; only missing it again after the walk-through pays nothing, resets the streak and shows the answer with the worked steps. A brand new concept at or above the player's grade opens with the walk-through before the first attempt. For facts and names, which have nothing to work out in several steps, the walk-through is one or two questions that teach a strategy or the defining feature, and the missed question comes back once more at the end of the block. The few questions without a walk-through keep the older behavior: 0 coins, the streak resets, and a step-by-step explanation is shown. No other penalty — the game stays encouraging. Rules in plan.md Phase 15.
   - **Band-crossing bonus:** if a correct answer pushes the concept's proficiency across a band-boundary threshold for the first time (e.g. from challenging into comfortable), the player earns a one-time coin bonus with a distinct, bigger celebration. Awarded at most once per concept per threshold — this is the "you genuinely learned something new" moment, worth more than routine practice.
6. **Block summary** — After the block, a small card over the site tallies the coins earned, shows the streak, and teases anything that unlocked mid-block ("2 new topics are on the wheel!" with an icon per topic — the wheel itself is where new concepts are celebrated). The site's progress bar and construction art advance. Primary action: spin again (step 3); secondary: zoom back out to the city. When the bar reaches the building's price the building opens and the camera zooms out on its own.

### Answer Input

Input method is tied to the player's proficiency band for that concept:

- **Challenging band** → **Multiple choice** (4 options). Distractors are plausible (e.g. off-by-one, common conceptual mistakes). Reduces friction when the concept is unfamiliar.
- **Comfortable band** → **Typed numeric answer**. No hints from distractors; tests genuine recall and reinforces fluency.

This means the same player might type answers for concepts they've mastered and pick from options for concepts they're still developing.

### Scratch pad

*(added 2026-10-19)* Some questions are minutes of written work: long multiplication and division, multi-step word problems, two-step equations, fraction and decimal arithmetic, mean/median/MAD. A kid on an iPad usually has no paper to hand, so those questions come with a **scratch pad**: a sheet of squared paper (5 mm squares, like a maths exercise book) between the question and the answer, written on with a finger. One pen, blue-black so handwriting reads against the printed question; a rubbing eraser that shows its size as a translucent disc; undo. No clear button — the pad empties itself with the next question, and a stray tap on a clear would lose minutes of work. The ink is never saved; it is handed to the red screen as a **Your work** card beside the explanation, so the kid can find where it went wrong, and dropped after that.

**Which questions get one, and why.** The rule lives in `lib/domain/questions/scratch_pad.dart` with the reasons beside the ids: any concept whose expected seconds (the same estimate that prices the coins) are 40 or more, and every pre-algebra concept whatever its estimate (solving even `9x = 36` is done by writing the next line, not in the head), minus a short list of questions that are read off a figure or a list rather than worked (which point is missing from a scatter plot, the slope of a line already drawn, which term is the constant, is this a function), plus a short list rated just under 40 that every kid still writes out column by column (unlike-denominator fractions, decimal × and ÷, the median, order of operations) or whose figure is a number line to read, where the work is annotating the line (which decimal, fraction or integer is marked; the double number line). That is about a quarter of the catalogue. Quick questions get no pad at all; a pad under "7 × 8 = ?" is clutter, and the player is never asked to switch anything on.

**The layout.** Upright: the prompt card, the paper, then one light-green **Answer** button in place of the keypad; tapping it slides the keypad up over the paper's lower part, and the paper slides up just far enough that the most recent stroke stays in view (so the number the kid just wrote is never hidden behind the keys), never further than the keypad is tall. Multiple choice stays as it is, in two rows of two to leave the paper room. On a phone on its side the paper takes the full width with the Answer button floating on it and the keypad sliding in from the right; an iPad on its side has room for the keypad beside the paper as on every other question. Long + − × ÷ are **printed on the paper itself**, each digit in a two-square cell so the kid's own digits line up underneath: the stacked operands and the rule for multiplication, the long-division house with an empty quotient row for division, nothing else — carries, partial products and the answer are the kid's to write — and the one-word "Multiply." / "Divide." card is left out. Other diagrams (a dot plot for MAD, a coordinate plane) sit at the top of the paper so the working goes under them.

**Input mode, pay and cheating.** The pad changes neither the band→input rule nor the pay. It was considered as a cheating fix and deliberately is not one: the streak multiplier already makes blind tapping through multiple choice pay no better than honest work (a 55-second concept yields roughly 0.9 coins a second to a random tapper against 1.2 to an honest keypad answer at full streak). The real shortcut is smarter: the distractors for long × and ÷ sit within ±5 of the answer, so every multiple-choice long multiplication is solvable in seconds by checking the last digit, at roughly ten times the honest rate, and nothing is learned. That is a distractor problem, tracked as a GitHub issue, not a pad problem; forcing the keypad on these concepts was rejected for now because a kid meeting long division for the first time would lose the choices to lean on, and 15 of the heavy concepts (coordinate pairs, equations, expressions) have answers the keypad cannot type anyway.

**Not in v1.** A first-time tutorial for the pad (coach marks, a letter from the teacher, or ghost handwriting that fades on touch were mocked) is postponed. Zoom and pan are out: on an iPad-sized sheet they are not needed and they fight one-finger drawing. Only the first finger draws; a second finger or a resting palm is ignored.

### Timer

No hard timer in v1. After ~20 seconds of inactivity, the character plays a gentle "thinking" animation as a nudge — but the player can take as long as they need. A timed-mode toggle is out of scope for v1 (see *Out of Scope*).

### Multiplayer Turn Structure
When multiple players share a device, they **alternate rounds** in a single session (Player A spins → Player B spins → ...). Each player's coin balance and concept data update independently. A per-session leaderboard shows how many coins each player earned this session.

---

## Concept System & Adaptive Difficulty

The game tracks proficiency at the **sub-concept** level — not at broad category level — because a kid who's mastered single-digit addition has not necessarily mastered multi-digit addition, and the wheel needs to surface the right granularity.

### Two-level taxonomy: Categories → Concepts

**Categories** are how proficiency is *displayed* to the player (and how the wheel groups options visually). **Concepts** are what proficiency is *tracked* against and what the wheel selects. One category contains many concepts.

The full K–8 taxonomy — 12 top-level categories and ~361 sub-concepts, anchored on the US Common Core State Standards for Mathematics — lives in **[curriculum.md](curriculum.md)**. That document is the canonical source for concept IDs, prerequisite relationships, target grade, question-source strategy, and diagram requirements.

Top-level categories: Counting & Number Sense; Place Value & Number Properties; Addition & Subtraction; Multiplication & Division; Fractions; Decimals & Percentages; Ratios & Proportions; Measurement, Time & Money; Geometry & Shapes; Integers & Rational Numbers; Pre-Algebra (Expressions, Equations, Functions); Data, Statistics & Probability.

The wheel surfaces individual **sub-concepts** (e.g. "2-digit addition with carry"), not categories. The Player Progress screen rolls sub-concept data up to **categories** for a digestible at-a-glance view, with drill-down to see the per-sub-concept detail.

### Adaptive Logic

Each sub-concept has a **proficiency level** (e.g. 0.0–1.0) per player, updated after every answer:
- Correct answer → proficiency increases
- Wrong answer → proficiency decreases slightly (floor at 0)

**Grade is for initialization only.** A player's stated grade level seeds initial proficiency for sub-concepts at and below that grade. After initialization, the system advances the player along the **prerequisite DAG defined in [curriculum.md](curriculum.md)** — when a sub-concept reaches `mastered`, its DAG children become eligible to surface on the wheel. There is **no cross-domain gating**: a kid who's advanced in arithmetic but behind in geometry will see both branches advance independently. Kids who excel at visual concepts but struggle with word problems (or vice versa) progress at their own pace per branch.

Based on proficiency, each sub-concept is classified into one of four bands:

| Band | Condition | Action |
|---|---|---|
| **Mastered** | Player has demonstrated reliable correctness | Stays on the wheel in up to 2 *review* slots (typed input, normal pay) unless retired as outgrown; DAG children become eligible to surface |
| **Comfortable** | At fluency, but not yet mastered | Included; typed numeric input (keypad — pays the higher free-form coin rate) once the player has answered the concept correctly a few times in multiple choice; a brand-new player's opening questions are all multiple choice |
| **Challenging** | Newly introduced or partially understood | Included with lower probability; multiple choice |
| **Not yet** | Prerequisites not yet mastered, OR concept is far from the player's current frontier | Excluded from wheel. A concept the drip-feed *introduces* (all prereqs mastered) never starts here — it starts at the challenging floor so it is playable immediately |

The band determines the **input method**, not the pay rate — coins scale with the question's expected difficulty and the answer streak (see *Cosmetics System*). The wheel at any given round contains a **mix of comfortable + challenging** concepts across whichever branches the player is currently advancing on, plus a couple of **review** slots from mastered concepts so old material stays warm, so the player is always being stretched somewhere but isn't overwhelmed. The drip-feed keeps about a dozen concepts actively in play (introducing more as soon as one is mastered or retires) so every spin can offer 8 choices and rotate several of them. Concepts two or more grades below the player retire from the wheel once they reach the comfortable band.

### Question Generation

Questions must feel **infinite and varied**. The strategy is hybrid, chosen per sub-concept (see [curriculum.md](curriculum.md) for the per-sub-concept assignment):

- **Algorithmic generators** — bounded random parameters, computed answers, templated wording variation, deterministic step-by-step explanations. Covers ~85% of K–8 content (all arithmetic, fractions, percent, equations, signed numbers, etc.). Effectively infinite, near-zero storage cost.
- **Procedural diagram widgets** — for geometry, fractions-as-shapes, clocks, coordinate planes, etc., a small set of parameterized Flutter widgets (`FractionBar`, `Clock`, `CoordinatePlane`, etc.) renders the figure on the fly from the question's parameters. Diagrams are not bundled images.
- **Curated bundled datasets** — for reasoning-heavy content where templates would produce nonsense (multi-step real-world word problems, statistical-question recognition, qualitative graph descriptions). Sourced exclusively from permissively-licensed datasets (MIT / Apache 2.0 / CC-BY): DeepMind `mathematics_dataset`, GSM8K, MathDataset-ElementarySchool, MathQA, SVAMP. CC-BY-NC content is excluded (commercial-distribution risk on app stores).
- **Hand-curated gap-fills** — ~1500 items authored by humans to fill gaps where no open dataset has age-appropriate K–2 coverage or specific edge cases.

Each question carries a step-by-step explanation shown on wrong answers (after a failed walk-through, where the concept has one) — algorithmically templated for generators, hand-or-AI-authored for dataset items.

**Critical constraint:** No cloud LLM calls at runtime. **Offline batch LLM generation is also off the table for v1** — first see how far algorithmic generation + datasets get us. This keeps the app free, offline-capable, and avoids per-user API costs.

---

## Cosmetics System

Players earn in-game currency by answering math questions correctly. All currency is paid into **construction sites in the city builder only** — no gameplay advantage is purchasable, and the app is entirely free; currency cannot be purchased with real money. **There is no wallet (revised 2026-09-19):** a coin exists only inside the construction site it was earned for, so a coin balance is never shown and the question flow is only reachable through a site. See *City Builder › Construction*.

**One currency: coins (revised 2026-09-08 — supersedes the Phase-7 two-currency 🧱/🔬 design, which shipped through Phase 9 but proved more confusing than motivating).**

- **A coin is a second of study.** Each question pays out roughly the number of seconds an average student *at the question's grade* is expected to need — a kindergarten sum pays ~5 coins, an 8th-grade long division pays ~40+. Free-form (keypad) answers pay ~1.5× the multiple-choice rate for the same concept, because typing the answer genuinely takes longer than recognizing it. Expected-seconds values are per-concept estimates in code, tuned by hand; rewards are **never** based on the actual time a player took (that would reward idling).
- **Answer streak multiplier.** Pay is scaled by a streak that climbs 0.2 per consecutive correct answer up to 1.0 (full credit at a 5-streak) and resets to 0 on a wrong answer (for a concept with a walk-through: on a problem still missed after the walk-through, or abandoned after a miss; a rescued problem holds the streak) — so the first correct after a miss pays 20%, the next 40%, and so on, chess-puzzle style. The streak is global per player and persists across sessions. This makes rapid guess-spamming pay no better than honest work, keeps accuracy valuable, and gives every wrong answer a natural, non-punitive cost. (Distinct from the *daily* streak under Retention Features.)
- **Band-crossing bonus.** The first time a concept's proficiency crosses a band boundary, a one-time coin bonus with its own bigger celebration marks the "genuinely learned something new" moment — the single-currency descendant of the old research award. Thresholds per concept are configurable in code.

The time-denomination is the point: because coins ≈ seconds of honest work, **every building price reads as minutes of study** ("this landmark costs about an hour of math"), earning rates are automatically fair across ages — a kindergartner and an 8th grader afford the same building after the same study time — and pricing decisions become intuitive. Multiplier steps, the streak cap, the keypad multiplier, and per-concept expected seconds are all code constants tunable post-launch without schema changes.

The avatar is *not* part of the economy: players customize it freely (see *Player Creation & Profile*) and can re-edit anytime. The Phase 4 spike showed that no off-the-shelf Flutter avatar library combines full-body rendering with rich purchasable accessory slots, so the design was simplified to a single long-arc spending sink: the city builder. See [plan.md](plan.md) Locked Decisions for the full reasoning.

### City Builder

Each player has their own persistent city, accessed from a dedicated **"My City"** screen. The city is built on an isometric tile grid and is **purely cosmetic** — it does not affect math gameplay. Its purpose is to give players a long-running creative project that visualizes how far they've come, paced by a story of citizens reacting to what they build.

The design ambition is **"feels infinite"**: hundreds of building types over the long arc of the catalog, each with a place in a content-rich progression — not a flat list of 10–15 buildings gated by a single coin threshold. Buildings are organized into four roles, **all of which contribute to city growth**:

| Category | Examples | Role |
|---|---|---|
| **Civic core & housing** | mayor's office; single home, apartment, high rise; school | Provides population capacity and the seed of the city. The mayor's office is the player's *first* build — the city starts empty, no free placement |
| **Services** | clinic, hospital, veterinarian, power plant, gas station, waste management, fire station | Gates further growth via aggregate ratios (1 clinic per N residents, 1 power plant per N, etc.). Missing a needed service stalls growth |
| **Commercial** | grocery, clothing store, bike shop, restaurants, coffee shop, car dealership | Variety multiplies growth — a city with only one commercial type stalls or shrinks; introducing each new commercial subtype unlocks a small growth boost |
| **Entertainment** | playground, park, cinema, amusement park | Same variety effect as commercial. Cities top-heavy in entertainment without supporting services or housing draw complaints rather than residents |

**Unlock model — a branching DAG, instantly startable once revealed (revised 2026-09-08: the separate research-spend step is gone; 2026-09-19: buildings are paid down on site, not bought).** A building type becomes *available to start* when a combination of conditions is met (any combination of the following):

- *Lifetime coins threshold* — enough lifetime coins earned to date. Since coins are study-seconds, this reads as "unlocks after ~N minutes of total study."
- *Prerequisite buildings placed* — e.g. a hospital requires at least one clinic and apartment-tier-2 already on the map (multi-parent prereqs use AND semantics, kept narratively coherent — we don't add prereqs that would feel random).
- *Population minimum* — e.g. the cinema only becomes available once the city passes 50 residents.
- *Story beat arrived* (revised 2026-09-28) — the citizen **letter** that asks for this building has arrived. Letters interrupt on arrival and never expire, so arrival is the gate; reading is no longer a separate step. This is the primary gate: every non-starter building is hidden until a citizen has asked for it.

Once available, the building appears in the build menu and **can be placed immediately as a construction site** — no intermediate unlock step, no up-front payment. Choosing which open site gets today's work IS the player's progression decision; the branching gates (not a second currency) do the pacing.

**Construction (revised 2026-09-19 — the seam between the city and the questions).** Placing a building places a *construction site*, not a finished building. The ghost footprint fades into a site, the camera zooms in on that neighbourhood, and the spin wheel appears above the site. Every coin earned while zoomed in pays the site down; a bar shows `paid / price 🪙` and the site's art advances through construction stages as it fills (dirt pad → foundation and crane → scaffolding → the finished building), with no stage text. When the bar reaches the price the building opens, the praise beat fires, and the camera zooms back out. Sites persist across sessions with their paid-in coins; a player may have **up to 3 open sites** and chooses which to zoom into. Before placing, a commit screen shows the price and a personalised estimate ("about 3 play sessions at your pace"). Land blocks and parks are sites too — everything with a price is paid down the same way. The zoom in and out is the whole transition: the player never *switches* to a question mode, they go closer to their city. Full mechanics, art plan, and open questions in [city_builder.md §8](city_builder.md).

Because the DAG is branching, different players will follow different paths — one player might invest heavily in commercial variety before unlocking advanced healthcare, another might push housing density first. The UI is **discovery-based, not a visible tech tree** — buildings whose gates aren't met don't appear in the build catalog at all; the next thing to build is hinted at via citizen requests (see below), and newly available buildings appear in the catalog with their coin price alongside everything else. This keeps new players from feeling overwhelmed and preserves the surprise of each reveal.

**Citizen requests — letters (revised 2026-09-28; supersedes the floating emoji bubbles — design in [city_builder.md §10](city_builder.md)).** The story reaches the player through three channels, each with one job:

- **Letters** carry every request. A letter is a card from a named citizen: their face and name, a two-word *"wants a 🏠"* line, one spoken sentence addressed to the player by name ("Dear Mayor Sam, …"), a picture of the building, and two big buttons — **Build it!** and **Later**. One template for every age: pre-readers get the face, the picture and the voice; readers also get the sentence. *Build it!* proposes a spot beside the road so placement is one tap; *Later* leaves the request on a badged card in the build bar, where tapping it re-opens the letter. Letters interrupt only when the city is at rest (no site selected, nothing being placed, not during the wheel, a question or a celebration), are spaced by play (one per few answered rounds, so nothing piles up while the app is closed), and never expire. A request is never made for something already under construction.
- **Thank-you replies.** When the requested building opens, the celebration is followed by a reply from the citizen who asked, with a snapshot of the building. Request → build → reply is one thread.
- **Pedestrian bubbles** carry every other bit of praise ("the coffee shop smells amazing"): a small speech bubble over a walker passing the building, gone in a few seconds, tap to hear it. Nothing to dismiss.
- **The Math City Times** — a front page for milestones ("From a single office to a whole skyline") and the two balance warnings (too many shops for the homes; growth stalled). Rare by design; past editions are kept.
- **A cast of ten named citizens** (Mrs. Pomeroy and her cat, Mr. Alvarez and his avocados, a doctor, a coach, a kid who wants a playground, the events organiser, …), each with a face from the same avatar system the player uses. The player's own avatar is the mayor: on every letter's "To:" line and cutting the ribbon at openings.
- Tone stays mixed — kid-friendly silly alongside slightly less cutesy civic notes — and beats can still recur ("we want more parks") with their own pacing rules.

**Beat trigger conditions** combine several inputs (all optional per beat):

- *Buildings present* — the beat only fires once a prerequisite mix exists (citizens don't demand a shopping mall before the city has a variety of small shops).
- *Buildings absent / under-served* — the inverse: a beat about needing healthcare only fires while healthcare is missing or insufficient for the current population.
- *Population minimum* — keeps low-end-of-DAG beats from firing in the first few minutes.
- *Building age* — some beats only fire N rounds after a specific building was placed ("the bakery's been open a month — citizens love it").
- *Beat history* — a beat can require another beat to have already fired, letting narrative threads chain without forcing the chain into the building DAG.
- *Coin-progress spacing* — beats are paced by progress (coins earned since the last beat, i.e. study time elapsed) so they don't fire all at once.

**Other mechanics:**

- **Land:** Players start with a small fixed beginner map. Expanding it outward is a construction site like any other (a block is paid down by answering, priced by ring); additional themed maps (countryside, big city, futuristic) may follow later. Each map has its own independent placement state.
- **Placement:** Buildings snap to any free tile and may be placed directly touching other buildings — players arrange their city however they like. The one rule: **no building can be boxed in.** Every building must keep at least one of its perimeter sides open to a free tile, so the auto-road network can always reach it. A placement *or* move that would landlock a building is rejected with a gentle nudge — and the check runs both ways: it blocks both the building being placed (if it would have no open side) and any existing neighbor whose last open side the new placement would seal off.
- **Roads:** Auto-generated to connect placed buildings — the player never manually draws roads. Avoids fiddly precision placement on a phone. Because every building is guaranteed an open perimeter side (see *Placement*), the road network can always reach every building.
- **Moving buildings and sites:** Free. Players can rearrange their city — including open construction sites — without spending more coins.
- **Cancelling sites and taking buildings down:** An unfinished site can be cancelled for a full refund. A finished building can be taken down for **half** of everything it cost, upgrades included. Both come back as credit for any other site. Taking down is guarded against mistakes: it sits inside *Move*, needs a press and hold, and can be undone with *Put it back* until the refund is spent or the plot is used ([city_builder.md §8.11](city_builder.md)).
- **Upgrades (revised 2026-09-19; ladders revised 2026-09-29):** Smaller buildings upgrade into bigger ones along short linear ladders (single home → duplex → townhouse row; apartment → mid-rise → high-rise; clinic → hospital; park → community garden → botanical garden → zoo; …) for the *difference* in price. An upgrade is asked for by letter like anything else: the letter names a specific building (the oldest eligible one), *Build it!* pans to it, and ◀ ▶ let the player pick another before confirming; a building's info card offers the same "Grow into…" any time. An upgrade is a construction site whose grown footprint can go anywhere on owned land — over the old building if it fits, or out in the suburbs — without rearranging the old neighbourhood. The old building keeps standing and housing its people until the upgrade opens, then its plot clears. Upgrades sit alongside new builds, never replace them.
- **Population:** A visible counter shows the current population. Growth follows from a *mix* of buildings: monotone cities (all cinemas, or all apartments and nothing else) stall or even shrink, with citizens complaining that the city is unbalanced.
- **Growth model:** A combination of aggregate service ratios (1 clinic per N residents, 1 power plant per N, etc.) and category-balance multipliers (variety of commercial + entertainment + services boosts growth; lopsided mixes stall it). Concrete formulas are tuned across Phase 7–9 by play-testing.
- **Events — the block party (designed 2026-09-29, [city_builder.md §10.7](city_builder.md)):** the one v1 event. Population fills new housing gradually; when a real gap opens (typically after an apartment or tower opens) the events organiser writes, offering a block party at a park or plaza the town already has. It is a cheap construction site — about one question block of maths — and when it is ready the party plays there and the new residents move in at once, filling the town to capacity. Offered only by letter, with a cooldown, never from the build menu. Themed and seasonal events are the same mechanic later.

**Out of v1, nice to have later:**
- Animated city: cars driving on roads, building lights turning on at night, pedestrians on sidewalks, day/night cycle.
- Sharing screenshots of cities with friends.
- A player-facing "city journal" — the album of letter threads (request → build → reply) and past Times front pages.

(Detailed coin prices, DAG unlock conditions, beat scripts, and growth formulas are tuned across Phases 7–9 — see [plan.md](plan.md). Phase 7 ships a small proof of the system with ~10 buildings and ~5 beats; Phase 8 designs the full DAG + hundreds of beats in a future `city_builder.md`; Phase 9 implements the full content and generates the building art.)

---

## Sound & Visual Design

- Bright, playful color palette appropriate for kids
- Animated character that reacts to correct/wrong answers (jumps, cheers, looks sad)
- Sound effects for: wheel spin, correct answer, wrong answer, coin collection, band-crossing bonus, building placed
- Background music (loopable, upbeat, with a mute toggle)
- All UI copy uses simple language appropriate for the youngest end of the target age range

---

## Engagement Mechanics

- **Daily streak:** Playing at least one round per day maintains a streak (calendar-based — distinct from the per-answer streak multiplier in the core loop). Streak milestones award bonus coins.
- **Daily challenge:** One special concept challenge per day with a bonus coin reward.
- Push notifications for streak reminders (v2, requires parental consent flow on iOS/Android).

---

## Player Progress Screen

Each player can view their own progress from their profile — the goal is to **empower the player** to understand where they shine and what they can improve, not to report to an adult.

The screen shows:
- **Concept proficiency chart** — visual breakdown of current level per concept category (e.g. a radar/spider chart or color-coded grid)
- **Strengths** — concepts currently in the "comfortable" band, highlighted positively
- **Growing edges** — concepts in the "challenging" band, framed as exciting opportunities ("You're leveling up in fractions!")
- **Coins earned** — total and recent history (current balance + lifetime earned — which, at a coin a second, doubles as total study time)
- **Sessions and questions answered** — simple stats the player can feel proud of

No PIN, no adult-only section. The data is the player's own, presented in a way that's motivating rather than evaluative.

---

## Onboarding

First-time experience:
1. "Create your player" screen (name, grade, basic avatar)
2. **Chapter one** (revised 2026-09-29, [city_builder.md §10.4](city_builder.md)): the mayor's office is already on the map; three scripted letters (a home, the school, a park) walk the player through place → spin → answer → open, with an animated hand showing each gesture the first time and no build menu until the third building opens; a hand-over letter from the whole town then unlocks free building. A parent-facing skip lives in settings.
3. First question is intentionally easy to create an early win

---

## Saving User Data

All player data (profiles, avatar config, proficiency levels, coin balance and streak, city state) is:

- **Stored locally** on the device with no account required for basic use.
- **Optionally backed up and restored** via the platform's own game services — Game Center (iOS, tied to the user's iCloud) and Google Play Games (Android). The user signs in with their existing Apple or Google account; the app does not run a backend or store any data on our infrastructure.

If the user is not signed in to their platform's game service, local-only storage is the fallback — the app remains fully playable, just without cross-device backup.

---

## Content & Licensing

All third-party content, assets, and libraries must be compatible with free non-commercial educational distribution:

- **Math questions:** Permissively licensed only — MIT / Apache 2.0 / CC-BY / CC0. **CC-BY-NC and CC-BY-NC-SA content is excluded** because app-store distribution of free apps is generally treated as commercial channel use, and the legal-risk floor is non-zero for NC licensors. This excludes EngageNY/Eureka, OpenStax K–12, Khan Academy, CK-12, and Illustrative Mathematics v.360 — all of which are NC-family. Approved sources are inventoried in [curriculum.md §7](curriculum.md). v1 does not use offline LLM batch generation.
- **Art assets:** CC0 or CC-BY licensed sprite sheets and icons, or custom-created.
- **Music & sound effects:** CC0 or royalty-free with no attribution required (e.g. OpenGameArt.org, Freesound.org with appropriate licenses).
- **Fonts:** OFL (SIL Open Font License) or equivalent.
- **Libraries/frameworks:** MIT, Apache 2.0, BSD, or similar permissive licenses.
- **Math City's own licence:** the code is Apache 2.0 and the base game's art is CC BY 4.0, so others may reuse both with credit. The name, wordmark and icon are reserved, and so is any paid add-on art (README *Licensing*). v1 stays free with no in-app purchases.

---

## Edge Cases

- **Player masters all v1 content.** If every available concept is mastered, the wheel simply fills all 8 segments from the review tier (mastered, not-outgrown concepts) and keeps paying normally — coin pay is pinned to expected difficulty, so grinding review is not lucrative. A "You've mastered everything!" celebration when the frontier first runs dry is a polish item.
- **Mid-question abandonment.** If the player closes the app or switches profiles before answering, the question is discarded with no proficiency change, no coin award, and no streak change. It does not count as wrong.
- **Profile deletion.** Players can delete their own profile from the profile picker (with a confirmation prompt). All local data for that profile is removed; cloud-save data for that profile is also removed on next sync if signed in.
- **Two players want to play simultaneously.** Not supported — gameplay is turn-based on a single device. The "alternate rounds" structure is the v1 multiplayer model.
- **Grade-level advancement.** A player's stored grade level is the *starting point* for the adaptive system, not a moving target. The system adapts based on actual proficiency, so a player who advances grades in real life will naturally see harder concepts enter their wheel without any manual update. A "change grade" option is available in settings if a parent wants to recalibrate.

---

## Out of Scope (v1)

- Real-time multiplayer over the internet
- Teacher/classroom mode
- Timed quiz mode
- Leaderboards beyond the per-session summary
- Push notifications (v2)
- In-app analytics or crash reporting (revisit if needed; would require privacy disclosure)
