---
title: Security - exploits found in past games
type: roblox
tags: [security, exploits, validation, remotes, purchases, anti-cheat, teleport, trading, rate-limit]
summary: Real exploits found while reviewing past games, common Roblox exploits to check for, and the server rule that prevents each one, plus a checklist for every remote.
---

# Security: exploits found in past games

Each of these shipped in, or was caught while reviewing, a real project. Check new features
against this list.

| Exploit | Rule |
|---|---|
| Client sent the upgrade **cost** and target stat → free upgrades | Client sends only an id; server computes cost and target. |
| Server treated a client-set "dashing" state as i-frames with no time limit → permanent damage immunity; clients could also clear their own stun state | When the server accepts a dash intent it grants i-frames itself, for its own duration and cooldown; clients write only movement states, never effect or combat results. See [movement](../systems/movement-abilities.md). |
| Pack click handler ignored the caller, found the buyer from the room → any client could spend another player's coins | Always act on the player Roblox passes to the handler; check ownership. |
| Robux purchase context (which pack, which rarity) sent by the client → top pack at the cheapest price | Store purchase context on the server before prompting. |
| Effect trigger relied on client-reported touches | Detect touches/zones on the server (or validate distance on the server). |
| Anti-teleport trusted a client-reported position | Read the root part's position on the server. |
| Code list sent to every client | Keep secret config server-only. |
| No PurchaseId dedupe; grant not saved before `PurchaseGranted` | Use this base's PurchaseService pattern. |
| Mini-game progress sent by the client (fixed later) | Clamp to monotonic and rate-cap by a minimum time from balance data. |
| Training gains predicted by the client (fixed later) | Server replays `min(clientTicks, serverTimeLimit)`, distance check, session cap. |
| Damage decided by the client (avoided by design) | Client reports intent/hits; server validates state, cooldown, range, and computes damage. |

## Common Roblox exploits to check (unverified in past games)

General Roblox practice, not found in a past project review. Check for them anyway.

| Exploit | Rule |
|---|---|
| **TeleportData trusted**: it travels through the client and can be edited, so a player picks the quest, mode or party | Store session setup server-side (MemoryStoreService keyed by the reserved server access code / `game.PrivateServerId`), or re-validate it against the player's saved unlocks. See [multi-place](multi-place.md). |
| **Instance arguments**: a client passes any Instance (another player's tool, a part far away, a server-only object) | Check the type (`typeof`, `IsA`) and ancestry (`IsDescendantOf` the expected folder or the player's character) before using it. Prefer ids. |
| **Client-owned physics**: the client owns its character, so speed hacks, fly and noclip need no remote | Server sanity checks on speed and position wherever time or position earns a reward. Unanchored NPCs near players need `SetNetworkOwner(nil)` or the nearest client can move them. |
| **Admin / dev commands** reachable by anyone | Gate on the server by UserId or group rank, never by a client flag or a hidden button. |
| **Unfiltered text**: pet names, signs, plot names shown to others | Filter with `TextService:FilterStringAsync` on the server before showing or saving it. |
| **Remotes that hit DataStores**: spam them to burn the server's DataStore budget | Work on the cached profile through `DataService:Update`; rate-limit and throttle anything that reads or writes a DataStore directly (leaderboards, lookups). |
| **Trading and duplication**: leave mid-trade, change the offer after accept, trade an item twice | Server holds the trade state; lock offered items; re-check ownership at commit; move items for both players in one step with no yield in between; give rare items unique ids and refuse duplicates. |

## Checklist for any remote

1. Who is calling? Use the player argument, never an id in the payload.
2. Is every value of the right type and in range? (Blink types first, then server checks.) Reject
   NaN (`x ~= x`) and infinity (`math.abs(x) == math.huge`): NaN fails every comparison, so
   `if x < 0 then return end` lets it through, and infinity passes any lower-bound check.
3. Is an Instance argument the right class, under the expected parent?
4. Does the player own / can afford / is allowed / is in range / is off cooldown?
5. Is it rate-limited? Use `shared/Utils/RateLimit`: `RateLimit.new(perSecond, burst)` once per
   remote, then `if not limiter:Allow(player) then return end`.
6. Does the server compute every result (cost, reward, damage, roll)?
7. Does it trigger a DataStore call, a teleport or a purchase prompt? Throttle it harder.

## Related

- `.claude/rules/server.md`, [Engine gotchas](engine-gotchas.md),
  [Shop and grants](../systems/shop-and-grants.md)
