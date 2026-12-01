# Game knowledge

ItsnotHiu's knowledge base for building Roblox games on BaseGame. Claude reads this before
planning or building. Most docs were pulled from several past projects; numbers are what those
games used, not proven optima. Lines marked (unverified) were added later and not tested in a game.

To add something, paste notes to Claude and say "add this to docs" (`add-knowledge` skill), or copy
`_template.md`.

## Folders

| Folder | `type` | What goes in it |
|---|---|---|
| `genres/` | genre | A general game genre: core loop, first 5 minutes, reference numbers, systems it needs. A game usually mixes 2-3 genres. |
| `systems/` | system | Reusable mechanics that work across genres. |
| `design/` | design | Monetization, retention, onboarding, economy balancing, production lessons. |
| `roblox/` | roblox | Platform knowledge: security, engine gotchas, multi-place, Studio setup. |

## Index

### Genres

- [RPG](genres/rpg.md) - quests, combat, bosses, loot and gear; co-op session-based on Roblox.
- [Tower defense](genres/tower-defense.md) - build defenses, hold a core or path against scaling waves.
- [Survival](genres/survival.md) - gather, craft, hunger, day/night, revive teammates.
- [Roguelite](genres/roguelite.md) - fresh runs on a new map, meta progression in the lobby.
- [Tycoon and idle](genres/tycoon-idle.md) - own plot, earners per second, offline earnings, collections.
- [Simulator and incremental](genres/simulator.md) - grind, multiply, unlock worlds, rebirth; huge numbers.

### Systems

- [Ability system](systems/ability-system.md) - attributes, tags, effects and abilities for buffs, DoTs and CC.
- [Behavior-tree AI](systems/behavior-tree-ai.md) - sensors, blackboard, controller graphs and tasks for NPCs.
- [Boss AI](systems/boss-ai.md) - aggro scoring, zone-based attack choice, phases, room movement, nest healing.
- [Part breaking](systems/part-breaking.md) - breakable/severable parts, weak spots, hurtbox setup.
- [Melee combat](systems/melee-combat.md) - hit detection that works, server combos, falloff, input buffer.
- [Stats and damage](systems/stats-and-damage.md) - stat aggregation and a damage formula players can reason about.
- [AOE attacks](systems/aoe-attacks.md) - cast/strike/update/destroy lifecycle and hit windows.
- [Movement system](systems/movement-abilities.md) - start here for parkour: why it felt good, physics regimes, chaining, input, server checks.
- [Movement - ground and air](systems/movement-ground-air.md) - sprint, jump, double jump, landing roll, dash, air dash, slide, leap, vault.
- [Movement - walls](systems/movement-walls.md) - wall run windows, wall kick, wall cling and slide, wall tags.
- [Movement - grapple and swings](systems/movement-grapple-and-swing.md) - grapple overshoot, zipline, pole swing, rope swing.
- [Movement - camera](systems/movement-camera.md) - camera modifier stack, per-move framing, FOV, shakes.
- [Movement - feel](systems/movement-feel.md) - haptics, speed trails, wind and run sound, animation.
- [Challenges](systems/challenges.md) - Studio-authored collect/race/clear/defend events with tiered rewards.
- [Quest sessions and revive](systems/quest-sessions.md) - one-quest servers, objectives, Down/Out states, hit-to-revive.
- [Player lifecycle](systems/player-lifecycle.md) - spawn/death/revive orchestrator and server-owned HP.
- [Wave defense and match scaling](systems/wave-defense.md) - wave tables, day/night, player-count curves.
- [Procedural map](systems/procedural-map.md) - seeded biome slots, POIs, chests, minibosses, spawn areas.
- [Loot, rarity, luck and gacha](systems/loot-and-gacha.md) - weighted rolls, luck formulas, pity.
- [Upgrades and reset layers](systems/upgrades-and-resets.md) - cost curves, rebirth/prestige, keep-on-reset ladder.
- [Big numbers](systems/big-numbers.md) - storing, formatting and ranking numbers past 1e308.
- [Leaderboards](systems/leaderboards.md) - OrderedDataStore index, SurfaceGui boards, pluggable rankings.
- [Shop and grants](systems/shop-and-grants.md) - packages, one grant path, entitlements, shop availability, receipts.
- [Daily rewards and quests](systems/daily-rewards-and-quests.md) - login streaks, daily quests, achievements, codes.

### Design

- [Monetization](design/monetization.md) - product types and offer patterns with prices used.
- [Retention](design/retention.md) - streaks, offline earnings, AFK checkpoints, rotating shops.
- [Onboarding](design/onboarding.md) - tutorial step lists, rigged early luck, funnels.
- [Economy balancing](design/economy-balancing.md) - curve shapes, reward sizing, tuning workflow.
- [Production lessons](design/production.md) - practices that saved time and mistakes that cost time.

### Roblox

- [Security](roblox/security.md) - exploits found in past games, common Roblox exploits, a checklist for every remote.
- [Engine gotchas](roblox/engine-gotchas.md) - engine behaviors that caused real bugs, and fixes.
- [Multi-place games](roblox/multi-place.md) - lobby + match places, place ids, teleports.
- [Level-design contracts](roblox/level-design-setup.md) - tags, attributes, auto-discovered folders, fail loud.
