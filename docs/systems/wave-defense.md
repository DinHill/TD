---
title: Wave defense, day/night and match scaling
type: system
tags: [waves, tower-defense, survival, day-night, scaling, coop, spawning]
summary: Hand-authored wave tables, nights that end when waves are cleared, enemy level by boss index, and player-count scaling anchored on a 5-player lobby.
---

# Wave defense and match scaling

The rules are general; the numbers are one example from a past survival / core-defense game.

## Waves

- Written out wave by wave (no generator) so designers hand-edit them:
  `{ WaveId, AreaIds (lanes), Trigger = time(delay) | clear, MaxAliveAtOnce, Enemies = { {EnemyType, TotalCount} } }`.
- Waves ~24-28 s apart. Totals grow from 8 mobs (night 1) to ~290 (night 20). `MaxAliveAtOnce`
  5-17 (a performance cap, never scaled).
- Each boss has its own tribe of Regular and Elite mobs.
- Targeting rolled per mob at spawn (e.g. 45% may target players, 100% defenses; core always).
- Enemy level = boss index; multiplier `1 + rate × (level - 1)`. Regular/Elite rate 0 (wave counts
  carry difficulty); critters HP +30% / dmg +15%; minibosses HP +50% / dmg +25% per level.
- Wave budgets can also use a threat cost per mob (1-10) - see [challenges](challenges.md).

## Day/night

- Segments Day / Noon / Night; night 300 s, noon 40 s, day grows per boss (140 → 320 s).
- **A night ends when every wave has spawned and every enemy is dead** - not on a timer. Then a 5 s
  beat. A 90 s stall timeout guards stuck nights.
- Day-only NPCs (trader) despawn at night and re-roll offers.

## Match scaling (player count)

Anchor = **5 players**. Direct lookup per player count 1-6:

| Curve | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|
| Combat (mob count, core HP, core upgrade cost) | 0.25 | 0.45 | 0.65 | 0.85 | 1.0 | 1.3 |
| Economy (shared Wood/Stone costs) | 0.8 | 0.9 | 0.95 | 1.0 | 1.0 | 1.2 |
| Miniboss HP | 0.65 | 0.8 | 0.9 | 1 | 1 | 1 |

- Core HP floor 1000. Master `ENABLED` switch.
- Latch the player count once after the party arrives. **Send the integer, never the factor** -
  server and client compute identical numbers from the shared module.
- Not scaled: per-unit stats and `MaxAliveAtOnce`.

## Game state machine

`Idle → Warmup → Playing → Ending → Results` (results after 5 s). Modes are pluggable modules
(Survival, Endless...). Mode from the session setup the lobby stored server-side (not raw
TeleportData, which can be spoofed - see [multi-place](../roblox/multi-place.md#teleports-and-sessions))
→ a `DebugGameMode` Workspace attribute → default.

## Build notes

`WaveService`, `DayNightService`, `GameStateService` on the server; config in
`shared/Data/Waves.luau` and `shared/Data/MatchScaling.luau` (shared, so UI shows real costs).
Phase and timers synced as a shared CharmSync signal with an `EndsAt` timestamp.

## Related

- [Tower defense](../genres/tower-defense.md), [Behavior-tree AI](behavior-tree-ai.md)
