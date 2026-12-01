---
title: AOE attacks (cast, strike, update, destroy)
type: system
tags: [combat, aoe, boss, vfx, hitbox, telegraph]
summary: Shared server/client lifecycle for area attacks - telegraph, strike, optional moving hitbox, cleanup - with hit windows per player.
---

# AOE attacks

## How it works

Server and client classes share one lifecycle:

```
Cast → (castTime) → Strike → optional Update (moving hitbox) → Destroy after hitboxDuration
```

- **Client** only does visuals: telegraph in `OnCasted`, impact in `OnStrike`.
- **Server** does hits: it runs the hit query itself (volume query against player roots or
  hurtboxes). Never rely on the victim's client reporting its own hit - a client can simply not
  report. `ReportHit` = a 250 ms window, max one hit per player. `ReportHitUpdate` lets moving
  AOEs hit repeatedly, with a cooldown per player.
- Cleanup happens only in `Destroy`; an AOE never destroys itself mid-flow.
- AOE modules are resolved by file name, so every `aoeType` needs a file on both client and server.

## Build notes

Blink event `AoeCast(type, cframe, params)` from server to clients near the position; damage stays
server-side. Telegraph length = `castTime`, which is the fairness rule: if players can't see it,
they can't dodge it.

## Pitfalls

- The update event fired twice → moving hitboxes created twice. Guard with a "created" flag.
- An AOE destroyed (after a short `hitboxDuration`) before the animation marker fired did zero
  damage silently - see [animation gotchas](../roblox/engine-gotchas.md#animation).

## Related

- [Boss AI](boss-ai.md), [Melee combat](melee-combat.md)
