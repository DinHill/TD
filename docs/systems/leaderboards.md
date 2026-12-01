---
title: Global leaderboards
type: system
tags: [leaderboards, ordered-datastore, social, retention, surfacegui]
summary: OrderedDataStore as a sorted index over profile data, with dirty-tracked writes, jittered backoff, world SurfaceGui boards and pluggable rankings.
---

# Global leaderboards

## Design

- **Profile data is the source of truth**; the OrderedDataStore is only a sorted index.
- Write only when the value changed (dirty tracking), coalesced: save every ~120 s (a past game
  used 200 s). Leaderboard writes come from these timers, never directly from a remote.
- Read top 100 (up to 500 with paging) every ~90 s.
- Exponential backoff **with jitter** - every server runs the same intervals, so without jitter
  they hit the limits together.
- Resolve names server-side once per server; deleted accounts show `[Unavailable]`.
- Broadcast to clients only when the ranking actually changed. On a fetch failure keep showing the
  last good ranking.
- Derive values from data changes, not gameplay calls: "Gems spent" = watch the Gems balance
  going down. No gameplay code calls the leaderboard.

## Rankings used

Playtime (`45m`, `12h 30m`, `4d 6h`), Gems spent (`1.2K`), income per second (idle), level/stats
(incremental, big-number encoded - see [big numbers](big-numbers.md)). Commit playtime to the
profile every 15 s.

## Studio setup

- An empty `SurfaceGui` tagged `LeaderboardBoard` with string attribute `LeaderboardId`
  (`Playtime`, `GemsSpent`, or `Rotate` to cycle every 12 s). The client mounts the UI into it;
  boards that stream in later go live immediately.
- Move the board GUI into PlayerGui with `Adornee` set to the part - world SurfaceGuis ignore
  scroll input.
- Podium styling for ranks 1-3.

## Extending

Each ranking is a behavior module bound to its id. New ranking = config entry + data template stat
+ behavior module.

## Build notes

`LeaderboardService` (server) reads from `DataService` changes; React component renders into
tagged SurfaceGuis (`ReactRoblox.createPortal`). Also a wipe helper to remove a cheater from all
boards. A ranking by time or position (fastest clear, furthest run) is only as honest as the
server's speed and teleport checks - see [security](../roblox/security.md).

## Related

- [Retention](../design/retention.md)
