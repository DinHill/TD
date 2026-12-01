---
title: Shop, packages, entitlements and grants
type: system
tags: [shop, monetization, purchases, products, entitlements, rentals, grants, receipts, offers, policy]
summary: The base's GrantService and Products data, data-driven packages with triggers, entitlement terms (rentals/permanent), shop availability rules, paid random items policy and safe receipt handling.
---

# Shop, packages and grants

## One grant path: GrantService

`GrantService` (server) is the **only** way anything is given: purchases, daily rewards, quests,
codes, dev commands, starter packs. Easy to audit, and every grant is logged as an economy event.

- `GrantService:Give(player, rewards, transactionType, sku?)`: `rewards` is
  `{ [currencyField]: amount }`, e.g. `{ Coins = 100 }`. It applies them through
  `DataService:Update` and logs each with `AnalyticsService:LogEconomyEvent`. `transactionType` is
  an `Enum.AnalyticsEconomyTransactionType` (`IAP`, `Gameplay`, `TimedReward`, `Onboarding`,
  `Shop`...) and `sku` names the product or item.
- `GrantService.ApplyToDraft(draft, rewards)` applies the same rewards inside a
  `DataService:Update` you are already running, so a purchase or a claim and its reward are one
  save. Call `GrantService:LogGrant(player, rewards, transactionType, sku?)` once that update
  succeeded.
- Rewards that aren't currency fields (pets, entitlements, items) need a game-specific reward type
  added to GrantService, not a second grant path.

## Products as data

Developer products and game passes are declared in `src/shared/Data/Products.luau`:

```lua
DeveloperProducts = {
	Coins100 = { Id = 0, Rewards = { Coins = 100 } }, -- granted through GrantService
},
GamePasses = {
	VIP = { Id = 0 },
},
```

- A product with `Rewards` needs no code. A product without `Rewards` needs a custom handler in
  `PurchaseService`; a product with neither makes PurchaseService warn loudly.
- An `Id` of 0 means "not set up yet".
- Prices are not in config: read them from MarketplaceService at runtime.

## Packages as data

Bigger shops bundle rewards into packages:

```lua
PackageDef = {
	items = { {type, id, amount} }, triggers = { {id, args} }, subPackages = { "..." },
	oneTimeOnly = boolean?, coinPrice = number?, productId = number?,
}
```

- One `Purchase(player, packageId)` handles both coin and Robux paths.
- Triggers registry runs effects: `addCoins`, `earnCoins(minutes)`, `upgradeAbility`, `openEgg`...
- Context for a purchase (which pack, which rarity) is stored **on the server** before prompting;
  never trust a context sent by the client (a past game sold the top pack at the cheapest pack's
  Robux price).

## Entitlements

A past survival game used no game passes: every "pass" was a developer product, and ownership is
its own record with terms in saved data. Passes bought with tickets or other in-game currency work
the same way: they are entitlement records, not real Roblox game passes.

- permanent + anything = permanent
- rental + rental = extend from `max(now, currentExpiry)`
- rental → permanent pins it
- Expiry checked on every read; a 15 s sweep only removes effects.
- A bundle can grant other products' entitlements so those show "Owned".

## Shop availability as data

`Always`, `Window` (per player or global, e.g. 10 min after first join, 30-day launch window pinned
to a date), `Clutch` (shown only while a live trigger holds - e.g. core below 35% → emergency
shield), `Rotation` (every 7 days, seeded by `floor(now / period)` so every server shows the same
shop without DataStore), `Unlock` (latching trigger). Plus `HideWhileLocked`, `Featured`.

- **Latching triggers** are saved and never cleared; **live triggers** are polled from game state.
- Timed effects are saved as **remaining seconds** so they survive rejoin.
- **Paid random items** (eggs, gacha, rerolls bought with Robux or with Robux-bought currency) are
  hidden when `ComplianceService:GetPolicy(player).PaidRandomItemsRestricted` is true (fails
  closed), and the server refuses them too. See
  [paid random items](loot-and-gacha.md#paid-random-items-platform-policy). Hide trading UI when
  `PaidItemTradingAllowed` is false.

## Receipts (ProcessReceipt)

`PurchaseService` is the one owner of `ProcessReceipt`, dispatching by product id. The receipt id
is stored in the profile **in the same write** as the grant (`GrantService.ApplyToDraft`), and
`PurchaseGranted` is returned only after a confirmed save. If the save can't be confirmed within a
timeout it returns `NotProcessedYet`, so Roblox retries later. Grants that can't apply now are
banked (pending rewards). Keep it that way.

## Build notes

- Server: `GrantService`, `PurchaseService`, `ComplianceService`; client: `PurchaseController`
  prompts by product name and reads `State.policy`.
- `DataTemplate` already has currency fields (`Coins`) and `PurchaseIdCache` (server-only). Add
  entitlements and pending rewards there when a game needs them.

## Pitfalls seen

- No PurchaseId dedupe → double grants.
- Returning `NotProcessedYet` for an already-owned one-time product → Roblox retries forever.
- Remote config mistakes (A/B variants racing, client-side fallback prices): see
  [remote config](../design/economy-balancing.md#tuning-workflow).

## Related

- [Monetization](../design/monetization.md), [Loot and gacha](loot-and-gacha.md),
  [Security](../roblox/security.md)
