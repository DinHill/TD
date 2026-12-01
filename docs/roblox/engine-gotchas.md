---
title: Engine gotchas and performance notes
type: roblox
tags: [engine, gotchas, physics, animation, ui, datastore, performance, determinism, streaming]
summary: Roblox engine behaviors that caused real bugs in past games, grouped by area, with the fix for each.
---

# Engine gotchas

Collected from several past games.

## Instances and lifecycle

- `Model.Destroying` fires **after** children are cleared - capture `PrimaryPart.Position` before.
- Module-level constants computed at require time (e.g. a key list) don't see later config
  additions - compute lazily.
- Use `PrimaryPart` as a model's root; not every model has a HumanoidRootPart.
- `Humanoid.Health` can be changed by anything (kill bricks, falls), and a `math.huge` Health does
  not stop death by `Health = 0`, the void or the reset button. Own HP on the server if combat
  matters; how to really block death is in [player lifecycle](../systems/player-lifecycle.md).
- **StreamingEnabled**: never send BaseParts *or Models* through remotes for cosmetics. Both arrive
  nil on a client that hasn't streamed them in. Only a model with `ModelStreamingMode = Persistent`
  is always there; `Atomic` models stream in and out whole but can still be missing. Send an id and
  handle nil on the client (unverified for the model case).
- Under `Workspace.SignalBehavior = Deferred` (the default), **every** signal is deferred, not only
  attribute-changed signals - teardown must force handlers that haven't run yet.
- With no ordering between subscribers, an effect can be wiped by a cleanup in the same frame - use
  `task.defer` for "after everyone reacted".

## Physics and movement

- Moving an anchored root by setting CFrame stutters on clients - use `LinearVelocity` +
  `AlignOrientation`.
- Unanchored NPCs and bosses driven by constraints need `SetNetworkOwner(nil)` on their root, or a
  nearby client takes ownership and the movement jitters (and that client can move them).
- `.Touched` misses things already inside, anchored pairs and fast movers - also query the volume
  (`GetPartsInPart` / `GetPartBoundsInBox`).
- A part's `CollisionFidelity` decides its real collision shape; hollow meshes count only the rim.
- Use collision groups for hit queries (e.g. `AttackQuery` only hits `Hurtbox`).
- Walking NPCs home after a leash breaks on re-aggro - teleport them back.

## Animation

- Marker names must match exactly; Moon Animator gives a new asset id on export (data may point at
  the old clip). Verify markers via `KeyframeSequenceProvider`.
- Server and client both hear markers of replicated animations - arm listeners once.
- Prefer a start marker + duration over paired start/end markers: a clip missing one marker silently
  does nothing.
- A hitbox or AOE that dies before its marker fires does zero damage silently - give marker-driven
  attacks a long timeout.

## UI

- `UIAspectRatioConstraint` with `DominantAxis = Width` recomputes height every frame - the height
  scale in your config is dead; change the width scale.
- World `SurfaceGui`s ignore scroll input - parent the GUI to PlayerGui and set `Adornee`.

## Data

- DataStore keys and data template keys are permanent: renaming one loses data (and a
  "delete unknown keys" reconcile destroys it). To rename or reshape, bump `DataVersion` in the
  DataTemplate and add a step to `src/server/Migrations.luau` (an ordered list; each entry upgrades
  one version).
- For table values, change events may give the same table as old and new - compare a copy.
- Write `LastSeen` periodically; on leave it loses the race with profile release.

## Time

- `os.clock()` for local timing windows (cooldowns, input windows); `workspace:GetServerTimeNow()`
  for times shared between server and client (`EndsAt`). Avoid `tick()`; never mix clocks.

## Performance

- Never resolve services, call remotes or query stats inside Heartbeat/RenderStepped - cache and
  refresh on change.
- For gauges, send the rate once and let the client interpolate; only send real events.
- One Heartbeat table of timers beats a thread per object.
- Server-scheduled batches simulated on the client (conveyor) cut network traffic massively.
- Halve client-only visual crowds on mobile.
- Short time windows can open and close between two Heartbeats - sample at least once.

## Determinism

- Never iterate a dictionary to drive RNG (order is undefined); sort keys first, numerically.
  `shared/Utils/Random.luau` already sorts keys.
- One seeded `Random` stream per purpose with a fixed draw order; store the seed so a session can be
  reproduced.

## Related

- [Security](security.md), [Multi-place](multi-place.md) (teleports in Studio), `.claude/rules/luau.md`
