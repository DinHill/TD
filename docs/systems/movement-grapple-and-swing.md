---
title: Movement - grapple, zipline, pole swing, rope swing
type: system
tags: [movement, parkour, grapple, zipline, pole-swing, rope-swing, aim-assist, level-design]
summary: Point-based traversal - aim-assisted grapple pull with a launch overshoot, ziplines on a motor, self-pumping pole swings with a forgiving jump, and physics rope swings - with numbers and tags.
---

# Movement - grapple and swings

All four use **tagged points placed by level designers**, never free aim - that is what makes them
reliable. Physics regimes and input routing are in [Movement system](movement-abilities.md).
Reference numbers, from a past parkour game.

## Shared targeting (grapple and rope swing)

- Candidates: parts with the tag, searched from the **camera** along its look.
- Filter: distance from the camera within [min, max] (per-part attribute can raise max), angle to
  the look within a cone, and a line-of-sight ray that must hit the part first.
- Score = `-3 × angle(rad) - 0.01 × distance` - angle dominates (1° ≈ 5 studs).
- The best candidate gets a Highlight every frame while usable, so the player knows what the key
  will do before pressing it.
- LOS rays hit non-collidable parts too: set `CanQuery = false` on clutter, triggers and
  invisible volumes near points.

## Grapple (key F, tag `GrapplePoint`)

| | Value |
|---|---|
| Range from camera | 50 - 200 (attribute `GrappleDistance` overrides max) |
| Cone | 20° |
| Hook travel (player frozen in place) | `clamp(distance / 90, 0.35, 1.1)` s |
| Pull | straight line at **150**, gravity cancelled, re-aimed every frame |
| Arrive | within 5 studs of the point's center |
| Max duration | 15 s |
| Cooldown | 1 s after any end |

1. **Fire**: freeze the player mid-air while the hook travels (a deliberate hang that sells the
   throw); the cast clip is time-stretched to the travel time. Rope end lerps to the target; three
   glowing orbs fly curved arcs and all arrive exactly when the pull starts.
2. **Pull**: straight line, no rope physics. Weapon holstered, double jump reset.
3. **Release**: velocity is **set to 150 along the original start → target line** - you fly past
   the point. That overshoot *is* the launch, and the main fun of the grapple.
4. **Queued jump**: a jump pressed during the pull, if less than 0.5 s old on arrival, fires a
   post-grapple jump: Y = **95**, +30 along the camera's flat look, double jump refreshed.

The player can't cancel a pull (only stuns or grabs do). Speed lines in front of the camera scale
with speed: `rate = ((speed - 20) / 430)^0.45 × 150` - reset the rate after the pull (a past bug
left them running).

## Zipline (touch, tag `Zipline`)

- Part tagged `Zipline` with two child Attachments `ZiplineHead1` / `ZiplineHead2` (cable ends).
  Touching it starts the ride; direction = the end the camera looks toward. Min cable 5 studs.
- Grab at the root's projection on the cable, hang 1.1 below the line. Pose the root onto the rail
  first (an off-axis root gets yanked by the solver).
- Ride: a client-only anchored rail part with a **PrismaticConstraint motor at speed 60**, infinite
  force, velocity preset so it starts at full speed.
- Exit 10 studs before the end with dir × 60 + **150 up** (lands you on the platform, avoids
  wall-grabs at wall-mounted ends). Jump or dash off: dir × 60 + 35 up. Re-ride cooldown 0.5 s.
- Exit speed comes from config, not the measured velocity, so it doesn't depend on frame rate.
- A player-placed zipline ability worked well too: place both ends on `ZiplineTarget` surfaces
  (range 10-500), ride line lifted 5 studs above each end, max 3 per server, oldest removed.

## Pole swing (automatic, tag `Swingable`)

- Auto-grab in the air when a pole (the part's longest axis) is within **10 studs** and at or above
  the root. The pole just used is blocked until landing. Grab cooldown 0.15 s.
- **Kinematic pendulum**: root CFrame set every frame. Hang 3 studs below; restoring force
  `g / (3 × 8)` ≈ 8.2 (period ~2.2 s). Snap to the hang point in 0.15 s and start at full swing
  speed - no wind-up.
- **Self-pumping**: the swing drives itself toward 90° amplitude; the player only times the jump.
  Damping 0.998/s, angular speed cap 6, hard limit 100°.
- Left/right flips the facing and swing in place, keeping momentum (0.3 s cooldown).
- **Forgiving jump**: a "good" jump is `|angle| ≥ 35°` and (`|angle| ≥ 60°` or swinging that way at
  ≥ 2.5 rad/s). Good → snap to the 85° position and launch with a **fixed** 65 forward + 75 up,
  which always reaches the next pole if spaced right. Bad → raw momentum, falls short.
- **Spacing**: a good jump rises ~14 studs and returns to launch height ~50 studs out; with the
  10-stud grab radius, put the next pole **35-55 studs away at the same height**, or nearer and higher.
- Animation speed = `|ω| × 0.3` clamped 0.5-2, rounded to 0.1 steps (each speed change replicates).
- Camera pins to the hang point and ignores the arc.

## Rope swing (grapple key in the air, tag `SwingPoint`)

- Takes priority over the grapple when a swing point is in its cone; not blocked by the grapple
  cooldown. Range 35-100 (attribute `SwingDistance`), cone 35°.
- **Real physics**: RopeConstraint from the root to an anchor, length = current distance (slack -
  you fall until it goes taut). Humanoid forced into the Physics state.
- Steering: camera-relative input × 70 acceleration, only while horizontal speed < 90.
- Jump: add up `clamp(horizontal × 0.4, 30, 80)`; double jump refreshed. No timeout.

## Tags summary

| Tag | Part | Attributes |
|---|---|---|
| `GrapplePoint` | any BasePart, target = center | `GrappleDistance` |
| `SwingPoint` | anchor for the rope | `SwingDistance` |
| `Swingable` | pole/bar, longest axis = pole | - |
| `Zipline` | touch trigger + `ZiplineHead1`/`ZiplineHead2` attachments | - |
| `ZiplineTarget` | surface a placed zipline can attach to | - |

## Pitfalls

- Planned features left as dead config misled later readers: a "no-grapple" tag, obstacle arcing,
  launch boost and an 80% momentum keep were all in config and never read. Delete unused config.
- The grapple key didn't check whether a wall run or zipline was active - constraint fights.
  Every traversal move must check the others (or one owner arbitrates).
- A debug Billboard over the head was created on every pole swing in shipping code.
- Steering and flips read keyboard keys only; gamepad and touch couldn't steer. Read the move vector.
- A "stop movement" helper killed the grapple-point highlight loop for good. Keep long-lived
  loops out of per-use cleanup.

## Related

- [Movement system](movement-abilities.md), [Walls](movement-walls.md),
  [Movement feel](movement-feel.md)
