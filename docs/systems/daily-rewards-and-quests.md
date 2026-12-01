---
title: Daily login, daily quests, achievements, codes
type: system
tags: [retention, daily-rewards, quests, achievements, streaks, codes, playtime, friends]
summary: Reward tables and rules for daily login streaks, daily quest tiers, achievements, playtime rewards, codes and friend bonuses, with UTC day keys.
---

# Daily rewards, quests and achievements

## Day key

`DayKey = floor((now - offset) / 86400)`, where `now` is UTC seconds (`os.time()`) and `offset`
is the reset time in seconds after 00:00 UTC (`0` = reset at 00:00 UTC, `3600` = 01:00 UTC). Roll
over lazily when the player joins or claims - no scheduled jobs.

## Daily login (example from a past survival game)

14-slot table. Days 1-7 are the hook: 20 / 30 Gems, a Rare pet, 40, a Legendary pet, 50, a class.
Days 8-14 loop 30-80 Gems. Missing a day resets the streak. (A past collection idle used a 7-day
streak that resets after completion.)

## Daily quests

One Easy / Medium / Hard per day (5 / 15 / 20 Gems), +20 for completing all 3, +40 for a 7-day
streak. Quests are metric-driven: a quest is `{ metric = "TreesChopped", target = 25 }` and
gameplay just increments metrics on the server. Reroll is a product; a reroll is a paid random
item, so it follows the [paid random items rule](../design/monetization.md#rules) (hidden when
`PaidRandomItemsRestricted`).

## Achievements

~25 achievements worth 10-100 Gems, counters + flags in data, claimed in the lobby (claim button
gives a reason to come back). Some games make achievements permanent multipliers instead
(`1.33^n` per tier).

## Playtime and timed rewards

- Gem claim every 12 h, amount `(streak + 1) × bonuses`, streak resets after 24 h without a claim.
- Tickets: +1 per 5 min online (spendable on passes - see [monetization](../design/monetization.md)).
- Time rewards skippable with a product.
- Returning-player gift; win-back bundle after 10+ days away.

## Codes and social

This is the home for friend bonuses; other docs link here.

- Codes from [remote config](../design/economy-balancing.md#tuning-workflow), claimed codes saved as
  a set. Keep the code list **server-only** (a past game sent every code to clients).
- Friend bonus: +5% per friend in party (max 3) or +10% per friend in server (cap 1.5×). Verified
  follow/group rewards give small boosts.

## Red-dot badges

Hierarchical ids like `Badge.Pet.New`; any UI element tagged with a prefix lights up when a child
badge is active. Players find new stuff without reading.

## Build notes

- Server services own the day key, streaks, quest metrics and claims; every reward goes through
  `GrantService:Give(player, rewards, Enum.AnalyticsEconomyTransactionType.TimedReward, sku)`.
- `DataTemplate` fields: last claim day key, streak, today's quests and their progress, claimed
  achievements, claimed codes.
- The client sends only "claim <id>"; the server checks the day key and the metric itself.

## Related

- [Retention](../design/retention.md), [Shop and grants](shop-and-grants.md)
