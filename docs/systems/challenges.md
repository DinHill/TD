---
title: Studio-authored challenges (collect, race, clear, defend)
type: system
tags: [challenges, events, level-design, studio, coop, solo, rewards, waves]
summary: Level designers place challenge Models with a Config folder in Studio; one schema validates them; coop or solo runs with tiered rewards.
---

# Challenges

## How it works

- A challenge is a **Model with a `Config` folder**, placed in Studio. The Model name is its key.
  The single "kind" folder inside picks the code: `Collect`, `Race`, `ClearEnemies` (+ Survive
  variant), `Defend`, `FlyingEgg`, `AttackRush`. No code per instance.
- **One `Schema` table** drives the reader, validation and a "stamp template" tool. A variant with
  its own fields is a folder named after it, so mistyped names are refused at load.
- Values that are the same everywhere live in constants, never in each Config.
- Duplicate names auto-renamed `_2`, `_3`, sorted deterministically so seeded sessions stay
  reproducible.

## Modes and triggers

- **Coop**: one run on the server, objects shown by the server.
- **Solo**: one run per player, objects shown by that client. The **server** checks the distance
  from the player's root to each object instead of `.Touched` (the client only shows them; it
  never reports a pickup). Max one Solo run per player at a time.
- Triggers: Manual, Server schedule, Rotation (coop only), Zone (`.Touched` + a sweep every 5 s for
  players already inside).

## Rewards and rules

- Only a **cleared** run starts the cooldown; failed runs can be retried immediately.
- Tier ladders by `MinProgress` or by `MaxSeconds`; a race always pays at least the lowest tier.
  The server times the run and runs speed / teleport sanity checks on the player's root, since a
  speed hack would otherwise win the top tier (see [security](../roblox/security.md)).
- Survive waves: weighted mob picks per phase; mob cap scales with player count
  (1, 1.5, 1.85, 2, 3 for 1-5 players); refill every 2 s. Mobs have a threat cost 1-10 spent from a
  wave budget.
- Arena leash: teleport runaway mobs back after a grace period (walking home kept breaking).
- Which instances are active is drawn at server start from the session seed and never redrawn.

## Build notes

- A `ChallengeService` (server) reads every challenge Model through the `Schema` at start, owns
  runs, timers and rewards, and pays through `GrantService`.
- Coop run state as a shared CharmSync signal; Solo objects are spawned by the client from an id
  the server sends.

## Pitfalls

- The original doc was 2,500+ lines - too big to be useful. Keep one doc per challenge kind.
- Tolerate missing config fields (formatting `%d` with nil crashed a UI board).

## Related

- [Quest sessions](quest-sessions.md), [Level-design conventions](../roblox/level-design-setup.md)
