---
title: Retention patterns
type: design
tags: [retention, daily, streaks, offline-earnings, afk, social, leaderboards]
summary: What brought players back in past games - streaks, offline earnings, AFK checkpoints, rotating shops, friend bonuses, collection goals.
---

# Retention patterns

| Pattern | Details | Used in (past games) |
|---|---|---|
| Daily login streak | 7 or 14 days, big rewards on days 2-6 (pets, classes), loop after | survival, collection idle |
| Daily quests | Easy / Medium / Hard + all-done bonus + 7-day streak | survival |
| Offline earnings | income × min(offline, cap) with an upgradable cap (3 h base, +0.5 h per level) | collection idle |
| AFK checkpoint | at 19 min idle save position; on rejoin return to the farming spot | simulator |
| Playtime currency | +1 ticket per 5 min, spendable on passes | simulator |
| Timed boosts | potions tick only while online, time stacks | simulator |
| Rotating shop | 3 slots every 7 days, same in every server | survival |
| Collection board | fill 54 slots; an index with counts per mob | collection idle, simulator |
| Friend bonus | see [codes and social](../systems/daily-rewards-and-quests.md#codes-and-social) | all |
| Leaderboards | playtime, spending, income, level | all |
| Red-dot badges | hierarchical "new stuff here" dots | collection idle |
| Win-back | bundle and gift for returning players | survival, simulator |
| Meta progression between runs | gems, permanent upgrades, gacha classes | survival roguelite |

Details and reward tables: [Daily rewards and quests](../systems/daily-rewards-and-quests.md).

## Notes

- Stamp saved timestamps (`LastSeenAt`) periodically (every 60 s); see
  [engine gotchas](../roblox/engine-gotchas.md#data).
- Funnel analytics on the first session steps show exactly where new players quit (see
  [onboarding](onboarding.md)).

## Related

- [Daily rewards and quests](../systems/daily-rewards-and-quests.md), [Onboarding](onboarding.md)
