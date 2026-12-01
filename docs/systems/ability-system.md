---
title: Ability system (attributes, tags, effects, abilities)
type: system
tags: [combat, abilities, buffs, debuffs, status-effects, crowd-control, stats, gas]
summary: GAS-style data-driven system - one component per entity holding attributes, refcounted tags, timed effects and abilities - for damage, DoTs, buffs, CC and immunity.
---

# Ability system (GAS-style)

Use it once a game has more than ~3 status types or several sources stacking the same debuff
(tower defense, survival, RPG, roguelite, wave combat, PvP with CC). Overkill for clickers and obbies.

## Architecture

```
ASC (one per entity: player, enemy, defense)
├── AttributeSet   Current = clamp((Base + ΣAdd) × ΠMul, Min, Max); last Override wins
├── TagSet         refcounted hierarchical tags ("Status.CC.Hard.Stunned")
├── activeEffects  Duration / Infinite effects, ticked
└── abilities      granted actions, activated by id
```

```lua
type EffectDef = {
	Id: string, DurationPolicy: "Instant" | "Duration" | "Infinite",
	DurationSec: number?, PeriodSec: number?, Modifiers: { ModifierSpec }?,
	GrantedTags: { string }?, ApplicationRequiredTags: { string }?, ImmunityTags: { string }?,
	StackingPolicy: ("None" | "ByTarget" | "BySource")?, MaxStacks: number?,
	OnApply: ((ctx) -> ())?, OnTick: ((ctx) -> ())?, OnRemove: ((ctx) -> ())?,
}
```

- Effects are pure data in a frozen registry `{[Id]: EffectDef}` (warn on missing/duplicate ids).
  Callers pass runtime values via `overrides` (e.g. `{ Magnitude = 25 }`).
- Modifiers are keyed by a handle so they're removed exactly.
- `ASC.Get(anyPart)` walks ancestors to find the owning entity.
- **Stacking formula**: the ASC stacks multipliers multiplicatively (`ΠMul`). The base's
  recommended formula for stats is additive percents (see
  [stats and damage](stats-and-damage.md#stats)); to match it, sum percent bonuses into one Mul
  (`1 + Σpercent / 100`) and keep `ΠMul` for reductions like resistance. Pick one per game.

## Runtime: one weapon hit

1. Client reports `UseTool(toolId, targetModel)` (an Instance argument: check its type and
   ancestry - see [security](../roblox/security.md)).
2. Server validates: tool equipped, cooldown (scaled by AttackSpeedMul), attacker not
   `Status.CC.Hard`, target in reach, target type allowed for the tool, not already hit this swing.
3. For each `OnHit` entry, apply the effect to the target ASC.
4. Gates: required tags present, no immunity tags, not `Status.Invincible`, target alive (unless
   `Application.AllowOnDead`).
5. Purge `RemoveEffectsWithTags`, resolve stacking, apply. Damage:
   `-Magnitude × source.AttackDamageMul × (1 - target.DamageResistance)`.
6. Health is mirrored to a model attribute → health bars, AI sensors and death detection listen.
   In a game with an ASC, the ASC's Health attribute **is** the single HP owner described in
   [player lifecycle](player-lifecycle.md#health-ownership); don't also run a separate HealthService.

## Conventions

- Tick every 0.1 s (players by a service, agents inside their AI update). Periodic effects catch up
  in a loop when dt is large. Without `OnTick`, Add modifiers apply every period (default DoT).
- Stacking: `None` = separate effects; `ByTarget` = one per target+id (auras, zones);
  `BySource` = one per target+id+source (focus fire). Re-apply resets duration; adds a stack only
  after `StackCooldownSec`.
- Linger (ByTarget auras): each source registers and releases; when the last releases, a fixed
  `LingerSec` tail runs.
- Tags: `Status.CC.Hard.{Stunned,Frozen,Knockedback}` (stops AI, blocks tools),
  `Status.CC.Soft.{Rooted,Slowed}` (handled per task), `Status.DoT.*`, `Status.Immunity.*`,
  `Status.Invincible`, `Status.Downed`. Effect ids `Effect.<Category>.<Name>`.
- Attributes: Health, MaxHealth (replicated), MoveSpeedMul [0..5] (players min 0.4),
  AttackDamageMul [0..10], DamageResistance [-1..0.95].

## Recipes

- **New effect**: data file with Id + DurationPolicy, modifiers/tags/gates, document the override
  keys it reads, register it. Don't combine `RemoveEffectsWithTags` with stacking (resets stacks).
- **New ability**: subclass, set required/blocked tags, override `Activate` and `CanActivate`. A
  "channeling" tag in blocked tags prevents double activation.
- **Give an entity an ASC**: fresh attribute defs from a factory - never share one def table.
- Classes, upgrades, pets and passes are all modifiers, **rebuilt from scratch on spawn** rather
  than diffed.

## Build notes (server/client)

All logic server-side. Clients get replicated attributes (health bars), Charm state for buff icons,
and one cosmetic event `AgentEvent(agentId, eventName, ...primitives)`. Never send BaseParts or
Models - under StreamingEnabled both arrive nil when streamed out (see
[engine gotchas](../roblox/engine-gotchas.md#instances-and-lifecycle)). Send an id and handle nil
on the client. Cosmetics are best-effort.

## Pitfalls

- Keep lifetime in the ASC, not in the applier (appliers die; effects must still expire).
- On death `ClearAll` wipes effects and tags; rebind the model on respawn.
- pcall effect callbacks so one bad effect can't break the tick loop.
- Clamp Base in `ApplyDelta` (no negative health debt). Change MaxHealth through `SetMax`.
- Speed changes need re-applying the requested speed × `MoveSpeedMul`, or slows apply late.
- Forward all OnHit keys (knockback `Strength` was silently dropped). Use canonical tag constants
  (ad-hoc `Status.Slowed` vs `Status.CC.Soft.Slowed` drifted).

## Related

- [Behavior-tree AI](behavior-tree-ai.md), [Stats and damage](stats-and-damage.md),
  [Player lifecycle](player-lifecycle.md)
