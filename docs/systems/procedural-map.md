---
title: Procedural map (biome slots, POIs, chests, minibosses, spawn areas)
type: system
tags: [procedural, generation, map, biomes, poi, chests, minibosses, spawning, seed, level-design]
summary: Seeded slot-based map generation with a pure decide step and an impure build step, plus POI, chest, miniboss and spawn-area placement driven by tags and attributes.
---

# Procedural map

The rules below are general. The numbers, slot count and names are one example from a past
survival game, where the map regenerated after each boss kill.

## Biome slots

- Fixed slot Parts under `Workspace.Slots` (12 in the example), named `Slot_<group><letter>` with
  a `SlotId` attribute. **Primaries** get a random biome; **dependents** mirror their primary with
  another preset and rotation.
- Biomes = folders `Assets/Prefabs/Biomes/<Biome>/<Preset>`. Adding a folder adds a biome (no code
  list). Presets are pivoted onto the slot with a random Y rotation.
- Rules: not a biome used by that slot in its last 2 cycles; not the same as an adjacent primary.
  If nothing is left, relax history first, adjacency last.
- Output `Workspace.GeneratedMap` with a `LayoutSeed` attribute; each root tagged with `SlotId`
  and `BiomeId` attributes.
- **Fail loud**: misnamed slots or empty biome folders abort generation.

## Decide / build split

- **Decide** (pure, unit-testable): seed + history → manifest of what goes where.
- **Build** (impure): clone and place from the manifest.
- Determinism: sort slots numerically (never raw string sort), turn maps into sorted arrays before
  sampling, one RNG stream with a fixed draw order. A SeedService gives derived seeds
  (`base + offset`, e.g. `base + bossIndex`) so any cycle can be reproduced.

Regeneration order: park and freeze players → stop spawners → generate → restart POIs and spawners.
Full startup order in the example: seed → puzzles → map → POIs → chests → pickups → day/night →
minibosses → boss → wander mobs → scaling → buildings/core → resource nodes → waves → cinematics.

## POIs

POIs are pre-placed inside biome presets, tagged `POI` with optional `Weight`; one weighted POI is
kept per primary slot group, the rest destroyed. (An older, still good design: POI marker parts
with a POI library of `PoiId`, size S/M/L with one L per map, and `DisallowedCategories`.)

## Chests (one per POI)

`ChestSpawn` tagged part per POI. Seeded types: reserve 2 teleport pairs, then roll Common 60 /
Rare 30 / Mimic 10.

| Chest | Pet chance | Other reward | Respawn |
|---|---|---|---|
| Common | 75% | Bandage | 300 s |
| Rare | 50% | Golden key | 900 s |
| Mimic (fight: HP 100, dmg 10) | 100% | - | 1200 s |

Opening: 3.5 s roll animation, result shown 3 s. Teleport pairs cycle every 120 s, 30 s cooldown
per player.

## Minibosses

Region root attribute `Minibosses` lists the allowed miniboss ids as CSV (e.g.
`"MinibossA,MinibossB"`); `MinibossSpawn` tagged part gives the exact CFrame. One seeded pick per
region, no respawn until regeneration, level scales with day. Deterministic weapon drop per level;
claim with E, first come first served, destroy the drop before granting (atomic), expires after
60 s.

## Spawn areas

Parts with attributes `AreaId`, `SpawnRadius`, `AmountMin`, `AmountMax`, `RespawnDelay`,
`SpawnKind`. Points sampled with Poisson-disc + ground raycasts. Spawned things are parented under
their area's folder so they die with the biome. In the example, each boss kill scaled ranges +25%
of base.

## Build notes

- Server only: a `MapService` runs decide then build; a `SeedService` hands out derived seeds.
- Setup lives in Studio as tags and attributes (see
  [level-design contracts](../roblox/level-design-setup.md)); tuning numbers (chest odds, respawns)
  in `shared/Data/`.
- Rolls go through `RandomUtil` with the session's seeded `Random` ([loot](loot-and-gacha.md)).

## Pitfalls

- Tagged templates in ReplicatedStorage get picked up by tag listeners - only manage descendants
  of Workspace.
- Fog props (~40k) were raycast once and cached; positions go stale after regeneration (accepted).
- Setup guides drifted from code after a refactor - update docs in the same change.

## Related

- [Level-design setup](../roblox/level-design-setup.md), [Loot and gacha](loot-and-gacha.md),
  [Roguelite](../genres/roguelite.md)
