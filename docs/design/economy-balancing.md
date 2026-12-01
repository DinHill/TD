---
title: Economy balancing and tuning workflow
type: design
tags: [economy, balancing, curves, remote-config, spreadsheet, scaling, rewards]
summary: Curve shapes that worked, reward sizing rules, player-count scaling, and a tuning workflow with data tables, remote config and spreadsheets.
---

# Economy balancing

## Shapes that worked

- **Tiered families**: each tier costs ~30-40× the previous and earns ~4-7× more (a past collection
  idle's packs: 100 → 3k → 80k → 2M → 48M → 30B).
- **Rarity multipliers as clean powers**: value ×2, price ×45, XP ×3 per tier.
- **Breakpoint curves**: `a·b^lvl` where `a` and `b` jump at L250, L500... - keeps numbers moving
  in incremental games (see [upgrades](../systems/upgrades-and-resets.md)).
- **Gentle meta upgrades**: `BaseCost × 1.2^lvl`, 10 levels, +6.75% per level.
- **Level XP doubling**: total XP to level L = `2^L - 1` (dup-based leveling).

## Reward sizing rules

- Bonus rewards should be a fraction of the next goal (a past survival game's boss rewards were
  10-15% of the next core upgrade) so a bonus never lets the team skip a step.
- Sinks must grow faster than sources (a past collection idle: upgrades super-exponential vs income
  exponential).
- One currency + huge numbers needs good number formatting from day one.

## Player-count scaling

Pick an anchor lobby size (5 players), use lookup curves for combat and economy separately, latch
the count at match start, never scale performance caps. See [wave defense](../systems/wave-defense.md).

## Tuning workflow

- **All balance numbers in `shared/Data/`**, never inside services or controllers. Aesthetic values
  (animation names, easing, trail lengths) stay local to their module.
- **Remote config override with code fallback** (`ConfigService`) for live tuning and A/B tests.
  This is the home for remote config; other docs link here. Rules that came from bugs:
  - Load it on both server **and** client, or the UI shows fallback prices and odds.
  - Never write a per-player A/B variant into the shared config table - variants leaked between
    players. Copy, then change.
  - Load once at start-up and fail loud; a getter that busy-waits can return nil.
  - Secret config (codes) stays server-only.
- **Spreadsheet → data tool**: designers balance in a sheet, paste TSV into a converter that outputs
  the Lua/JSON table (normalizes `1.00E+05` → `1e5`, parses list fields). Worth rebuilding.
- Generate item descriptions from the balance data so text never drifts from numbers.
- Debug flags that print breakdowns (`DEBUG_DAMAGE`) and force behaviors (`forceAttack`).
- Seeded RNG so a session can be replayed from its seed.

## Related

- [Monetization](monetization.md), [Stats and damage](../systems/stats-and-damage.md),
  [Production lessons](production.md)
