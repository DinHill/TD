---
title: Boss AI (brain, aggro, attack selection, phases)
type: system
tags: [boss, ai, combat, aggro, phases, coop]
summary: Tick-based boss brain with aggro scoring, zone-based attack choice, phase-scaled cooldowns, movement gauge and nest healing.
---

# Boss AI

## How it works

**Brain tick** every `TICK_RATE = 0.35 s` on Heartbeat (accumulate `dt`, subtract the tick so no
time is lost). Each tick, first match wins:

1. currently attacking (a pending stagger cancels it)
2. a running sequence
3. the phase's opening attack
4. scripted behaviors
5. a drawn movement decision
6. movement scoring
7. attack selection

**Aggro score per player** (target = highest):

```
0.45 * damage + 0.25 * (1 - hp%) + 0.10 * maxHpShare + 0.20 * (1 - dist / arenaRange)
```

- `damage` = damage dealt in the last 4 s, normalised against the top player (not divided by time
  - avoids spikes).
- Target lock 4 s, force-expired if the target leaves. Weights can be overridden per phase.

**Attack selection** - each attack has zones in the boss's local space (`box`, `multibox`,
`cylinder`, `donut`). Utility = Σ over players of `aggro × proximity` (proximity 1 at zone centre,
0 at edge, so overlapping zones resolve naturally). Best utility wins.

**Three timers per attack**

- `DURATION` - the `isAttacking` flag, matched to the animation by hand.
- Global cooldown interpolated by phase: `MAX + (p-1)/(N-1) * (MIN - MAX)` (e.g. 2.5 s → 0 s).
- Per-attack cooldown (melee ~1 s, big charges/beams 25-30 s).
- Optional pre-rotation per attack (e.g. 0.2 s, max 15°). The boss does *not* track its target
  constantly - that's what makes it dodgeable.

## Numbers (example boss from a past RPG)

One boss's tuning, not a rule for every boss.

- HP 15000, arena/aggro range 500, 4 phases at HP 1.0 / 0.75 / 0.5 / 0.25.
- Damage: sting 115, whips 70 / 85, small 35, big 160.
- Phase transition: invincible → roar → ~2 s → attack pool swaps.
- Head stagger: 1000 damage within 3 s, 15 s cooldown, no invincibility.
- Dive (phase 3+): invincible, triggers when every player is > 80 studs away. Uses a token so a
  death mid-dive still restores visibility.
- Losing a part removes attacks (tail cut → no tail whips). See [part breaking](part-breaking.md).

## Movement between rooms

- **Decision gauge** fills by `1/60` per second + `4 × share of HP lost` (full after 1 min, or at
  25% HP lost). The n-th fill draws from `Draws[n]`: weighted pick of `Floor`, `Lair`, `Nest`.
  `NoRepeat` multiplies the previous destination's weight down. A pending phase change always
  plays before a move.
- **Nest**: sleeps, regenerates 2% HP/s after 60 s, capped at 20% per visit, 1 visit per fight.
  Woken by a player within 120 studs or by a hit. Flees after 10 min.
- Bosses steer around each other (`BossSpacing`).

## Encounter

- Fight starts on the first hit. A hunter who lands no hit for 60 s drops out of the party.
- `FightEnded(Reason = Killed | Despawned | Abandoned)`.
- On kill each hunter gets their own reward chest (visible only to them); auto-claimed after 60 s.

## Build notes

`BossService` (server) owns brains; config per boss in `shared/Data/Bosses/<Name>.luau` (HP,
phases, attacks with zones/timers/damage). Cosmetics (telegraphs, roar) go to clients through
Blink events; damage is server-only. A debug flag `forceAttack` that makes the boss cast only one
attack is essential for tuning; cheat-panel attacks must go through the same busy gate.

## Pitfalls

- Don't anchor the root and set CFrame to move a boss - clients see stutter. Use
  `LinearVelocity` + `AlignOrientation` and a `movementSuspended` flag.
- An unanchored boss moved by constraints needs `SetNetworkOwner(nil)` on its root, or a nearby
  client takes physics ownership (jitter, and that client can move the boss).
- Use `PrimaryPart` as the root; some bosses have no HumanoidRootPart.
- Attack `DURATION` must be retuned when the animation changes ("retune the balance, not the
  animation").
- Docs drifted from code for stagger numbers - keep numbers in data, not in docs.

## Related

- [Behavior-tree AI](behavior-tree-ai.md) (for regular agents), [AOE attacks](aoe-attacks.md)
