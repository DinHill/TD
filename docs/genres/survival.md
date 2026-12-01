---
title: Survival (gather, craft, day/night)
type: genre
tags: [survival, crafting, gathering, building, hunger, day-night, coop, revive, taming]
summary: Gather resources, craft tools and buildings, manage hunger, and survive dangerous nights together; downed players are revived by teammates.
---

# Survival

## Overview

The team arrives with nothing and turns the map into resources: trees into wood, rocks into
stone, animals into food. Day is safe and for building; night is dangerous. Co-op works best with
shared storage and revives, so one weak player doesn't end the run.

Usually combined with another genre for a goal: [Tower defense](tower-defense.md) (defend a base
at night), [Roguelite](roguelite.md) (runs with meta progress), or [RPG](rpg.md).

## How it works

- **Gather**: chop trees, break rocks, forage, hunt. Drops go to a shared team storage.
- **Craft**: a crafting table unlocks blueprints; tools upgrade in chains (Axe 1-3, Bag 1-3...).
- **Survive**: hunger drains; at zero it hurts. Cook food for better values than raw.
- **Explore**: points of interest, chests, puzzles, minibosses, a day-only trader NPC.
- **Night**: enemies attack; a downed player has a short window to be revived.
- **Tame** (optional): animals tamed with food or a small mini-game become companions with buffs.

## First 5 minutes (past game: 12 steps, 50 Gems reward)

Find the objective → recover the first tools → hunger warning → kill an animal, cook, eat → chop a
tree, break a rock → crafting table: first blueprint, first upgrade → build → survive night 1 →
upgrade the objective. If one teammate finishes the key step, complete it for everyone.

## Numbers (reference, from the past game)

- Trees 50-100 HP → 3 Wood; rocks 50-150 HP → 3 Stone.
- Hunger max 100, drains 0.22/s (~7.5 min), 1 HP/s damage at 0. Revive restores 50.
- Food (HP / Hunger): raw meat -5 / +20, cooked +15 / +40, mushroom 7 / 15, fruit 3-5 / 15.
- Downed: 20 s to be revived by a teammate or a Bandage. (This survival game's numbers; a past
  co-op RPG used different ones - both are examples, see
  [knockdown and revive](../systems/quest-sessions.md#knockdown-and-revive).)
- Crafting table tiers: 18 W; 20 W + 12 S; 28 W + 32 S. Tools in 3-level chains.
- ~15 weapons, damage 4-48, cooldown 0.3-0.9 s.
- Day 140 s growing +45 s per cycle (to 320 s); night 300 s; noon 40 s.
- Companion example: Wolf +35% speed.

## Systems it needs

- [Player lifecycle](../systems/player-lifecycle.md) and [revive](../systems/quest-sessions.md)
- [Procedural map](../systems/procedural-map.md) for resources, POIs, chests, minibosses
- [Behavior-tree AI](../systems/behavior-tree-ai.md) for animals and night enemies
- Hunger, poison, buffs: [Ability system](../systems/ability-system.md)
- Day/night and wave tables: [Wave defense](../systems/wave-defense.md)
- [Level-design contracts](../roblox/level-design-setup.md) for resource nodes and spawn areas

## Build notes

- Resource nodes are tagged instances with attributes (HP, drop, respawn); one server service owns
  all of them, not a script per tree.
- Server owns HP, hunger and inventory; the client only sends "hit node <id>" / "craft <id>".
- Every wait (cinematics, map regen, night end) needs a timeout so the match can't soft-lock.

## Pitfalls

- Hunger that drains too fast turns the game into a food chore; ~7.5 min to empty felt fine.
- Shared storage needs clear ownership rules or players grief each other's resources.
- Losing the whole team to one night with no warning: give a grace warning before a loss.

## Related

- [Tower defense](tower-defense.md), [Roguelite](roguelite.md)
