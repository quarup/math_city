# Math City — City Builder Reference

> Canonical reference for the Math City city-builder content: the building DAG,
> the citizen story-beat catalog, and the asset checklist.
> Companion to: [prd.md](prd.md) (product scope), [plan.md](plan.md) (execution),
> and [curriculum.md](curriculum.md) (the math content — this doc is its city-side analogue).

---

## Status

- **Last updated:** 2026-10-01 (§11 *Ground and sky* mock round three; see §11.5 for what is locked). Previously 2026-09-30 (rounds one and two; D2 chosen as the day/night driver). Previously 2026-09-29 (§10 *Letters from Math City* designed and **implemented** the same day — see the note under §10.9). Previously 2026-06-14 (Phase-9 catalog completed — all 54 anchors wired + sprite-backed; `train_station` dropped, the rail can't be drawn coherently in 2:1 dimetric)
- **Phase:** Phase 8 — City Builder: Research & Rich Design. Content-authoring only, **no code changes**. Deliverable is this document; Phase 9 implements it.
- **Drafting mode:** *fill pass complete (first draft)*. §1 (references), §2 (categories), §3 (full building specs — 54 anchors), §4 (beat catalog), §5 (asset checklist), and §7 (open questions) are drafted. §6 (implementation status) is auto-managed by [tools/city_builder/sync_implementation_status.py](tools/city_builder/sync_implementation_status.py); as of 2026-06-14 all 54 anchors are wired and sprite-backed. Three structure decisions are locked (2026-05-31): education (`school`/`high_school`) lives under `services`; `water` is a hard-gating service; the housing spine keeps all 7 rungs. **Still expects Phase-9 iteration** — costs and service ratios are designed-coherent placeholders, finalized by playtest.
- **Framework:** extends the Phase-7 model — four categories, the service-ratio + variety-multiplier growth model, and the typed `UnlockRule` / `TriggerRule` gates. **Currency revised 2026-09-08:** the two-currency 🧱/🔬 design this document was drafted against was replaced by a single currency, **coins** (1 coin ≈ 1 expected second of study); §3's cost columns and §3.5 were re-denominated accordingly, and the research step is gone — a building whose unlock rule passes is bought straight away. See prd.md *Cosmetics System*.
- **Scope of this pass:** *representative breadth* — full coherent arcs across all four categories with ~54 anchor buildings individually specced; the long-tail variants (cosmetic re-skins, minor tier infills) are described as patterned templates rather than itemized. This keeps the design coherent and reviewable and gives Phase 9 a clear queue without committing to hundreds of hand-authored rows up front.
- **Construction loop (2026-09-19):** placement is no longer a purchase — a building is placed as a *construction site* and paid down by answering questions while the camera is zoomed in on it; there is no wallet; upgrades are sites priced at the difference. Designed in **§8**, implemented in plan.md Phase 10. §3 prices are unchanged in meaning (coins ≈ seconds of study) but are now the *total* a site must be paid to open.
- **Letters (2026-09-28 / 29):** the sticker-bubble beat delivery is replaced by citizen *letters* (interrupting, spoken, never expiring), pedestrian bubbles for ambient praise, and a *Math City Times* front page for milestones and warnings; chapter one is a scripted home → school → park; the bottom bar becomes sites → requested → four folders; housing splits into two ladders; the one v1 event is a beat-triggered *block party*. Designed in **§10**, implemented as plan.md Phase 10 steps 1–6. §4's beat catalog is unchanged in content — only its delivery moved.
- **Source of truth note:** once Phase 9 starts wiring content, the building/beat **IDs here become the source of truth**, mirrored by [building_registry.dart](lib/domain/city/building_registry.dart) and [beat_registry.dart](lib/domain/city/beat_registry.dart) — exactly as `curriculum.md` is mirrored by `generator_registry.dart`.

---

## 1. References & Lessons Learned

Phase 8 exists so the building DAG *feels infinite without becoming a junk drawer*
(see [plan.md](plan.md) Risks). Before designing, we studied how established
city-builders pace their progression — what makes unlocks feel rewarding, and
what makes them feel like a grind. Findings below, then what Math City borrows
and what it deliberately rejects.

### 1.1 What the reference games do

**SimCity 4 — reward buildings & the RCI feedback loop.**
SC4's headline progression is *unlock-by-need* and *unlock-by-population*: reward
buildings (and whole zone tiers) appear as the city crosses population thresholds
and as mayor rating / demand rises. Underneath sits the **RCI loop** (Residential
/ Commercial / Industrial): residents create demand for jobs, jobs create demand
for residents, and the three must stay *balanced* — a lopsided city stalls or
abandons. Desirability is local (the mayor's house and parks raise the
desirability of nearby tiles). The lesson: a small set of **interdependent
categories whose imbalance the player can feel** produces emergent, legible
progression without a scripted tech tree.

**Cities: Skylines (I & II) — milestone XP pacing.**
Progress is gated by *milestones*; almost every building has upgraded versions
that unlock as the city grows, so the player is "constantly looking forward to
the next milestone." Cities: Skylines II refined this into **Expansion Points**
that accrue two ways: **passively** (steady drip from population + happiness) and
**actively** (bursts from placing/upgrading service buildings, signature
buildings, expanding roads). The stated design goal: let players build the city
they want — *a small, well-run town should still progress* — rather than forcing
everyone toward a high-population end-game. The lesson: **steady passive drip +
active bursts**, and **don't make scale mandatory** to feel progression.

**Anno series — need-driven tier-ups.**
Residents sit in tiers (e.g. Anno 117's Liberti → Plebians → …). Each tier has a
set of **needs** (food, public services, fashion); satisfy them and residents
*upgrade to the next tier*, which unlocks more advanced buildings — which in turn
have their own, higher needs. The main loop *is* need-satisfaction → tier-up →
new needs. Production-chain ratios reward keeping supply matched to demand. The
lesson: **needs surface the next unlock**; progression reads as "the town asked
for X, I provided it, now the town wants Y."

**SimCity BuildIt — the cautionary case.**
Its progression is widely critiqued: the soft-currency economy is so tight that
*leveling up doesn't feel good* — players sometimes deliberately avoid it because
each new tier raises costs faster than rewards. The lesson (a **reject**):
unlocks must feel like a *reward for play*, never a tax that makes the next thing
harder to afford. Artificial scarcity + pay-to-skip timers are exactly the
free-to-play patterns Math City's PRD forbids.

**Township / Stardew Valley — the cozy loop.**
Even "relaxing" games run on a tight, satisfying core loop: venture → gather →
return → **reinvest in a visible upgrade** → repeat. The reward is that the loop
is *short* and the reinvestment is *immediately visible*. The tension worth
naming: cozy aesthetics can still hide a grind. The lesson: keep the
answer→earn→place→see-it-grow loop short and always-positive; no fail states.

### 1.2 What Math City borrows

1. **Need-driven discovery (Anno + SC4 "unlock by need").** The citizen demand
   bubble *is* the need signal. A building's catalog card only appears after the
   player reads the demand beat that asks for it (already true in Phase 7 via
   `requiredBeatsRead`). Phase 8 scales this into **arcs**: satisfying one tier's
   need surfaces the next tier's demand ("the apartments are full — what about a
   high-rise?").
2. **Within-category upgrade arcs (Cities: Skylines).** Every category is a
   legible ladder (housing: single home → duplex → apartment → high-rise → …),
   each rung gated on the previous rung + a population / lifetime-coin threshold.
   The player always has a visible "next rung."
3. **Steady drip + active bursts (CS2 Expansion Points).** Maps onto the coin
   economy for free: coins drip from *every* correct answer (steady, scaled by
   the answer streak); the **band-crossing bonus** arrives in bursts on
   per-concept band-crossings (active). Math practice is the XP source — the
   kid earns progression by *learning*, which is the whole point of the app.
4. **Category-balance feedback (SC4 RCI / Anno ratios).** Already modeled in
   [population_model.dart](lib/domain/city/population_model.dart): service-ratio
   ceilings + a variety multiplier + a lopsidedness penalty. Beats *narrate* the
   imbalance ("trash everywhere!", "all shops and nowhere to live") so the kid
   understands *why* growth stalled and what to build next.
5. **Short, visible, always-positive reinvestment loop (cozy games).** Answer
   math → earn coins → place a building → watch population tick up and a praise
   bubble pop. Keep it short; keep it kind.

### 1.3 What Math City rejects

1. **Tight soft-currency walls / pay-to-skip (SimCity BuildIt).** No
   monetization, no timers, no artificial scarcity. The *only* "cost" of progress
   is math practice. Unlocking must always feel like a reward.
2. **Fail states — bankruptcy, abandonment, RCI collapse (SC4).** Too punishing
   for ages 6–14. Imbalance only ever **slows growth** (a soft population cap) and
   raises a gentle demand bubble; it never destroys what the kid built.
3. **Real-time/energy gating (mobile city-builders).** No "come back in 4 hours."
4. **Deep production chains (Anno).** Too complex for the target age. We abstract
   supply/demand to **service ratios + variety**, not multi-good logistics.
5. **Mandatory high-population end-game (SC4).** Like CS2's stated goal, a kid who
   builds a small cozy town should still feel a full progression arc. Scale is an
   option, not a requirement.

### 1.4 Sources

- [Progression Control in Sim City BuildIt — Game Developer](https://www.gamedeveloper.com/design/progression-control-in-sim-city-buildit) (cautionary tight-economy analysis)
- [SimCity 4 Reward Buildings — StrategyWiki](https://strategywiki.org/wiki/SimCity_4/Reward_Buildings) (unlock-by-population / unlock-by-need)
- [RCI / Zoning & Demand — StrategyWiki](https://strategywiki.org/wiki/SimCity_4/Zoning_and_Demand) and [SC4D Encyclopaedia: RCI](https://wiki.sc4devotion.com/index.php?title=RCI) (category-balance feedback loop)
- [Cities: Skylines Milestones — Paradox Wiki](https://skylines.paradoxwikis.com/Milestones) and [Cities: Skylines II Game Progression feature](https://www.paradoxinteractive.com/games/cities-skylines-ii/features/game-progression) (milestone / Expansion Point pacing)
- [Anno 117 Beginner's Guide — Into Indie Games](https://intoindiegames.com/walkthroughs/anno-117-pax-romana-beginners-guide/) and [Anno 1800 Production Chains — Fandom](https://anno1800.fandom.com/wiki/Production_chains) (need-driven tier-ups, balance ratios)
- [Cosy games still maintain "the grind" — GamingBible](https://www.gamingbible.com/features/stardew-valley-like-games-maintain-grind-mentality-044899-20240118) (cozy-loop tension)

---

## 2. Categories

Math City keeps the **four** Phase-7 categories (the `BuildingCategory` enum in
[category.dart](lib/domain/city/category.dart)). Each plays a distinct role in
the growth model so that a balanced city outgrows a lopsided one — the RCI lesson,
softened for kids into "slows growth" rather than "collapses."

| Category (`enum`) | Display | Growth role | Variety-counts? |
|---|---|---|---|
| `housing` | Homes | **The spine.** Housing sets the raw population *ceiling* (`populationContribution`). (The civic anchors — mayor's office, town hall, city hall, post office, library — sat here as `civicHousing` until 2026-10; they're now `services`.) | Mostly no (housing tiers aren't "celebrated for variety") |
| `services` | Services | **The enabler.** Gating infrastructure (power, water, waste, health) lifts the service ceilings so housing can actually fill; soft services (education, safety, transit) add desirability. | Yes |
| `commercial` | Commercial | **The multiplier.** Shops/food/offices raise desirability via the variety bonus and give the town life; over-building them without housing triggers the lopsidedness penalty. | Yes |
| `entertainment` | Entertainment | **The delight.** Parks/culture/recreation are the cozy, praise-heavy channel; they feed the variety multiplier and anchor the happiest beats. | Yes |

**How the categories interact (the growth model, already implemented):**
- **Housing** contributes `populationContribution`; the sum is the raw ceiling.
- **Gating services** (`power`, `clinic`, `waste`, and Phase-8's new `water`) cap
  the population the city can actually support — the thinnest gating service wins,
  each with a small free allowance so a brand-new hamlet isn't pinned at zero.
- **Soft services** (`school`, plus Phase-8 `police`/`fire`/`transit`) are
  *non-gating* amenities — they don't hard-cap growth but feed desirability.
- **Variety** across `services` / `commercial` / `entertainment` adds a capped
  desirability multiplier (livelier mix → denser city).
- **Lopsidedness** (amenities dwarfing housing) applies a desirability penalty.

Phase 8 does **not** change these mechanics — it populates the catalog that feeds
them. New service IDs (`water`, `police`, `fire`, `transit`) are content additions
to the existing `serviceProvision` map and `gatingServiceIds` set, not new
machinery. *(`water` joins the gating set; `police`/`fire`/`transit` are soft.)*

---

## 3. Building catalog

The full DAG. Each category below is a within-category arc rooted (directly or
indirectly) at `mayors_office`. Tier (Early / Mid / Late / Capstone) is a
narrative pacing label, not a schema field — it maps loosely to the rising
population / lifetime-coin gates in the unlock rule.

**Reading the spec tables.** Columns: **Coins** = `coinCost` (per placement;
one coin ≈ one expected second of study, so the parenthesis is the price in
minutes of math — see prd.md *Cosmetics System*, revised 2026-09-08), **Pop** =
`populationContribution`, **Service** = `serviceProvision` (`id:capacity`), **V** =
`varietyContribution`, **Foot** = `footprint` (`w×h` tiles). The **Unlock rule**
column is the typed `UnlockRule`, written in shorthand:

- `B` (bare building id) → `requiredBuildingsPlaced` includes B
- `pop≥N` → `minPopulation: N`
- `life🪙≥N` → `minLifetimeCoins: N` (lifetime coins = total seconds studied)
- `reads:beat_id` → `requiredBeatsRead` includes that demand beat (the discovery
  gate — the card stays hidden until the player opens that bubble; see §4)

Every non-starter building names exactly one demand beat in `reads:` — that beat
is what reveals its catalog card; once revealed it is bought straight away for its
coin price (there is no separate research/unlock step any more). `✓P7` marks the ten buildings already shipped
in the Phase-7 registry (IDs and Phase-7 numbers preserved).

**Footprint scale.** `1×1` is the base unit — a single house lot. Sizes scale with
how big the real building reads, *not* with how much land we want to spend (land
isn't scarce: the player unlocks more space over time via Phase-9 land expansion,
so footprints aim for *plausibility*, not economy). Guidelines used below:

- **Small shops & utilities** (market stall, coffee shop, bakery, water tower,
  bookshop) — `1×1`–`1×2`.
- **Houses → blocks** grow along the ladder: home `1×1` → duplex `1×2` →
  townhouse row `3×1` (long & thin) → apartment `2×2` → mid-rise `2×3`.
- **Towers stay compact but tall** — `high_rise` / `luxury_condo` / `business_tower`
  / `observation_tower` sit on a `2×2`–`3×3` base; their *scale is conveyed by
  height in the art*, not by sprawling footprint (realistic, and keeps skylines
  legible).
- **Civic & big services** (town/city hall, hospital, school, power station, water
  treatment) — `2×2`–`3×3`.
- **Naturally rectangular things are rectangular** — sports field `3×2`, solar
  farm `4×4` (NB drew the lot square — reconciled 2026-06-12), townhouse row `1×3`.
- **Capstone attractions sprawl** — stadium / shopping mall `4×4`, zoo `5×5`,
  amusement park `6×6`. These are deliberately large "wow" builds that **assume an
  expanded map** (the beginner `12×12` map can't hold a `6×6` park alongside a
  city — see §7 on land expansion / starting map size).
- **Footprint orientation follows the art** (2026-06-12). NB tends to draw a
  rectangular building's long axis toward screen lower-right regardless of the
  prompt, so a `W×H` row is reconciled to the generated sprite at wiring time
  (`duplex`/`post_office` → `2×1`, `town_hall` → `3×2`, `townhouse_row` →
  `1×3`, `aquarium` → `4×3`). Orientation is purely cosmetic — the placement
  engine is orientation-agnostic, and mirroring the art instead would flip its
  shadow direction.

### 3.1 Civic & Housing (`civicHousing`)

> **2026-10:** the enum is now `housing` ("Homes"); the civic-core line
> and the library/post office below moved to `services`.

**Civic-core line** (unique narrative anchors; gate later arcs):

| Building | Coins | Pop | Service | V | Foot | Unlock rule |
|---|---|---|---|---|---|---|
| ✅ `mayors_office` 🏛️ ✓P7 | 0 | 0 | — | – | 2×2 | *open* (starter, **unique**) |
| ✅ `town_hall` 🏤 | 720 (12 min) | 0 | — | – | 3×2 | `mayors_office` + pop≥20 · reads:`demand_town_hall` (**unique**) |
| ✅ `city_hall` 🏙️ | 2400 (40 min) | 0 | — | – | 3×3 | `town_hall` + pop≥80 · reads:`demand_city_hall` (**unique**) |
| ✅ `library` 📚 | 300 (5 min) | 0 | — | – | 2×2 | `school` · reads:`demand_library` |
| ✅ `post_office` 📮 | 300 (5 min) | 0 | — | – | 2×1 | `town_hall` · reads:`demand_post_office` |

**Housing line** (the population spine — 7-rung ladder, rising `Pop`):

| Building | Coins | Pop | Service | V | Foot | Unlock rule |
|---|---|---|---|---|---|---|
| ✅ `single_home` 🏠 ✓P7 | 60 (1 min) | 4 | — | – | 1×1 | `mayors_office` · reads:`demand_first_home` |
| ✅ `duplex` 🏘️ | 120 (2 min) | 8 | — | – | 2×1 | `single_home` + pop≥8 · reads:`demand_duplex` |
| ✅ `townhouse_row` 🏘️ | 300 (5 min) | 12 | — | – | 1×3 | `duplex` + pop≥12 · reads:`demand_townhouse_row` |
| ✅ `apartment` 🏢 ✓P7 | 120 (2 min) | 16 | — | – | 2×2 | `single_home` + pop≥8 · reads:`demand_apartment` |
| ✅ `mid_rise_apartment` 🏢 | 720 (12 min) | 30 | — | – | 2×3 | `apartment` + pop≥30 · reads:`demand_mid_rise` |
| ✅ `high_rise` 🌆 | 1500 (25 min) | 60 | — | – | 3×3 | `mid_rise_apartment` + pop≥60 + life🪙≥3600 · reads:`demand_high_rise` |
| ✅ `luxury_condo` 🏨 | 3000 (50 min) | 50 | — | ✅ | 3×3 | `high_rise` + life🪙≥7200 · reads:`demand_luxury_condo` |
| ✅ `farmhouse` 🏡 | 90 (1.5 min) | 3 | — | – | 2×2 | `single_home` · reads:`demand_farmhouse` (countryside flavor) |

### 3.2 Services (`services`)

Gating infrastructure (hard population caps) + soft amenities (desirability only).
Gating-service rows are `varietyContribution: true` (matching Phase 7); soft
services are `false`. **Education moved here from `civicHousing`** per the
2026-05-31 decision.

**Power** (`power`, gating):

| Building | Coins | Service | V | Foot | Unlock rule |
|---|---|---|---|---|---|
| ✅ `power_plant` ⚡ ✓P7 | 120 (2 min) | `power:200` | ✅ | 2×2 | `single_home` · reads:`demand_power` |
| ✅ `power_station` 🏭 | 900 (15 min) | `power:500` | ✅ | 3×3 | `power_plant` + pop≥40 · reads:`demand_power_station` |
| ✅ `solar_farm` ☀️ | 1800 (30 min) | `power:800` | ✅ | 4×4 | `power_station` + life🪙≥5400 · reads:`demand_solar_farm` |

**Water** (`water`, gating — **new service ID**):

| Building | Coins | Service | V | Foot | Unlock rule |
|---|---|---|---|---|---|
| ✅ `water_tower` 🚰 | 120 (2 min) | `water:150` | ✅ | 1×1 | `single_home` · reads:`demand_water` |
| ✅ `water_treatment` 💧 | 900 (15 min) | `water:500` | ✅ | 3×3 | `water_tower` + pop≥40 · reads:`demand_water_treatment` |

**Waste** (`waste`, gating):

| Building | Coins | Service | V | Foot | Unlock rule |
|---|---|---|---|---|---|
| ✅ `waste_management` 🚮 ✓P7 | 120 (2 min) | `waste:150` | ✅ | 2×2 | `single_home` + pop≥12 · reads:`demand_waste` |
| ✅ `recycling_center` ♻️ | 900 (15 min) | `waste:400` | ✅ | 2×3 | `waste_management` + pop≥40 · reads:`demand_recycling` |

**Health** (`clinic`, gating):

| Building | Coins | Service | V | Foot | Unlock rule |
|---|---|---|---|---|---|
| ✅ `clinic` 🏥 ✓P7 | 120 (2 min) | `clinic:50` | ✅ | 2×1 | `single_home` · reads:`demand_clinic` |
| ✅ `hospital` 🚑 | 1500 (25 min) | `clinic:200` | ✅ | 3×3 | `clinic` + pop≥60 · reads:`demand_hospital` |

**Education** (`school`, soft):

| Building | Coins | Service | V | Foot | Unlock rule |
|---|---|---|---|---|---|
| ✅ `school` 🏫 ✓P7 | 120 (2 min) | `school:60` | – | 2×3 | `single_home` · reads:`demand_school` *(was `civicHousing` in P7)* |
| ✅ `high_school` 🎓 | 900 (15 min) | `school:150` | – | 3×3 | `school` + pop≥40 · reads:`demand_high_school` |

**Safety** (soft — **new service IDs `police` / `fire`**):

| Building | Coins | Service | V | Foot | Unlock rule |
|---|---|---|---|---|---|
| ✅ `fire_station` 🚒 | 600 (10 min) | `fire:100` | – | 2×2 | `town_hall` · reads:`demand_fire` |
| ✅ `police_station` 🚓 | 600 (10 min) | `police:100` | – | 2×2 | `town_hall` · reads:`demand_police` |

**Transit** (soft — **new service ID `transit`**):

| Building | Coins | Service | V | Foot | Unlock rule |
|---|---|---|---|---|---|
| ✅ `bus_depot` 🚌 | 900 (15 min) | `transit:200` | – | 2×3 | `city_hall` · reads:`demand_bus_depot` |

**Wellness** (soft — a variety amenity with no gating service; `V ✅` so it
feeds the desirability multiplier):

| Building | Coins | Service | V | Foot | Unlock rule |
|---|---|---|---|---|---|
| ✅ `gym` 🏋️ | 600 (10 min) | — | ✅ | 2×2 | `sports_field` · reads:`demand_gym` |

### 3.3 Commercial (`commercial`)

Shops / food / offices — the desirability-multiplier and "town life" channel. All
`varietyContribution: true`, no `populationContribution`.

**Food & daily goods:**

| Building | Coins | Foot | Unlock rule |
|---|---|---|---|
| ✅ `market_stall` 🍎 | 90 (1.5 min) | 1×1 | `single_home` · reads:`demand_market_stall` |
| ✅ `grocery` 🛒 ✓P7 | 120 (2 min) | 1×2 | `single_home` · reads:`demand_grocery` |
| ✅ `supermarket` 🏪 | 720 (12 min) | 2×3 | `grocery` + pop≥20 · reads:`demand_supermarket` |
| ✅ `bakery` 🥐 | 300 (5 min) | 1×2 | `grocery` · reads:`demand_bakery` |
| ✅ `coffee_shop` ☕ ✓P7 | 120 (2 min) | 1×1 | `single_home` · reads:`demand_coffee_shop` |
| ✅ `restaurant` 🍽️ | 600 (10 min) | 1×2 | `coffee_shop` · reads:`demand_restaurant` |
| ✅ `farmers_market` 🧺 | 300 (5 min) | 2×2 | `farmhouse` · reads:`demand_farmers_market` |

**Retail & offices:**

| Building | Coins | Foot | Unlock rule |
|---|---|---|---|
| ✅ `bookshop` 📖 | 300 (5 min) | 1×1 | `library` · reads:`demand_bookshop` |
| ✅ `toy_store` 🧸 | 300 (5 min) | 1×2 | `grocery` · reads:`demand_toy_store` |
| ✅ `clothing_store` 👕 | 600 (10 min) | 1×2 | `supermarket` · reads:`demand_clothing_store` |
| ✅ `office_building` 🏬 | 900 (15 min) | 2×2 | `town_hall` · reads:`demand_office` |
| ✅ `shopping_mall` 🛍️ | 2400 (40 min) | 4×4 | `supermarket` + `clothing_store` + pop≥80 · reads:`demand_shopping_mall` *(multi-parent)* |
| ✅ `business_tower` 🏢 | 3000 (50 min) | 2×2 | `office_building` + pop≥80 + life🪙≥5400 · reads:`demand_business_tower` |

### 3.4 Entertainment (`entertainment`)

Parks / culture / recreation — the cozy, praise-heavy delight channel. All
`varietyContribution: true`, no `populationContribution`.

**Green & cozy:**

| Building | Coins | Foot | Unlock rule |
|---|---|---|---|
| ✅ `park` 🌳 ✓P7 | 120 (2 min) | 2×2 | `single_home` · reads:`demand_more_parks` *(recurring — see §4)* |
| ✅ `playground` 🛝 | 120 (2 min) | 1×2 | `park` · reads:`demand_playground` |
| ✅ `community_garden` 🌻 | 180 (3 min) | 2×2 | `park` + pop≥12 · reads:`demand_community_garden` |
| ✅ `fountain_plaza` ⛲ | 600 (10 min) | 2×2 | `town_hall` · reads:`demand_fountain_plaza` |
| ✅ `botanical_garden` 🌺 | 1200 (20 min) | 3×3 | `community_garden` + pop≥50 · reads:`demand_botanical_garden` |

**Recreation & culture:**

| Building | Coins | Foot | Unlock rule |
|---|---|---|---|
| ✅ `sports_field` ⚽ | 600 (10 min) | 3×2 | `school` · reads:`demand_sports_field` |
| ✅ `swimming_pool` 🏊 | 720 (12 min) | 2×2 | `sports_field` · reads:`demand_swimming_pool` |
| ✅ `movie_theater` 🎬 | 900 (15 min) | 2×3 | `restaurant` · reads:`demand_movie_theater` |
| ✅ `museum` 🏛️ | 1200 (20 min) | 3×3 | `library` · reads:`demand_museum` |
| ✅ `stadium` 🏟️ | 2700 (45 min) | 4×4 | `sports_field` + pop≥80 · reads:`demand_stadium` |

**Capstone attractions** (aspirational, late-game, signature praise beats):

| Building | Coins | Foot | Unlock rule |
|---|---|---|---|
| ✅ `zoo` 🦁 | 3600 (1 h) | 5×5 | `botanical_garden` + pop≥100 · reads:`demand_zoo` |
| ✅ `aquarium` 🐠 | 3600 (1 h) | 4×3 | `museum` + pop≥100 · reads:`demand_aquarium` |
| ✅ `amusement_park` 🎢 | 5400 (1.5 h) | 6×6 | `stadium` + pop≥120 + life🪙≥10800 · reads:`demand_amusement_park` |
| ✅ `observation_tower` 🗼 | 7200 (2 h) | 2×2 | `city_hall` + life🪙≥14400 · reads:`demand_observation_tower` |

### 3.5 Economy sanity check

*(Re-denominated 2026-09-08 for the single-currency coin economy — coins =
expected seconds of study, so every price reads as minutes of math. These are
first-draft numbers for playtest tuning; the old 🧱 tiers mapped 1:1 onto a
minutes ladder, see the table in the rework PR.)*

- **Coin curve** runs 60–120 (1–2 min; starters) → 300–720 (5–12 min; the
  median building is 600 = 10 min) → 900–1800 (15–30 min; late) → 2400–7200
  (40 min–2 h; landmarks). At full streak a correct answer pays its concept's
  expected seconds (×1.5 on the keypad), so a 600-coin building is ~10 minutes
  of accurate work at any grade — a kindergartner and an 8th grader afford the
  same building after the same study time.
- **Whole catalog once over ≈ 57,700 coins ≈ 16 h of study.** Housing
  repeats (several homes/apartments per city) and land (600 for a block on
  the first new ring, +30% per ring beyond) push the long arc well past that.
  No artificial scarcity (the §1.3 reject) — everything is reachable through
  normal play.
- **`life🪙` gates** (3600 / 5400 / 7200 / 10800 / 14400 = 1 / 1.5 / 2 / 3 / 4 h
  of lifetime study) read as "you've practiced a lot" milestones. Capstones gate
  on lifetime coins so they feel earned by *total practice*, not just city
  state. Each gate is below the cumulative spend needed to reach it through the
  DAG, so it never binds harder than the prices already do.
- **Research is gone.** The band-crossing coin bonus (2× the concept's expected
  seconds, once per concept per threshold) is the single-currency descendant of
  the old +1 🔬 award — a burst on top of the steady per-answer drip.

### 3.6 Long-tail variants (patterned, not itemized)

Beyond the 54 anchors, the "feels infinite" long tail is generated by *pattern*,
not hand-authored rows:

1. **Cosmetic re-skins** of an existing rung — same stats, different
   `assetRef`/`emoji`, no new unlock logic (e.g. a blue-roof vs red-roof home).
2. **Tier infills** — a new rung slotted between two anchors when play shows a
   pacing gap; just a new `requiredBuildingsPlaced` link, no new mechanic.
3. **Map-themed variants** (countryside / city / futuristic — Phase 9 maps) — the
   same arc re-skinned per theme. The `farmhouse` / `farmers_market` pair is the
   first countryside seed.

**Anchor totals:** 13 civic & housing · 15 services · 13 commercial · 14 entertainment = **55**.

### 3.7 DAG sanity check

- **No cycles.** Every "chains from" points to an earlier or same-tier rung; the
  graph is a forest rooted at `mayors_office` → `single_home`, off which every
  service / commercial / entertainment arc hangs.
- **Multi-parent nodes** are intentional and narratively sensible:
  `shopping_mall` ← (`supermarket` + `clothing_store`); plus soft cross-links that
  read naturally — `library` ← `school`, `bookshop` ← `library`,
  `museum`/`sports_field` ← education/library, `farmers_market` ← `farmhouse`.
  No building depends on an unrelated cross-category prereq.
- **Every building has ≥1 trigger beat** in §4 (the `reads:` demand beat, at
  minimum).

---

## 4. Story beat catalog

Mirrors §3. Three kinds (Phase-7 `BeatKind`): **demand** (a request — also the
discovery gate via `requiredBeatsRead`), **praise** (placement celebration), and
**warning** (an imbalance the growth model is producing). Tone ∈ silly / civic /
cozy. Each beat below is `id` · tone · emoji `shortLabel` · longText · trigger
summary. Trigger shorthand: `+B` present, `−B` absent, `pop≥N`, `age(B)≥N`
(building age in rounds), `fired:X` (`requiredBeatsFired`), `🪙since≥N`
(`minCoinsEarnedSinceLastBeat`, coins ≈ seconds of study). The exact `TriggerRule` encodes in Phase 9.

> **Delivery revised 2026-09-28 — see §10.** Demand beats now arrive as *letters*
> from a named citizen (interrupting, spoken, never expiring; arrival is the
> discovery gate, not reading). Praise beats triggered by the building that just
> opened are *thank-you replies* to the letter that asked; every other praise
> beat is a bubble over a pedestrian near the building. Warnings and milestones
> are *Math City Times* front pages. A demand treats a building with an open
> site as present. The tables below are unchanged.

> **Authoring convention.** A demand beat fires when its prereq is present and its
> target building is still absent (`+prereq −self`, plus any pop gate matching the
> §3 unlock rule). Once the building is placed it flips to `completed` and clears
> (the Phase-7 demand-completion behavior). Praise beats fire on `+self`.

### 4.1 Demand beats (one per non-starter building — the discovery gates)

**Civic & housing:**

| Beat | Tone | Sticker | Text | Trigger |
|---|---|---|---|---|
| ✅ `demand_first_home` ✓P7 | cozy | 🏠 a home! | "We've got a mayor's office but nowhere to live yet — could we get a house, please?" | `+mayors_office −single_home −apartment` |
| ✅ `demand_duplex` | cozy | 🏘️ share a yard | "Two families want to share a yard — a duplex would fit them both nicely." | `+single_home pop≥8 −duplex` |
| ✅ `demand_townhouse_row` | cozy | 🏘️ row houses | "Lots of folks want to live close together — how about a row of townhouses?" | `+duplex pop≥12 −townhouse_row` |
| ✅ `demand_apartment` ✓P7 | cozy | 🏢 more homes! | "More families want to move in but every house is full — an apartment block would help." | `+single_home pop≥8 −apartment` |
| ✅ `demand_mid_rise` | cozy | 🏢 go taller | "The apartment filled up in a flash — a taller mid-rise would house even more." | `+apartment pop≥30 −mid_rise_apartment` |
| ✅ `demand_high_rise` | civic | 🌆 to the sky | "People are lining up to move in — a high-rise tower would reach for the sky!" | `+mid_rise_apartment pop≥60 −high_rise` |
| ✅ `demand_luxury_condo` | silly | 🏨 fancy! | "Mr. Alvarez sold his avocados for a fortune and wants a fancy condo." | `+high_rise −luxury_condo` |
| ✅ `demand_farmhouse` | cozy | 🏡 chickens? | "Someone wants chickens and a big garden — a farmhouse on the edge of town?" | `+single_home −farmhouse` |
| ✅ `demand_town_hall` | civic | 🏤 town hall | "The mayor's office is bursting at the seams — a proper town hall would give the town a real heart." | `+single_home pop≥20 −town_hall` |
| ✅ `demand_city_hall` | civic | 🏙️ a city! | "The town's grown into a city — time for a grand city hall to run it all." | `+town_hall pop≥80 −city_hall` |
| ✅ `demand_library` | cozy | 📚 books! | "The kids have read every book in the school twice — can we build a library?" | `+school −library` |
| ✅ `demand_post_office` | civic | 📮 mail! | "Letters are piling up at the town hall — a post office would sort things out." | `+town_hall −post_office` |

**Services:**

| Beat | Tone | Sticker | Text | Trigger |
|---|---|---|---|---|
| ✅ `demand_clinic` ✓P7 | civic | 🏥 a clinic? | "Someone tripped chasing the ice-cream truck and needs to see a doctor — could we build a clinic?" | `+single_home −clinic` |
| ✅ `demand_power` ✓P7 | civic | ⚡ power! | "The lights keep flickering and the fridges are getting warm — the town really needs a power plant." | `+single_home −power_plant` |
| ✅ `demand_water` ⚠ | civic | 🚰 water! | "The taps are sputtering and the gardens are going brown — the town needs a water tower." | `+single_home −water_tower` |
| ✅ `demand_waste` ✓P7 ⚠ | civic | 🚮 trash! | "The neighborhood is tired of stepping over garbage — we need a Waste Management facility before it gets worse!" | `+single_home pop≥12 −waste_management` |
| ✅ `demand_power_station` ⚠ | civic | 🏭 brownouts | "The power plant's maxed out and brownouts are spreading — a bigger power station would keep the lights on." | `+power_plant pop≥40 −power_station` |
| ✅ `demand_solar_farm` | cozy | ☀️ go green | "Why not go green? A solar farm would power the whole city from sunshine." | `+power_station −solar_farm` |
| ✅ `demand_water_treatment` ⚠ | civic | 💧 clean water | "More homes means more water — a treatment plant would keep it flowing and clean." | `+water_tower pop≥40 −water_treatment` |
| ✅ `demand_recycling` | cozy | ♻️ recycle | "We're throwing away things we could reuse — a recycling center would help the town go green." | `+waste_management pop≥40 −recycling_center` |
| ✅ `demand_hospital` ⚠ | civic | 🚑 hospital | "The clinic can't keep up with everyone — the city really needs a proper hospital." | `+clinic pop≥60 −hospital` |
| ✅ `demand_school` ✓P7 | civic | 🏫 a school? | "The neighborhood kids have nowhere to practice their math — could we build a school?" | `+single_home −school` |
| ✅ `demand_high_school` | civic | 🎓 high school | "The kids have outgrown the school — a high school is the natural next step." | `+school pop≥40 −high_school` |
| ✅ `demand_fire` | civic | 🚒 fire truck! | "Someone's stove caught fire and there's no truck nearby — a fire station, please!" | `+town_hall −fire_station` |
| ✅ `demand_police` | civic | 🚓 police? | "A few too many bikes have gone missing — a police station would help everyone feel safe." | `+town_hall −police_station` |
| ✅ `demand_bus_depot` | civic | 🚌 buses! | "Walking everywhere is tiring — a bus depot would get folks around the city." | `+city_hall −bus_depot` |
| ✅ `demand_gym` | silly | 🏋️ get fit | "All that running at the field gave folks the bug — could we build a gym to work out indoors too?" | `+sports_field −gym` |

**Commercial:**

| Beat | Tone | Sticker | Text | Trigger |
|---|---|---|---|---|
| ✅ `demand_market_stall` | cozy | 🍎 a stall | "A little market stall would be a sweet first shop for the neighborhood." | `+single_home −market_stall` |
| ✅ `demand_grocery` ✓P7 | cozy | 🛒 groceries? | "Folks are tired of driving far for milk and bread — a grocery store would be so handy." | `+single_home −grocery` |
| ✅ `demand_supermarket` | cozy | 🏪 bigger! | "The grocery's always crowded — a big supermarket would have room for everyone." | `+grocery pop≥20 −supermarket` |
| ✅ `demand_bakery` | silly | 🥐 fresh bread | "The whole street woke up dreaming of warm bread — a bakery, please!" | `+grocery −bakery` |
| ✅ `demand_coffee_shop` ✓P7 | cozy | ☕ coffee? | "A cozy coffee shop would give everyone a warm place to meet up — what do you think?" | `+single_home −coffee_shop` |
| ✅ `demand_restaurant` | cozy | 🍽️ dinner out | "Coffee's lovely, but folks are hungry for dinner out — a restaurant?" | `+coffee_shop −restaurant` |
| ✅ `demand_farmers_market` | cozy | 🧺 farm fresh | "The farmhouse has extra veggies to sell — a farmers market would be perfect." | `+farmhouse −farmers_market` |
| ✅ `demand_bookshop` | cozy | 📖 a bookshop | "Readers want their own copies to keep — a bookshop next to the library?" | `+library −bookshop` |
| ✅ `demand_toy_store` | silly | 🧸 toys! | "Every kid in town has the same birthday wish this year: a toy store!" | `+grocery −toy_store` |
| ✅ `demand_clothing_store` | cozy | 👕 new clothes | "Folks want something new to wear — a clothing store would be a hit." | `+supermarket −clothing_store` |
| ✅ `demand_office` | civic | 🏬 jobs | "Grown-ups need somewhere in town to work — an office building?" | `+town_hall −office_building` |
| ✅ `demand_shopping_mall` | civic | 🛍️ one big roof | "All these shops could share one big roof — a shopping mall!" | `+supermarket +clothing_store pop≥80 −shopping_mall` |
| ✅ `demand_business_tower` | civic | 🏢 booming | "Business is booming — a tall business tower would put the city on the map." | `+office_building pop≥80 −business_tower` |

**Entertainment:**

| Beat | Tone | Sticker | Text | Trigger |
|---|---|---|---|---|
| ✅ `demand_more_parks` ✓P7 | cozy | 🌳 a park? | "The town's feeling a little grey — a new park would brighten everyone's day." | `+single_home 🪙since≥600` *(recurring)* |
| ✅ `demand_playground` | cozy | 🛝 playground | "The little ones need somewhere to climb and slide — a playground!" | `+park −playground` |
| ✅ `demand_community_garden` | cozy | 🌻 grow together | "Neighbors want to grow tomatoes together — a community garden?" | `+park pop≥12 −community_garden` |
| ✅ `demand_fountain_plaza` | cozy | ⛲ town square | "The town square feels empty — a fountain plaza would make it sparkle." | `+town_hall −fountain_plaza` |
| ✅ `demand_botanical_garden` | cozy | 🌺 rare plants | "The garden's a hit — imagine a whole botanical garden of rare plants." | `+community_garden pop≥50 −botanical_garden` |
| ✅ `demand_sports_field` | civic | ⚽ let's play | "The school kids need somewhere to run and play — a sports field!" | `+school −sports_field` |
| ✅ `demand_swimming_pool` | silly | 🏊 so hot! | "It's sweltering and everyone's fighting over the sprinkler — a swimming pool?" | `+sports_field −swimming_pool` |
| ✅ `demand_movie_theater` | cozy | 🎬 movie night | "Friday nights need a movie — can we build a theater?" | `+restaurant −movie_theater` |
| ✅ `demand_museum` | civic | 🏛️ our story | "The town's got stories to tell — a museum would show them off." | `+library −museum` |
| ✅ `demand_stadium` | civic | 🏟️ go team! | "The team's outgrown the field — a stadium would pack in the crowds!" | `+sports_field pop≥80 −stadium` |
| ✅ `demand_zoo` | silly | 🦁 a zoo! | "A lonely penguin needs a home — and so do its friends. A zoo, please!" | `+botanical_garden pop≥100 −zoo` |
| ✅ `demand_aquarium` | silly | 🐠 fishy | "The museum's little fish tank started a craze — let's build a whole aquarium." | `+museum pop≥100 −aquarium` |
| ✅ `demand_amusement_park` | silly | 🎢 coaster! | "The whole city is chanting for a roller coaster — an amusement park!" | `+stadium pop≥120 −amusement_park` |
| ✅ `demand_observation_tower` | civic | 🗼 the view | "The city's so beautiful now — a tower to see it all from the very top." | `+city_hall −observation_tower` |

### 4.2 Praise beats (placement celebrations)

| Beat | Tone | Sticker | Text | Trigger |
|---|---|---|---|---|
| ✅ `praise_first_home` ✓P7 | silly | 🎉 home sweet home | "The new home is cozy! Mrs. Pomeroy moved her cat in already — she sends thanks." | `+single_home` |
| ✅ `praise_school` | civic | 🔔 first bell | "The school bell rang for the first time — the kids can't wait for math class!" | `+school` |
| ✅ `praise_town_hall` | civic | 🎀 ribbon cut | "Ribbon cut! The new town hall already feels like the heart of the town." | `+town_hall` |
| ✅ `praise_library` | cozy | 📚 storytime | "Storytime at the library is packed — kids are reading more than ever." | `+library` |
| ✅ `praise_grocery` ✓P7 | silly | 🛒 yum! | "The new grocery is a hit — Mr. Alvarez bought twelve avocados and won't say why." | `+grocery` |
| ✅ `praise_coffee_shop` ✓P7 | cozy | ☕ cozy! | "The coffee shop smells amazing — half the town is in there swapping stories." | `+coffee_shop` |
| ✅ `praise_hospital` | civic | 🚑 thank you | "The new hospital is open and the doctors send their heartfelt thanks, Mayor." | `+hospital` |
| ✅ `praise_solar_farm` | cozy | ☀️ sunshine | "The solar farm gleams in the sun — the whole city runs on sunshine now." | `+solar_farm` |
| ✅ `praise_recycling` | cozy | ♻️ green day | "Recycling day is the neighborhood's new favorite — green and clean!" | `+recycling_center` |
| ✅ `praise_high_rise` | silly | 🌆 what a view | "Whoa — you can see the whole town from the top floor! Residents are thrilled." | `+high_rise` |
| ✅ `praise_museum` | civic | 🏛️ grand opening | "The museum's grand opening drew a line all the way around the block." | `+museum` |
| ✅ `praise_stadium` | silly | 🏟️ the wave | "The first game sold out — the crowd did the wave for ten whole minutes!" | `+stadium` |
| ✅ `praise_zoo` | silly | 🦁 hello! | "The penguins have settled in and the whole city came to say hello." | `+zoo` |
| ✅ `praise_amusement_park` | silly | 🎢 wheee! | "The roller coaster's first riders are still grinning — what a day!" | `+amusement_park` |
| ✅ `praise_observation_tower` | cozy | 🗼 magical | "From the tower the city looks magical at night. You built this, Mayor." | `+observation_tower` |

### 4.3 Warning beats (imbalance the growth model is producing)

These narrate *why growth stalled*. The capacity-pressure cases are encoded as
the `⚠`-marked **demand** beats in §4.1 (each names the upgrade that relieves the
pressure, so the warning *and* the unlock are one bubble). The two genuinely
ratio-driven cases below have no single target building, so they need a small
`TriggerRule` extension (see §7) — drafted here, wired in Phase 9.

| Beat | Tone | Sticker | Text | Trigger (needs §7 extension) |
|---|---|---|---|---|
| ✅ `warn_lopsided` | civic | 🏚️ no homes! | "So many shops and not enough homes — folks love to visit, but nobody can stay! Let's build some housing." | `lopsided` flag (amenities ≫ housing) |
| ✅ `warn_growth_stalled` | civic | 🐌 stuck | "The city's stopped growing — something's holding it back. Check your power, water, clinics, and trash." | `population == capacity < housing` |

### 4.4 Recurring & milestone beats

| Beat | Kind | Tone | Text | Trigger |
|---|---|---|---|---|
| ✅ `demand_more_parks` ✓P7 | demand | cozy | (see §4.1 — re-fires with coin spacing even after a park exists) | `+single_home 🪙since≥600` |
| ✅ `praise_established_town` ✓P7 | praise | civic | "The town's really taking shape — folks are proud to call it home. Nice work, Mayor!" | `+single_home age(mayors_office)≥10 fired:praise_first_home` |
| ✅ `milestone_big_city` | praise | civic | "From a single office to a whole skyline — what an incredible journey, Mayor." | `+high_rise age(mayors_office)≥40 fired:praise_established_town` |

### 4.5 Beat catalog totals

54 demand (one per non-starter building; 5 marked `⚠` are warning-toned
capacity asks) · 15 praise · 2 ratio-warnings · 3 recurring/milestone = **~74
beats** in this first pass. The hundreds-of-beats target is reached in Phase 9 by
adding flavor variants (multiple interchangeable texts per trigger, picked at
random) — a content multiplier on the same trigger set, not new mechanics.

---

## 5. Asset checklist

Bundled third-party assets must be **CC0, CC-BY, or equivalent —
CC-BY-NC and CC-BY-NC-SA are excluded** (matches [curriculum.md](curriculum.md)
§7 and the licensing rules in [CLAUDE.md](CLAUDE.md)). Attribution accrues in
[LICENSES_THIRD_PARTY.md](LICENSES_THIRD_PARTY.md). **AI-generated building art
is a separate bucket** — we own the rights to outputs under the generator's
commercial-use terms; any *style-anchor reference images* used to constrain the
generator are still attributed if their source license requires it.

**Per-building need:** one raster sprite, **PNG with transparency**, single
dimetric 2:1 projection, sized to its §3 footprint (`1×1`–`6×6`), with a base
anchor point so the sprite sits on the grid. Phase-7's opaque `assetRef` makes
the emoji-placeholder → sprite swap a resolver change with no domain churn.

### 5.1 Building art pipeline — locked 2026-06-04

**Pipeline: Nano Banana, style-anchored to hand-curated reference images.** A
small set of 2–3 anchor refs (e.g. one home, one tall building, one
cozy/park) — sourced from a CC0 isometric kit so the style influence is
licensing-clean (**Kenney's "Isometric Tiles" series** is the leading anchor
source per the prior-session Kenney research) — is fed on *every* prompt so
palette, line weight, shadow direction, and projection stay coherent across all
54 buildings.

**Scale: 1 tile = 10m × 10m on the ground.** Pinned because a residential
street (6m roadway + 2m sidewalk × 2) is exactly one tile wide, and 10m/tile
sanity-checks across the catalog (a 1×1 `single_home` reads as a 10×10m lot, a
2×2 `apartment` as a 20×20m footprint, etc.). Capstones (`stadium`,
`shopping_mall`, `zoo`, `amusement_park`) are intentionally stylised-small
relative to real-world counterparts so they remain buildable on the player's
grid; their *iconic art cues* (stadium roof, rollercoaster silhouette) carry
the recognition, not square-meterage. The prompt template uses absolute
meters — `"a 20m x 20m footprint"` — to give Nano Banana a consistent scale
reference across the catalog. Height is conveyed by the building's *name*
(`high_rise`, `tower`, `mid_rise`) rather than an explicit meters figure.

**Variants per building.** Generic buildings placed many times (low-rung
housing, parks, coffee shop) ship with multiple sprite variants chosen at
random per placement; unique and rare-late-game buildings ship with one. See
§5.4 for the per-building counts. Phase-9 adds `BuildingType.numVariants` +
`BuildingPlacement.assetVariantIndex` to wire this in.

**Workflow (per building):**
1. Compose the prompt: same anchor refs + per-building noun phrase + tier
   descriptor + "2:1 dimetric, transparent background."
2. Generate 4–6 variants; pick best; light cleanup (trim, base alignment).
3. Side-by-side coherence check every ~10 buildings — drift becomes visible
   quickly; if it has, re-lock the anchors before continuing.
4. Save under `assets/buildings/<building_id>.png`; `building_registry.dart`'s
   `assetRef` points to it. Rendered as Flame sprites (the existing isometric
   renderer already loads tiles by path).

**Hard rules:**
- **No procedural `CustomPainter` art for buildings.** The Phase-7 placeholders
  (colored tile + emoji + label) read as flat / cardboard-y; we won't extend the
  approach to real buildings. *Procedural diagrams for math content
  (`FractionBar`, `Clock`, …) are unaffected — those stay procedural per
  [curriculum.md](curriculum.md).*
- **No mixing finished sprites from different CC0 packs.** Style seams between
  artists are immediately visible to kids and read as amateur.
- **No multi-source generation.** Same anchor refs, same generator, every time.
- **No text on any sprite** — no shop signs, brand names, building lettering,
  street numbers, or other readable characters. Required because the renderer
  flips sprites horizontally per placement to make the building's "front" face
  the nearest road (see §7 *Sprite facing*); mirrored text would read backwards.
  Enforced by appending `"No text."` to every prompt
  ([generate_prompts.py](../tools/sprite_pipeline/generate_prompts.py)).

### 5.2 Alternatives considered (research log)

Recorded so the decision is reviewable and we don't re-litigate it next session.

| Option | Why considered | Why rejected |
|---|---|---|
| **CC0 vector pack as the only source** (Kenney Isometric Vector Buildings) | Vector = beautiful, scales infinitely, CC0, $0 cost. | Covers ~25–30 of the 54 anchors; **missing solar farm, water tower, amusement park, zoo, aquarium, observation tower, recycling** — the late-game capstones the player works toward. Backfilling them by mixing other packs hits the style-seams rule. |
| **Mix multiple CC0 packs** (Kenney + Freepik + OpenGameArt) | Could plug the catalog holes from disparate CC0 sources. | Visible style seams between artists — kids notice and it reads amateur. Hard rule in §5.1. |
| **Procedural `CustomPainter` buildings** (parameterized, mirrors `curriculum.md`'s diagram strategy) | Infinite scaling, no asset pipeline, no licensing surface. | Phase-7 placeholders demonstrated the problem: parameterized shapes look flat next to real sprites. Hard rule in §5.1. |
| **Commission a freelance vector artist** | Best aesthetic ceiling; one consistent hand across the catalog. | ~$1.5–3k indie for the 10-building Phase-7 set; ~$8–20k indie for the full 55 (sources: Whimsy Games, Pixune, 2D Will Never Die — see prior-session research notes). Out of budget for a free hobby project; calendar time (months for 55) also bad. |
| **Recraft V4 Vector** (native SVG GenAI, "Style Lock") | True SVG output; strongest style-consistency feature among native-vector tools; paid plan grants commercial rights. | First-hand evaluation (2026-06-04) unimpressive at the quality bar we want for game art. |
| **Magnific AI Vector** | Also true SVG output. | First-hand evaluation unimpressive (prior session). |
| **Midjourney / SDXL / Flux → Vectorizer.ai trace** | Painterly look possible; Flux + LoRA is the strongest consistency tactic across many assets. | Raster→SVG traces produce thousands of anchor points — heavy, slow to render, painful to clean. Painterly mismatches the chunky-iso aesthetic. |
| **Nano Banana, style-anchored to CC0 refs ← chosen** | Raster output is a native fit for the Flame sprite pipeline (no vector-trace tax). 2026 quality on the iso / clean-geometric end is strong. Anchor-refs-on-every-prompt is the right consistency tactic for 55+ assets. Commercial rights covered by the generator's TOS; reference-style attribution clean via CC0 sources. | Trade-offs: per-building curation cost; coherence drifts and must be re-checked every ~10 buildings; not vector (loses infinite scaling — acceptable since target devices are phones at known DPI ranges). |

### 5.3 Audio

Deferred to Phase 12 per [plan.md](plan.md), listed for completeness: a
building-placed SFX and a bubble-pop SFX cover the whole catalog; capstones may
get a one-off fanfare. Source CC0 from Freesound / OpenGameArt.

### 5.4 Sprite variant counts

**Total: 97 sprites for the 55 anchor buildings.**

Rubric: unique or capstone → 1 · common mid-arc → 2 · frequently placed → 3 ·
highest-volume (low-rung housing, parks, coffee shop) → 4–5. Authoritative copy
of these counts mirrors in
[tools/sprite_pipeline/generate_prompts.py](tools/sprite_pipeline/generate_prompts.py)'s
`VARIANT_COUNTS` dict (the script emits an `Nx` prefix on each generated prompt
from this); keep both in sync when tuning.

**Civic & Housing — 32 sprites**

| Building | Variants | Building | Variants |
|---|---|---|---|
| `mayors_office` | 1 | `apartment` | 4 |
| `town_hall` | 1 | `mid_rise_apartment` | 2 |
| `city_hall` | 1 | `high_rise` | 2 |
| `library` | 2 | `luxury_condo` | 2 |
| `post_office` | 2 | `farmhouse` | 3 |
| `single_home` | 5 | | |
| `duplex` | 4 | | |
| `townhouse_row` | 3 | | |

**Services — 20 sprites**

| Building | Variants | Building | Variants |
|---|---|---|---|
| `power_plant` | 2 | `school` | 2 |
| `power_station` | 1 | `high_school` | 1 |
| `solar_farm` | 1 | `fire_station` | 1 |
| `water_tower` | 2 | `police_station` | 1 |
| `water_treatment` | 1 | `bus_depot` | 1 |
| `waste_management` | 2 | `gym` | 1 |
| `recycling_center` | 1 | | |
| `clinic` | 2 | | |
| `hospital` | 1 | | |

**Commercial — 23 sprites**

| Building | Variants | Building | Variants |
|---|---|---|---|
| `market_stall` | 3 | `bookshop` | 1 |
| `grocery` | 2 | `toy_store` | 1 |
| `supermarket` | 1 | `clothing_store` | 1 |
| `bakery` | 2 | `office_building` | 2 |
| `coffee_shop` | 4 | `shopping_mall` | 1 |
| `restaurant` | 2 | `business_tower` | 1 |
| `farmers_market` | 2 | | |

**Entertainment — 22 sprites**

| Building | Variants | Building | Variants |
|---|---|---|---|
| `park` | 5 | `movie_theater` | 1 |
| `playground` | 3 | `museum` | 1 |
| `community_garden` | 2 | `stadium` | 1 |
| `fountain_plaza` | 1 | `zoo` | 1 |
| `botanical_garden` | 1 | `aquarium` | 1 |
| `sports_field` | 2 | `amusement_park` | 1 |
| `swimming_pool` | 1 | `observation_tower` | 1 |

### 5.5 Road tiles — decided 2026-06-11; implemented 2026-06-12

Roads are **auto-generated**, not hand-placed: `generateRoads()`
([road_network.dart](lib/domain/city/road_network.dart)) hugs each building
cluster and connects clusters into one network, returning a set of road tiles.
**Implemented (2026-06-12, device-verified):** the tiles render as composited
sprite art — see *Resolution* at the end of this section; the flat grey
diamond fill survives only as the brief async-load fallback.

**The tile set — 7 sprites (5 core + 2 safety).** A road tile connects only to
its **4 orthogonal grid neighbours**, so there are 2⁴ = 16 possible
neighbour masks. The 2:1 dimetric diamond survives **horizontal and vertical
mirroring but *not* 90° rotation** (rotating a 2:1 diamond yields a wrong 1:2),
so the available symmetry group is the flip group `{identity, H, V, 180°}` — not
the full rotate-and-reflect group a square top-down tileset enjoys. Collapsing
the 16 masks under that group yields **7 distinct sprites**:

| Sprite | Connects | Covered by flips | Status |
|---|---|---|---|
| `road_cross` | 4-way (+) | symmetric (no flip) | core |
| `road_tee` | 3-way (T) | 1 sprite → all 4 orientations via H/V/180 | core |
| `road_straight` | 2 opposite | 1 sprite → both diagonals via flip | core |
| `road_curve_ud` | 2 adjacent (opens up/down) | 1 → 2 via V-flip | core |
| `road_curve_lr` | 2 adjacent (opens left/right) | 1 → 2 via H-flip | core |
| `road_deadend` | 1-way (stub) | 1 → 4 via flips | safety |
| *(isolated)* | none (0-way) | symmetric | optional — reuse `road_cross` or skip |

**Two curve sprites, not one,** because flips can't perform the 90° rotation that
would turn an "opens-up" bend into an "opens-right" bend — the iso projection
costs exactly one extra curve versus a rotatable top-down set. In practice the
hug-ring + connector generator emits only **≥2-connection** tiles, so
`road_deadend` and the isolated tile essentially never occur; ship `road_deadend`
as a cheap renderer fallback and skip the isolated tile.

**Required code — the autotiling resolver (✅ done 2026-06-12).** For each road
tile the renderer computes its **4 orthogonal road-neighbour mask** and maps it
to a `(sprite, transform)` pair, `transform ∈ {none, flipH, flipV, flip180}` —
the road analogue of the building **Sprite facing** flip (§7). Implemented as
the pure function `roadSpriteFor` in
[road_sprites.dart](lib/domain/city/road_sprites.dart) (all 16 masks covered by
a flip-algebra round-trip test in `test/domain/city/road_sprites_test.dart`);
the board renders the resolved sprite with canvas mirroring in
[city_board_component.dart](lib/game/city/city_board_component.dart)
(`_drawRoadTile`), drawn after the terrain pass so the overscan rim isn't
clipped by later grass diamonds.

**Art conventions** (shared with building sprites, §5.1): 2:1 dimetric, **192 px**
authoring tile, anchored to the NB road look, **no text**.
Road-specific: the asphalt must **exit each connected diamond edge exactly at its
midpoint** so neighbouring tiles join seamlessly; per the §5.1 10 m/tile scale a
road is **6 m roadway + 2 m sidewalk each side** (= one tile wide). Each road tile
is a **flat 1×1 ground tile** that *replaces* the terrain diamond — not an
extruded object.

**Resolution — generation method (2026-06-12): build-time compositor, geometry
from code + surface from NB.** Two generation methods were tried and rejected
first-hand: (a) "one NB prompt emits the whole sheet" — tiles came out
inconsistent and edges didn't meet at the diamond-edge midpoints, breaking
seamless tiling; (b) pure procedural fills — flat color next to painterly NB
buildings reads as cardboard (same failure as the Phase-7 placeholders). The
shipped pipeline splits the difference:
[compose_roads.py](tools/sprite_pipeline/compose_roads.py) renders each tile's
**geometry analytically** (signed-distance fields in top-down meter space,
inverse-projected per pixel, 4× supersampled — so edge-midpoint crossings,
6 m + 2 m + 2 m widths, curve radii, and tile-periodic dash spacing are exact by
construction) and fills it with **textures quilted out of a single NB-generated
reference tile**,
[raw_sheets/road_style_ref.jpeg](tools/sprite_pipeline/raw_sheets/road_style_ref.jpeg)
(asphalt + sidewalk blocks mean-normalized and re-blended; yellow dash color,
slab-joint and curb styling matched to the same ref). Output: the 6 sprites as
final `assets/buildings/road_<shape>.png` on a 200×100 canvas — a 192×96
diamond plus a **0.4 m overscan rim** so adjacent road tiles overlap a hair
instead of showing grass through AA-thinned shared edges (road tiles therefore
draw after the full terrain pass). No `process.py` involvement — the compositor
emits game-ready PNGs directly, so the slice-step + 1×1-flat-tile-path ideas
from the 2026-06-11 draft are moot. Re-rolling the look = drop in a new
`road_style_ref.jpeg`, re-run the script. This is the *one sanctioned
exception* to §5.1's "no procedural building art" rule — road tiles are flat
geometric ground, not buildings, and the surface pixels are still NB's.

---

## 6. Implementation status

<!-- IMPL_STATUS_BEGIN (auto-generated by tools/city_builder/sync_implementation_status.py) -->
- **Implementation status (auto-updated 2026-10-02):**
  - §3 buildings: **55 / 55 wired** — see ✅ marks in §3.1–§3.4. Source of truth: [building_registry.dart](lib/domain/city/building_registry.dart).
  - §4 beats: **74 / 74 wired** — see ✅ marks in §4.x. Source of truth: [beat_registry.dart](lib/domain/city/beat_registry.dart).
  - Sprite art: **55 / 55 wired buildings have processed art** in [assets/buildings/](assets/buildings/). Still on the box placeholder: (none).
  - To refresh these counts and the per-row ✅ marks, run `python3 tools/city_builder/sync_implementation_status.py`.
<!-- IMPL_STATUS_END -->

✅ markers per §3 building and §4 beat are **auto-managed by**
[tools/city_builder/sync_implementation_status.py](tools/city_builder/sync_implementation_status.py)
(mirroring [tools/curriculum/sync_implementation_status.py](tools/curriculum/sync_implementation_status.py)),
syncing against `building_registry.dart` / `beat_registry.dart` /
`assets/buildings/`. Run it after any registry or sprite change; the rollup
below and the per-row marks refresh idempotently.

---

## 7. Open questions

**Resolved during Phase 8 drafting (2026-05-31):**
- **Education category** → moved to `services` (`school` + `high_school`). Phase 9
  applies the one-field category change to the existing `school` row.
- **Water** → a **hard-gating** service (`water` joins `gatingServiceIds`), arc
  `water_tower` → `water_treatment`.
- **Housing depth** → keep all **7 rungs**; tune pacing by playtest.
- **Capstone gating** → capstones gate on **lifetime coins** (1–4 h of total
  study, re-denominated 2026-09-08) so they read as "you've practiced a lot"
  trophies. Applied in §3; confirm feel in playtest.

**Resolved 2026-06-04 (art-pipeline session):**
- **Sprite facing** → one sprite per building variant, all generated in the
  same south-west-facing convention Nano Banana produces by default (entrance
  on the bottom-left face). The renderer **flips horizontally per placement**
  when that orientation would point the building's front toward the nearest
  adjacent road. **No 4-facing rotation system** — mobile-iso convention is
  fixed camera + at most 2 effective facings; 4× generation cost not justified
  for a kids math game. The §5.1 "No text on any sprite" hard rule is the
  corollary that makes horizontal mirroring legal (mirrored text reads
  backwards). Phase 9 adds (a) a `BuildingPlacement.flipped: bool` column
  (additive, default `false` — no schema-wipe needed), (b) a flip-decision step
  in `road_network.dart` that walks each placed building and picks the
  orientation whose south-west face touches the most adjacent road tiles, and
  (c) a `flipHorizontally: bool` parameter on the sprite-draw call in the Flame
  city renderer.
- **No camera rotation in v1** → fixed isometric camera angle, no
  clockwise/counter-clockwise rotation control. Mobile-iso convention; players
  adapt in seconds; would gate on the 4-facing system above. Forward-compatible
  if added in a later phase — `BuildingPlacement.flipped` extends cleanly to a
  `facing: enum` if the decision is ever revisited.

**Still open (need Phase-9 implementation or playtest):**
- **Multi-tile footprints (up to `6×6`).** Every Phase-7 building is `1×1`; this
  catalog uses footprints from `1×1` to `6×6`, including rectangular ones (`3×1`,
  `4×2`, `4×3`). The placement invariant in
  [placement_rules.dart](lib/domain/city/placement_rules.dart) already walks the
  real footprint ring, but the **renderer, tap-to-place hit-testing, and road
  generation** need verification/work for multi-tile (and non-square) buildings
  before these can ship. First Phase-9 task on the art/placement track.
- **Starting map size & land expansion.** The beginner map is `12×12`
  ([city_map_registry.dart](lib/domain/city/city_map_registry.dart)). With the
  realistic footprints above, that fills up by mid-game and *cannot* hold the
  late/capstone builds (a `6×6` amusement park is a quarter of it). Phase 9's
  **land expansion** is therefore a prerequisite for the late game, not optional
  polish — and the beginner map may want a modest bump. The big capstone unlock
  rules (`pop≥100`+, `life🪙≥10800`+) already pace these well past the point where a
  player would have expanded. Confirm the starting size + expansion cadence in
  Phase 9.
- **`TriggerRule` extension for ratio warnings.** `warn_lopsided` and
  `warn_growth_stalled` (§4.3) can't be expressed with the current
  buildingsPresent/absent/pop/age/beats/coins fields — they need the growth
  model to surface a `lopsided` boolean and a `growthStalled` boolean into
  `TriggerContext`. Small, additive; the only mechanic touch Phase 9 needs beyond
  content. Everything else in this doc fits the existing typed rules.
- **Flavor-variant beats.** §4.5's path to "hundreds of beats" is multiple
  interchangeable texts per trigger, chosen at random. Confirm the
  `StoryBeat`/registry shape wants a `List<String>` of longTexts vs. separate beat
  rows — a Phase-9 authoring-ergonomics call.
- **Service-ratio & cost tuning.** All §3 numbers are designed-coherent
  placeholders; final values come from Phase-9 playtest (per plan.md's standing
  Phase-9 open question on residents-per-service and variety curves).
- ~~**Per-tier upgrades vs. distinct types.**~~ **Resolved 2026-09-19 (§8.6):**
  distinct types, linked by `upgradesFrom`. An upgrade is a construction site
  priced at the difference; the in-place `maxTier` / `assetRefByTier` path is
  superseded. Which arcs are ladders is still confirmed per arc in Phase 10.

---

## 8. Construction loop (designed 2026-09-19)

**Status:** designed in a brainstorm session (18 directions → 3 → 1, then
knob-by-knob decisions); implementation is [plan.md](plan.md) **Phase 10**.
Supersedes the "instantly buyable" placement model in prd.md *City Builder*,
the §7 "per-tier upgrades vs. distinct types" question, and the Phase-9
"upgrade tiers keep the footprint" task.

### 8.1 The problem it solves

The city screen and the question flow felt like two apps joined by a coin
balance and a FAB. Coins are an abstraction: answer → number goes up → later,
elsewhere, number goes down → building appears. Nothing on either screen
*pointed* at the other. The fix is not decoration around the seam — it is
making the question flow **the act of building**.

### 8.2 The loop

1. **A demand beat fires** (unchanged). The building it unlocks is
   **highlighted** in the catalog and the expanded beat card carries a
   *Build it* action. (Derivation is the existing inverse link: a beat
   highlights every `BuildingType` whose `unlockRule.requiredBeatsRead`
   contains it.)
2. **Place the footprint.** No coins change hands. The yellow ghost fades
   into a **construction site** (stage-0 art), the camera **zooms** to that
   neighbourhood, the site pins to the bottom of the screen, the city dims
   behind it, and the spin wheel appears above the site. *Zoom, never swap* —
   the player must feel they went closer to their city, not to a different
   screen.
3. **Spin → block of questions**, exactly as today: 8-segment wheel, blocks
   of 1–6 questions sized to ~25 s, MC/keypad by band, red explanation screen
   on a miss.
4. **Every coin earned pays into the site.** A bar reads `180 / 300 🪙`. The
   site's sprite advances through construction stages as the bar fills —
   **no stage text**, the art alone says how far along it is.
5. **Block ends → summary card over the site** (coins this block, streak,
   any unlocks). Primary action *Spin again*; secondary *Back to city*. The
   player stays zoomed in by default.
6. **Bar reaches the price → the building opens**: final sprite swaps in,
   the praise beat fires (the mayor replies to the citizen who asked),
   population ticks. Camera zooms back out.
7. **Pause at any point** (back / zoom out). A site persists across sessions
   with its paid-in coins — a half-built stadium is a better reason to come
   back tomorrow than a coin balance was.

### 8.3 Currency: coins stay, the wallet goes

- **Coins stay** as the unit. They don't fully make sense diegetically, and
  that's fine — Mario collects coins to rescue a princess. Kids read a coin
  instantly. The pitch is *"this building costs 300 coins; pay it off by
  answering questions."*
- **No wallet.** A coin exists only inside a site. `Players.coinBalance` is
  dropped; `lifetimeCoinsEarned` stays (it drives the `life🪙` unlock gates and
  the progress screen's "total study time"). **Everything with a price is a
  site** — buildings, upgrades, land blocks (600 on the first ring, +30% per ring), parks — so there is
  never a state where coins are earned into nothing, and the question flow is
  only reachable *through* a site.
- **Earning rules unchanged.** Streak ramp (0.2 → 1.0 over five), keypad ×1.5,
  band-crossing bonus, wrong answer = 0 and streak reset. They move the bar by
  different amounts per answer, which is fine for a coin — money is a unit
  whose real-world referent is naturally variable in size. (This is exactly
  why "shifts" and "days" were rejected as the unit: a day has a fixed expected
  size, so a day that's worth more because you concentrated harder reads as a
  lie. Question-count fails the same test and additionally breaks the
  same-study-time-for-every-grade fairness that `coin_economy.dart` is built
  on.)
- **Migration:** schema bump, wipe-and-recreate per the pre-launch precedent.
  Existing balances are dropped.

### 8.4 Progress readout — three layers, one number

| Where | What | Why |
|---|---|---|
| Site HUD, always | Bar + `paid / price 🪙` | The absolute, fixed total the player is working toward |
| Site sprite | Construction stage from the paid fraction (draft thresholds 0 / ⅓ / ⅔ / done) | Position, legible to a six-year-old, no text |
| Commit screen, once, before placing | Price + a **personalised estimate** — *"about 3 play sessions at your pace"* — from the player's recent coins-per-block | Answers "how much work is this?" honestly; because it never appears in the HUD it never has to agree with anything, and it quietly improves as the kid gets faster |

Rejected readouts: percent (relative), shifts / days (see 8.3), stage labels
("Roof · 2 of 4" — decided against; the sprite carries it), crew size as a
progress unit (it's velocity, not position — see 8.10).

### 8.5 Concurrency

- **At most 3 open sites.** Enough to choose where today's work goes; few
  enough that nothing is forgotten. Starting a fourth is blocked with a nudge
  that names the three.
- Tapping any site zooms into it; the shift's coins go to the site you're
  zoomed into.
- Sites can be **moved** freely, like buildings. **Cancelling** is an open
  question (8.11) — v1 default is *no cancel*, mirroring "no selling".

### 8.6 Upgrades — ladders paid for the difference

> **Housing revised 2026-09-29 — see §10.6.** The single spine below ended
> `high_rise → luxury_condo`, an upgrade that houses fewer people. It is now
> two ladders (`single_home → duplex → townhouse_row` and `apartment →
> mid_rise_apartment → high_rise`) with `luxury_condo` standalone, four more
> ladders added, the town-hall ladder upgrade-only, and the footprint
> invariant relaxed to *area never shrinks*. Delta pricing, relocation and
> the old-building-stands rule are unchanged.

An upgrade is a construction site placed *over or beside* an existing
building, priced at `target.coinCost − source.coinCost`.

| Housing spine | Full price | Upgrade delta | ≈ blocks at full streak |
|---|---|---|---|
| `single_home` (from scratch) | 60 | 60 | ~2 |
| → `apartment` | 120 | 60 | ~2 |
| → `mid_rise_apartment` | 720 | 600 | ~24 |
| → `high_rise` | 1500 | 780 | ~31 |
| → `luxury_condo` | 3000 | 1500 | ~60 |

Walking the whole spine drops from 5 400 to 3 000 coins, and each plot gets a
story — *"this was my first house and now it's a tower."* The top rungs are
still long; cutting the two landmark tiers ~30 % on top of delta pricing is
the draft recommendation, finalised by playtest.

- **Footprints grow** (1×1 → 2×2 → 2×3 → 3×3), so an upgrade **needs free
  tiles** — but the player may place the upgrade footprint **anywhere on
  owned land**, including the suburbs, without rearranging the old
  neighbourhood. Placing over the old building's own tiles is allowed when
  the grown footprint fits and the no-boxing-in rule holds.
- **The old building stays standing and counts** (population, services) until
  the upgrade opens; then it is removed and its plot clears. Net population
  change = target − source. No mid-construction dip.
- **Data model:** the in-place `currentTier` / `maxTier` / `assetRefByTier`
  path is superseded. An upgrade is a distinct-type placement carrying an
  `upgradesFrom` link to the placement it replaces. This resolves the §7
  "per-tier upgrades vs. distinct types" question in favour of distinct types.
- **Which arcs are ladders** (to confirm per arc in Phase 10): the housing
  spine above (`duplex`, `townhouse_row`, `farmhouse` are side rungs, not
  ladder steps); `power_plant → power_station → solar_farm`;
  `water_tower → water_treatment`; `clinic → hospital`;
  `school → high_school`; `mayors_office → town_hall → city_hall`;
  an entertainment ladder ending in `zoo` / `amusement_park` is the user's
  ask and still needs authoring. Upgrades are **parallel to** new builds,
  never a replacement — a town that only upgrades gets emptier, not bigger.

### 8.7 Camera and wheel

- `SpinScreen` stops being a pushed route and becomes an **overlay state of
  `CityScreen`**: Flame camera tweens to the site, the site anchors to the
  bottom of the viewport, a dim layer covers the rest, the wheel renders
  above. The PR #112 wheel art is unchanged; its static city backdrop is
  replaced by the live camera.
- **The PR #112 spin effect carries over to the live city** (restored
  2026-10-03, after PR #115 had dropped it with the static backdrop): the
  slight blur behind the wheel (sigma 2.5) smears sideways with wheel
  speed — easing up over ~⅓ s after a throw and calming as the wheel
  slows — and pale streaks fly out from the rim (`SpinStreaks`). The blur's feathered
  lower edge is stepped strips, not a `ShaderMask` — a `BackdropFilter`
  under a mask blurs nothing.
- `ResultScreen` becomes the summary card overlay of 8.2 step 5.
- **Question screens stay full-screen routes** pushed over the overlay
  (default, to confirm): they are the teaching surface, diagrams need the
  room, and a six-year-old shouldn't have a city to look at behind a
  question. The zoom in/out is what frames the session as one place.
- Navigation stack: *Home → City* (states: browsing / site-zoomed /
  spinning) *→ Question*. Back from site-zoomed = zoom out, not pop.

### 8.8 Construction stage art

A bottom-up 2D reveal of the final sprite was considered and rejected — on a
2:1 dimetric sprite the base isn't a horizontal line and a naive wipe shows the
roof before the walls. The interim plan is **generic overlays that never touch
the final sprite**:

| Stage | Art on the footprint |
|---|---|
| 0 | cleared dirt pad + fence hoarding |
| 1 | + foundation slab + crane |
| 2 | + scaffold cage + the final sprite as a ~35 %-opacity ghost |
| 3 | the final sprite |

Pad and fence are flat and footprint-parameterised (procedural `CustomPainter`
is fine); crane and scaffold are ~3 reusable sprites through the §5.1
pipeline. **Real per-building stage art is expected eventually** for the hero
landmarks — the user's call — but it is not a precondition for shipping the
loop.

### 8.9 First five minutes

> **Superseded 2026-09-29 by §10.4** (chapter one: office auto-placed, three
> scripted letters home → school → park, hand-over letter, hand animations,
> progressive disclosure). The paragraph below is the original sketch.

Strong guidance early, loosening later. The mayor's office is already placed
at creation; `demand_first_home` fires at once with its card auto-expanded and
*Build it* showing; the catalog shows only the highlighted `single_home`;
placing it zooms and opens the wheel without a further tap. After the first
building opens, guidance relaxes to the highlight-only affordance of 8.2
step 1. The construction loop *is* the first-launch tutorial — the Phase-12
tutorial item is folded into this.

### 8.10 Designed, deferred (not v1)

- ~~**Festival prep** — a community site; completion brings citizens visibly
  arriving and a party animation. The first non-building goal.~~ **Designed
  2026-09-29 as the block party — §10.7** (a cheap event site on an existing
  public space, beat-triggered by a housing gap, fills the town to capacity).
- **Repairs** — an existing building needs a shift of work. Hard rules so a
  big city never nags: at most 1 open repair, never more than 1 block, a
  cooldown independent of city size, and no visual decay beyond a small
  marker (no crumbling, no post-apocalypse).
- **Green space** — use the existing park buildings as the short-session sink
  before authoring new content.
- **Crew** — the streak rendered as workers on the site (a correct answer adds
  one, a miss sends one for coffee). Liked, but it's a *velocity* indicator
  and the visualisation is fiddly; revisit once the loop is live.

### 8.11 Open questions (Phase 10)

- ~~**Cancel a site?**~~ **Revised 2026-09-20 (later the same day): cancel
  is in, with a full refund as credit.** *(Button revised 2026-10-04: no
  longer red or labelled Cancel, which kids read as losing the coins. It
  reads ↩ 🪙 N, the dialog confirms with *Get 🪙 N back*, and the coins fly
  into the credit pill.)* Playtesting showed a placed-by-
  mistake site is a dead end once the 3-site cap is hit. A red *Cancel* on
  the site bar deletes the site; every coin paid into it comes back as
  `Players.creditBalance` (schema v17), shown as a pill in the city AppBar
  only while above zero. A green *Use N* on any site's bar pays credit in
  (as much as the site still needs; leftover stays), opening it — with the
  celebration — when that fills the bar. 100 % refund, no haircut: coins
  only come from answering questions, so moving them between sites can't be
  gamed, and a haircut would only punish a change of mind. No confirm
  dialog on *Use N* (it's fully reversible via cancel); one on cancelling a
  site with coins in it. The `ConstructionSites`
  row still carries no status column — its exits are *moved*, *opened* and
  now *cancelled* (deleted).
- ~~**Sell a finished building?**~~ **Revised 2027-01-02: a finished building
  can be taken down for half its full price** (`coinCost ~/ 2`, so upgrades
  count), paid as the same credit. Half, unlike a site's 100 %, because the
  building has already paid out population, unlocks and beats. Chosen over
  two rounds of mocks. Kids tap through pop-ups, so a confirmation alone is
  not the guard; in order:
  (1) the bin is **inside Move**, at the left end of the *Moving …* bar, and
  adds no height to any bar; (2) the sheet's big green button is *Keep it*,
  and going through with it takes a **1.5 s press and hold**; (3) *Put it
  back* floats over the map above the catalog and restores the same
  placement (spot, age, sprite, residents) for the refund. The offer
  survives a restart (`DemolishedBuildings`, schema v23, one row per city).
  It hides while the plot is in use and ends when the refund is spent or
  another building is taken down. Not offered for the civic core, in
  chapter one, or while the building is being upgraded or hosting a party.
  The sheet warns when the town would run short of a gating service.
  Residents leave through the normal population tick, and letters are
  re-evaluated, so a town that took down its only power plant is asked for
  one again. Rules in
  [demolition.dart](lib/domain/city/demolition.dart).
- **Question screens** full-screen (default) vs. drawn over the zoomed city.
- **Stage thresholds** (0 / ⅓ / ⅔ / done is a draft) and whether a stage swap
  deserves a small animation.
- **Landmark price cuts** on top of delta pricing.
- ~~**Which arcs are ladders**~~ **Resolved 2026-09-20** in
  `lib/domain/city/upgrade_ladders.dart`: the six §8.6 arcs as listed, plus
  two entertainment ladders — `park → botanical_garden → zoo` and
  `sports_field → stadium → amusement_park` (they sit on different arcs, so
  one green and one sports ladder rather than a single chain). **Revised
  again 2026-09-29 — §10.6:** housing split into two ladders, `luxury_condo`
  standalone, `community_garden` inserted into the green ladder, waste /
  grocery / office ladders added, town hall upgrade-only.
- **Estimate formula** for the commit screen (window size, cold start for a
  brand-new player).
- **Land blocks as sites** — the select-then-confirm `_BuyLandBar` flow
  becomes "start a land site"; decide whether a land site zooms to the block
  or to the nearest owned edge.
- **Recurring demands** (`demand_more_parks`) now point at a site to start
  rather than a purchase — confirm the beat copy still reads.

## 9. Animated city (mocked 2026-09-22 / 23)

The board is static. The PRD lists cars, lights, pedestrians and a day/night
cycle as Phase 12 extra credit; this section records the mock round that
scoped them so a later session can pick any idea up without re-deriving it.
Three live mock pages (HTML + JS on real sprites) live in
[tools/city_mocks/](tools/city_mocks/) — `python3 tools/city_mocks/build_sprites.py`
once, then open the pages in a browser. Published copies (private):
[29 animation ideas](https://claude.ai/code/artifact/01d2ac9b-bf6b-4d50-b324-a90ef8bc9b11),
[31 walker styles](https://claude.ai/code/artifact/267d9ac8-0a3e-4815-885c-2e2bb0a1102f),
[chosen citizen, walk + shoes](https://claude.ai/code/artifact/524f2d6f-eecf-4460-ae8a-bbf0f8b23c23).

### 9.1 Decisions

- **Art for moving things:** both routes stay open per idea. Code-drawn
  (Flame canvas) is the default; a Nano Banana sheet is only worth it for
  cars. **Cars (A2, shipped 2026-09-24):** one NB image per vehicle — a
  *turnaround sheet*, the same car drawn eight times in a ring on green,
  one per 45° screen heading, no shadows (the game draws the shadow). One
  vehicle per image is what keeps the car identical across headings; NB
  ignores per-cell heading instructions, so the heading of each ring
  position is typed into `process_vehicles.py` after a glance at the sheet
  (recipe + prompt in the [sprite pipeline README](tools/sprite_pipeline/README.md)).
  Eight headings rather than four because a 90° snap at a bend read as a
  flick; the two diagonal views are not mirrors (the lit side would flip).
  Do **not** ask NB for people or walk frames — it cannot keep a sheet
  consistent.
- **Day/night driver:** **D2, the ~8 min ambient loop (decided 2026-09-30,
  see §11).** D1 (device clock) and D3 (play-driven, one persisted hour) were
  the alternatives; the rendering is identical. The clock policy — frozen at
  9:30 through chapter one, then 5 min day + 3 min night, **running on
  through the question screens** (revised 2026-10-02) — is §11's S4.
- **Bespoke per-building animation:** a few landmarks only (§9.4).
- **Tap reactions:** yes, but the board hit-tests moving things **only when
  nothing is picked up and no site is selected**; otherwise the tap goes to
  placement as today.
- **Motion keeps going** under the wheel and the celebration (decided
  2026-09-23 after seeing it paused: a frozen city behind the wheel looked
  dead). Only the question screens, which cover the city, stop it.
- Everything lives in `lib/game/city/` behind the existing
  `CityBoardComponent` render pass; entities are merged into the
  depth-sorted building list. No domain or schema change except D3's hour.

### 9.2 The 29 ideas

Art: *code* = I draw it in Flame; *NB* = a sheet the user generates;
*anchors* = points I read off an existing sprite once; *pipeline* = an
offline `process.py` step. Effort: S < ½ day, M 1–2 sessions, L several.

| # | Idea | Art | Effort | Perf | Tier |
|---|---|---|---|---|---|
| A1 | Cars on the auto-roads, flat iso boxes; graph walk, right-hand lane 6.5 | code | M | light | **shipped 2026-09-24** (as A2 directly) |
| A2 | Same movers with painterly car sprites | NB | M | light | **shipped 2026-09-24** (`hatchback`; more kinds are one image each) |
| A3 | Fire-truck call-outs from the fire station, a bus that pauses at corners | code | M | free | nice |
| A4 | Traffic lights on cross/tee tiles, queueing behind the car ahead | code | M | light | nice |
| A5 | Headlight cones + tail lights at night (needs D) | code | S | light | nice |
| B1 | Pedestrians on the sidewalk band, code-drawn (§9.3) | code | M | light | **ship first — in progress** |
| B2 | Painterly pedestrian sprites | NB | L | light | later (skip) |
| B3 | Park life: wander inside park footprint, swing on playground, runaway balloon | code + anchors | M | free | **ship first — in progress** |
| B4 | Citizen thought bubbles (emoji) over random buildings, tap to pop | code | S | free | ship first |
| C1 | Birds in a loose V, screen-space, tap to scatter | code | S | free | ship first |
| C2 | Hot-air balloon drifting; occasional plane with contrail | code (NB optional plane) | S | free | nice |
| C3 | Cloud shadows drifting over ground and rooftops (multiply blend) | code | S | light | ship first |
| C4 | Rain shower / snow, short and rare | code | M | light | later |
| D1 | Day/night from the device clock | code | M | light | decide |
| D2 | Day/night as a slow ambient loop | code | M | light | decide |
| D3 | Day/night advanced by answered blocks | code | M | light | decide |
| D4 | Windows stay lit at night: emissive mask `<id>_v<n>_lit.png` (warm-bright pixels: r>205, g>150, b<175, r−b>55; cool-white threshold for offices TBD) drawn over the tinted sprite; per-building flicker | pipeline | M | light | ship first |
| D5 | Street lamps on every other road tile, switch on at dusk, light pools | code | S | light | nice |
| D6 | Stars, moon tracking the hour, fireflies over parks | code | S | free | nice |
| E1 | Amusement park: gondolas orbit the painted wheel, drop tower drops | anchors | M | free | nice |
| E2 | Fountain plaza: spray particles + ripples | anchors | S | light | nice |
| E3 | Power plant: cooling-tower steam, pulsing core glow | anchors | S | light | nice |
| E4 | Coffee shop: steam from the roof cup, sign glow at night | anchors | S | free | nice |
| E5 | Observation tower: red beacon, night searchlight sweep | anchors | S | free | nice |
| E6 | Flag waving on civic buildings | anchors | S | free | later |
| F1 | Working construction site: crane, hard-hats, dust, sparkle per stage | code | M | free | ship first |
| F2 | Opening day: sprite bounces in, neighbours gather, balloons | code | M | free | nice |
| G1 | Tap reactions: honk, wave, window blink + heart, scatter birds | code | M | free | nice |
| G2 | Idle camera drift after a few seconds, any touch stops it | code | S | free | nice |

**Build order:** B1 + B3 → D4 with a D driver → C1 + C3 + B4 → A1 → F1 →
A5, D5, G1, G2 → E1–E5.

### 9.3 Citizen spec (settled 2026-09-23)

Chosen from 31 styles: **P02 "toy chibi"** in **saturated shirts with dark
ink**, **knees-and-heel-lift** walk, **current shoe size**. Renderer of
record: `drawPed(ctx, x, y, dir, phase, look, style)` in
[tools/city_mocks/ped.js](tools/city_mocks/ped.js); the Dart port is a
straight translation of its canvas calls.

- **Proportions** (world px at the 64 px tile): height 15; head radius
  0.20 h; leg length 0.30 h; torso width 0.42 h; stride 0.20 h; jointed
  legs (`legW` 3.1) with a knee that bends on the swinging leg and a heel
  lift of 0.10 h; feet as dark ellipses 2.2 × 1.1; arms two-segment with
  round hands; outline ink `#2b2b3a` at 0.9 px; dot eyes; a hair cap when
  walking toward the camera, a full hair dome from behind; ground shadow
  ellipse at 25 % black.
- **Colours:** shirts from `#e0523f #3a7bd5 #f2b134 #3DA85F #8e5bd1 #ff8c42
  #f06292 #26c6da`; pants `#3a3f5c #4a4a4a #6b4b3a #2f5d8a`; five skins,
  six hairs (see `citizen()` in engine.js).
- **Draw order** (the user's two fixes): far arm → far leg → near leg →
  torso → near arm → head. "Near" is the side of the body facing the
  camera: with `sv = UNIT[(dir+1) % 4]` (the figure's right-hand side in
  screen space), the near screen side is `sign(sv.x · sv.y)`.
- **Sidewalk position.** In tile units the road sprites' asphalt spans
  ±0.3 about the centre line and the beige band 0.3–0.5, so walkers keep a
  lane of **±0.405 tile** along their right-hand axis (`kSidewalkLane`;
  14.5 screen px at the 64 px tile — 12 put the feet on the kerb). Walking
  tile-centre to tile-centre with that offset puts the corner of every bend
  in the asphalt, so [pedestrian_walk.dart](lib/domain/city/pedestrian_walk.dart)
  walks a **per-tile sidewalk path** instead: entry-edge point → corner →
  exit-edge point, where the corner is where the two offset lines meet
  (inside the inner-kerb triangle for a turn toward the lane, sweeping the
  outer sidewalk for a turn away), and at a dead end a detour 0.38 past the
  centre and around the cap. Walkers still cross a side street's mouth at a
  junction, on the sidewalk line — that is the "crossing" cars will have to
  respect (A4). The JS mock's `Mover` predates this and still cuts corners;
  the Dart is the reference. Cars use ±0.18 tile (6.5 px).
- **Movement:** same `Mover` as cars — at each tile centre pick a road
  neighbour (straight preferred, no U-turn unless dead end), speed ~0.16
  tiles/s, random 1.5–3.5 s pauses. Park wanderers pick random points in
  the park's footprint diamond instead.
- **Crowd (first pass):** three ages (kids 60 % with 1.35× head, faster;
  elders 90 % with cane, slower) and parent-and-child pairs; props and dogs
  as a second pass.

### 9.4 Landmark anchors (authoring px on the `_v1` sprite, 192 px/tile)

| Sprite | Anchor | Use |
|---|---|---|
| `amusement_park_v1` | wheel centre (690, 1005), radius 82 | E1 gondolas orbit (ellipse, y × 0.96) |
| `amusement_park_v1` | tower (580, 900) → (580, 775) | E1 drop ring climbs 4 s, holds 1 s, drops 0.5 s |
| `fountain_plaza_v1` | spout (192, 296); basin ellipse ~30 wide, 26 below | E2 |
| `power_plant_v1` | cooling tower (268, 330); core (200, 292) | E3 |
| `coffee_shop_v1` | cup (100, 84); sign glow (100, 96) | E4 |
| `observation_tower_v1` | beacon (200, 38); deck (200, 120) | E5 |
| `police_station_v1` | flag pole top (163, 226) | E6 |
| `playground_v1` | swing pivot (75, 300); balloon release (200, 250) | B3 |

Anchors convert to world space via the sprite box: `x = box.x + ax·(64/192)`
(see `Scene.anchor` in engine.js and `_drawSprite` in
`city_board_component.dart`). Other variants need their own row.

### 9.5 Street life: which vehicles, and how many movers

**Vehicle kinds.** Each is one NB 2 turnaround sheet
([tools/sprite_pipeline/raw_sheets/vehicle_prompts.txt](tools/sprite_pipeline/raw_sheets/vehicle_prompts.txt);
✅ cut and registered in `street_life.dart`; all 16 are in as of
2026-09-24, four with a mirrored or copied view noted for a later
re-roll).
Civilian kinds are always in the pool; the rest appear only while the
gating building is placed (one per building, capped), so the streets tell
the player what the city has.

| Kind | `--length` | Appears when | Count |
|---|---|---|---|
| `hatchback` ✅, `sedan` ✅, `suv` ✅, `van` ✅, `pickup` ✅ | 0.42–0.5 | always | weighted pool (4 / 3 / 2 / 1 / 1; pickup 3 with a `farmhouse`) |
| `taxi` ✅ | 0.46 | population ≥ 40 | pool weight 1, 2 with a `restaurant` |
| `bus` ✅ | 0.9 | `bus_depot` | 1 per depot, max 2 |
| `school_bus` ✅ | 0.8 | `school` / `high_school` | 1 per school, max 2 |
| `police_car` ✅ (one view mirrored) | 0.46 | `police_station` | 1 |
| `ambulance` ✅ | 0.55 | `clinic` / `hospital` | 1 (2 with both) |
| `fire_truck` ✅ (one view mirrored) | 0.8 | `fire_station` | 1 (drives around until A3 call-outs exist) |
| `garbage_truck` ✅ (magenta sheet; up/down views copied from neighbours) | 0.7 | `waste_management` / `recycling_center` | 1 |
| `mail_van` ✅ | 0.45 | `post_office` | 1 |
| `delivery_truck` ✅ (one view mirrored) | 0.6 | `supermarket` / `grocery` / `shopping_mall` | 1 |
| `tractor` ✅ | 0.4 | `farmhouse` / `farmers_market` | 1 |
| `ice_cream_truck` ✅ | 0.5 | `park` / `playground` / `amusement_park` | 1 |

**Budget (implemented 2026-09-24 in [street_life.dart](lib/domain/city/street_life.dart); the board replans on every placement, road change and population tick).** Inputs: live
population `P`, road-tile count `R`, placed building types. No absolute
caps anywhere — the map expands without limit, so every count is a
*density* that scales with the road network, bounded by population:

1. **Movers on the streets** `M = min(P, ⌊0.45 · R⌋)` — never more people
   out than live in the city, never more than one per ~2 road tiles.
   Before the first home nothing moves; the city comes alive as people
   move in. Constant density means a big city looks as busy per block as
   a small one, not busier.
2. **Cars** `C = min(⌊M / 3⌋, ⌊0.15 · R⌋)`. Gated kinds fill the car slots
   first (emergency → bus → service), one per gating building per the
   table; the remainder are civilians drawn from the weighted pool.
3. **Pedestrians** `= min(M − C, ⌊0.3 · R⌋)`; ages as today.
4. Recompute on every placement and population tick; keep existing
   movers, trim from the end, spawn the shortfall — counts drift, never
   pop.

What keeps an unbounded city cheap (the render/update cost, not the
counts, is what the old caps were guarding):

- **Stepping** is O(movers) and trivial: a 1 000-tile road network holds
  ~450 movers, a few µs each.
- **Car following** is the one quadratic piece (`vehicleBlocked` scans
  every other car). Bucket cars by tile and scan only the car's own tile
  and the next one along its heading — O(cars).
- **Painting** must cull to the viewport: the board already knows the
  camera's visible rect; skip movers whose position is outside it (plus a
  tile of margin). Off-screen movers still step, so they are in the right
  place when the camera pans back. Buildings would benefit from the same
  cull; today everything is painted every frame.

Worked: starter ring `R = 8, P = 0` → empty streets; first `single_home`
(`P = 4`) → 1 car, 2 walkers; the 2026-09 sample city (`R ≈ 26, P = 20`)
→ 3 cars, 7 walkers; a town with `R = 120, P = 400` → 18 cars, 36
walkers; `R = 1 000, P = 5 000` → 150 cars, 300 walkers, of which a
phone screen shows perhaps a tenth at a time. Today's fixed densities
(0.12 cars and 0.25 walkers per road tile, capped at 12 and 24) are what
this replaces.

**Cheap colour variants.** A civilian sheet can be recoloured in the
pipeline (hue-rotate the saturated body colour, leave glass / tyres / chrome)
instead of asking NB for a red and a green hatchback — same silhouette,
zero consistency risk. Not built yet.

---

**Spacing (2026-09-30).** A car holds while another sits within one tile
ahead in its lane (`kFollowGap` 1.0, side tolerance 0.2 so a car part-way
round a bend still counts) — a car is about half a tile long, so a full
tile leaves clear road between them instead of bumpers touching — and
while a walker is within 0.7 tiles ahead and 0.16 to the side — the lane
itself, so a walker on the near sidewalk (0.285 to the side) never
counts, only one that has stepped onto the asphalt
(`vehicleBlockedByWalker`): pedestrians crossing a side street's mouth
have right of way. A held car drives on anyway after 6 s so a packed ring
never freezes. The other way round, a walker waits at the kerb while a
car sits within 0.45 tiles ahead on its line and 0.2 to the side
(`pedestrianBlockedByVehicle`) — below the 0.285 between the sidewalk band
and the near lane, so nobody stops for traffic they are walking beside —
and never waits for a car that is itself holding, so the pair cannot
deadlock: the pedestrian goes first.

## 10. Letters from Math City (designed 2026-09-28 / 29)

The story-delivery and guidance redesign. Brainstormed as ~50 ideas across
six areas, then narrowed over two decision rounds; the visual mocks (letter,
grow bar, bottom bar) live in the "Letters from Math City" artifact
(<https://claude.ai/code/artifact/26f2beb6-a935-4bc2-aace-7c4cf0276904>).
This section is the record; the artifact is the picture. Implemented in
plan.md Phase 10 (steps 1–6 in §10.9).

### 10.1 What was wrong with the bubbles

The Phase-7 sticker row (up to five emoji along the top of the city, tap to
expand, "Got it") fails a six-year-old in seven ways:

- **It is the discovery gate, yet it expires.** An untapped demand bubble
  rotates off after `kBubbleRotationRounds` (8) and its building stays hidden
  until the beat re-fires. A distracted kid loses whole branches.
- **Reading is the action.** The only payoff is "Got it", so bubbles read as
  noise to clear.
- **Text first, voice second.** Speech only plays after a tap; the sticker
  label ("share a yard") is unreadable at K–1.
- **Nobody is asking.** Mrs. Pomeroy and Mr. Alvarez exist in the copy, never
  on screen.
- **Demand, praise and warning look the same.** One row for three jobs.
- **The reply never arrives.** The citizen who asked never says thanks.
- **It asks for what is already being built.** `TriggerRule` checks placed
  buildings only, so a demand can fire while that building's site is half
  paid.

### 10.2 Three channels, one job each

| Channel | Carries | Interrupts? |
|---|---|---|
| **Letter** | every *demand* beat (incl. upgrade and block-party asks), the chapter-one script, the hand-over, and *thank-you replies* | yes, at rest |
| **Pedestrian bubble** | every other *praise* beat (age-based, recurring, "the town's taking shape") | no |
| **The Math City Times** | milestones (`praise_established_town`, `milestone_big_city`, population 50 / 100 / 200) and the two ratio *warnings* (§4.3) | yes, at rest, rare |

**The letter.** One template for every age — no grade switch, no second
modality. Anatomy, top to bottom:

1. The citizen's face (a DiceBear Adventurer config from the cast, §10.8),
   name, and a two-word *"wants a 🏠"* line — the ask is legible before any
   sentence.
2. One spoken sentence, addressed to the kid by name ("Dear Mayor Sam, …").
   Text-to-speech plays on open, with a replay button; the existing
   `ttsEnabledProvider` toggle still mutes it.
3. A picture panel holding **the building sprite alone** (the face is already
   in the header). A thank-you reply shows a snapshot of the opened building;
   the celebration's confetti already carries the festivity, so the reply
   panel needs at most a light garland.
4. Two buttons, the primary one always the action: **Build it!** and
   **Later**. *Later* leaves the request on its badged catalog card (§10.5);
   the building is unlocked either way — arrival is the gate, not reading.

**Pedestrian bubbles.** The pedestrian system picks a walker whose path
passes within two tiles of the relevant building (or reroutes the nearest
one) and the bubble — emoji plus the beat's `shortLabel` — rides with them
for ~6 s. Tap to hear the sentence. Nothing persists, nothing to dismiss.
This is Phase-12's *B4 citizen bubbles* given a purpose.

**The Times.** A front page: masthead, headline, a photo, one spoken line.
The photo is the story's (2026-10-08): the building's sprite as an artist's
impression on an ask, a black-and-white snapshot of the board on news, with
the mayor inset on a milestone. Capacity asks (water, trash, hospital, …)
are *demands delivered as front pages*: *Later* / *Build it!*, a 📰-badged
card, cleared when the building goes up. The two balance warnings (§4.3) do
the same (2026-10-10): `warningFixFor` names the cheapest building that
moves the number — any home for *no homes!*, the thinnest gating service's
provider for *stuck* — and the headline quotes the numbers; a warning with
no buildable fix never fires. Past editions stack in a drawer on the profile
(later). Rare by design.

**Thank-you replies.** A praise beat whose trigger is the building that just
opened (`praise_first_home`, `praise_school`, … — the `+self` rows of §4.2)
becomes a reply from the citizen who asked, shown right after the opening
celebration, with a snapshot. Demand → build → reply is one thread; the
album of threads is the PRD's "city journal" (later).

### 10.3 Cadence and triggers

- **Interrupt on arrival, but only at rest:** on the city screen with no site
  selected, no placement or move in progress, not during the wheel, a
  question, or a celebration. Otherwise the letter waits for the next rest.
- **Spacing is unchanged:** one new beat per `kNewBeatSpacingRounds` (5)
  answered rounds, per-beat `minCoinsEarnedSinceLastBeat` /
  `cooldownAfterAckCoins`. Spacing counts rounds *played*, so nothing accrues
  while the app is closed — reopening after a week shows at most one letter.
- **Under construction counts as present.** `TriggerContext` gains the set
  of building types with an open site; `buildingsAbsent` treats those as
  present. The same rule skips upgrade sources that already have a growth
  site (§10.6).
- **A grown building still counts as the one it grew from.** Opening an
  upgrade removes its source, so demands, warnings and milestones read the
  placed types plus their ladder ancestors (`placedWithLadderAncestors`), as
  unlock rules do. Otherwise growing the power plant into a power station
  re-sent the "we need a power plant" letter (reported by a player,
  2027-01-02). Praise for one building still needs that exact building.
- **Letters never expire.** `kBubbleRotationRounds` / `kReadHideRounds`
  retire with the sticker row. A fired demand stays on its badged card until
  the building opens.
- **No mailbox for now** (deferred, §10.10). The envelope badge on the
  catalog card *is* where a postponed letter lives; if badges get ignored in
  playtest, a mailbox is the fallback.

### 10.4 Chapter one — a directed first ten minutes

Supersedes §8.9. Strong guidance early, loosening after the third building.

1. **The mayor's office is placed for the kid** at the centre of the map when
   the city is created. (§8.9 assumed this; the code still auto-picks it from
   a one-card catalog and has the kid place it.) A placed **unique** building
   has no catalog card; *Move* stays on its info card.
2. **Three letters in a fixed order, no catalog bar at all:** a home
   (Mrs. Pomeroy), then the **school** (from the cast's kid — the maths
   building), then a **park** (the same kid, somewhere to play). The park is
   both the happiest beat and the venue the block party needs (§10.7). Power
   is not needed yet: `serviceFreeAllowance` (20) covers the first home and
   apartment, so the engine asks for it later.
3. **Auto-proposed placement, always:** *Build it!* drops the ghost on a
   sensible free tile beside the road and shows the existing *Place here*
   bar. Dragging still works; the default is one tap.
4. **An animated hand for three gestures** — fling the wheel, tap an answer,
   tap *Place here* — each on first encounter, never again. The wheel waits
   for the kid (a self-spinning first wheel was considered and dropped: it
   would teach the wrong thing).
5. **The hand-over letter.** When the park opens, a letter signed by everyone
   (the cast's faces in a row): *"Thank you, Mayor Sam! Math City is on the
   map. From now on you can build whatever you like — look in the folders
   below."* The folder bar slides in under it while it is up, so the words
   and the thing they describe arrive together. Citizens only — no narrator
   or companion character.
6. **Progressive disclosure:** *Move* and the info card after the fourth
   building; land expansion the first time a site cannot fit; *Cancel* the
   first time a fourth site is refused.
7. **Idle nudge:** no site open and no tap for ~8 s → the requested card
   bounces once.
8. A parent-facing *Skip the guide* in settings marks chapter one done.

Chapter-one progress is a small integer on the player row; the engine is
suppressed until the hand-over fires. The Phase-12 "first-launch tutorial"
item is this.

### 10.5 The bottom bar — three zones, four folders

Replaces the flat unlock-order list.

```
🚧 Building        ✉️ Asked for          Everything else
[🏫 ◔][🌳 ◔]   |  [⚡ ✉][🏢 ✉ Grow]  |  [🏠 Homes][🚒 Services][🛒 Shops][🎡 Fun]
```

- **Zone 1 — open sites** (≤ 3), each with a progress ring for
  `paid / price`; tap selects the site and shows its bar.
- **Zone 2 — requested** buildings whose demand letter has arrived, wearing
  an envelope badge with the citizen's face. **Tapping re-opens the letter**
  (Build it / Later), so the story is one tap from the card that fulfils it.
  An upgrade request's card reads *Grow a …* and enters §10.6's flow.
- **Zone 3 — four folders** mapping one-to-one onto the `BuildingCategory`
  enum with kid-facing names: **Homes** (`housing`), **Services**,
  **Shops** (`commercial`), **Fun** (`entertainment`). Tapping a folder swaps
  zone 3 for its cards with a back chevron. Never a third level; if a folder
  outgrows a screen, split by tier (small / big) rather than adding a scroll.
- Placed unique buildings have no card. A card new since the last visit
  shimmers once; its folder shows a dot until opened.
- **Upgrades are not in the folders** — they come from letters and from the
  building's info card.
- Alternatives kept for a later mock: a single *Build* button opening a
  sheet; drag-from-card placement.

### 10.6 Upgrades — the housing split, the taxonomy, and the grow flow

**Housing (supersedes the §8.6 spine).** The spine ended
`high_rise → luxury_condo`, and the condo houses *fewer* people (50 vs 60):
an upgrade that shrinks the town. Fix — two short ladders and a landmark on
the side, every ladder still a linked list (so no branch is ever hidden
after the kid picks another):

| Ladder | Footprints | Price | Residents |
|---|---|---|---|
| **Homes:** `single_home → duplex → townhouse_row` | 1×1 → 2×1 → 1×3 | 60 → 120 → 300 | 4 → 8 → 12 |
| **Towers:** `apartment → mid_rise_apartment → high_rise` | 2×2 → 2×3 → 3×3 | 120 → 720 → 1500 | 16 → 30 → 60 |
| `luxury_condo` — **standalone** landmark, unlocked by `high_rise`, built from scratch | 3×3 | 3000 | 50 |
| `farmhouse` — side rung off `single_home` | 2×2 | 90 | 3 |

The `duplex → townhouse_row` step rotates (2×1 → 1×3), which fails the ladder
test's *footprint never shrinks in either dimension* rule. **Relax it to
"area never shrinks"** — safe because an upgrade may already be placed
anywhere on owned land, and placing over the old tiles is only allowed when
the grown footprint fits. (The one-chain alternative, home → duplex →
townhouse → apartment → mid-rise → high-rise, has monotonic area 1 2 3 4 6 9
but needs the apartment repriced above 300 and makes every early letter an
upgrade letter; rejected.)

**Full taxonomy.** Every building is one of: **rung** (on a ladder; buildable
from scratch *and* as an upgrade), **side rung** (needs a ladder building as
prerequisite, never an upgrade target), **unique civic** (upgrade-only, one
per city), or **standalone**.

| Ladder | Footprints | Price | Decision |
|---|---|---|---|
| `mayors_office → town_hall → city_hall` | 2×2 → 3×2 → 3×3 | 0 → 720 → 2400 | **upgrade-only** — all three are unique; from-scratch would allow an office and a town hall side by side |
| `power_plant → power_station → solar_farm` | 2×2 → 3×3 → 4×4 | 120 → 900 → 1800 | keep |
| `water_tower → water_treatment` | 1×1 → 3×3 | 120 → 900 | keep |
| `waste_management → recycling_center` | 2×2 → 2×3 | 120 → 900 | **add** — the only gating service without a ladder |
| `clinic → hospital` | 2×1 → 3×3 | 120 → 1500 | keep |
| `school → high_school` | 2×3 → 3×3 | 120 → 900 | keep |
| `grocery → supermarket` | 1×2 → 2×3 | 120 → 720 | **add** — variety counts distinct *types* and the swap is atomic at opening, so it is neutral |
| `office_building → business_tower` | 2×2 → 2×2 | 900 → 3000 | **add** — height carries the upgrade |
| `park → community_garden → botanical_garden → zoo` | 2×2 → 2×2 → 3×3 → 5×5 | 120 → 180 → 1200 → 3600 | **insert `community_garden`** — the botanical garden's unlock rule and letter already depend on it |
| `sports_field → stadium → amusement_park` | 3×2 → 4×4 → 6×6 | 600 → 2700 → 5400 | keep |
| `market_stall → grocery`, `coffee_shop → restaurant` | | | left out for now |
| `museum → aquarium` | | | no — the story has them coexisting |

**How an upgrade letter plays.** A rung above a root fires its demand only
while the source exists (already the trigger), so a rung's letter is always
a *growth* letter; roots keep from-scratch letters.

1. **The letter names a building.** The engine picks the **oldest source
   placement without a growth site** and the letter comes from one of its
   residents, with the *target* sprite in the picture panel: *"Our building
   is full to the roof — could it grow into a high-rise?"* No eligible source
   → the beat does not fire (§10.3's under-construction rule).
2. ***Build it!* pans to that building**, which pulses, and the bottom bar
   becomes the **grow bar**: `◀  Grow this one? · Mid-rise · 2 of 3 ·
   780 🪙 to a high-rise  ▶` with *✕ not now* and *Yes, grow it*. ◀ ▶ step
   through candidates oldest-first and pan the camera to each; tapping
   another eligible source on the map selects it too; sources already
   growing are skipped; a single candidate shows no arrows.
3. ***Yes, grow it*** proposes the grown footprint **over the old tiles**
   when it fits and the no-boxing-in rule holds, else on the nearest free
   spot; draggable like a move; *Place here* starts the site with its
   `UpgradeLink`, then zoom and wheel as always. The old building stands
   until the new one opens (§8.6 unchanged).
4. **Also from the building itself:** any rung's info card offers *Grow into
   a high-rise · 780 🪙*, jumping to step 3 with that building chosen — how a
   kid grows a second mid-rise once the letter's ask is done.

### 10.7 The block party

One event, one mechanic, supersedes the §8.10 *festival prep* sketch (the
"festival site" and "welcome festival" ideas were the same thing split into
mechanic and trigger). **What it is for:** population closes only
`defaultGrowthRate` (25 %) of the gap to capacity per tick, so a fresh
apartment or tower sits half-empty for a while; the party is the burst that
fills it.

- **Held at a public space the town already has** — park, playground,
  fountain plaza or sports field. Nothing new is built. While the party is
  being prepared, bunting and a small stage appear on that space (its stage
  art); when it is ready, the party plays there.
- **Prepared by answering questions.** It is a site (`EventGoal`, the third
  `SiteGoal` after building and land) priced at about one question block —
  **~90 coins, ≈ 1.5 min of maths** — paid down the same way, just cheap.
  Never free and instant: §8.3's rule that a coin only exists inside a site
  holds, and the maths builds everything.
- **What the kid gets:** new residents. On completion the population **jumps
  to capacity in one step** (the counter rolls up) with a crowd of walkers
  converging on the space, balloons and confetti; the organiser's thank-you
  reply follows with a snapshot; a sticker for the album later.
- **Only when a letter offers it** — never in a folder. The organiser writes
  when: a public space exists; `capacity − population ≥ max(8, 0.25 ·
  capacity)`; no other event is open; and ≥ 900 coins (~15 min) have been
  earned since the last party. The first one arrives naturally soon after
  chapter one, when the first apartment opens (capacity 20, population 4).
- The same rule and letter carry a bigger town; only the name, the price and
  the crowd scale later (street fair, city festival). Themed and seasonal
  events (harvest fair, sports day, parade, fireworks night, math fair at
  the school, winter market by device date) are the same mechanic with
  different venues and overlays — after the package.
- Guardrails match the §8.10 repair rules: at most one open event, a
  cooldown independent of city size, never more than ~3 blocks.

### 10.8 The cast

Ten named citizens, each a DiceBear Adventurer config composed by the
existing `composeAdventurer` (no new art): one per arc — Mrs. Pomeroy and her
cat (homes), Mr. Alvarez and his avocados (shops), a doctor, a coach, a
librarian, the kid who wants a playground (and a school), a farmer — plus
the over-enthusiastic **events organiser** (every party letter, so the face
alone means "party") and a grumpy neighbour who writes the Times' warnings.
Every `StoryBeat` gains a `citizen` id; the kid's own avatar is the mayor —
on the "To:" line of every letter and cutting the ribbon at openings.

### 10.9 Build order (plan.md Phase 10)

| Step | Lands | Layers |
|---|---|---|
| 1 | Letter card replaces the sticker row (interrupt at rest, one template, voice on open, name in the salutation); envelope badge on requested cards; under-construction counts as present; `citizen` on beats + cast registry; mayor's office auto-placed and card-less; rotation/hide constants retired | domain, state, presentation |
| 2 | Bar in three zones with four folders; site rings; new-card shimmer | presentation, one provider |
| 3 | Chapter one script (home, school, park), hand-over letter, progressive disclosure, auto-proposed placement, hand animations, idle nudge, parent skip | state (guide progress on the player row), presentation |
| 4 | Thank-you replies after openings; pedestrian praise bubbles; the Times for milestones and the two ratio warnings (needs the §7 `TriggerRule` ratio extension) | domain, game, presentation |
| 5 | Ladder changes (housing split, town hall upgrade-only, four additions, area invariant); the grow bar with ◀ ▶; info-card grow option | domain, presentation |
| 6 | Block party: `EventGoal` site on a public space, stage art, population burst, guardrails, organiser letters | all four layers, schema bump |

**Implemented 2026-09-29** (PRs #121–#126, every step device-verified on
the emulator). Where the code differs from the text above:

- The letter's picture panel shows the building sprite alone (round-2
  decision); the hand-over letter is signed *The whole town* with five cast
  faces in the header. In chapter one, *Place here* zooms straight onto the
  wheel with no further tap.
- Schema **v18** carries `Players.guideStep` / `guideHints` (players from
  before the guide migrate straight to free play); **v19** carries
  `ConstructionSites.eventId` / `venuePlacementId`.
- Beats gained `citizen`, `scripted`, `delivery`, `oneShot`, `event`. The
  engine skips scripted beats, one-shot beats that have fired, and any beat
  still inside its own `cooldownAfterAckCoins` (praise used to repeat every
  five rounds). Debug force-fire of praise fires it as a bubble.
- The block party ask is its own card in the bar's requested zone and
  completes the moment its site starts; the party's reply is a scripted
  beat fired by the opening. The venue is the *oldest* public space.
- After the first playtest (2026-09-29, evening): the thank-you reply is a
  note *on the celebration card* (face, name, sentence; the button reads
  *Thanks!*) rather than a letter after it — a reply only falls back to a
  letter when the opening had no celebration (a debug pay-in). The answer
  hand on the question screen was dropped (a hand over one choice read as
  the answer); the two remaining hands point *down* at their target
  (*Place here*, the wheel fling). The placement bar says "Tap the map to
  move it" instead of "place it here?".
- Second playtest round (2026-09-29, evening): empty folders are not shown
  at all; picking a card from a folder proposes a spot at once, exactly
  like a letter's *Build it!*; a refused tap paints the building's
  footprint translucent red at the tapped tile for ~1.6 s so the kid can
  see how much room it needs; the debug *Unlock all* list obeys the same
  card filters as the real catalog.
- Third round (2026-09-29, evening): chapter one gained a **move step** —
  after the home opens Mrs. Pomeroy asks for it to be moved (the info card
  and *Move* are open during chapter one, with the hand over *Move*), the
  actual drop advances the step and sends her thanks, and the school
  letter waits until that thanks has been shown (`guideStep` renumbered,
  v20 migration shifts existing players). A letter now waits 2.5 s after
  the city comes to rest before interrupting. "Grow into" became
  "Upgrade to" everywhere (the bar reads *Upgrade this one?* / *Yes,
  upgrade it*).
- Fourth round (2026-09-29, evening): the info card offers *Upgrade to …*
  only once the rung's own demand letter has arrived and its unlock rule
  passes (`unlockedBuildingIdsProvider`; the catalog is now derived from
  it), so upgrades appear at the story's pace, not the moment the source
  opens. The two ungated upgrade asks gained gates: duplex pop ≥ 8,
  community garden pop ≥ 12. The info card is two rows — name, detail
  and ✕ above; *Upgrade to …* and *Move* lined up below. Two letter
  bugs fixed on the way: a re-fired letter that had been shown once was
  never shown again (the announce guard and the pending-delay id now
  reset when a letter closes), and praise letters / front pages / the
  celebration reply now retire on close instead of lingering open.
- Fifth round (2026-09-30): a building being upgraded is hidden while its
  upgrade is proposed or under construction (it comes back by itself if
  the proposal or the site is cancelled — the placement row only goes
  when the upgrade opens). The info card's *Upgrade to …* skips the
  "Upgrade this one?" bar: the building is already chosen. The bar with
  ◀ ▶ is only for a letter, which names the oldest candidate first.
- Not built: the mailbox (deferred), the album, the requester at the
  opening, themed events, drag-from-card — all still in the deferred list.

### 10.10 Decisions log

Round 1 (2026-09-28): one letter template for every age · letters interrupt
on arrival · mailbox deferred · chapter one scripted, then a hand-over
letter · auto-proposed placement always · folders Homes / Services / Shops /
Fun · ladder changes accepted · block party as the one event, beat-triggered
· cast of ten with DiceBear faces · citizens only, no companion · ambient
praise on pedestrians · the Times is in.

Round 2 (2026-09-29): chapter one = home, school, park · the ladder
invariant relaxes to area · block party draft numbers (90 coins; gap ≥ 8 and
≥ 25 %; 900 coins between parties) · the party fills to capacity in one step
· the letter's picture panel shows the building sprite only (the face is in
the header); the reply gets at most a light garland over the confetti.

**Dropped:** a self-spinning first wheel (teaches the wrong thing); a
persistent "next" pill (the requested cards already say it); a K–2 postcard
variant (one template instead); a companion / narrator character.

**Deferred (still liked):** mailbox; notice board by the town hall; petitions
with signed avatars for stadium-sized asks; sticker album of completed
threads; the requester attending the opening as a walker; population shown
as faces for the youngest; day/night; mayor's badges; the citizen walking up
to knock; drag-from-card placement; a single *Build* button + sheet.

## 11. Ground and sky (mocked 2026-09-30)

The user's complaint: the board reads as *a green square in the middle with
a cross of darker tiles*, the cross (the twelve purchasable blocks, painted
pale from the first second) is visible during chapter one when the first
block costs twenty minutes of maths, and the coming 8-minute day cycle
needs a sky that an isometric fixed-angle board has nowhere to put. One
brainstorm, then one mock page with every idea live on the real sprites:
[tools/city_mocks/terrain_sky.html](tools/city_mocks/terrain_sky.html)
(`python3 tools/city_mocks/build_sprites.py` first; published copy, private:
[Math City Ground and Sky](https://claude.ai/code/artifact/a554fe87-2794-4688-8eea-aa247b58ae61)). Twenty-three mocks in four sections, each with
effort / perf / tier; every one is code-drawn, no Nano Banana sheet.

### 11.1 The mocks

| # | Idea | Tier |
|---|---|---|
| T1 | Today: lawn square, pale cross, flat green (baseline) | — |
| T2 | A clearing in the countryside: lawn inside, procedural meadow (tufts, flowers, bushes, rocks, trees) outside; frontier not drawn | **Recommend** |
| T3 | Density as distance: meadow on rings 2–3, scrub, then forest; the price gradient reads as terrain | Nice |
| T4 | The ground dissolves into sky over the top ~40 % of the viewport (screen-space haze band; sun, moon, stars, clouds live there) | **Recommend** |
| T5 | Island: owned blocks as a plateau with cliff faces, water around, sandbank frontier, bought blocks rise | Reject |
| T6 | Cloud shadows crossing meadow and town (the same clouds as the sky band) | Nice |
| S1 | The sky never pans: viewport-fixed backdrop while the camera roams | **Recommend** |
| S2 | The eight-minute day: sun / moon / stars on an arc, dusk and night tints, D4 windows | **Recommend** |
| S3 | City glow: a warm halo over the city at night scaled by building count | Nice |
| S4 | Clock policy: frozen at 9:30 through chapter one, then 5 min day + 3 min night, paused under questions | **Recommend** |
| S5 | Parallax: clouds shift at ~a tenth of the pan | Decide |
| F1 | Nothing until it matters: the frontier appears (signs popping in) with the land beat | **Recommend** |
| F2 | Signposts, not washes: a constant-screen-size for-sale sign per block; tap → survey stakes + yellow wash + buy bar; lawn wipes across on purchase | **Recommend** |
| F3 | Survey stakes only, meadow inside (better as the selected state than the resting one) | Nice |
| F4 | A hedge around the town with two-tile gates where land is for sale | Nice |
| F5 | One sign, beside the site that did not fit, with the park ghosted inside it | **Recommend** |
| F6 | Prices on signs; gold + glint when affordable | Nice |
| F7 | Buy-land mode: the frontier washes pale only inside a Land folder | Decide |
| N1 | First sight: zoomed in on the mayor's office, no edge anywhere | **Recommend** |
| N2 | A tighter pan clamp (owned + one tile) until the land beat | Nice |
| N3 | The land letter: refused fit → letter → *Show me* → sign → hand taps → buy bar → lawn wipe → park built | **Recommend** |
| N4 | The first deed is a gift: the neighbours have paid, the kid opens the gate | Decide |
| N5 | The disclosure schedule as a stepper: chapter one / hand-over / land beat / first purchase | **Recommend** |

### 11.2 Recommended build order

1. **T2 + T4 + S1** — meadow beyond the lawn, ground dissolving into a
   viewport-fixed sky. Removes the square, the cross and the flat backdrop
   in one change and gives the day cycle somewhere to live.
2. **S2 + S4** — the eight-minute day with the chapter-one freeze.
3. **F1 + F2 + F5** — no frontier until the land beat, then one sign, then
   a sign per block after the first purchase; F3's stakes as the selected
   state.
4. **N3** — the land letter (§10.4 item 6 made concrete), with the animated
   hand on the sign and on Buy.
5. **N1 + N2 + N5** — start zoom, the tighter clamp, and the disclosure
   flags on the chapter-one integer.
6. Then, as taste allows: T3, S3, T6, F4, F6, F7 as the home of a price list.

Implementation notes: the meadow and the signs are branches in
`CityBoardComponent`'s terrain and overlay passes (the `LandWindow` needs
a ~6-tile unowned margin around the owned bbox); the sky is a gradient
behind the `GameWidget` plus a viewport-space haze component drawn after
the board; nothing touches the domain layer or the schema.

### 11.3 Round two (2026-09-30, later the same day)

Feedback on round one: the meadow *outside* the town looked better than
the checkerboard *inside*; T3 (density as distance) is liked, and the user
is on the fence about drawing inside and outside differently at all —
maybe the boundary only while placing or moving a building; T4's haze is
liked but not the sun and clouds floating in it; T5 (island) is killed;
F3's stakes are liked but should only show in an explicit *Expand city*
mode (or when a building will not fit), where buyable land can be more
obvious — and the for-sale signs are cheesy.

Second page, eighteen mocks:
[tools/city_mocks/ground_round2.html](tools/city_mocks/ground_round2.html)
(published copy, private: https://claude.ai/code/artifact/e88be617-5e3b-4c31-ad1e-d2a90987fa70). Every mock uses T3 outside and the
haze band with nothing in it.

| # | Idea | Tier |
|---|---|---|
| R1 | One meadow: owned land drawn exactly like the countryside | Decide |
| R2 | Tended ground: the meadow's grain, a shade greener, no wild things | **Recommend** |
| R3 | Mown stripes at low contrast | Nice |
| R4 | A faint checker, two percent apart | Nice |
| R5 | Tended ground + street trees and flower beds at the kerb (hash-seeded, hide under buildings) | **Recommend** |
| B1 | Placement mode: boundary (moving dashes), tile grid, dimmed outside; ghost red when it straddles the edge | **Recommend** |
| B2 | Placement mode: boundary line only | Nice |
| B3 | Placement mode: a grid halo that follows the ghost | Nice |
| B4 | Move mode: lifting a building shows the same edges | **Recommend** |
| H1 | Haze alone, daytime (30 / 42 / 55 %) | **Recommend** |
| H2 | Haze alone through the eight-minute day (colour carries the hour) | **Recommend** |
| H3 | Haze with stars in the band at night only | Decide |
| E1 | *Expand city* button in the bar; stakes + string + a price pill per block (gold when affordable); outside the ring dims | **Recommend** |
| E2 | Plus marker per block, price only once selected | Nice |
| E3 | Breathing string, no marker | Nice |
| E4 | Selecting a block previews it as tended ground | Nice |
| E5 | No room → *Expand city* in the bar → the block that fits breathes with the park ghosted inside → buy (replaces N3 + F5) | **Recommend** |
| E6 | Entering the mode pulls the camera back to frame the ring; leaving restores it | **Recommend** |

Recommended set: **R5 + H1**, then **B1 + B4**, then **E1 + E6** with E5 as
the no-room path, then **H2**. This supersedes round one's F1 / F2 / F5 /
N3 (signs and the land letter) and T5.

### 11.4 Round three (2026-10-01)

Feedback on round two: R1 liked but the *outside* ring (its trees, rocks
and greens) should be the look *inside* too; wants options for marking
where the town ends; **B1 + B4 locked** (edges only while placing or
moving); the haze was teal at 10 am, blue at midnight and purple at 5 am
(sky should be mostly white by day, black at night); **no stars**; **E1 +
E6 locked** (Expand city with stakes, price pills, camera pull-back); and
two problems with E5: paying land then building (together or separately,
and is the wanted building remembered?), and buildings bigger than a 4×4
block.

Third page, fourteen mocks:
[tools/city_mocks/ground_round3.html](tools/city_mocks/ground_round3.html)
(published copy, private: https://claude.ai/code/artifact/efc96078-6b96-44f2-8c55-763c3252dc0f). Inside and outside now share the
ring-2 meadow with its decor on free owned tiles.

| # | Idea | Tier |
|---|---|---|
| X1 | No indication: the town is where the buildings are | Decide |
| X2 | A line: a worn footpath round the boundary | Nice |
| X3 | White picket fence | Nice |
| X4 | Low stone wall | Nice |
| X5 | Split-rail farm fence | **Recommend** |
| X6 | Hedge | Nice |
| X7 | Planted flower border | Nice |
| X8 | A line of trees just inside the edge | Nice |
| X9 | Forest two tiles deep right outside the town | **Recommend** |
| X10 | Wilder beyond: sparse inside, wooded everywhere outside, no hard line | Nice |
| X11 | **X5 + X10** (added 2026-10-01 at the user's request): rail fence on the line, woods everywhere beyond, the fence opening where a road crosses | **Recommend** |
| K1 | Haze colour from a fixed horizon table (`HAZE_KEY` in terrain.js): near-black at midnight, dark grey → peach → white at dawn, off-white by day, orange → grey-brown → dark at dusk; interpolation only between neighbouring keys, so no purple | **Recommend** |
| E7 | **Land as a construction site** + a remembered *next* building: the block is staked and paid off through the question loop; the wanted building is a one-slot `nextBuilding` chip; when the land opens the app auto-proposes it on the new block as the second site | **Recommend** |
| E8 | One bundled site: land + building at one price, a two-stage bar; land stage completes first (fence moves out, pad appears), then the building stage | Decide |
| E9 | Bigger than a block: the fit search returns the smallest connected block set that, with owned land, fits the footprint (cheapest, then nearest); outlined as one region, priced as a group, bought as one site; ring-3 blocks allowed inside a group | **Recommend** |

Recommended set: X1 ground + X9 forest ring + X5 rail fence, K1, E7, E9.
Land-as-site is the first domain touch in these rounds: a `land` goal kind
on `ConstructionSites` and `nextBuilding` on the player row.

### 11.5 Open decisions (the user's)

- **E9 ring rule** — allow ring-3 blocks inside a group buy (as mocked) or
  require the group to grow ring by ring. *Default if unanswered: as mocked.*
- **Haze band height** — 30 / 42 / 55 %. *Default if unanswered: 42 %.*

**Roads leave town (2026-10-01):** the main street runs off the map east
and west and the high street south, so there are at least two ways in and
out by road; the edge marker opens where a road crosses it (`edgeSegments`
skips road-to-road tile edges). Applied to every scene on all three pages.

**Camera framing under the haze (2026-10-01):** with the haze band over
the top of the viewport, a town centred on the screen sits half in the
fog. The default framing (city creation, `releaseFocus`, the Expand-city
pull-back) should place the town's centre **below** the screen centre —
about 55–60 % of the viewport height down — so the clear ground holds the
town and the haze reads as sky above it. Pinch/pan limits unchanged.

**X11 locked (2026-10-01):** rail fence on the boundary, wooded countryside beyond, fence opening at road crossings, decor on free owned tiles.

Locked so far: **X11** · **E7** (land is a construction site; the wanted building
is a remembered `nextBuilding` the app proposes when the land opens) ·
**E9** (a big footprint stakes the smallest connected block set that fits,
as one group-priced site) · D2 ambient 8-minute loop · T3 density rings outside · T4
haze (band height still open: 30 / 42 / 55 %) with nothing in it, no stars
· B1 + B4 · E1 + E6 · no island, no signs, no letter-and-sign land beat.

- **Inside at rest** — R5 (tended + street decor), R2 (tended), or R1
  (no distinction at all)?
- **Placement edges** — B1 (grid + boundary + dim) or B2 (line only)?
- **Expand-mode marker** — E1 price pills, E2 plus discs, or E3 nothing?
- **H3** — stars at night, or a strictly empty band?
- **Haze band height** — 30 / 42 / 55 %.
- Superseded from round one: N4 (gift deed) is moot if E5 is the path;
  S5 parallax is moot without clouds; F7 is now E1's button.

- **N4** — is the first block a gift / discounted, or full price (🪙 1200)?
- **S5** — parallax clouds or a fully fixed sky.
- **F7** — a Land folder in the bottom bar at all, and if so, when.
- **Haze band height** — T4 offers 30 / 42 / 55 %.

### 11.6 Shipped (2026-10-01, PR)

Every lock in §11.5 is implemented; one commit per item, in the order
below. Domain logic lives in `lib/domain/city/` with unit tests, drawing
in `lib/game/city/`, mode state in `city_screen.dart`.

| Item | What shipped | Where |
|---|---|---|
| Ground (T2 / T3 / X10) | One meadow inside and out, three shades per band by distance from the town (meadow on owned blocks, scrub on the next ring, forest beyond — the light shade grows with the fence, see §11.7), per-tile hash noise and tufts; a 6-tile countryside margin round the owned land; hash-seeded trees / bushes / flowers / rocks on free tiles — 4 % trees in town, 32 % beyond — depth-sorted with buildings, hidden under footprints, roads and staked land; the ground past the window is painted from a cached picture, so there is no board edge | [terrain.dart](lib/domain/city/terrain.dart), [decor_painter.dart](lib/game/city/decor_painter.dart), `CityBoardComponent._drawGround` |
| Edge (X11) | Split-rail fence on every owned-tile edge that faces unowned land, opening where a road crosses; the **main street** (world row 0) runs off the map east and west and the **high street** (world col 3) south — fixed roads the auto-roads join. Outside the fence they never move; inside it the player may build on them (the auto-roads go round the building) as long as the stretches outside can still reach each other through town. Automatic proposals keep off them | `edgeSegments`, `highwayTiles`, `checkPlacement(through:)` / `(reserved:)`, `generateRoads(fixedRoads:)` |
| Sky (S4 / D2; T4 + K1 dropped, §11.7) | A whole-scene tint by time of day — a warm multiply wash at dawn and dusk, a dark multiply at night — with **no haze band**. The 8-minute clock: 5 min day (6:30 → 18:30), 3 min night; frozen at 9:30 through chapter one, running on real time through the question screens (§11.8); shown as a digital clock chip top-right. Default framing puts the town's centre at **58 %** of the visible height | [day_clock.dart](lib/domain/city/day_clock.dart), [sky_component.dart](lib/game/city/sky_component.dart), `_ClockChip`, `kTownAnchorY` |
| Edges on demand (B1 + B4) | Only while placing or moving: unowned land dims, a thin tile grid over owned land, the boundary as a marching dashed line; the red footprint for a refused spot | `CityBoardComponent.placementEdges` |
| Expand city (E1 + E6) | *Expand city* card at the end of the folder bar; beyond the ring dims, each purchasable block gets stakes + string + a faint wash + a constant-screen-size price pill; tap → amber selection + the buy bar; the camera pulls back to frame the ring and returns on exit. Land taps outside the mode do nothing | `FrontierBlockView`, `_enterExpand` / `_exitExpand` |
| Land as a site (E7) | Schema **v21**: `LandBlockGoal.blocks` (`ConstructionSites.landBlocks`), `Players.nextBuildingTypeId`. Land sites draw as staked plots; opening one owns every block and the fence moves out. The wanted building shows as a *next* chip beside the sites and is auto-proposed on the new land after the celebration; dismissing the chip or cancelling the site forgets it | `LandBlockGoal`, `CityActions.setNextBuilding`, `_proposeNextOn` |
| Big footprints (E9) | A refused placement finds the smallest connected purchasable block set that fits (cheapest total, then nearest to town; ring 3 allowed inside a group), frames it in Expand city, stakes it as one plot with the ghost inside and a *N blocks · 🪙 total* pill; *Buy it* starts one group-priced land site and remembers the building | [land_fit.dart](lib/domain/city/land_fit.dart) |

Wording: the kid-facing bars say **buy** (“Buy this land for 🪙 1200?”,
“Expand city · tap a block to buy it”), never *stake*.

Not in this PR: D4 lit windows at night (the tint is in; the emissive
pass is the next piece), a hand hint on the Expand city card, E8's
bundled two-stage site (E7 won).

### 11.7 First-look revisions (2026-10-01, same PR)

The user's notes after seeing §11.6 on the device, all implemented:

- **No haze.** The gradient from the top "looks weird": T4 and K1 are
  dropped. The time of day is one tint over the whole screen (dusk / dawn
  wash, night multiply). A **digital clock** chip (`9:30 am`) sits
  top-right, opposite the population chip, ticking in quarter hours.
- **The light grass follows the fence.** Bands are keyed on the distance
  to the nearest owned block, not on the world ring: meadow inside the
  perimeter, scrub one block out, forest beyond. Buying a block turns it
  meadow and pushes the darker bands out.
- **Roads run to the edge of what is seen.** The main street and the high
  street are painted on every visible tile past the window, so they never
  end in the grass.
- **Through traffic.** On top of the town's fleet, `kCommutersPerExit` (6)
  civilian cars per road out of town drive in from far past the window,
  through the town, and out by whichever exit they reach (then a fresh one
  comes in). They keep to the main street and the high street, so the
  inter-town roads stay busy; only where a legacy building breaks the
  highway do they fall back to the town's streets.
- **Who may leave town.** `VehicleKind.leavesTown`: civilians, the bus and
  the delivery truck use the roads beyond the fence; the school bus, ice
  cream truck, garbage truck, mail van, tractor and the emergency vehicles
  stay on the town's own roads. **Pedestrians never leave the perimeter.**
- **Street life follows the clock** (`planStreetLife(hour:)`): walkers
  follow `pedestrianActivityAt` — the full crowd at the 8:00 and 17:00
  peaks, thinner in between, nobody from 22:00 to 5:30; gated kinds keep
  hours (`VehicleKind.hours`: school bus 7–16, ice cream truck 11–19,
  garbage truck 6–14, mail van 8–17, tractor 6–18, bus 6–22; emergency
  vehicles and the delivery truck at any hour); civilian cars thin to
  about a third at night (never below one) and the through traffic to two
  per exit. Movers fade in and out over 0.8 s as the plan changes, so
  nobody pops.
- **Wording**: *buy*, not *stake* (§11.6). A debug-sheet *Town clock*
  row (+1 h / +3 h / +6 h) jumps the hour for testing. In debug builds
  **tapping the clock chip** opens a time-of-day control
  (`clock_debug_sheet.dart`, 2026-10-02): a slider over the whole day in
  quarter hours, presets (6 am, noon, 6 pm, 8 pm, 11 pm, 2 am) and a
  pause that outlasts the sheet (the chip shows ⏸). No scrim, so the
  town follows the slider.

### 11.8 Remaining work (written 2026-10-01, after PR #129 merged)

Everything in §11.6–11.7 is on `main`. What is left, most useful first.

**Device checks — done by the user, 2026-10-02.** The five paths that
had only unit tests behind them (E7 end to end, an E9 group, chapter one
on a fresh player, dawn, iOS) were driven by hand, with fixes committed
where needed.

**Designed, not built.**

- [x] **D4 lit windows at night** — shipped 2026-10-02, see §12. A5
  headlights and D5 street lamps are mocked there and wait on a pick.
- [ ] **A hand hint for Expand city** — the coach hand
  (`coach_hand.dart`) on the card the first time it appears, and on *Buy
  it* the first time a placement is refused.

**The user's calls — decided 2026-10-02.**

- [x] **The gold price pill is dropped.** Every price pill is the dark
  one; "affordable" had no meaning without a wallet.
- [x] **Hours and counts** stay as picked, for now.
- [x] **The clock still restarts at 9:30 on every visit**, but it **no
  longer pauses for the question screens**: it runs on real time
  (`IsoCityGame` ticks it from a stopwatch, not from frame time), so four
  minutes of questions moves it half-way round the eight-minute day —
  from 9:30 am to 7:30 pm with the 5 + 3 split. Chapter one's freeze is
  unchanged.

**Rough edges** — accepted for now (2026-10-02); listed so they are not
rediscovered.

- [x] **A building on the main street or the high street** (allowed by
  hand since 2026-10-02). The road is missing under it, the auto-roads go
  round it, and the through traffic falls back to the side streets. A
  placement that would leave the roads outside the fence with no way to
  reach each other through town is refused, so the roads outside never
  move.
- [ ] **Expand city locks the camera** (no pan, no pinch) while the mode
  is on, because it reuses the focus tween.
- [ ] **Walkers fade out where they stand at night** instead of walking
  home.
- [ ] **Performance is unmeasured on a large city or a slow device.** The
  ground picture re-records on every road change and every eight tiles of
  camera travel; decor is depth-sorted with the buildings every frame.
- [ ] **No widget tests** for Expand city, the land bars or the clock
  chip; the painters in `lib/game/city/` have none either.
- [ ] **The mock pages are out of date** (`tools/city_mocks/ground_round*.html`
  still show the haze band and ring-keyed greens). §11.1–11.5 above are
  the record of what was mocked, §11.6–11.7 of what shipped.

---

## 12. Night lights (2026-10-02)

The night (§11) was a tint and nothing else. This section is windows
that light up, and the mocks for headlights and street lamps.

### 12.1 Why the early mock had artifacts

§9's D4 kept every pixel that was *warm and bright* (`r > 205, g > 150,
b < 175, r − b > 55`). On this art that is terracotta roofs, cream stone
and sunlit paving as much as windows, and it misses every window painted
as dark glass. A window is a shape, not a colour.

### 12.2 Windows: draw regions by hand, relight them

1. ~~**Detect**~~ **Removed 2026-10-02 (the user's call).** A detector
   (`detect.py`) found windows as regions by shape: warm lit panes, dark
   glass darker than its frame, curtain walls cut along their mullions.
   On real play the user found its regions "mostly garbage": more work to
   clean up than to draw. It and its `candidates.json` are gone (git
   history has them); **every region is now drawn by a person**, and a
   sprite nobody has drawn on has no lights.
2. **Draw** (`tools/night_lights/serve.py`, a local page). Every sprite
   at night, starting blank. **Every region is a simple polygon of at
   most six corners**: drag a box, click out a polygon, or use the magic
   wand; a region is a *window*, a *glow* (a window that stays on all
   night), a *sign* (keeps the art's own colour: a cross, a screen, a
   tank) or a
   *lamp* (one click on a point of light). Edit: drag a corner or the
   whole shape, double-click an edge to add a corner, Alt-click one to
   remove it; Shift-click or drag a box to select many and move, delete
   or duplicate (⌘D) them together; undo. Saved to `regions.json` and
   baked at once.
3. **Bake** (`build.py`). The lit pixels are the sprite's own, recoloured:
   a window keeps its frames and curtains as a brightness pattern in one
   of a few warm shades, pale gold to amber, picked per window (no white
   or blue ones: they looked wrong beside the rest), and a glow is lit the
   same way; only a sign keeps its hue; a lamp
   bakes nothing (the app draws it). Output:
   `assets/buildings/lights.json` (polygons + kind) and
   `assets/buildings/lit/<sprite>.png`.
4. **Draw** (`CityBoardComponent`). The board paints the time-of-day
   tint itself and then a light layer over it, walking the same
   back-to-front order as the town: each building first cuts its own
   silhouette out of the layer (so it hides the windows behind it), then
   draws its lit regions through a clip, over a soft glow, and its lamps
   as a bright core in a round halo. Trees cut
   themselves out too. Overlays (price pills, placement edges, speech
   bubbles) are no longer tinted.

### 12.3 Hours (`window_lights.dart`)

Every window draws its own times from a hash of the placed building and
the window's index, so a facade fills in one window at a time and two
identical houses never switch together.

| Profile | Buildings | On | Off | Before dawn |
|---|---|---|---|---|
| Home | houses, flats, farmhouse | 17:15 – 20:00, spread | 21:00 – 23:30, spread; one flat in eight stays dark | a third, 5:35 – 7:50 |
| Shop | commercial | about 17:00, the whole shop within minutes | 20:30 – 22:00, as one | none |
| Office | offices, school, civic | 16:45 – 17:45 | 18:30 – 21:30, emptying | three in ten |
| Staffed | hospital, clinic, police, fire, power | 17:00 – 18:00 | 22:30 – 23:45 | half |
| Venue | entertainment | about 17:00 | 22:30 – 23:45 | none |

**No window is lit from midnight to 5:30**, whatever the profile.
**Glows, signs and lamps burn all night** (the user's
call, 2026-10-02): on at about 17:00 with the building, each within
minutes of the others, off between 6:20 and 6:45. A light takes 0.05 clock hours to
fade. Lights only show once the scene is dark enough (they ramp in with
the dusk tint).

### 12.4 Headlights and street lamps: H3 and L3 locked and built (2026-10-02)

[tools/city_mocks/night_lights.html](tools/city_mocks/night_lights.html)
(`python3 tools/city_mocks/build_sprites.py` first; published copy,
private: https://claude.ai/artifact/FYQqvkNW67AxVDtr2gXwPw). Seventeen
mocks on the real building and vehicle sprites, using the same light
layer as the app.

| # | Idea | Tier |
|---|---|---|
| W1 | The window schedule as a time-lapse, 4 pm round to 8 am | **Recommend** (built) |
| H1 | The early mock: two radial blobs in the air ("fog") | Baseline |
| H2 | Lamps only: points at the nose, red tail lamps | Nice |
| H3 | One soft beam lying on the road, in lane space | Nice |
| H4 | Twin beams, one per lamp | Nice |
| H5 | Dipped: a short pool just ahead | Nice |
| H6 | Beam + lamps + tail lamps that flare when the car holds + the patrol car's roof bar | **Recommend** |
| L1 | The early mock: a pole and a screen-space glow | Baseline |
| L2 | Globe lamp, alternating sides, a pool on the pavement | **Recommend** |
| L3 | Victorian lantern with a cap, amber | **Recommend** |
| L4 | Tall road lamp with an arm, cool white, pool on the lane | Nice |
| L5 | Lanterns on both sides | Nice |
| L6 | Corners only: lamps where streets meet | Nice |
| L7 | L2 with a visible cone of light | Decide |
| L8 | Bollards along the kerb | Nice |
| L9 | Pools only, no posts | Nice |
| L10 | String lights across the street | Decide |

**Locked by the user: H3 and L3.** Both are in the app
([night_light_painter.dart](lib/game/city/night_light_painter.dart)):

- **H3 headlights.** One soft beam on the road ahead of every car, from
  its length, width and heading (no per-sprite art): as wide as the bumper
  at the nose, fanning to about a third of a tile nearly a tile ahead.
  Two points at the nose when the car faces the viewer, two red points
  when it drives away. No brake flare and no roof bar (those were H6).
- **L3 lanterns** ([street_lamps.dart](lib/domain/city/street_lamps.dart)).
  A caged lantern with a cap on the town's own streets: every other road
  tile in a checkerboard, at a kerb (a side with no road beyond it: a
  straight tile's two sides in turn, a T-junction's or a wide road's one,
  a bend's outer side, a dead end's far end; a crossing has none), never
  within a tile of another lamp, at the outer edge of the pavement. (The
  first rule, 2026-10-02, lit straight tiles only; road rings round
  neighbouring buildings merge into wide roads and tight grids of
  junctions, so the built-up middle of a town stayed dark. Changed
  2026-10-03: Sam's town went from 24 lamps on 119 road tiles to 52.)
  Placed by *world* tile, so none moves when the town grows elsewhere. Each comes on at its own moment between about 17:30 and 18:20
  with a brief flicker, burns all night and goes out around 6:30. The
  light is an amber pool on the pavement and a tight halo round the lamp.
  None on the roads beyond the fence.

What changed from the early mocks: light is drawn **on the ground**, in
tile space, so a beam foreshortens with the road and a lamp's pool is the
right ellipse for the projection; it sits in the depth-ordered light
layer, so the building in front hides it; and it is small — a pool ends
within four tenths of a tile.

### 12.5 Open

- [x] **The user drew the lights** on all 101 sprites in the review page
  (2026-10-03): 1,128 windows, 68 glows, 23 signs and 122 lamps over 87 sprites
  (the glows were split into warm glows and own-colour signs the same day:
  the user wanted warm light everywhere except signs such as the clinics'
  crosses); 14
  sprites are left dark on purpose (market stalls, playgrounds, water
  towers, the pool and the like).
- [x] Headlight style and street lamp picked and built (H3, L3).
