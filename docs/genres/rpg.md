---
title: RPG (action, co-op, bosses)
type: genre
tags: [rpg, action, combat, boss, coop, quests, gear, stats, movement, matchmaking]
summary: Take a quest, fight mobs and bosses, earn loot that makes your character stronger, take harder quests. Covers co-op boss raids and dungeon runs.
---

# RPG

## Overview

The player's character grows stronger through gear, stats and levels, and stronger characters
unlock harder content. On Roblox the strongest form is **co-op and session-based**: party up in a
lobby, run one quest or dungeon on its own server, come back with loot. Combat feel (hit
detection, telegraphs, movement) matters more than the number of systems.

Variants: boss hunting (one big multi-phase boss per quest), dungeon crawler (rooms of mobs then a
boss), open world (zones gated by level). The past game was boss hunting with advanced movement.

## How it works

1. **Lobby** - party, gear, crafting, quest board. Matchmaking reserves a server for the party.
2. **Quest server** - one quest per server (quest id stored server-side, not trusted from teleport
   data - see [multi-place](../roblox/multi-place.md#teleports-and-sessions)). The clock starts at the
   first join. Limited revives and potions per player.
3. **The way there** - traverse the map; mobs and timed challenges sit along the routes. If
   movement is good (grapple, wall run, dash) it is fun on its own.
4. **Boss** - phases, breakable parts with their own rewards, telegraphed attacks.
5. **Result** - Won / Failed. Save records at the moment of the win (before any teleport), show a
   short countdown (10 s, 90 s if there is an exit portal), teleport back.
6. **Spend** - loot goes into gear, crafting and stats; harder quests unlock.

## First 5 minutes

Let the player move and fight before any menu: a short route with 2-3 weak mobs, one simple
challenge, then a small boss that teaches dodging a telegraphed attack. Gear and crafting come
after the first win. (unverified - the past game had no tested tutorial.)

## Numbers

- Stats, damage formula and reference values: [Stats and damage](../systems/stats-and-damage.md).
- Movement numbers that felt good: [Movement system](../systems/movement-abilities.md).
- Boss tick rate, phases and aggro weights: [Boss AI](../systems/boss-ai.md).
- Scale enemy HP by party size: [Match scaling](../systems/wave-defense.md).

## Systems it needs

- [Melee combat](../systems/melee-combat.md), [AOE attacks](../systems/aoe-attacks.md),
  [Stats and damage](../systems/stats-and-damage.md)
- [Boss AI](../systems/boss-ai.md), [Part breaking](../systems/part-breaking.md); many enemy
  types → [Behavior-tree AI](../systems/behavior-tree-ai.md)
- Buffs, debuffs, crowd control → [Ability system](../systems/ability-system.md)
- [Quest sessions and revive](../systems/quest-sessions.md), [Player lifecycle](../systems/player-lifecycle.md)
- [Challenges](../systems/challenges.md), [Movement system](../systems/movement-abilities.md)
- [Loot and gacha](../systems/loot-and-gacha.md) for drops, [Multi-place games](../roblox/multi-place.md)

## Build notes

Lobby and quest server are separate places sharing one codebase; load Services/Controllers per
place tier. Seed the RNG per session so bugs can be replayed. Hit detection: server box hitbox
plus client hit prediction, not server-side weapon sweeps (see melee combat).

## Pitfalls

- Teleports don't work in Studio playtests: keep a "play the quest server directly" path (quest id
  from a Workspace attribute) and test teleports in a live server - see
  [testing teleports](../roblox/multi-place.md#testing-teleports).
- Quest ids are saved data keys; renaming one loses players' records.
- The quest id in teleport data can be spoofed - store the session setup server-side
  ([multi-place](../roblox/multi-place.md#teleports-and-sessions)).
- A full inventory dropping overflow right before a teleport loses items.
- Movement physics stays on the client for feel, but anything that pays out for time or position
  (timed challenges, races, leaderboards, rewards for reaching a spot) needs server speed and
  teleport sanity checks, even in co-op. See
  [movement](../systems/movement-abilities.md#state-machine-and-the-server).
- Attacks without telegraphs feel unfair - build telegraphs with the first attack.
- Placeholder animation ids left in at launch (the past game had 64) - see
  [production lessons](../design/production.md#cost-time).

## Related

- [Roguelite](roguelite.md) for run-based RPGs, [Survival](survival.md)
