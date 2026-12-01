---
title: Monetization patterns
type: design
tags: [monetization, robux, gamepasses, products, offers, starter-pack, gifting, ab-test, policy]
summary: Product types and offer patterns that were used across past Roblox games, with prices, when each one fits, and the platform rules for paid random items.
---

# Monetization patterns

Prices are the ones past games used, not proven optima.

## Product types

| Type | Examples | Fits |
|---|---|---|
| Multiplier pass ladder | VIP 499 / MVP 999 / Elite 1499 R$ bundling many multipliers (a past simulator) | incremental, simulator |
| Single ×2 passes | ×2 XP, ×2 loot, ×3 HP, faster conveyor, luck ×2: 79-799 R$ across past games (the past simulator used 199-799) | any progression game |
| Sequential multiplier chain | income ×1.5 → 2 → 3 → 5 → 7 → 10 → 13 → 16 → 20, bought in order (a past collection idle) | idle/tycoon |
| Automation | auto-open, auto-collect, auto-rank-up | idle, incremental |
| Currency packs | 6 tiers, best value at the top (gems 19 → 2999 R$) | any |
| Time skips | "earn 10 min / 30 min / 1 h of income now", skip opening timer | idle |
| Rentals | 24 h / 72 h / 7 d / permanent versions of a pass (a past survival game) | session games |
| Clutch offers | revive, team revive, emergency shield when the core is < 35% - shown only while relevant | survival, co-op |
| Starter pack | short window after first join (10 min - 24 h), contents via remote config | any |
| Limited bundles | personal timer from first sight (24 h / 7 d / 14 d) or global launch window | any |
| Win-back bundle | offered after 10+ days away, open 48 h | any with a lobby |
| Server-wide buff | one player buys, whole server gets a buff for 5 min, buyer announced | social / incremental |
| Gacha pulls | 10-pull / 30-pull with a guaranteed top roll | gacha meta |

## Patterns worth repeating

- **"Can't afford" → Robux prompt** on the item itself (a past collection idle's packs). Price must
  scale with the item value, not one flat product for everything.
- **Gifting**: every pass has a mirror dev product to buy it for another player in the server.
- **Tickets earned by playtime** (1 per 5 min) that buy passes at 1 ticket = 1 Robux - free players
  get a path to passes; payers aren't hurt. A "pass" bought with tickets or any in-game currency is
  an **entitlement record in saved data**, not a real Roblox game pass (those can only be bought
  with Robux). Check ownership as "owns the game pass **or** has the entitlement"; see
  [entitlements](../systems/shop-and-grants.md#entitlements).
- **Feature a premium item after a loss or near-loss** (a past survival game showed a pet after a
  night-4 wipe or core < 25%).
- **A/B test the starter pack** price (39 vs 99 R$) through remote config experiments (see
  [remote config](economy-balancing.md#tuning-workflow)).
- **Starter pack triggered by a milestone** (first time beating a given mob) rather than on join.
- Chat titles with priority (VIP < Founder < top bundle).

## Rules

- Product descriptions must match what is granted (a past game: "for 1 hour" was permanent,
  "10 levels" granted 1). Generate descriptions from data when possible.
- Read prices from MarketplaceService; don't hard-code them.
- Show odds for anything random that costs Robux.
- **Paid random items** (eggs, gacha, loot boxes, rerolls bought with Robux or with a currency that
  can be bought with Robux) must be hidden or disabled for players where
  `PolicyService:GetPolicyInfoForPlayerAsync(player).ArePaidRandomItemsRestricted` is true. Treat a
  failed call as restricted. In this base, `ComplianceService:GetPolicy(player)` (server) returns
  `PaidRandomItemsRestricted`, `PaidItemTradingAllowed`, `AdsAllowed` and `SubscriptionsAllowed`,
  all failing closed; the client reads the same table from `State.policy` to hide the UI. The
  server must still refuse the purchase - hiding the button is not enough.
- Grant through `GrantService` ([shop and grants](../systems/shop-and-grants.md)); developer
  products are declared in `src/shared/Data/Products.luau` with their rewards, and receipts are
  saved before `PurchaseGranted`.

## Related

- [Shop and grants](../systems/shop-and-grants.md), [Loot and gacha](../systems/loot-and-gacha.md),
  [Retention](retention.md)
