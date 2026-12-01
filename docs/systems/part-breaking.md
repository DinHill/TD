---
title: Part breaking (hurtboxes, weak spots, severing)
type: system
tags: [combat, boss, mobs, hurtbox, damage]
summary: Breakable and severable monster parts with shared HP pools, weak spots, damage-type hitzones and collision-group setup.
---

# Part breaking

## How it works

- A **part** is a gameplay object made of one or more hurtboxes that share one HP pool. Symmetric
  limbs need separate entries or they break together.
- Three categories:
  - `Cut` - severable: ×1.0 damage, ×0.5 once severed.
  - `Break` - ×1.0 → ×0.5 once broken.
  - `Weak` - ×2, never breaks. Every boss has one.
- Bosses can use **hitzones** instead of multipliers: values out of 100 per damage type, e.g. a
  Head with 11200 HP: sever 67.5, blunt 93, fire 15.
- **Hit resolution**: the boss's global HP takes the best multiplier among the parts touched by the
  swing; each touched part takes the raw damage into its own pool.
- Behaviour per part in `Parts/<PartName>` with hooks `OnDamaged`, `OnBreak`, `CanBreak` (a veto
  that holds the part at 1 HP, e.g. "tail can't be cut in phase 1"). A `handler` field lets several
  parts share one file. Numbers stay in data.
- `Sever` detaches the meshes (finds Motor6D / Weld / WeldConstraint / RigidConstraint to the bones
  itself) and destroys that part's hurtboxes. Broken parts can remove boss attacks.

## Setup rules

- Hurtboxes normalised on spawn: `CanQuery = true`, `CanCollide = false`, `CanTouch = false`,
  `Massless`, collision group `Hurtbox`.
- Attack queries use an `AttackQuery` collision group that only collides with `Hurtbox` - cheap and
  no false hits on the environment.
- Run a validation pass on spawn that warns about hurtboxes missing from the model or not claimed
  by any part: the data↔model link is only a name.

## Build notes

- Part data (HP pool, category or hitzones, hurtbox names) lives in the boss's or mob's config in
  `shared/Data/`; per-part behaviour modules sit next to the server service that owns the enemy
  (e.g. `BossService`).
- Severing and breaking are server-only; clients see the result through replication and a
  cosmetic Blink event.

## Pitfalls

- Without per-swing falloff, damage scales with how many colliders a rig has (see
  [melee combat](melee-combat.md)).
- Hurtbox shape depends on `CollisionFidelity` - see
  [physics gotchas](../roblox/engine-gotchas.md#physics-and-movement).

## Related

- [Boss AI](boss-ai.md), [Stats and damage](stats-and-damage.md)
