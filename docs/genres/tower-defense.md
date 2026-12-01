---
title: Tower defense
type: genre
tags: [tower-defense, waves, building, defenses, coop, core, match-scaling]
summary: Build and upgrade defenses, then hold a core or path against waves of enemies that get stronger; co-op scales by player count.
---

# Tower defense

## Overview

Players place defenses that fight on their own, then watch them hold against waves. The fun is in
choosing what to build where, and in the moment a wave almost breaks through.

Variants:
- **Core defense** - enemies come from several sides to attack one objective with HP. Players can
  also fight. This is what the past game did, mixed with survival.
- **Path defense** - enemies walk a fixed path; towers on the side. (Not built yet - no numbers.)

## How it works

1. **Build phase** - spend resources on defenses: unlock a blueprint once (team cost), then pay a
   per-placement cost for each copy. Build takes a few seconds.
2. **Wave phase** - waves come from spawn areas toward the objective. Kills drop resources.
3. **The wave ends when the enemies are cleared, not on a timer**, with a stall timeout so a stuck
   enemy can't freeze the match.
4. Upgrade the objective and defenses between waves; the match ends on a goal (survive N waves,
   beat a boss) or when the objective dies.

## Numbers (reference, from the past core-defense game)

- Core: 7000 HP. Core upgrade costs 70, 260, 450, 490, 530.
- ~22 defenses in tiers 1-4, build time ~5 s, one-time team blueprint cost + per-placement cost.
- Wave phase 300 s max; wave clear check every 5 s; stall timeout 90 s.
- Enemy HP and count scale with players, anchored on 5: see [match scaling](../systems/wave-defense.md).

## Systems it needs

- [Wave defense and match scaling](../systems/wave-defense.md) - wave tables, spawn areas, scaling
- Enemy AI: [Behavior-tree AI](../systems/behavior-tree-ai.md)
- Slows, stuns, burns from defenses: [Ability system](../systems/ability-system.md)
- [AOE attacks](../systems/aoe-attacks.md) with telegraphs
- [Level-design contracts](../roblox/level-design-setup.md) for spawn areas, paths and build zones
- Meta progression between matches: [Roguelite](roguelite.md), [Upgrades and resets](../systems/upgrades-and-resets.md)

## Build notes

- Defense stats live in `shared/Data/`; the UI shows the same numbers through shared formula
  modules, so what the card says is what the server does.
- Generate defense descriptions from the balance data so text can't drift.
- A separate **showroom place** where every defense can be placed and tested saves a lot of QA time.
- Many enemies: run AI at a fixed tick (0.1 s), not every frame; pool models.

## Pitfalls

- Waves on a fixed timer while enemies are still alive feel broken; end on clear + timeout.
- An enemy type without its AI module must not crash the spawner - skip it and warn.
- The match-end check races (core dies on the same frame the last wave clears): guard against
  resolving twice.
- Enemy area attacks without telegraphs hit players with no warning.

## Related

- [Survival](survival.md), [Roguelite](roguelite.md)
