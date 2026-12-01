---
title: Movement - wall run, wall jump, wall cling
type: system
tags: [movement, parkour, wallrun, walljump, wall-cling, wall-slide, level-design]
summary: Tagged-wall movement - wall run with activation windows, two-wall kick jumps, wall cling and slide with anti-ladder rules - with numbers and the level-design contract.
---

# Movement - walls

Three wall moves, each on its own tagged walls, all automatic (no button to start). Physics
regimes and the jump routing are in [Movement system](movement-abilities.md). Reference numbers,
from a past parkour game.

## Shared rules

- **Walls are opt-in by tag**: `WallRun`, `WallJump`, `WallClimb`. Untagged walls do nothing, so
  level designers decide exactly where parkour happens. Wall must be near-vertical: `|normal.Y| ≤ 0.35`.
- **Detection**: rays from the root - front 2.5 studs, left/right 3-3.5. The nearest collidable hit
  wins; the front ray counts because a wall grazed at speed is in front of you.
- **One decision function** (`WouldTakeWall`) decides wall run vs cling for a wall, and every wall
  module asks it first - otherwise run and cling fight over the same wall.
- Not near the ground: no wall move starts with ground within ~5.5 studs below (wall run: 1 stud).
- **Motion**: suspend the air physics owner, then hold the body with a velocity constraint
  (infinite force, cancels gravity) and an orientation constraint, rebuilt every frame. Hold the
  root a fixed distance off the face with a P-correction instead of CFrame snaps - a teleport puts
  the Humanoid into the Physics state and kills input for seconds.
- **Exit**: set the exit velocity while still suspended, then resume with a short airborne grace
  so a ground snap doesn't eat it.
- After a wall kick, keep AutoRotate locked until the next grab or landing, or air auto-rotate
  turns the player back toward the wall.
- Wall moves don't need gamepad-only fixes as long as "hold down to slide" reads the move vector,
  not keys (a past bug: keyboard-only `IsKeyDown` checks).

## Wall run (tag `WallRun`)

**Starting it needs one open window** - this is what stops accidental wall runs:

| Window | Opens | Length |
|---|---|---|
| Air dash | dash start | 0.6 s (dash 0.3 + 0.3 grace) |
| Leap jump | leap | 0.8 s |
| Chain | jumping off a previous wall run | 0.6 s - skips angle and speed checks, keeps the run direction |

All windows close on landing or on catching a cling/kick wall.

**Checks** (normal entry): approach angle `|facing · normal| < 0.96` (≈16° or more off head-on;
uses the *facing*, since players aim with the camera), then horizontal speed ≥ 18. Rejected walls
fall through to cling (a head-on hit is a cling). Re-entry cooldown 0.3 s.

**Run**:
- Direction locked at entry: facing projected on the wall plane (velocity gave random directions
  on a dash straight into the wall). Refused if blocked ahead (chest and knee rays, 2.5 studs).
- **Fixed speed 46, Y = 0** - perfectly horizontal, no gravity arc, entry speed not carried.
- Each frame: re-ray 5 studs into the wall (stop if gone or untagged), re-project the direction
  (follows curved walls), hold 2.2 studs off the face (gain 15, clamp ±40).
- Ends after **2 s**, wall lost, obstacle ahead, or ground within 2 studs: hand back the run
  velocity (keeps momentum, starts falling).
- **Jump off**: velocity = normal × 45 + up × 45 + run direction × 10 - mostly away from the wall,
  toward the next one (chains).
- Walls run on since landing are "spent": a cling on them becomes an immediate slide.

**Feel**: left/right run clips by side; hand trails and wall smoke; camera FOV 76, pushed 1.5 away
from the wall, 5° roll (see [movement feel](movement-feel.md)).

## Wall kick (tag `WallJump`) - climbing between two walls

- Auto-grab in the air (any vertical speed), not the same wall as last time (reset on landing) -
  so one wall is not a ladder, but two facing walls go up forever. Re-grab cooldown 0.15 s.
- **Grab**: held still facing the wall, 0.5 studs off (stiffness 20); after **3 s** let go.
- **Hold back** (move vector against the camera look > 0.5): slide down at **50** until ground is
  3.5 below; zero Y at the end so the slide doesn't become a bounce.
- **Kick**: normal × **40** + up × **70** + 0.5 × the along-wall velocity at grab (diagonal climbs
  keep drifting). Rises ~12.5 studs, ~14 studs out at the apex. Turn to face away in 0.1 s.
- Per-wall attributes `JumpOutForce` / `JumpUpForce` override the kick for special spots.
- A wall tagged both `WallJump` and `WallClimb` belongs to the kick.

## Wall cling and slide (tag `WallClimb`)

Climbing up/sideways was built and turned off; what shipped is **catch → hang → slide → jump**.

- Catch: falling or rising slower than 5, re-catch cooldown 0.25 s. **Head clearance check**: a ray
  2.5 above the root must still hit the wall - if the head already clears the top, vault owns it.
- **First hang on a wall since landing is unlimited.** Re-hanging the same wall turns into a slide
  after 0.75 s idle.
- **Spent wall** (jumped from or run along): immediate slide, jump locked 0.5 s; the jump press is
  still consumed so it doesn't fall through to another move.
- **Anti-ladder rule** (keep it when tuning): slide speed × jump lock (50 × 0.5 = 25 studs lost)
  must be more than the jump height `JumpUp² / 2g` (80² / 392 ≈ 16.3).
- Hold back → slide at 50. **Jump**: normal × 30 + up × 80 (~16 studs), turn away in 0.15 s; for a
  near-180° turn pick the side from the camera.
- After a wall jump, catching is blocked until landing, except within a 3 s chain window.

**Feel**: catch impact VFX, slide sound and haptic loop, camera "WallSlide" (FOV 72, dropped 2.5).
The camera keeps one "wall climb" state for the whole chain so it doesn't pump on every hop.

## Level-design contract

| Tag | Part | Attributes |
|---|---|---|
| `WallRun` | near-vertical wall, long enough for ~2 s × 46 ≈ 90 studs | - |
| `WallJump` | two facing walls, ~12-16 studs apart | `JumpOutForce`, `JumpUpForce` |
| `WallClimb` | wall to catch and slide on | - |
| `UnVaultable` | obstacle the auto-vault should ignore | - |

A wall can carry both `WallRun` and `WallClimb`; angle and windows decide which one takes it.
Ship **distance-gauge prefabs** (Studio-only models showing jump, dash and kick distances) so
level designers can space walls without playtesting every gap.

## Pitfalls

- Side ray lengths differed between modules (3.5 vs 3) after a comment said they must match - put
  shared detection numbers in one config.
- A wall HUD showing left/right keys was built but never mounted; the run has no steering anyway.
- Mixed clocks (`tick()` vs `os.clock()`) for windows across modules. Use `os.clock()` for local
  timing windows and `workspace:GetServerTimeNow()` for times shared between server and client;
  avoid `tick()`.

## Related

- [Movement system](movement-abilities.md), [Ground and air moves](movement-ground-air.md),
  [Grapple and swings](movement-grapple-and-swing.md), [Level-design contracts](../roblox/level-design-setup.md)
