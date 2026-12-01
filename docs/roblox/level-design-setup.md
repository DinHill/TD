---
title: Level-design contracts (tags, attributes, Studio setup)
type: roblox
tags: [level-design, studio, tags, attributes, collectionservice, workflow]
summary: How designers set up content in Studio without code - tags mark instances, attributes hold config, folders are auto-discovered, and loaders fail loudly.
---

# Level-design contracts

## Rules

- **A tag marks the instance; attributes hold its config.** E.g. `ChestSpawn` tag; spawn area with
  `AreaId`, `SpawnRadius`, `AmountMin`, `AmountMax`, `RespawnDelay`.
- **Folders are the registry**: a new biome / puzzle kind / unlock condition / leaderboard ranking
  is a new folder or module, auto-discovered. No central list to edit.
- **One schema per content type** drives reading, validation and a "stamp a template" helper.
  Variants with their own fields are folders named after the variant, so typos are refused.
- **Fail loud** on broken setup (misnamed slot, empty folder) with a prefixed warning
  (`[Chests] ...`), and keep a troubleshooting table in the doc: warning → cause → fix.
- Assume tags/attributes may be set by hand in Studio, not only by code - check before refactoring
  tag logic.
- When raycasting against models, read tags on the **model root**, not just the hit part.
- Prefer a new dedicated tag (`Untargetable`) over overloading an existing one (`Defense`).
- Only manage tagged instances under Workspace; tagged templates in ReplicatedStorage/ServerStorage
  must be ignored.
- Each setup guide has a quick-reference table: tag / attribute / type / default / meaning.

## Doc for each content type

Write one guide per type in `docs/` (setup steps, the table, troubleshooting) and update it in the
same change as the code - a past game's guides drifted after a refactor.

## Related

- [Procedural map](../systems/procedural-map.md), [Challenges](../systems/challenges.md)
- Parkour tags (`WallRun`, `WallJump`, `WallClimb`, `GrapplePoint`, `Swingable`, `SwingPoint`,
  `Zipline`, `Jumper`, `UnVaultable`): [Walls](../systems/movement-walls.md),
  [Grapple and swings](../systems/movement-grapple-and-swing.md)
