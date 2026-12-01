---
title: Behavior-tree AI (agents, sensors, tasks, blackboard)
type: system
tags: [ai, npc, enemies, behavior-tree, pathfinding, companions, turrets]
summary: Server-side NPC framework - sensors write a blackboard, a declarative controller graph picks a branch, tasks act; one tick loop for every agent.
---

# Behavior-tree AI

Use it when many NPC types share building blocks (chase, attack, patrol, leash, flee) with
different priorities. A single scripted NPC doesn't need it. Bosses with phases may prefer a
dedicated brain ([Boss AI](boss-ai.md)).

## Architecture

```
AIService (registry + one tick loop)
└── Agent (BaseAgent → EnemyAgent / DefenseAgent → concrete)
    ├── Sensors[]   Update(agent) -> changed: boolean   (writes Blackboard)
    ├── Tree        compiled from a Controller graph table
    ├── Blackboard  { [string]: any }
    └── ASC?        optional ability-system component (CC, stats)
```

```lua
type NodeDef = { type: "selector" | "sequence" | "blackboard" | "task",
	nodes: { NodeDef }?, key: string?, value: string?, source: ModuleScript?, args: {}? }
type Task = { start: ((agent, args?) -> ())?, run: (agent, args?) -> number, finish: ((agent, status, args?) -> ())? }
```

- Controller = plain table describing the tree. SubGraphs = functions returning a NodeDef for
  shared branches (e.g. companion follow/leash/react).
- Registry maps type name → agent class (`"AI" .. modelName`). Tuning numbers in a data module per
  agent.

## Runtime: one enemy tick

1. One Heartbeat accumulator; every **0.1 s** `agent:Update(dt)` for all agents, then remove
   invalid ones through the same teardown path. The live agent count is published so heavy tasks
   can throttle (e.g. re-path rate).
2. Dead → return. Tick the ASC.
3. Any `Status.CC.Hard` tag → abort the tree, play idle, return.
4. `_activeTime += dt` (timers pause during CC).
5. Sensors run on their own intervals (~0.1 s). A sensor with `Abort = true` that reports a change
   aborts the tree (running task gets `finish(FAIL)`), restart from root.
6. Typical selector: returning home → ReturnHome; in attack range → Attack; has target → Chase;
   not at home → ReturnHome; else Idle.

**Key fact**: the tree compiles to a flat list; a RUNNING task resumes directly next tick and gates
above it are **not** re-checked. The tree only reacts through sensor aborts or the task returning.

## Conventions

- Return codes: SUCCESS 1, FAIL 2, RUNNING 3 (nil = FAIL).
- Blackboard gates: `"true"`/`"false"` are strict equality (nil fails both - seed defaults),
  `"set"` non-nil, `"unset"` nil.
- Target priority: Companion 11, Player/Enemy 10, DefenseWall 8, Defense 7, Core 5. Higher takes
  over instantly; equal priority swaps only after `SwapTargetTimer` (hysteresis). `MemoryDuration`
  keeps a lost target briefly. An `Untargetable` tag hides instances.
- Attack sensor abort: default on entering range only, so a started swing finishes.
- Crowd slots around a shared target: 8 in the first ring, +6 per ring, 2.75-stud spacing, inside
  attack range - stops enemies stacking on one point.

## Recipes

- **Sensor**: interval, early return until next run, compute, compare, write, return changed. Use
  spatial indexes, not `GetTagged` sweeps per agent.
- **Task**: `start/run/finish`; per-agent state on the agent with `_underscore` keys, never module
  locals; clean up in `finish`; use `_activeTime` for pausable timers.
- **Agent**: data module + controller table + class (seed blackboard defaults, append sensors,
  build tree) + registry entry + client visual class + server network ownership of the root.

## Build notes (server/client)

Server: all logic in `AIService`. Client: one controller per agent type (`OnStreamed`,
`OnUnstreamed`, `OnAgentEvent`). Cosmetics via one Blink event `AgentEvent(agentId, name,
...primitives)`: send an id, not the model - under StreamingEnabled a model arrives nil on a client
that hasn't streamed it in, so the client looks the id up and drops the event if it's missing (see
[engine gotchas](../roblox/engine-gotchas.md#instances-and-lifecycle)). Current animation also
mirrored to a model attribute so clients streaming in mid-animation can replay it. Persistent visual
state goes in attributes, not one-off events. Unanchored agents need `SetNetworkOwner(nil)` on
their root.

## Pitfalls

- Only selector / sequence / blackboard / task exist; negate with `"unset"`/`"false"` gates.
- `args` is deep-frozen and shared by all agents - never mutate.
- Don't replace the base `Sensors` list - append.
- Deadlines stored on the agent survive an abort - clear them when a cycle ends.
- Benched mobs without an AI module hard-errored the spawner - validate the registry at start.

## Related

- [Ability system](ability-system.md), [Wave defense](wave-defense.md)
