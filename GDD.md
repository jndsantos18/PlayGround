# Chronicle: Shards of the First Dawn

**Production GDD + technical starter blueprint · v0.1 · 26 Dec 2026**  
**Working title chosen:** *Chronicle: Shards of the First Dawn*  
**Target:** Portrait-first mobile, responsive desktop companion; 2D squad idle RPG; single-player; asynchronous progression; 5–8 minute sessions, with meaningful 30–90 second check-ins.  
**Audience:** Hero-collector and idle-RPG players who value readable formation choices, character stories, and generous long-tail progression.  
**Product promise:** A thoughtful male Chronicle Arbiter summons and tactically guides an all-women company of remembered heroes. He is the backline strategist, not a combat unit. Stories deepen bonds but never gate a hero's combat function.

## 1. High concept and art direction

### Pillars
1. **Formation before friction.** Five slots, legible counters, and useful auto-play; manual ultimate timing is a tactical advantage, never an input tax.
2. **A living archive.** History, folklore, and bestiaries meet in a fictional memory-world. Each companion has a clear silhouette, respectful research notes, and an independent story arc.
3. **Progress while away.** Predictable AFK income, a generous cap, and catch-up routes let players return without punishment.
4. **No disposable favorites.** Resonating Hall level sync, universal ascension materials, and duplicate conversion keep experimentation viable.

### World and player role
The First Dawn fractured time into memory-shards. The male **Chronicle Arbiter** operates the Chronicle Gate, places relics, calls tactical commands, and builds trust with companions. In battles he appears only as a subtle field sigil / command interface; no enemy targets him and he has no attack animation. A bond is a two-way relationship with boundaries and character agency, not ownership. The fantasy is alliance and strategy, not conquest.

### Camera / composition
- 2D side-on, three-quarter orthographic presentation. Camera fixed per encounter with a 5% safe inset; no camera shake that obscures health bars.
- Five allied silhouettes across a shallow 2.5D plane: two front, one mid, two rear by default. Enemies occupy a mirrored lane. Bosses may occupy a 2-slot footprint.
- Battle frame at 16:9 desktop and 19.5:9 mobile crops without losing any unit, target cue, or ultimate button. Character sprites are 96–160 px tall at reference 1080p; icons retain recognizability at 24 px.
- Combat VFX are additive and brief (≤0.45s); they cannot obscure the active target for more than 0.2s. Damage numbers are optional and bounded to avoid visual noise.

### UI hierarchy
1. **Primary:** wave / chapter, living units and their health, current target / telegraph.
2. **Action:** auto toggle, speed (1×/2×/3×), manual ultimate affordance, pause.
3. **Progression:** AFK cache with elapsed time and exact preview, claim and quick patrol.
4. **Meta:** currencies, roster, Resonating Hall, Chronicle Gate, expeditions.

Use warm parchment-gold for action and earned currency; teal for healing/support; red for enemy danger; violet for magic/energy; never rely on color alone (add icon, border pattern, or label). Faction color is secondary to role affordances. Rarity palette is neutral bronze / silver / gold / iridescent, not the hero's faction color; rarity is indicated with star pips and text. Minimum body text 12sp mobile; contrast target WCAG AA; captions and reduced-motion mode included.

### Character readability and respectful adaptation
Every playable recruit is female; the Arbiter is male and noncombatant. Silhouette rules: Guardian = broad shield/robe footprint; Duelist = narrow forward blade line; Artillery = raised long weapon; Support = open hand / orbiting icon; Controller = asymmetric ribbons or linked forms. Distinguish each unit using head outline, weapon, negative space, and one signature color—not just costume hue. Do not mix unrelated sacred symbols into decorative noise. Research each real person and living tradition; document source notes, avoid caricature and exoticizing shorthand, and invite sensitivity review for culturally specific designs. Mythic characters are adaptations, not asserted historical facts. Bond scenes can be skipped and are not power gates.

## 2. Roster blueprint: launch six

All stats are base-level tuning seeds. The playable prototype provides local placeholder portraits; final production requires commissioned art and source review. No character's culture is a gameplay weakness.

| Hero | Origin / faction | Role & default position | Visual hook | Passive | Ultimate |
|---|---|---|---|---|---|
| **Hestia** | Greek hearth myth · Myth | Guardian · front | Hearth-flame mantle, round brazier shield; broad, calm silhouette | **Hearthward:** front-row allies take 10% less incoming damage while Hestia is alive. | **Kindled Sanctuary:** shield all allies for 18% of their max HP for 4s. |
| **Tomoe** | Tomoe Gozen, historical/epic tradition · History | Duelist · front | Asymmetric lamellar plates, long naginata and wind-tied hair; clear diagonal | **Unbroken:** +12% Attack while above 70% HP. | **Crimson Arc:** two strikes on the lowest-current-HP enemy, each 175% Attack before defense. |
| **Hypatia** | Hypatia of Alexandria · History | Arcanist · rear | Astrolabe halo and chalk-white mantle; circular geometry | **Axiom:** every third basic attack reduces target Haste by 15% for 2s. | **Celestial Orrery:** 165% Attack to all enemies, interrupting a charge once per cast. |
| **Anansi** | Akan / West African storytelling tradition · Myth | Controller · mid | Ink-black spider-silk ribbons connect to floating story cards | **Eightfold:** first hit on each distinct enemy deals +50% Attack as true damage. | **Silken Snare:** bind the two highest-Attack enemies for 2s and apply Weaken (-20% damage) for 4s. |
| **Mulan** | Ballad of Mulan · Legend | Ranger · rear | Crescent bow, layered travel cloak, long arrow silhouette | **Composure:** when an ally falls below 50% HP, Mulan gains 10 Energy (once per ally per battle). | **Northern Volley:** 140% Attack to all enemies; +25% against flying targets. |
| **Seshat** | Ancient Egyptian writing goddess · Myth | Sage · mid/rear | Reed pen, star-map mantle, geometric writing palette | **Living Record:** every 4s heal the lowest-HP ally for 3% max HP. | **Name of the Stars:** heal all allies for 24% max HP and cleanse one removable affliction. |

**Launch acquisition:** Hestia and Mulan via onboarding; Hypatia via chapter reward; the remaining three enter the standard Gate pool and also have deterministic Memory Archive paths. Prototype starts with all six unlocked to expose systems immediately.

### Faction / origin synergies
Faction synergy uses deployed unique tags, recalculated on battle entry: 2 matching = +5% HP; 3 = +8% Attack; 4 = +10% HP and +5% Haste; 5 = +12% Attack and +8% HP. Only the highest threshold applies per tag, and a hero may carry one primary faction plus optional origin tags. No formation bonus is required to clear baseline content. Avoid framing historical cultures as enemies or as inherently magical/violent factions.

## 3. Combat system and math spec

### Core units and formulas
Use floating-point simulation internally; round only UI output. Clamp all final damage to at least 1 for a successful hit.

- **ATK / HP / DEF:** base stat × level curve × ascension factor × gear factor × temporary effects. Initial prototype uses base × 3 HP and base Attack directly; production level curve: `LevelStat = BaseStat × (1 + 0.045 × (level−1))`, subject to per-stat tuning caps.
- **Damage reduction:** `Mitigation = DEF / (DEF + 600 + 4 × AttackerLevel)`; `Damage = max(1, ATK × SkillCoefficient × (1 − Mitigation) × CritMultiplier × ElementMultiplier × (1 − DamageReduction))`.
- **Crit:** `CritChance = clamp(BaseCrit + CritBonus − CritResist, 0, 75)%`; `CritMultiplier = 1.5 + CritDamageBonus` (base 1.5). Crit never multiplies healing or true damage.
- **Haste:** `ActionIntervalSeconds = BaseInterval × 100 / clamp(100 + Haste, 50, 250)`. Haste affects basic attacks and Energy gain from attacks, not duration of hostile crowd control.
- **Energy:** 0–100. Gain `8 + 0.12 × Haste` per basic attack; taking a direct hit grants 4 (max once per 0.5s). Ultimates spend 100. Start at 0 unless a skill states otherwise. Manual and auto command share the same legality and cost checks.
- **Healing:** `Heal = (ATK × HealCoefficient + TargetMaxHP × MaxHPPercent) × (1 + HealingBonus) × (1 − HealingReduction)`, capped at missing HP. Shields use Target Max HP and cannot stack beyond 30% max HP unless a skill explicitly refreshes.
- **Control:** bosses have 50% duration reduction and immunity to hard control after 2 seconds of lockout; ordinary enemies follow stated duration. Show resistance / immunity feedback.
- **Threat/targeting:** enemies prefer front positions. A taunt overrides for its duration; backline-hunter families can bypass front rows with telegraph. Ties are stable by formation slot index.
- **Weakness:** exploit grants 1.25× damage and a clear break VFX; resistance grants 0.8×. Affinity is disclosed before encounter. Do not use real-world origin as an elemental counter.

### Tick and turn order
Production simulation uses fixed 100ms ticks, deterministic seeded RNG, and event queue. UI may render at 30/60fps independently.
1. Advance battle clock; expire buffs/debuffs and resolve periodic effects.
2. Resolve completed enemy telegraphs; display wind-up at least 0.8s before high-damage boss action.
3. Add Haste-scaled Energy and action progress for living units.
4. Resolve ready actions in stable order: speed descending, then formation slot, then team tie-break (alternating team tie-break on exact ties).
5. For each action, validate source/target, resolve hit/crit/mitigation/weakness, apply damage/heal/shield/control, then create combat log event.
6. Check KO/revive, victory/defeat, wave transitions. End-of-tick victory rewards are granted once via idempotent encounter ID.
7. Fast-forward on 2×/3× by processing identical fixed ticks; pause freezes simulation. Manual ultimate only casts for an ally at 100 Energy. Auto uses role policy (heal low HP, interrupt imminent cast, then highest-value AoE).

**Example 5v5 at t=1.0s:** Hestia guards front-left, Tomoe front-right, Anansi mid, Hypatia and Mulan rear. Enemy telegraph from Void Wraith is due at 1.2s. Hypatia (higher effective speed) basic-attacks and reaches 18 Energy; Mulan gains 19 Energy; Tomoe's basic attack hits the lowest-HP enemy; the enemy frontline advances its energy and targets Hestia. If Anansi is at 100 Energy, player can manually Snare the two highest Attack enemies before their action; auto instead chooses the Snare if both are about to attack. At 1.2s the Wraith telegraph resolves, damage is mitigated by DEF, then Hestia's passive reduction applies; KO and energy are recalculated before next tick.

### Boss mechanics / counter-formations
- **The Glass Basilisk (Clockwork):** two-second gaze telegraph marks the two units with highest current Energy; a cone petrifies for 1.5s and drains 25 Energy. Counter: spread key damage across the squad, bring Hypatia to interrupt with Orrery, or manually spend marked ultimates before impact. A Guardian front pair alone is not enough.
- **The Drowned Index (Mire Hydra / chapter boss):** three heads telegraph a backline sweep and regenerate one head if it is not defeated in the same 3s window as another. Counter: Mulan's multi-target volley plus Hypatia AoE; Anansi's control delays a head; Hestia's shield can absorb the sweep. Boss has clear head HP, shared telegraph, and no unavoidable one-shot.

## 4. Enemy bestiary

| Family | Combat role / readable tell | Weakness / resistance | Counterplay |
|---|---|---|---|
| **Clockwork Basilisks** | Disruptor; brass eye aperture flashes before energy drain / gaze | Lightning weakness; poison resistance | Interrupt wind-up, avoid concentrating all energy in one unit. |
| **Ash Harpies** | Backline hunter; wings fold and shadow marks rear row | Ice weakness; fire resistance | Anti-air volley; spread support and artillery; shield rear. |
| **Obsidian Golems** | Bulwark; crack lines glow before heavy frontal slam | Water weakness; physical resistance | Magic or armor-break; stagger after slam; bring sustained DPS. |
| **Mire Hydras** | Regenerator; multiple head markers telegraph; severed head can regrow | Fire weakness; water resistance | Burst coordinated heads during vulnerability; prevent heal channel. |
| **Void Wraiths** | Energy leech; purple tether targets the highest-energy hero | Radiant weakness; shadow resistance | Manual ultimate before tether, cleanse, or redirect with taunt; don't hoard energy. |

Bestiary uses fantasy creature design, not cultural shorthand. Silhouettes remain distinct in monochrome and on a 6-inch display. Affliction icons: Burn (damage over time), Snare (speed/action), Petrify (hard control), Leech (energy drain), Weaken (damage down); all have duration and counter iconography.

## 5. Idle progression and economy

### AFK chest
Base rates at campaign level 1: **36 gold/min, 5.4 Hero XP/min, 0.16 Gear Dust/min**. Chapter milestone bonus adds `min(40%, chapter × 1.5%)` to all rates. Rewards accrue while away, including offline time; no requirement to launch quick patrol. First 12h is full rate, 12–24h is 50% rate, hard stop at 24h. Prototype display uses 12h soft cap as an easier slice and can be tuned; release target is 24h hard cap with conspicuous claim preview. Collection does not reset anything other than elapsed cache time.

`Reward(resource, elapsed) = rate × min(elapsed, 12h) + rate × 0.5 × min(max(elapsed−12h,0),12h)` (release). Clamp elapsed against server-authoritative claim timestamp; prevent clock rollback and duplicate claims. Quick Patrol: two free 2-hour equivalent claims/day; subsequent claims cost optional Prisms with diminishing value, never required. Show exact yield before confirmation.

### Progression pillars
- **Level:** shared Resonating Hall level; top 5 owned heroes occupy pedestals. Other companions sync to the lowest occupied level. No loss of XP on experimentation; removing/readding has no cooldown.
- **Ascension:** duplicate conversion to universal Memory Shards; stars grant horizontal passive upgrades and modest stat budget (+2–3% per tier), not hard campaign locks. Materials have repeatable free sources. Archive shop provides any base hero at a predictable shard cost.
- **Gear / relic:** four gear slots and a signature relic. Gear dust upgrades gear to soft cap; duplicate gear dismantles into universal dust. Relics add playstyle options and are earned via chapter, Labyrinth, and weekly objectives. No exclusive paid stat relic.
- **Bond:** 5 affinity ranks per hero; scenes, voice notes, and cosmetic keepsakes. Bond rewards are cosmetics, lore, and small collection bonuses; combat viability and core passive/ultimate unlock at recruit, not bond rank. Give story skip and replay.
- **Labyrinth:** 12-node weekly route, branching combat / recovery / relic / memory choices. Progress reset is free; no energy cost to retry. Failure preserves milestone currency. Challenge mode rewards cosmetics and titles, not exclusive power.

### Recruitment and monetization safety
- Standard Chronicle Gate: 300 Prisms per pull, 2,700 per 10. Base featured target rate 4%; hard guarantee at 60 pulls; pity carries across banners. At 60, featured selection is guaranteed and player chooses among featured heroes when multiple are offered. Publish odds and counter in summon UI. No duplicate-only banner.
- Duplicates become Memory Shards at a fixed published value (prototype: 240 shards); non-duplicate lower-rarity result grants shards. Universal Archive currency lets F2P select any standard hero. Rotating banner cannot remove a hero from permanent standard acquisition.
- Prisms from daily/weekly play, chapters, event milestones, and first-clear achievements; no purchase-only progression material. Paid offers sell transparent cosmetics, battle pass cosmetics + earned currency, and optional catch-up bundles with capped value. No loot-box-only cosmetics, expiring power, stamina gate, PvP stat advantage, or paid ascension wall.
- **Pacing target:** new F2P account earns ~2,100–2,700 free Prisms/week at healthy retention, a ten-pull every 1–1.5 weeks, plus first-clear recruit guarantee. First four chapters can be cleared with the starting formation and one or two freely recruited heroes. A $5–10 monthly cosmetic pass should shorten collection time, not unlock exclusive combat roles. A spender cannot buy past boss mechanics.
- Duplicate sinks: ascension Memory Shards; after max stars, convert to Relic Ink / universal gear dust at an equal-or-better disclosed value. Never silently waste duplicates. Refund/respec costs are zero for formation and level sync; gear removal is free.

## 6. Engine-ready data contracts

The JSON Schemas live in `schemas/hero-definition.schema.json` and `schemas/enemy-definition.schema.json`. Content IDs are stable lowercase slugs; schema versioning is additive. `faction` and `originTags` are localization keys, not display text. Skill effects are declarative and server validated; never execute arbitrary content strings.

### Idle calculator (TypeScript reference)
```ts
export type CacheRates = { goldPerMinute: number; xpPerMinute: number; gearDustPerMinute: number };
export type CacheResult = CacheRates & { seconds: number };
export function calculateIdle(nowMs: number, claimedAtMs: number, rates: CacheRates): CacheResult {
  const seconds = Math.min(24 * 3600, Math.max(0, (nowMs - claimedAtMs) / 1000));
  const fullSeconds = Math.min(seconds, 12 * 3600);
  const halfRateSeconds = Math.max(0, seconds - fullSeconds);
  const minutes = (fullSeconds + halfRateSeconds * 0.5) / 60;
  return {
    seconds,
    goldPerMinute: Math.floor(rates.goldPerMinute * minutes),
    xpPerMinute: Math.floor(rates.xpPerMinute * minutes),
    gearDustPerMinute: Math.floor(rates.gearDustPerMinute * minutes),
  };
}
// Claim: lock account transaction; reject reused idempotencyKey; add rewards once;
// set claimedAt to serverNow (or preserve elapsed remainder per product rule).
```

### Fixed-step battle loop (TypeScript reference)
```ts
const STEP_MS = 100;
function simulateFrame(deltaMs: number, state: BattleState) {
  state.accumulatorMs += Math.min(deltaMs, 500); // prevent huge catch-up spikes
  while (state.accumulatorMs >= STEP_MS && !state.paused && !state.ended) {
    state.accumulatorMs -= STEP_MS;
    state.clockMs += STEP_MS;
    expireEffects(state);
    resolvePeriodicEffects(state, STEP_MS);
    resolveDueTelegraphs(state); // boss telegraphs resolve before normal actions
    advanceEnergyAndActionMeters(state, STEP_MS);
    for (const actor of stableReadyOrder(state)) {
      if (!actor.alive) continue;
      const action = chooseAction(actor, state, state.auto || actor.manualCommand);
      resolveAction(action, state); // validate -> target -> hit -> damage/heal -> effects
      actor.manualCommand = undefined;
      if (checkEncounterEnd(state)) break;
    }
    state.tick++;
  }
  return state;
}
```

## 7. Prototype implementation in this repository

- `index.html`, `style.css`, `game.js`: playable no-build browser slice. Campaign wave auto-battle, speed, pause, auto/manual ultimate, roster swap, AFK cache, quick patrol, gate summons/pity, Resonating Hall, route-choice Labyrinth, persistent local save.
- `GDD.md`: product/design/system specification.
- Schemas: engine-facing content contracts.
- Start by opening `index.html` in a browser or serving this directory as static files. Save uses localStorage key `chronicle-save`; clear that key to reset the prototype.

Prototype is deliberately client-only and not production-secure. Production requires server-owned currency, claim timestamp, pity, encounter rewards, and idempotent transactions. Local save is for demo only. Combat portrait shapes are placeholder silhouettes; replace with original commissioned assets after art/sensitivity review.

## 8. 30-day vertical-slice plan

**Day 1–3 · Lock foundations:** confirm target devices, source/cultural review, UX wireframes, seed economy. Deliver combat simulator unit tests, event schema, art style sheet, data inventory. QA: fixed seed replay determinism, input and safe-area review.

**Day 4–8 · Battle vertical:** five allies, five enemy families, fixed-step tick, target rules, status effects, two bosses, pause/speed/manual ult. Assets: 6 temporary hero bust/sprite rigs, 5 enemy silhouettes, 2 boss telegraph sets, 8 VFX, 6 ability icons, battle background. QA: 5v5 replay, defeat/retry, all targets valid, telegraphs legible at 320px width, no deadlock.

**Day 9–13 · Meta loop:** campaign wave/chapter, offline calculator, claim and patrol, server-contract stubs, level-sync, gear/relic data, save migration. Assets: cache icons, chapter map nodes, gear/relic icons, reward modal. QA: 0/1/12/24/48h idle boundary, clock rollback handling, duplicate claim idempotency, save migration, 12h/24h cap policy agreement.

**Day 14–18 · Roster / collection:** six hero definitions, roster filtering, formation editor, Chronicle Gate, published odds/pity, duplicate-to-shard and Memory Archive stub. Assets: 6 portraits, 6 battle sprites with 2–3-frame idle/attack/cast loops, faction icons, star/rarity frame set. QA: pity at 59/60, duplicate conversion, recruit/replace/sync flows, all heroes viable in baseline chapter.

**Day 19–22 · Story / side mode:** Arbiter introduction, one bond vignette per starter, 12-node Labyrinth route prototype, 2 boss counters in tutorial tips. Assets: 6 bust expressions, 3 archive backgrounds, dialogue UI, 12 room cards, 4 relic icons. QA: story skip/replay, route retry, rewards persist once, sensitive-content review, localized string expansion (+35%).

**Day 23–26 · UX finish:** onboarding, settings/accessibility, reduced motion, captions, sound mix, combat log, tutorial. Assets: 10 UI SFX, 5 music stems, button states, accessibility icon variants. QA: keyboard and touch, 200% text, color-blind patterns, sound-off, reduced motion, device safe areas, memory/performance profiling.

**Day 27–30 · Balance / release candidate:** 20-stage test campaign, first-week economy sim, instrumentation, regression, build packaging. QA gates: 30-minute soak with no memory growth; 100 seeded battle replays; 90%+ tutorial completion in moderated test; no softlock; no purchases required; F2P test account clears chapter 4 in target time; economy simulation over 30 days; all schemas validate; 60-pull guarantee and reward claim tested server-side.

### Exact vertical-slice screens
1. **Title / Arbiter intro** (skip available).
2. **Campaign battle** with wave, formations, telegraphs, speed, auto/manual, pause, battle result.
3. **AFK cache / claim summary** with timer and capped reward preview.
4. **Hero roster + detail** (passive, ultimate, origin note, bond entry, formation add/remove).
5. **Formation editor** (front/mid/rear slot, role/faction cues, power preview).
6. **Resonating Hall** (5 pedestals, shared level and sync explanation).
7. **Chronicle Gate** (odds, pity, single/ten pull, duplicate result).
8. **Memory Archive** (fixed-price hero exchange stub).
9. **Echo Labyrinth** (branch choice, room result, route progress).
10. **Bond vignette viewer** (dialogue, source note, skip/replay).
11. **Settings/accessibility** (motion, text, sound, auto behavior, language placeholder).

## 9. Release and quality gates

Analytics events: `battle_start/end`, `formation_change`, `ultimate_manual/auto`, `idle_claim`, `patrol_claim`, `summon_result`, `pity_threshold`, `hero_sync`, `lab_route_choice`, each with versioned non-PII IDs. Never log dialogue choice text or sensitive personal data. Remote tuning is versioned, reversible, and never changes displayed odds mid-banner.

Before a live build: server-authoritative economy and gacha, account restore, content validation, schema migrations, localization, accessibility signoff, age/store compliance, privacy review, attribution/source bibliography, and a plan for player refunds if a banner is misconfigured. Telemetry and monetization consent must be region-aware. F2P completion, not revenue, is the combat-balance acceptance criterion.
