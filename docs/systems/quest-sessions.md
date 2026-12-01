---
title: Quest sessions, knockdown and revive
type: system
tags: [sessions, quests, objectives, coop, revive, death, teleport, matchmaking]
summary: One-quest-per-server session flow with objectives, Alive/Down/Out player states, hit-to-revive and safe end-of-session teleports.
---

# Quest sessions, knockdown and revive

## Session flow

- One server runs one quest. The quest id comes from the session setup the lobby stored
  server-side (TeleportData can be spoofed - see
  [multi-place](../roblox/multi-place.md#teleports-and-sessions)), or from a Workspace attribute
  when the map place is played directly in Studio.
- States: `Running → Won | Failed → Completed | Closed`. The clock starts at the first join.
- Objectives: `KillMob`, `KillBoss`, `HuntBoss`, `ClearChallenge` (optional `MinTier`),
  `ReachZone`, `Cutscene`. `ReachZone` is checked on the server from the root part's position.
- The server owns the clock and sends `EndsAt` (from `workspace:GetServerTimeNow()`); clients count
  down themselves - no per-second remote.
- Records are written into the profile **at the moment of the win, before any teleport**.
- After the result: 10 s countdown (90 s with an exit portal), then teleport to the lobby. Studio
  can't teleport: see [testing teleports](../roblox/multi-place.md#testing-teleports).

## Knockdown and revive

Example from a past co-op RPG. These are one game's numbers; a past survival game used a 20 s downed window instead (see
[survival](../genres/survival.md)). Both are examples, not rules.

- Player states: `Alive / Down / Out`. Wipe = everyone `Out`.
- At 0 HP a player goes **Down**: crawl speed 4, bleeds out after 30 s.
- Teammates revive by **hitting the downed player with weapons**: hits needed
  `4 × 3^(downs - 1)`; one hit decays every 2 s without a new hit.
- HP restored by down count: 50%, 25%, 12.5%.
- Hold the self-kill key 3 s to give up early. Respawn delay 3.3 s.
- Revives and potions are counted per player per session.

## Build notes

`QuestService` + `ReviveService` on the server, state synced with CharmSync (shared signal for quest
state, player signal for own down count). Uses the [player lifecycle](player-lifecycle.md)
`"revive"` context. The original project kept an edge-case checklist (player leaves while down,
boss dies during wipe, etc.) - write one for each session game.

## Related

- [RPG](../genres/rpg.md), [Multi-place](../roblox/multi-place.md)
