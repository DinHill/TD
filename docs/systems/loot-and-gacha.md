---
title: Loot, rarity, luck and gacha
type: system
tags: [loot, rarity, gacha, luck, eggs, pets, chests, weighted-random, pity, odds, policy]
summary: Weighted random rolls, rarity tiers, luck formulas that boost rare entries, pity counters, showing players the real odds, and the paid random items policy.
---

# Loot, rarity, luck and gacha

## One weighted-random utility

Every roll (packs, rarities, cards, eggs, chests) is one function over cumulative weights - this
base has `shared/Utils/Random.luau`. A past game copied the roll code ~6 times; never do that.

- `RandomUtil.weighted(weights, rng?)` for a dictionary `{ [id]: weight }`. It sorts the keys
  before rolling, so a seeded roll gives the same result every time.
- `RandomUtil.weightedList(items, getWeight, rng?)` for an array like `{ {Id, Weight, Tier} }`.
  Array order is fixed, so it is reproducible too.
- Weights don't need to sum to 100. Keep them as integers in data.
- Gameplay rolls use a **seeded `Random`** with named streams when reproducibility matters
  (procedural maps, challenges, sessions); `math.random` only for cosmetics.

## Rarity tiers that scale cleanly (example from a past collection idle)

| Rarity | Odds | Value × | Price × |
|---|---|---|---|
| Normal | 93.51% | 1 | 1 |
| Rare | 5.49% | 2 | 45 |
| Epic | 0.85% | 4 | 2,025 |
| Legendary | 0.13% | 8 | 91,125 |
| Special | 0.02% | 16 | 4.1M |

Value doubles per tier, price ×45 per tier, duplicate XP ×3 per tier.

## Luck

- **Per-entry luck**: `weight_i × (1 + rank_i × LuckFactor)` where `LuckFactor = T(T+1)/100` and T =
  upgrades + friends × 0.1 + pets (doubled by a luck pass). Rarer entries get boosted more.
  **Use an explicit `rank`/`tier` field**, not the entry's position in the table - reordering the
  config silently changed the odds.
- **Per-tier buff**: rarity tier weights `{0, 1, 6, 24, 60}`; each rarity weight becomes
  `weight × (1 + tier × buff)`, `buff = (upgrade + pet)^2`. At max level, the top rarity went from
  0.02% to ~11%.
- Return the luck-adjusted odds from the server to the UI so displayed odds match real odds.

## Gacha with pity

This is the home for pity; other docs link here. Example from a past survival roguelite's classes:

- 120 Gems per roll. Global pity counter: every 100 rolls forces a Legendary. A natural Legendary
  does **not** reset it - the bar reads "N rolls to the next guarantee", which players trust.
- Paid 10-pull / 30-pull: the 30-pull's last roll is guaranteed Legendary, independent of pity.

## Eggs and chests

- Eggs in 1 / 3 / 8 open sizes with bulk discount (1M / 2.7M / 6.4M coins); premium eggs Robux-only.
  Odds like 50 / 27 / 14 / 7 / 2.
- Chest tables: see [procedural map](procedural-map.md) (Common 75% pet, Rare 50%, Mimic 100%
  after a fight).
- Pets with one stat each; "equip best" sorts by a power score (sum of stat coefficients).

## Paid random items (platform policy)

Eggs, gacha pulls, loot boxes and rerolls bought with Robux, or with a currency that can be bought
with Robux, are **paid random items**. Hide or disable them when
`PolicyService:GetPolicyInfoForPlayerAsync(player).ArePaidRandomItemsRestricted` is true, and treat
a failed call as restricted. In this base the server asks `ComplianceService:GetPolicy(player)`
(`PaidRandomItemsRestricted` fails closed) and refuses the roll; the client reads `State.policy` to
hide the button. Items bought only with currency earned in game are not affected (unverified).
See [monetization rules](../design/monetization.md#rules).

## Build notes

Loot tables in `shared/Data/Loot/<Table>.luau`. A `LootService:Roll(player, tableId)` on the server
checks the policy for paid tables, applies luck from the stats service, rolls and grants through
[GrantService](shop-and-grants.md). Client only plays the reveal animation for the result the
server sent.

```lua
-- shared/Data/Loot/BasicEgg.luau
return table.freeze({
	{ Id = "Cat", Weight = 50, Tier = 0 },
	{ Id = "Dog", Weight = 27, Tier = 1 },
	{ Id = "Dragon", Weight = 2, Tier = 4 },
})

-- LootService (server)
local lootTable = require(Data.Loot[tableId])
local entry = RandomUtil.weightedList(lootTable, function(item)
	return item.Weight * (1 + item.Tier * luckFactor)
end, sessionRng)
```

## Pitfalls

- Rolling on the client, or trusting a client-sent rarity, is an exploit.
- Show odds in the UI (players and platform policy expect it for paid random items).
- Hiding a paid egg in the UI is not enough; the server must refuse the purchase too.

## Related

- [Shop and grants](shop-and-grants.md), [Monetization](../design/monetization.md),
  [Tycoon and idle](../genres/tycoon-idle.md)
