---
title: Upgrades, cost curves and reset layers (rebirth / prestige)
type: system
tags: [upgrades, progression, rebirth, prestige, reset, cost-curve, incremental]
summary: One cost/boost function per upgrade shared by server and UI, breakpoint curves, and data-driven reset layers with a "keep X on reset" ladder.
---

# Upgrades and reset layers

## Upgrade definition

Each upgrade is one function `Stuff(level) -> { Cost, Boost }` in a **shared** module, used by the
server to charge and by the UI to show "current → next". The client sends only the upgrade id; the
server computes the cost (a past simulator accepted the cost from the client - a free-upgrades
exploit).

## Cost curves that were used

| Game | Curve |
|---|---|
| Incremental | `Cost = a · b^lvl`, with `a`, `b` jumping at breakpoints (L250, L500...). E.g. `3·3^n`, then `5·1000^n`. Boost `1.33^n` → `1.5^n` → `2^n` at the same breakpoints. |
| Collection idle | L ≤ 17: `max(L × 250k, L^8.5)`; above: `L × 250k + L^log₁.₄(L)`. 250k at L1, ~316M at L10, ~28B at L17. Levels 0-50. |
| Survival meta | `floor(BaseCost × 1.2^lvl)`, BaseCost 60-90, 10 levels; effect `Base × GrowthRate^lvl` (HP ×1.0675/level) or flat. |

Gem upgrades: cost `1.75^n`, boost `1.75^n` or `2^n`. Achievements can be "upgrades" whose cost is a
counter (mobs defeated, playtime).

## Reset layers

- Layers (example from a past simulator): Rank (costs Levels, max 59) → Prestige (costs Level,
  pad) → Power (costs Prestige, multiplies stats `Power^k + 1`) → Evolution (named tiers like
  "Tamer [0]" → "Trainer [I]", each a small multiplier bundle).
- **Make resets data-driven**: one table `layer → { wipes = {...keys}, keeps = {...keys}, reward }`.
  A past simulator copy-pasted a ~25-line reset block into every layer and challenge.
- **"Keep X on reset" ladder** (strong design): each level of a prestige upgrade adds one more thing
  that survives resets (relic mastery, auras, each coin upgrade, keep rank 3/5/7..., keep level).
  Every reset feels less punishing over time.
- Challenges: resets with restrictions that grant permanent multipliers when finished.
- Auto-reset as a pass (AutoRankUp).

## Stats aggregation

All upgrades, pets, passes, friends and potions feed **one stats service** with one formula per
stat that sums every source, caches per player and is invalidated by events (upgrade bought, pet
equipped, pass granted). Other systems only call `GetStat`. See
[stats and damage](stats-and-damage.md).

## Build notes

- The shared upgrade module lives in `shared/Data/` so server and UI use the same `Cost`/`Boost`.
- An upgrade service (server) takes only an upgrade id over Blink, computes the cost, and charges
  and applies it in one `DataService:Update`.
- Upgrade levels and reset-layer counters are `DataTemplate` fields; the reset table lists those
  keys. Renaming one needs a `DataVersion` bump and a step in `src/server/Migrations.luau`.

## Related

- [Big numbers](big-numbers.md), [Economy balancing](../design/economy-balancing.md)
