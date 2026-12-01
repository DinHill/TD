---
title: Multi-place games (lobby + match servers)
type: roblox
tags: [places, teleport, lobby, matchmaking, reserved-servers, architecture, memorystore]
summary: One codebase for lobby and game places - place ids in shared data, modules loaded per place tier, server-side session setup, and testing teleports outside Studio.
---

# Multi-place games

## Place classification

- Place ids live in `src/shared/Data/Places.luau` (location key like `Lobby`, `InGame` → place id).
  Never hard-code place ids anywhere else.
- Past games kept them in a Studio-only `ReplicatedFirst.PlaceIds` folder. Don't do that here: this
  base maps ReplicatedFirst with `$path`, so Rojo deletes anything made only in Studio.
- A shared `PlaceIds` helper reads that data and answers `IsLobby()`, `GetCurrentLocation()`,
  `ResolvePlaceId(key)`.

## Load modules per tier

```
src/server/Services/{Core,InGame,Lobby}/
src/client/Controllers/{Core,InGame,Lobby}/
```

`Core` loads everywhere; `InGame` and `Lobby` only on their places. With this base's Loader, call
`Loader.LoadChildren` on `Core` plus the folder for the current place. Moving a module between tiers
changes only where it loads; fix relative requires if its depth changes.

## Teleports and sessions

- **TeleportData travels through the client and can be spoofed.** Use it only as a hint. Store the
  real session setup (mode, quest id, party) server-side before teleporting: MemoryStoreService
  keyed by the reserved server's id (`ReserveServer` returns the access code and the private
  server id; the new server reads its own as `game.PrivateServerId`), or re-validate the request
  against each player's saved unlocks. See [Security](security.md).
- When the place is played directly in Studio, fall back to a Workspace attribute
  (`DebugGameMode`, quest id).
- Party rooms in the lobby: tagged zones, default size 4 (max 6), host presses Start, 45 s disband
  deadline, a FIFO queue for touch events to avoid races.
- Write results to the profile before teleporting back.
- A **Showroom** place (every defense paired with a dummy enemy) is a great QA gallery.

## Testing teleports

This is the one home for this gotcha; other docs link here.

- TeleportService calls (including reserved servers) fail in a Studio playtest. Publish every place
  and test teleports in a live server.
- In Studio, skip the teleport and show a fallback button instead, and keep a "play the match place
  directly" path through the Workspace attribute above.
- A teleport always lands in the **published** version of the target place - publish all places
  together.
- A Studio playtest with API access can arm a global launch window early - pin dates.

## Related

- [Quest sessions](../systems/quest-sessions.md), [Wave defense](../systems/wave-defense.md)
