---
paths:
  - "src/server/**"
  - "network/**"
---

# Server rules

## Never trust the client

The client sends **intents with ids** ("buy upgrade `Luck`", "attack with slot 1"), never results
(costs, rewards, damage, positions, rarities, purchase context). Every handler:

1. Acts on the `player` Roblox passes in - never on a player or owner found from the payload.
2. Checks every value's type and range (Blink types first, then server checks for NaN, length,
   known ids).
3. Checks the player owns / can afford / is allowed / is in range / is off cooldown / isn't
   in a blocking state (stunned, downed, dead).
4. Rate-limits anything that can be spammed (`shared/Utils/RateLimit`, one limiter per remote).
5. Computes the result itself from `shared/Data` config.

Exploits that shipped in past games are listed in `docs/roblox/security.md` - check new features
against it.

## Client-side prediction

When feel requires it (hits, training, mini-games), the client may predict, but the server decides:
replay with `min(clientCount, serverTimeLimit)`, clamp progress to monotonic, rate-cap by the
minimum time the balance data allows, check distance from the server's view of the character.

## Purchases

- Only `PurchaseService` handles `ProcessReceipt`. Keep the PurchaseId cache and wait for the save
  before returning `PurchaseGranted`; every wait in the receipt has a timeout (Roblox retries a
  `NotProcessedYet` receipt later, and the PurchaseId cache stops a double grant).
- Purchase context (which item, which tier) is stored on the server before prompting.
- Give anything (purchases, rewards, codes, quests) through `GrantService`, so it can be logged
  and audited.
- Never return `NotProcessedYet` for something already owned - it retries forever.
- Paid random items (eggs, gacha, rerolls) and paid-item trading are gated by
  `ComplianceService:GetPolicy(player)` on the server; it fails closed.
- Don't hard-code Robux prices: they're regional. Read them with `GetProductInfoAsync`.

## Players and lifecycle

- Use `shared/Utils/PlayerAdded` (`onPlayerAdded`) so players who joined before the service started
  are handled.
- Clean up everything per player on `PlayerRemoving` (Trove per player).
- Games with combat/death/revive: one lifecycle service owns spawn/death/revive with ordered
  initializers (`docs/systems/player-lifecycle.md`). Don't hook `CharacterAdded` for gameplay setup
  there.
- Use `PrimaryPart` as a model's root. Don't store `WalkSpeed` to restore it later - recompute from
  stats.

## Data

- Saved data lives in ProfileStore through `DataService`. Write results (wins, records) **before**
  any teleport.
- Run/session state that shouldn't persist stays out of the template.
- Write timestamps like `LastSeen` periodically, not on leave.

## Robustness

- Every wait on something external has a timeout (cinematics, generation, a round that can stall).
- End-of-round code has a guard so it can't resolve twice (e.g. core dies as the timer ends).
- Fail loud with a prefixed warning (`[WaveService] ...`) when Studio setup is broken.
- Keep secret config (codes, admin lists) out of ReplicatedStorage.
- Debug flags (`DEBUG_*`) default to off and are read from one place.
