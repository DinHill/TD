---
title: Movement - ground and air moves
type: system
tags: [movement, parkour, sprint, jump, double-jump, dash, air-dash, slide, leap, vault, landing, jump-pad]
summary: Tuned rules and numbers for sprint, jump, double jump, landings and roll, ground dash, air dash, slide, leap jump, vault and jump pads.
---

# Movement - ground and air moves

Each move below lists trigger, physics, numbers and what it chains into. The two physics regimes
(humanoid on the ground, a velocity owner in the air), the state machine and the jump-button
routing are in [Movement system](movement-abilities.md). Reference numbers, from a past parkour
game whose movement players loved; default gravity 196.2.

## Sprint (automatic, no key)

- Moving on the ground starts at **32**; after **0.5 s** of grounded moving it becomes **46**.
  Standing still resets to 32 instantly. (The WalkSpeed owner's base is 16; sprint sits on top -
  see [two physics regimes](movement-abilities.md#two-physics-regimes).)
- The timer **pauses** (keeps its phase) in the air and during a dash, so jumping doesn't lose speed.
- It **resets** on: standing still, starting an attack, drawing/holstering a weapon, grapple pull,
  wall climb, zipline, drinking a potion, being unable to move.
- `GrantTopPhase()` jumps straight to 46: called on slide exit and on a landing roll, so speed the
  player earned isn't earned twice.
- Weapon drawn: no sprint, speed = base × weapon multiplier.
- Feel: loop sound pitched by real ground speed (`speed / 32`, clamped 0.5-4); a light haptic step
  every 14 studs at top speed.

## Jump and double jump

- **Jump**: keep horizontal velocity exactly, set Y = **80** (~16 studs high). The Humanoid's own
  jump is disabled (`JumpPower = 0`) and the default mobile jump button hidden; the movement code
  does every jump itself.
- **Coyote time 0.08 s**: the player stays "grounded" until the floor probe has missed for 0.08 s.
- **Double jump** (1 per airtime): new Y = `max(currentY + 50, 70)` - rising players are rewarded
  for chaining early, falling players get a fixed 70.
  - **It redirects horizontal speed, it doesn't add it**: new horizontal = input direction ×
    max(current horizontal speed, 30). Air control is capped, so this is the one moment a fast
    flight can be re-aimed. (Modes tested: input, camera, none - input won.)
  - Refreshed by landing, a ground jump, grapple, rope swing and pole swing.
- **Jump buffer**: only during a grapple pull - a jump pressed in the last 0.5 s fires on arrival
  as a post-grapple jump (Y 95, +30 along the camera's look). A general jump buffer was written
  but never wired; add one (0.1-0.15 s) (unverified).

## Landing

The landing class comes from the **peak fall speed of the whole airtime** (the velocity at
touchdown is unreliable).

| Class | Condition | Effect |
|---|---|---|
| Normal | fall < 90 | short clip, protected 0.3 s |
| Roll | fall ≥ 90 **and** horizontal ≥ 10 **and** move input held **and** didn't leave a wall this airtime | free roll clip, dash refused for 0.5 s |
| Hard | fall ≥ 120 | pinned 1 s (can't move), hard clip and sound |

- **Roll cancel**: a dash within **0.35 s** of a hard landing turns it into a roll, keeps momentum
  and grants top sprint. Feedback sells the timing: a short white body flash (the shipped 1.5 s
  was too long - see [movement feel](movement-feel.md#vfx)), camera shake, trail burst, dust, a
  "perfect roll" sound.
- Why the roll needs input held: a roll with no input plays on a stopped body and reads like
  hitting a wall.
- Before handing the body back to the Humanoid, zero the downward velocity, or it bounces.

## Ground dash

| Weapon | Speed | Duration | Cooldown (from start) | Distance |
|---|---|---|---|---|
| Holstered | 100 | 0.3 s | 0.5 s | ~30 studs |
| Drawn | 70 | 0.3 s | 0.4 s | ~21 studs |

- Direction: move input, else the camera's flat look. No charges, only the cooldown.
- Motion: WalkSpeed override = dash speed and `Humanoid:Move(dir)` every render step (bound after
  the player's input). No forces. Ends on a timer; speed drops to run speed unless a slide takes over.
- **Duck under obstacles**: tween HipHeight to 0.5 over 0.08 s and make Head/UpperTorso
  non-colliding (LowerTorso keeps the player on the floor). Restore collisions only *after*
  HipHeight is back up, or the player wedges under the ceiling just passed. Never resize the root
  part (rebuilds the assembly, the dash jumps) and never snap HipHeight (reads as a teleport).
- **Cancels attack recovery** - the dash is the only way out of a recovery.
- Opens a **dash-attack window** until 0.35 s after it ends.
- Holding the dash key into its end turns it into a **slide**; jump during it → **leap**.
- Auto-holsters the weapon (unless locked on). Locked on: directional sidestep clips instead.
- **I-frames**: when the server accepts the dash intent, it grants time-limited immunity to damage
  and knockback, using its own duration and cooldown. The client's "dashing" state never grants
  immunity (the past game did that, and a client could stay immune forever - see
  [server checks](movement-abilities.md#state-machine-and-the-server)).

## Air dash

- Only in the air. Speed **120** for **0.3 s** (~36 studs), **perfectly flat** (Y forced to 0, no
  gravity, no drag), cooldown **1 s** from start. No per-airtime limit.
- Exit at speed **30** horizontal (= the air-control cap) with Y = 0.
- Resets the peak fall speed, so an air dash saves you from a hard landing.
- Opens a window to start a wall run until 0.3 s after it ends (see [walls](movement-walls.md)).

## Slide (hold dash)

- Entry: dash key still held when a ground dash ends. Speed **55**.
- Every frame: `speed += (160 × sin(slope) - 35) × dt`, capped at **140**. Slope from a 5-stud down
  ray, signed along the slide direction. Balance angle asin(35/160) ≈ **12.6°**: steeper slopes
  speed up, flatter ones slow down. Any slope works, no tags.
- Ends when speed < **18**, the key is released, or the player goes airborne.
- Steering: turns toward input at most **80°/s**; input more than **120°** off is ignored (bend the
  line, can't reverse it).
- Exit: grant top sprint, then ease WalkSpeed from slide speed to run speed over **0.6 s**
  (ease-out quad). Skip the ease if airborne - the body keeps its own velocity.
- Animation: 0.1 s into a dash with the key held, crossfade dash → slide clip (0.12 s) so the dash
  clip doesn't stand the player up first.
- **Scripted slide** (tutorial slope): min speed 30, ends only off a real edge (no ground within 8
  studs), sideways lean only (25°), and "hug slope": clamp Y velocity to the slope's plane minus 2
  so fast downhill doesn't hop.

## Leap jump (jump during dash or slide)

- Needs horizontal speed ≥ **40**.
- Velocity = current flat direction × **100**, Y = **70**. Direction from velocity, not input.
- Double jump still available after it. Opens a 0.8 s window to start a wall run.
- Feel: body flash, medium haptic, speed streaks, its own camera state until landing or the next move.

## Vault (automatic)

Checked every frame; no button. Ignored on parts tagged `UnVaultable` and on characters.

| | Ground | Air |
|---|---|---|
| Needs | horizontal ≥ 24, input aligned with velocity (dot ≥ 0.5) | fall speed ≤ 60, direction from input |
| Obstacle top above feet | 1.2-3 studs | 0.3-3 studs |
| Duration | 0.4 s | 0.35 s |

- Air vault only helps jumps that would clip the edge: if the feet would clear it anyway, no vault.
- **Plan the whole path from raycasts first**:
  1. face ray at foot height, reach `max(3, speed × 0.15)`, face normal |Y| ≤ 0.4;
  2. top ray down from just above the max height (taller walls are never seen), normal Y ≥ 0.7;
  3. a far-face ray backward from the path end decides **over** (thin) or **onto** (deep);
  4. a landing ray (a drop deeper than 6 ends in a fall);
  5. a radius-1 spherecast along the path must be clear.
- Motion is kinematic: suspend the air physics, move the root along a smoothstep height curve
  (rise to top + 0.6, hold, drop), and set velocity from the position delta each frame so it
  replicates smoothly.
- Exit: give back **100%** of the entry speed along the vault direction.

## Ledge climb (built, then turned off)

Auto-grab when falling ≤ 60 near a ledge 3 studs above the feet to 2 above the head; hang, then
hold forward to climb (0.5 s). Turned off because it fought the air physics owner and had no
animation. If revived, it must suspend the air physics like vault does.

## Jump pads

Tag `Jumper`; attributes `JumpForce` (default 200, Y velocity) and `Cooldown` (0.5 s). Launch
through the velocity owner (forces airborne and blocks re-grounding for 0.35 s), not by writing
`AssemblyLinearVelocity` directly, or the floor probe eats the launch.

## Ground slide zones

Parts with `ZoneType = "GroundSlide"` and a `Speed` attribute (default 40) push the player along
the part's look vector (flipped if entered backward). Re-apply horizontal velocity one frame after
exit, because turning PlatformStand off makes the Humanoid overwrite it.

## Related

- [Movement system](movement-abilities.md), [Walls](movement-walls.md), [Grapple and swings](movement-grapple-and-swing.md),
  [Movement feel](movement-feel.md)
