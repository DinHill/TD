---
title: Melee combat (hit detection, combos, weapons)
type: system
tags: [combat, melee, weapons, hitbox, combo, animation]
summary: Server-validated melee with a front box hitbox, client hit prediction, server-counted combos, per-swing falloff and input buffering.
---

# Melee combat

## Hit detection - what worked

1. **Tried first**: sweep the weapon's hitbox parts between `Hit_Start` and `Hit_End` animation
   markers on the server. **Dropped**: the server's copy of the pose lags by one ping, so hits
   players saw land were missed.
2. **Current**: a box in front of the player (e.g. 12 wide × 8 high × 12 reach), cast on the
   `Hit_Start` marker (or after `castTime`) and alive for `hitboxDuration` (~0.3 s).
   - Query the box every update, not only `.Touched` - `.Touched` misses targets already inside
     (idle mobs, chests), anchored pairs, and fast swings between physics steps.
   - The client predicts hit feedback locally (sound, hit stop, VFX); damage, numbers and deaths
     come only from the server. The attacker must "claim" the confirmation so effects don't play
     twice.
   - The server runs the box query itself; a client's hit report is only a hint it re-checks
     (range, state, cooldown).
   - The server hears each animation marker twice (local + replicated): arm the listener once per
     attack.

## Combos

```
COMBO = { {hits=1, mult=1.0}, {hits=1, mult=1.5}, {hits=2, mult=1.0}, {hits=2, mult=1.5}, {hits=5, mult=2.0} }
```

- The step is counted **on the server** and is independent of which animation plays (2 clips can
  drive 5 steps). It advances only after the server validates the attack, so refused clicks never
  shift the chain. Resets after a 3 s window. Multi-hits are 0.05 s apart.
- Falloff by part hit in one swing: 1, 0.66, 0.33 (count parts, not colliders).
- Knockback and stagger once per target per window.

## Numbers (example weapon set from a past RPG)

- Base damage: a heavy sword 10 (sever), a hammer 12 (blunt), a long sword 12, dual blades 4.
- The heavy sword: hit 1 cast 1.1 s / server cooldown 1.12 s; hit 2 cast 0.85 s / 0.92 s.
- Input buffer 0.5 s, max 1 queued. Lunge force 20. Hit stop 0.08-0.11 s.
- Animation blend: ground 0.06 s, airborne 0.15 s.

## Server validation

Reject an attack if the player is in a blocking state (stunned, already attacking) or the
per-weapon server cooldown (`serverAttackCooldown`) hasn't passed. The client never sends damage.

## Build notes

- Weapon = a data folder (stats, combo, timings, animation keys). Attack type = one entry in a base
  table declaring which animation roles it stops and its blend time. Adding a weapon is data only.
- Blink: client sends `Attack(weaponSlot, comboIntent)`; server broadcasts hit results for
  cosmetics.

## Pitfalls

- Animation markers (`Hit_Start` must match exactly, re-exported clips get new ids, use a start
  marker + duration, a hitbox that dies before its marker = zero damage): see
  [animation gotchas](../roblox/engine-gotchas.md#animation).
- Short windows can open and close between two Heartbeats - keep a "sampled at least once" guard.

## Related

- [Stats and damage](stats-and-damage.md), [Part breaking](part-breaking.md),
  [AOE attacks](aoe-attacks.md)
