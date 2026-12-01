---
paths:
  - "src/**/*.luau"
  - "network/**"
---

# Luau code rules

## Structure

- Server logic: `src/server/Services/XService.luau`. Client logic:
  `src/client/Controllers/XController.luau`. Copy `TemplateService` / `TemplateController`.
- Before creating a new service, check whether the behaviour belongs in an existing one.
- `Init()` sets up the module's own state only (one module at a time, no yielding, no calls to
  other modules). `Start()` uses other modules and may yield (runs in parallel).
- Modules use each other with a plain `require`.
- **Balance numbers** (costs, rewards, damage, timings, odds) live in `src/shared/Data/`, never in a
  service or controller. **Aesthetic values** (animation names, easing, trail lengths, input
  thresholds) stay local in the module that uses them.
- Pure helpers in `src/shared/Utils/`. Check what exists before writing a new one (weighted random,
  number formatting, deep copy...). Never copy-paste a helper.
- Section order: services, packages, modules, types, constants, module table,
  `--|| Private ||--`, `--|| Public ||--`, `--|| Lifecycle ||--`, `return`.

## Typing

- New files start with `--!strict` as the very first line, then the owner header.
- Type every function parameter and return, and module-level tables.
- `?` for optional (`string?`), not `| nil`. Avoid `any` when a real type is possible.
- Enum-like values are string-literal unions (`"Idle" | "Active"`), with a frozen table of values if
  code needs to iterate or validate them.
- Types shared by several modules live in one place and are `export type`d (e.g. the data types in
  `shared/Data/DataTemplate.luau`). Big systems get a `Types` module that re-exports everything.

## Naming

- PascalCase: modules, public methods, types. camelCase: locals and local functions.
  UPPER_SNAKE: constants.
- Remote events: PascalCase verb-noun (`RequestDash`, `PlayerDied`, `ScoreUpdated`).
- Name things well enough that comments aren't needed.

## Modern Luau

- `task.spawn/defer/delay/wait`, never `spawn/delay/wait`. `game:GetService()` always.
- Guard clauses and early returns over nesting.
- Clean up every connection, instance and thread with Trove (or a `Destroying`/`Once` hook).
- `pcall` around calls that can fail (DataStore, MarketplaceService, HTTP, teleports), with a
  retry/backoff where it matters.

## Hot paths (Heartbeat, RenderStepped, per-frame loops)

- Never resolve services, call remotes, read stats or allocate tables per frame. Cache values and
  refresh them when they change.
- For bars and gauges, send the rate once and let the client interpolate.
- One loop over a table of timers beats one thread per object.

## Data and state

- Saved data: add the field (value and type) to `shared/Data/DataTemplate.luau`. Change it only with
  `DataService:Update(player, function(data) ... end)`; the updater must not yield. Never rename or
  remove a saved key without a migration (append to `server/Migrations.luau`, bump `DataVersion`) -
  saved data keys are permanent.
- Currency is given only through `GrantService` (validated and logged to analytics).
- Charm state is frozen in Studio: never mutate a table read from an atom, build a new one.
- Code inside `Charm.effect`/`subscribe`/`computed` must not yield.
- Server state the client needs: register in `SyncService`, subscribe in `SyncController`, expose as
  an atom in `client/State.luau`, key in `shared/SyncKeys.luau`.

## Networking

- Every remote is declared in `network/net.blink`, then regenerated. No hand-made
  RemoteEvent/RemoteFunction instances.
- Remote handlers stay thin: they call a named function that holds the logic
  (`Net.RequestDash.On(function(player, ...) DashService:Dash(player, ...) end)`).
- Server rules for handlers are in `.claude/rules/server.md`.

## Randomness

- Gameplay rolls (loot, spawns, procedural layout, crits) use a seeded `Random` per purpose so a
  session can be reproduced from its seed. `math.random` only for cosmetics.
- Never drive RNG by iterating a dictionary (undefined order): sort keys first.

## Input

- Input actions are data (`shared/Data/InputActions.luau`: action name → keyboard and gamepad keys)
  and bound through `InputController` (Roblox Input Action System). Touch buttons are bound with
  `InputController:BindButton`. Never hard-code keys in gameplay code or key labels in UI.

## Tags and attributes

- Tags mark instances, attributes hold their config (see `docs/roblox/level-design-setup.md`).
- Tags/attributes may be set by hand in Studio - check before refactoring tag logic.
- When raycasting against models, read tags on the model root, not only the hit part.
- Prefer a new dedicated tag over overloading an existing one.

## Comments

- English only, no emojis.
- File header block describes the module; function comments only when the name isn't enough.
- Comments explain *why*. Allowed markers: `TODO`, `FIXME`, `HACK`, `NOTE`.
- No commented-out code - delete it.
- Asset IDs of `0` mean "not set yet": skip them, don't error.
