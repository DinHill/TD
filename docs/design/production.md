---
title: Production lessons
type: design
tags: [workflow, qa, tooling, analytics, lessons, mistakes]
summary: Practices that saved time across past games, and mistakes that cost time - for planning how a new game is built, tested and maintained.
---

# Production lessons

Game-specific lessons live in the genre and system docs. This page holds the ones about *how* a
game gets built. Rules already enforced in `.claude/rules/` and [Security](../roblox/security.md)
are not repeated here.

## Worked well

- **Debug flags and kill switches per system** (`DEBUG_DAMAGE`, `forceAttack`, disable an ability
  live) - turn a bug hunt into one toggle.
- **Debugging checklists per system**: "when a hit doesn't register, check in this order".
- **"Add an X" checklists** (attack, phase, challenge, defense) next to the system's doc.
- **A QA place** where every defense / weapon / pet can be spawned and tested in isolation.
- **An in-game changelog**: one data file per day, lines written for testers, `WIP:` lines for
  what can't be tested yet.
- **One source of truth for derived stats**: a stats service that caches and invalidates on
  events, instead of each system computing its own.
- **Shared formula modules** so the UI shows exactly what the server charges, and **descriptions
  generated from balance data** so text can't drift from numbers.
- **Remote config with code fallbacks** and a spreadsheet → JSON converter: see
  [economy balancing](economy-balancing.md#tuning-workflow).
- **Analytics on every source and sink** of currency, and a funnel step on every tutorial step.
- **Products created by script** through Open Cloud (idempotent), not by hand in the dashboard.
- **UI**: a popup stack (one popup at a time, queued), hierarchical red-dot badges, one Button
  component with hover, press and sound.
- **Drop-in plugin folders** for content (puzzles, unlock conditions, leaderboard rankings): add a
  module, it is discovered automatically.

## Cost time

- **Placeholders left in at launch**: animation ids `rbxassetid://0` (one past game shipped 64),
  missing SFX, guessed prices. This is the home for this lesson: keep a list and grep for
  placeholders before release.
- **Giant files**: a 5,900-line UI script; a 2,500-line instruction doc. Split by feature.
- **Scripts Rojo doesn't map** (in Workspace folders, inside SurfaceGuis) silently never synced.
- **Remote config mistakes** (variants leaking between players, client-side fallbacks, busy-wait
  getters): see [economy balancing](economy-balancing.md#tuning-workflow).
- **Weighted random copied 6 times**, and luck depending on table order. One utility.
- **Product descriptions out of sync** with what the product grants.
- **Debug flags left on** in shipping code (debug billboards, shake offsets).
- **Dead dev panels, legacy systems and unread config** kept "just in case" - delete them.
- **Docs that drifted from code** after a refactor - update docs in the same change.

## Related

- [Economy balancing](economy-balancing.md), [Onboarding](onboarding.md),
  [Engine gotchas](../roblox/engine-gotchas.md)
