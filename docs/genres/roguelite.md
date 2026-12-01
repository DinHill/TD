---
title: Roguelite (runs + meta progression)
type: genre
tags: [roguelite, runs, meta-progression, gacha, permanent-upgrades, procedural, lobby]
summary: Each run starts fresh on a new map; what you earn in a run feeds permanent upgrades, classes and pets in the lobby that make the next run go further.
---

# Roguelite

## Overview

Two layers of progress. The **run** is short-lived: tools, levels and items found in it are lost
when it ends. The **meta** is saved: currency earned in the run buys permanent upgrades, classes
and pets in the lobby. Losing still feels like progress, and a fresh map keeps runs different.

Works on top of most action genres: [Survival](survival.md), [Tower defense](tower-defense.md),
[RPG](rpg.md).

## How it works

1. **Lobby** (persistent): spend meta currency on gacha classes, permanent stat upgrades, pets.
   Party up and queue.
2. **Run server**: a seeded map is generated; the run is split into cycles that end in a check
   (a boss, a quota). Pass → bonus rewards and the map **regenerates** for the next cycle. Fail →
   the run ends.
3. **Run end**: give meta currency for how far the team got, save it, teleport back to the lobby.

Example from a past survival roguelite (not a rule): 5 bosses × 4 nights = a 20-night run; at each
boss night, objective level ≥ boss index → boss beaten, otherwise the run is lost. 30 s grace
warning if the team is just short.

## Numbers (example from a past survival roguelite)

- Gacha classes: 120 Gems per roll, 16 classes by weight (Common 8-22, Legendary 0.8-1.2), with a
  pity counter - see [gacha with pity](../systems/loot-and-gacha.md#gacha-with-pity). If Gems can
  be bought with Robux, these rolls are paid random items and follow the
  [policy rule](../systems/loot-and-gacha.md#paid-random-items-platform-policy).
- Class stat = `(base + upgrade) × class%`.
- Permanent upgrades: 14 stats × 10 levels, cost `floor(BaseCost × 1.2^level)`, multiplier growth
  like HP ×1.0675 per level.
- Pets: run pets from chests (lost at run end) and shop pets (saved). All owned pets follow and
  stack, cap 15.

## Systems it needs

- [Procedural map](../systems/procedural-map.md) - pure decide / impure build, derived seed per cycle
- [Loot and gacha](../systems/loot-and-gacha.md) - weighted rolls and pity
- [Upgrades and resets](../systems/upgrades-and-resets.md) - permanent upgrade curves
- [Multi-place games](../roblox/multi-place.md) - lobby + run places
- [Leaderboards](../systems/leaderboards.md) - furthest run, fastest clear

## Build notes

- Keep run state in server memory (or a session table), never in the saved profile; only meta
  results go through `DataService:Update`.
- Save meta rewards **before** the teleport back, never after.
- Seed everything per run and per cycle so a bad run can be replayed.

## Pitfalls

- Run end resolved twice (objective dies the same frame the timer ends) → double rewards. Guard it.
- Every wait needs a timeout: cinematics 60 s, map regen 30 s, wave stall 90 s.
- Meta upgrades that are too strong make early cycles boring; keep them small (single-digit % per
  level) and let skill carry runs.

## Related

- [Survival](survival.md), [Tower defense](tower-defense.md), [Monetization](../design/monetization.md)
