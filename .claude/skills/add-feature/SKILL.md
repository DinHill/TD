---
name: add-feature
description: Build a gameplay feature or system end to end on this base (saved data, Blink events, server Service, client Controller, synced state, React UI). Use when the user asks to add a feature or system such as a shop, inventory, quests, daily rewards, pets, rebirths or a round system.
---

# Add a feature

## 1. Look before building

- Search `docs/` (`docs/README.md`, then grep `tags:` and titles) for a doc about this feature or
  the game's genre. Follow its rules and numbers.
- Read the existing Services and Controllers it touches. Reuse `shared/Utils` and `UI/Components`.
- If the feature is unclear (what it gives, what it costs, limits, what happens on rejoin), ask
  before writing code. Don't guess game-design numbers: put them in a config table in
  `shared/Data/` with a `-- TODO: tune` comment.

## 2. Plan in this order, and show the plan

| Layer | File(s) |
|---|---|
| Config | `src/shared/Data/<Feature>.luau` (costs, rewards, timings) |
| Saved data | `src/shared/Data/DataTemplate.luau` (fields and type) |
| Network | `network/net.blink` (client intents and server events, with tight types) |
| Server | `src/server/Services/<Feature>Service.luau` (validation, rate limit with `RateLimit`, changes through `DataService:Update`, currency through `GrantService`) |
| Input | `src/shared/Data/InputActions.luau` (new actions and keys), bound with `InputController` |
| Sync | only if it isn't already inside player data: `SyncService`, `SyncKeys`, `SyncController`, `State` |
| Client | `src/client/Controllers/<Feature>Controller.luau` (sends intents, plays sounds and VFX) |
| UI | `src/client/UI/Screens/<Feature>.luau` and an entry in `SCREENS`, plus a HUD button if needed |

## 3. Build

- Follow `.claude/rules/luau.md`. Owner header on every new file.
- The server validates everything: ownership, cost, cooldowns, distance, and the type and range of
  each value.
- After editing `net.blink`, run `blink network/net` (or `~/.rokit/bin/blink.exe network/net`).
- After adding files, run `rojo sourcemap default.project.json -o sourcemap.json`.

## 4. Check

- `rojo build -o BaseGame.rbxlx` succeeds and luau-lsp reports no new errors.
- Tell the user how to test it in a new Baseplate (`rojo serve`), and what to watch for.
- If the feature taught us something reusable, offer to save it with the `add-knowledge` skill.
