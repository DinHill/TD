---
title: Simulator and incremental (grind, multiply, rebirth)
type: genre
tags: [simulator, incremental, grinder, big-numbers, rebirth, prestige, worlds, pets, training]
summary: Grind an action (hit mobs, click, train) for currency, multiply it with upgrades and pets, unlock worlds by stat requirements, and reset for permanent multipliers.
---

# Simulator and incremental

## Overview

One simple action repeated (hit, click, collect, train) pays currency; currency buys multipliers;
multipliers make the action pay more. Worlds gate content behind stat requirements, and reset
layers (rebirth, prestige...) trade progress for a permanent multiplier. Numbers grow
exponentially, often past 1e300.

Variants: clicker/lifting simulator (train a stat), mob grinder (defeat or tame mobs), collecting
simulator (pick up items). The past game was a mob grinder with 4 worlds and many reset layers.

## How it works

1. Do the action: e.g. stand next to a mob and hit it automatically; it fills a bar by your Dmg.
2. Defeated → Coins + XP + the world's own currency. Respawns after 1 s.
3. XP → level; coins → upgrades; training pads → stats.
4. Reset layers (Rank → Prestige → Power → Evolution...), each wiping lower progress for a
   permanent multiplier.
5. Meet the next world's level / stat requirement → teleport there.

## First 5 minutes

Start with stats 10/10; the first mob (HP 10) dies in one hit, then mobs grow ~×10 HP each (100,
500, 2k, 5k, 25k). Upgrades start cheap (`3·3^n`). Hint when an upgrade is affordable (max 3
times). Show the starter pack when the player beats a chosen early mob.

## Numbers (reference, from the past game)

- World HP ranges: W1 10 → 1e8, W2 1e8 → 1e19, W3 5e18 → 1e40, W4 1e42 → 1e60. 9-11 mob levels per
  world + a boss and a secret mob.
- XP to level: `10 · scale^level`; scale starts at 3 and rises at breakpoints (L100, 250, 500, 1k).
- Rank multiplier `3^rank`, max rank 59.
- ~30 multiplier sources applied in one fixed order (upgrades, prestige, auras, relics,
  achievements `1.33^n`, passes, potions...).
- Friend buff per friend in the server, capped: see
  [codes and social](../systems/daily-rewards-and-quests.md#codes-and-social).
- Potions ×2 for 15 min, durations stack, only tick while online.

## Systems it needs

- [Big numbers](../systems/big-numbers.md) - storage, formatting, leaderboards
- [Upgrades and resets](../systems/upgrades-and-resets.md) - cost curves, "keep X on reset" ladder
- [Loot and gacha](../systems/loot-and-gacha.md) - eggs, pets, luck
- [Leaderboards](../systems/leaderboards.md), [Daily rewards and quests](../systems/daily-rewards-and-quests.md)
- [Retention](../design/retention.md) - AFK checkpoint, playtime rewards

## Build notes

- **One multiplier module** computes the final multiplier in a fixed order, shared by server and
  UI. Applying a multiplier twice, or a "×2" pass giving ×1.5, are the classic bugs.
- **One reset function** takes a list of what to keep; every reset layer calls it.
- Per-player HP on shared mobs: no kill stealing.
- Training pads: server raycasts down from the root part onto tagged pads (not client
  `.Touched`); the client predicts gains, the server replays `min(clientTicks, serverTime)` with a
  600 s session cap and a 120-stud distance check.
- Crowds of visual-only mobs on the client; halve the count on mobile.
- AFK checkpoint: after 19 min idle (before Roblox's 20 min kick) save the spot; put the player
  back there on rejoin.

## Monetization highlights

A pass ladder (VIP / MVP / Elite, 499 / 999 / 1499 R$) bundling multipliers, single ×2 passes
(199-799 in this game; other past games went down to 79), every pass giftable via a mirror dev
product, tickets earned by playtime that buy passes at 1 ticket = 1 Robux (stored as entitlements,
not real game passes), currency packs, a server-wide paid buff that announces the buyer. Eggs
bought with Robux follow the paid random items rule. See [Monetization](../design/monetization.md).

## Pitfalls

- Client-sent upgrade cost or target = free upgrades. The server reads the cost from data.
- Reset logic copy-pasted per layer drifts; one function only.
- Numbers and strings mixed in one saved key; big numbers stored as strings and converted only at
  the boundary.

## Related

- [Tycoon and idle](tycoon-idle.md), [Economy balancing](../design/economy-balancing.md)
