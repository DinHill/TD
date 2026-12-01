---
title: Movement system (parkour)
type: system
tags: [movement, parkour, physics, state-machine, input, mobile, chaining, server-validation]
summary: Start here for advanced movement - why it felt good, the two physics regimes, how moves chain, input routing, the state machine, server checks, and links to every move's numbers.
---

# Movement system

A parkour movement set players loved: sprint, jump, double jump, dash, air dash, slide, leap,
vault, wall run, wall kick, wall cling, grapple, zipline, pole swing, rope swing. Reference numbers,
from a past game, default gravity 196.2.

| Doc | Covers |
|---|---|
| [Ground and air moves](movement-ground-air.md) | sprint, jump, double jump, landing and roll, dash, air dash, slide, leap, vault, jump pads |
| [Walls](movement-walls.md) | wall run, wall kick, wall cling and slide, wall tags |
| [Grapple and swings](movement-grapple-and-swing.md) | grapple, zipline, pole swing, rope swing, point tags |
| [Movement camera](movement-camera.md) | camera stack, per-move framing, FOV, shakes |
| [Movement feel](movement-feel.md) | haptics, trails, wind and run sound, animation |

## Why it felt good

1. **Momentum is kept or handed on, never thrown away**: speed carries from slide to run (0.6 s
   ease), vault gives back 100% of its entry speed, the grapple overshoots at full pull speed,
   sprint keeps its top phase through jumps and after slides and rolls.
2. **Moves chain through short windows**, not free combinations: air dash or leap → wall run;
   wall run → wall run; dash → slide → leap. The windows stop accidents and reward intent.
3. **Forgiving where it matters**: coyote time, a pole-swing jump with a fixed good launch,
   auto-vault, aim-assisted grapple with a visible highlight, double jump that re-aims your speed.
4. **The camera sells the speed** - framing per move, FOV, pull-away, everything eased.
5. **Levels opt in by tags**: walls, poles and points are tagged by level designers, so parkour
   happens where it was designed and nowhere else.

## The flow between moves

```
run ──jump──> air ──double jump──> air (speed re-aimed)
 │             ├──air dash (flat 0.3 s)──> wall run window 0.6 s
 │             ├──near tagged wall──> wall cling / wall kick
 │             ├──near pole──> pole swing ──good jump──> next pole
 │             └──grapple key──> rope swing (swing point) or grapple pull ──> overshoot launch
 ├──dash──> (hold) slide ──jump──> leap ──> wall run window 0.8 s
 └──into low obstacle──> vault (keeps speed)
wall run ──jump──> wall run chain window 0.6 s (next wall, same direction)
land fast ──dash within 0.35 s──> roll (keeps speed) instead of a 1 s hard-landing pin
```

## Two physics regimes

**Ground - the Humanoid walks the body.**
- Speed is set only through one **WalkSpeed owner**: base 16 (Roblox's default walk); *locks*
  (factor 0-1, lowest wins, blocks boosts), *boosts* (multiplied), and an *override* (absolute,
  beats everything). 16 is the standing base; automatic sprint raises a moving player to 32, then
  46 (see [sprint](movement-ground-air.md#sprint-automatic-no-key)). Never write
  `WalkSpeed` directly from a move.
- Ground dash and slide set the override and call `Humanoid:Move(dir)` every render step (after
  the player's input) - no forces.

**Air - one velocity owner moves the body.**
- On take-off set `PlatformStand = true` so the Humanoid stops fighting physics. Engine gravity.
- **Quadratic drag** on horizontal speed only: force = 0.003 × speed² × mass (~3 at 30 studs/s, 30
  at 100, 67 at 150) - fast flights bleed off, slow ones don't.
- **Capped air control** (Quake-style): add speed along the input only up to 30 along that
  direction (accel 100). Pushing forward while fast adds nothing; braking and strafing still work.
- **Air auto-rotate** is reimplemented (PlatformStand kills it): face the move direction at rate
  10/s; moves can lock it by name.
- **Ground probe**: down ray of length `max(3.5, fallSpeed × dt + 1)` - a fixed length tunnels
  through floors above ~210 studs/s. Use a players collision group so hitboxes aren't floor.
- **Coyote time 0.08 s**: the probe must miss for 0.08 s before the player counts as airborne.
- **Launch protection**: any launch faster than 15 forces airborne and blocks re-grounding for
  0.35 s, so the probe can't eat the take-off.
- **Landing**: report the *peak* fall speed of the airtime, zero downward velocity *before*
  turning PlatformStand off (else the Humanoid bounces), fire `Landed(fallSpeed)`.
- **Suspend / Resume** for kinematic moves (vault, walls, grapple, swings): suspend stops the
  owner; resume either lands (if grounded and not rising), keeps flying (if faster than 15, with
  the 0.35 s block) or syncs with the probe.

Use **one grounded signal** everywhere. Having both `FloorMaterial` and the probe let them
disagree: in coyote time the dash routed to the ground dash, which then refused.

## Input

| Action | Keyboard | Gamepad | Mobile |
|---|---|---|---|
| Jump | Space | A | big button |
| Dash (hold to slide) | Q | B | small button, fires on press, release ends slide |
| Grapple / rope swing | F | L1 | (none - add one) |
| Camera lock | LeftCtrl | R3 | lock button |

Sprint is automatic; wall moves, vault, pole swing and zipline need no button.

**One button, many moves** - jump runs a priority chain:
1. ignored during a vault;
2. leave zipline → pole swing jump → wall kick → wall cling jump → wall run jump;
3. leap (if dashing or sliding fast enough);
4. grapple: rope swing jump, or queue during a pull;
5. otherwise ground jump or double jump.

Dash: leave zipline → air dash if airborne → ground dash.

Input rules:
- **Bindings in one place.** The past game had four sources (action list, mapping, defaults, a
  hard-coded map for physics) - rebinding Jump didn't reach the wall checks. One source, read
  everywhere. In this base that source is `src/shared/Data/InputActions.luau`, read by
  `InputController` (client), which is built on Roblox's Input Action System (`InputContext`,
  `InputAction`, `InputBinding`). Moves listen to actions, never to keys.
- Read the **move vector**, not `IsKeyDown`, for steering and "hold back to slide", or gamepad and
  touch can't do it.
- Key labels come from the bound key on the current device (`GetStringForKeyCode` for AZERTY),
  never typed into text. Watch for conflicts: AZERTY moves left with Q, which was also Dash.
- Rebinding saves per device in the profile; the server validates device, action and key against
  `InputActions`.
- Hide Roblox's touch jump button and keep it hidden (it re-shows itself).
- Detect mobile as `TouchEnabled and not KeyboardEnabled` (a screen-size check called iPads desktop).
- A "suspend gameplay input" set with one reason per owner (downed, cinematic, menu open).
- Movement locks per verb (dash, air dash, double jump, leap, slide, wall run, wall jump, grapple)
  so a tutorial can unlock moves one at a time.

## State machine and the server

- Groups per player: MOVEMENT, COMBAT, EFFECT, INTERACTION. The client **derives** basic movement
  states from velocity locally (idle < 0.5, walk < 8, run; jump/fall by Y) and **forces** special
  states (dashing, sliding, wall run, grappling...) which sync to the server fire-and-forget.
- `CanMove` is false during crowd control, hard landing, attacks and blocking interactions;
  `IsIncapacitated` (down/dead) is the narrower gate traversal checks.
- Every forced state must exist in the server's valid list - two (leaping, vaulting) didn't and
  were silently rejected.
- **Server validation was the big gap.** Movement physics stays client-owned (needed for feel),
  but:
  - The past game treated "dashing" as i-frames with no time limit; a client could stay "dashing"
    forever and be immune. **Rule: when the server accepts a dash intent, it grants time-limited
    i-frames itself**, using its own duration and cooldown. The client's "dashing" state never
    grants immunity.
  - Clients could clear their own stun by writing an EFFECT state. **Clients may only write
    MOVEMENT states**, never EFFECT or COMBAT results.
  - **Wherever time or position earns a reward** (races and timed challenges, leaderboards, reaching
    a zone, competitive play) add server speed and teleport sanity checks on the root part, with
    generous margins (max speed in this set: ~150 grapple, 200 jump pads). Co-op alone is not a
    reason to skip them.

## Build notes for BaseGame

- `MovementController` (client) owns input routing and the move modules; a `VelocityOwner` and
  `WalkSpeedOwner` module own the body; each move is its own module with `CanStart / Start / Stop`.
- All numbers in `shared/Data/Movement/` (one file per move) so the server, the camera and a
  tutorial guide can read the same tuning.
- Movement state sync and dash intent through Blink; the server checks timing and owns i-frames.
- Fire every move on a small **action bus** (`Dash`, `WallRun`, `Leap`...) - camera, tutorial,
  achievements and analytics listen instead of each move calling them.
- Feature kill switches per move in data; **delete config that nothing reads** - the past game
  had a dozen dead keys (dash stacks, launch boost, obstacle arcing) that misled every later reader.

## Dev tools worth building

- **Measure recorder**: each move leaves a model of takeoff, peak and landing markers with a bead
  trail every 3 studs; copy it from play into edit mode to space level geometry.
- **Route beads**: record a real run as beads to lay out paths.
- Cheat tabs for live tuning (double-jump redirect mode, haptics player, camera overlay) with
  "copy as Lua" - data files stay the source of truth.

## Teaching it

See [Onboarding](../design/onboarding.md) - a guide NPC that demonstrates each move with the real
tuning, one move per station, unlocked by chapter.

## Related

- [RPG](../genres/rpg.md), [Level-design contracts](../roblox/level-design-setup.md),
  [Security](../roblox/security.md)
