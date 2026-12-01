---
title: Stats and damage formula
type: system
tags: [combat, stats, damage, rpg, gear, crit, elements]
summary: Stat aggregation from many sources and a damage formula that keeps offense additive and defense multiplicative.
---

# Stats and damage

## Stats

Base stats (example from a past RPG): HL (health) 500, AD (attack) 50, SAD 250%, CC (crit chance) 5, CD (crit damage) 150%,
DEF 0, EDEF 0, ED (elemental damage) 0, ISPD 100, LK (luck) 0.

```
final = round((base + Σflat) × (1 + Σpercent / 100) × debuff)
```

This is the recommended stacking formula for stats (percent bonuses add up, then multiply once).
The [ability system](ability-system.md) stacks its multipliers multiplicatively (`ΠMul`); that
works too, but pick one per game - two formulas for the same stat drift apart.

- Round **once, at the end**. Rounding mid-way erases small percent bonuses. Never multiply the
  final value again elsewhere.
- Every system that grants stats (gear, pets, buffs, levels) registers a source
  `RegisterSource(name, fn)` and calls `RefreshBaseStats(player)`. No system writes stats directly.

## Damage

```
pool    = weaponBase + AD (+ elemental damage)
offense = 1 + Σ(m - 1)        -- additive: crit, combo, skill coefficients
defense = Π m                 -- multiplicative: resistances, armor 1 / (1 + def/100)
final   = pool × offense × defense
```

**Why split**: in one additive pool, ×0.5 resistance plus ×2 crit gives ×1.5. Split, a crit always
doubles and a resistance always halves - players can reason about it.

- Elements: fire, ice, thunder. Mobs declare resistance per element; a missing element = neutral.
- `hitCount` gives each hit of a multi-hit its own crit roll.
- Crit rolls go through the seeded RNG, not `math.random`.
- A `DEBUG_DAMAGE` flag that prints the full breakdown for each hit saves hours of tuning.

## Build notes

`StatsService` (server) computes and caches final stats per player, syncs the ones UI needs with
CharmSync. `DamageService` computes damage with the formula above and hands it to the single HP
owner (see [health ownership](player-lifecycle.md#health-ownership)); nothing else subtracts HP.

## Related

- [Melee combat](melee-combat.md), [Player lifecycle](player-lifecycle.md)
