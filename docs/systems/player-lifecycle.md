---
title: Player lifecycle (spawn, death, revive, leave)
type: system
tags: [player, lifecycle, spawn, death, respawn, revive, health, combat]
summary: One orchestrator for spawn/death/leave with prioritized idempotent initializers; server-owned HP so nothing kills a player by accident.
---

# Player lifecycle

Use this in any game with combat, death or revive. Simple games can stay with `onPlayerAdded` +
`CharacterAdded`.

## How it works

- One `LifecycleService` fires `PlayerSpawned(player, context)` with context `"initial"`,
  `"revive"` or `"respawn"`, plus `PlayerDied(player)` and `PlayerLeaving(player)`.
- Other systems **never hook `PlayerAdded` / `CharacterAdded` / `PlayerRemoving` directly** for
  gameplay setup. A revive keeps the same Character, so `CharacterAdded` never fires for it.
- Systems register `RegisterInitializer(name, priority, fn)`. Priority bands:

| Priority | What |
|---|---|
| 10 | reset state |
| 20 | clean up effects |
| 30 | compute stats |
| 40 | health and resources |
| 50+ | gameplay, UI |

- Initializers must be idempotent; registering the same name again replaces it.
- `"initial"` waits for the player's data (`DataService:WaitForData`).

## Health ownership

This is the home for who owns HP; other docs link here.

- **Recommended: one server owner of HP.** Real HP lives in a `HealthService` (server).
  `DamageService` computes the number ([stats and damage](stats-and-damage.md#damage)) and asks
  `HealthService` to apply it; nothing else changes HP. Option: in a game built on the
  [ability system](ability-system.md), the ASC's Health attribute is that owner instead - never run
  both.
- The past game pinned `humanoid.MaxHealth/Health` at `math.huge` so falling parts and a free
  model's kill brick couldn't kill a player. That alone is **not** enough: a `Health = 0` write,
  falling into the void and the player's own reset still kill. To really block death:
  - disable the Dead state where appropriate
    (`humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)`) and re-enable it for a
    deliberate death. It doesn't replicate, and a player's humanoid runs on their client, so call
    it on that client too;
  - set the reset button through `StarterGui:SetCore("ResetButtonCallback", ...)` (`false`, or a
    BindableEvent that routes into the lifecycle);
  - handle `Workspace.FallenPartsDestroyHeight`: catch players below a kill height yourself and
    respawn or teleport them back, before the engine destroys the parts.
- Death is a deliberate act of the HP owner (it fires `PlayerDied`), not a side effect.
- Never read `humanoid.Health` to know if someone is alive - ask the health system.
- To respawn, kill the character and let the initializers run; never patch the old character back.
- Never store `WalkSpeed` to "restore it later" - the stored value may include a debuff. Recompute
  from stats.

## Build notes

- `LifecycleService` (server) owns the signals and the initializer list; `HealthService` (server)
  owns HP and syncs the local player's HP to the client through CharmSync for the HUD.
- `"initial"` spawns wait for `DataService:WaitForData`.

## Related

- [Stats and damage](stats-and-damage.md), [Quest sessions and revive](quest-sessions.md)
