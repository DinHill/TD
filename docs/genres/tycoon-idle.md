---
title: Tycoon and idle (earners per second)
type: genre
tags: [tycoon, idle, plot, earners, collection, offline-earnings, upgrades, conveyor, rarity]
summary: Each player owns a plot that earns money per second; buy and place better earners, upgrade, collect, and earn while offline. Covers classic tycoons and collection idles.
---

# Tycoon and idle

## Overview

Each player gets their own plot (room, base, island). Things placed there earn currency per
second; money buys better earners; numbers keep climbing. The pleasure is watching income grow and
the next tier coming into reach. Sessions are short and frequent, so offline earnings matter.

Variants:
- **Classic tycoon** - buy buttons build the base step by step; droppers and conveyors.
- **Collection idle** - earners are collectibles (cards, pets, items) from timed packs or eggs,
  placed on a board; duplicates level them up. This is what the past game did (6 families × 9
  cards = 54 slots).

## How it works

Get an earner (buy, or open a pack on a timer) → place it on your plot → it earns per second,
stored until claimed → claim → buy pricier earners and upgrades → repeat. Duplicates give XP and
keep the highest rarity.

## First 5 minutes

Start with enough for exactly 3 cheapest earners (300 coins in the past game). 5-step guided
tutorial with beam arrows: buy → place → open (10 s) → claim → buy more. Rig early odds toward the
cheap tier during the tutorial (90 / 9 / 1). Keep guidance on until income reaches a threshold
(100/s). Track each step as a funnel.

## Numbers (reference, from the past collection idle)

- Tiers (price, open time): 100 / 10 s · 3k / 60 s · 80k / 210 s · 2M / 480 s · 48M / 1800 s ·
  30B / 90000 s. Each tier costs ~30-40× the previous and earns ~4-7× more.
- Rarities: odds 93.51 / 5.49 / 0.85 / 0.13 / 0.02%; income × powers of 2, price × powers of 45,
  duplicate XP powers of 3.
- Level: total XP to reach L = `2^L - 1`. Income = base × rarity × level bonus × passes.
- Max 15 placed packs; opening packs saved and restored.
- Offline earnings = income/s × min(offline time, cap) × multiplier; cap 3 h, +0.5 h per upgrade.
- 6 coin upgrades, levels 0-50, cost explodes past L17 (250k at L1, 28B at L17).
- Up to 6 players per server, one plot each.

## Systems it needs

- [Upgrades and resets](../systems/upgrades-and-resets.md) - cost curves, rebirth
- [Loot and gacha](../systems/loot-and-gacha.md) - packs, eggs, rarities, luck
- [Shop and grants](../systems/shop-and-grants.md), [Leaderboards](../systems/leaderboards.md) (income/s)
- [Daily rewards and quests](../systems/daily-rewards-and-quests.md), [Retention](../design/retention.md)
- Past ~1e15: [Big numbers](../systems/big-numbers.md)

## Build notes

- Plot assignment on join, freed on leave; plot positions saved relative to the plot, not the world.
- Conveyor: the server schedules **batches** (10 items, 3 s apart), clients simulate them and ask
  for the next batch when 3 are left - almost no network traffic.
- All timers in one Heartbeat table `{[item] = endTime}`, not a thread per item.
- Income ticks on the server; the client predicts the counter between syncs.
- Social twists that worked: a stealable buff NPC carried between plots; a paid portal that
  upgrades passing items for 3 minutes; a shop of 3 random earners reset every 5 minutes.

## Monetization highlights

Income multiplier chain bought in order (×1.5 → 2 → 3 → 5 → 7 → 10 → 13 → 16 → 20), time-skip
income (10 min / 30 min / 1 h), auto-collect / auto-open, faster conveyor, ×2 XP, luck boosters,
"can't afford → Robux prompt", starter pack (A/B test the price), limited bundles with personal
timers. See [Monetization](../design/monetization.md).

## Pitfalls

- A 25 h timer on the top tier with no skip.
- One flat Robux price for items worth 100 to 30B coins - price must scale with value.
- Rarity price multipliers that grow too fast make high rarities unobtainable outside Robux.

## Related

- [Simulator and incremental](simulator.md), [Economy balancing](../design/economy-balancing.md)
