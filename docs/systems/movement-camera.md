---
title: Movement - camera
type: system
tags: [camera, movement, parkour, fov, deadzone, shake, framing, feel, mobile]
summary: The layered camera that made parkour feel fast - a modifier stack over the default camera, weighted camera states per move, deadzone follow, FOV and framing numbers, shakes, and the rules that stop effects from snapping.
---

# Movement - camera

The camera is most of why the movement felt good. Every move has its own framing, every effect
eases in and out, and the player's own look input always wins. Reference numbers, from a past
parkour game (base FOV 70).

## Architecture

- **Keep Roblox's default camera** for the base pose (player look input, zoom, popper). A rig then
  runs an **ordered list of modifiers** over that pose and writes the camera **once per frame**
  (`CFrame`, `FieldOfView`, `Humanoid.CameraOffset`). Nothing else writes the camera.
- Modifiers in order (each can be switched off by name for debugging or player options):
  rotation → dynamic FOV → state framing → follow deadzone → parkour framing → facing assists →
  wall-run open side → stop orbit → lock-on → offsets → idle breath → FOV punch → landing impact →
  double-jump camera → vertical lag → occlusion release → shakes.
- **Rule 1: a modifier reads targets from context (velocity, wall normal...), never from its own
  last output.** That feedback loop made earlier effects pile up instead of fading.
- **Rule 2: every rotation goes through a blend** (lerp toward), so no effect can snap.
- Remove last frame's shake (bind at Camera priority - 1) before the default camera runs, or shake
  accumulates into a steady turn.
- `CameraOffset` is applied relative to the root part; convert from camera space, or a sideways
  correction becomes a dolly while strafing.
- Smoothing: `alpha = 1 - e^(-speed × dt)` (frame-rate independent; `min(speed × dt, 1)` varied
  40%). Smoothstep for state blends (starts and ends at rest, reversible mid-blend).
- Snaps (respawn, teleport) are the only instant changes, and live outside the stack.

## Camera states (weighted stack)

One file per state, auto-registered from a folder. A state has `Priority`, `Attack` (blend-in s),
`Release` (blend-out s), optional `FovDelta`, `DepthOffset`, a **partial** deadzone override (only
the fields it names), and one-shot effects on enter. `Enter/Exit` for moves with a known end,
`Pulse(name, duration)` for timed moves. Weight = smoothstep(progress); FOV and depth deltas add up
by weight.

| State | Prio | In / out (s) | FOV / depth | Deadzone idea |
|---|---|---|---|---|
| Idle (after 0.5 s still) | 5 | 4.5 / 0.8 | -2 | player off-center, slow breath |
| Walking | 8 | 0.4 / 0.5 | - | tight |
| Running | 10 | 0.45 / 1.5 | +2 / +3 | looser sideways, tilt down to -30° |
| Jump (any airtime) | 15 | 0.06 / 0.45 | - | loose vertical: camera carries half the height change |
| Fall (fast fall) | 20 | 0.6 / 0.45 | - | drives vertical lag |
| Wall climb chain | 25 | 0.35 / 0.8 | depth +2 | very wide so zigzag hops don't rock the shot |
| Wall hang | 26 | 0.5 / 0.15 | - | recenter |
| Zipline | 27 | 0.2 / 0.6 | +8 / +2 | tight, player never leaves frame on a slope |
| Dash | 30 | 0.06 / 0.25 | - | low lead (0.5) so the player **tears away** from the camera |
| Leap | 35 | 0.12 / 0.7 | +12 / +2.5 | loose |
| Pole swing | 38 | 0.25 / 0.6 | - | pinned to the hang point, ignores the arc |

**Release is longer than the move** (dash 0.25, leap 0.7, wall chain 0.8): the camera catches up
instead of snapping back.

One-shots on enter:
- **Dash**: FOV punch +8 (in 0.08-0.1, held, out 0.28), pull back 2.5 studs (out 0.32), far-only
  depth of field (intensity 0.2, focus radius 20), occlusion suspended, a light haptic. **No shake**
  - shake on a dash reads as being hit.
- **Leap**: FOV kick +14 (in 0.08, hold 0.15, out 0.6), pull back 4.

## Parkour framing

All air framing (wall moves, fall, double jump) writes into **one shared set of eased values**
(FOV, offset, roll, look-ahead). Separate eases caused a jolt at the jump apex.

| State | FOV | In / out | Offset | Extra |
|---|---|---|---|---|
| Wall run | 76 | 0.25 / 0.3 | 1.5 away from the wall | roll 5°, look-ahead 2 |
| Wall slide | 72 | 0.2 / 0.3 | down 2.5 | ground coming up stays in view |
| Slide | 75 | 0.15 / 0.2 | down 2 | min hold 0.35 s |

- Wall-run offset and roll mirror by where the wall is **on screen** (wall direction · camera right,
  continuous -1..1), so turning to face the wall eases through 0.
- On exit the state lingers `max(minHold - held, 0.4 s)`; **chaining into another move cancels
  the exit**, so the camera never dips to normal between moves.
- **Fall framing**: after 0.12 s airborne, at fall speed > 90 or 2+ moves within 1.5 s; FOV 70 → 82
  from fall speed 90 → 120, offset up 2 and back 1.5.
- **Double jump**: FOV up to 80 by launch speed 20 → 80 (smooth the launch velocity - it lands in
  one physics frame); look tilts to -30° and eases back on landing.
- An enemy in view fades parkour framing out over 0.3 s (combat framing wins).

## Other numbers

- **Dynamic FOV**: 70 flat below speed 34, up to 78 at speed 80. Use the *presented* velocity so a
  move that slows the body can keep the visual speed.
- **FOV punch is additive**, never an override, so it doesn't fight dynamic FOV; a new punch
  crossfades from the current one. **Cap the total** - leap could stack to ~104.
- **Follow deadzone** (fractions of half-screen): dead (0.025, 0.18), soft (0.08, 0.38), wall
  (0.2, 0.56), lead 1.0, lead smoothing 5. Tight sideways (line up with ledges), loose vertical.
- **Vertical lag** in the air: up to 4 studs behind when falling, 3 when rising.
- **Landing dip**: 0.8 studs, in 0.12 / out 0.35, scaled by fall speed 90 → 160. Out on a quarter
  sine (continues the fall), back on a smoothstep; a symmetric sine read as a glitch.
- **Landing shake** only on hard landings (fall ≥ 120, same threshold as the 1 s pin). Landing-roll
  shake fires a beat later and rougher: "you got the input right".
- **Vertical speed tremble**: faint, from vertical speed 45 to 160; off during wall-hop chains.
- **Wall-run open side**: if the look turns > 5° toward the wall, orbit around the player back to
  the open side (max 540°/s) so the camera never ends up in the wall.
- **Facing assists** (wall run, wall climb, grapple): only after the look has been idle 0.1-0.25 s,
  capped at 30-45° bias. **Any look input cancels all steering assists** until grounded and out
  of the move chain + 0.3 s. Shakes and FOV still play.
- **Occlusion release**: give back the distance the popper steals during a move; fade occluders
  to 0.8 transparency (max 6 parts).
- Zoom: desktop 15-35, mobile 15-25.

## Mobile vs desktop

Mobile gets two extra modifiers, written explicitly in each platform profile:
- **Turn follow**: the camera turns with travel direction (70°/s × sin(angle), cutoff 12°, idle
  0.8 s after a look drag) - one thumb can't move and aim at once.
- **Stop orbit**: after stopping for 0.5 s, swing behind the player (max 6 s, gives up on stall).
- A touch drag starting in the bottom-left 0.5 × 0.7 of the screen is steering, not looking.

## Tuning tools that paid off

- An overlay (one key) drawing the dead / soft / wall zones on screen with the player's actual
  position, plus a readout: FOV, speed, offset, and every active state with its weight in %.
- Sliders for deadzone and DOF with a hold preview, "copy as Lua" and "reset" - nothing saved,
  the data file stays the source of truth.
- A spike log that flags any camera value whose rate of change jumps between frames.

## Related

- [Movement system](movement-abilities.md), [Movement feel](movement-feel.md)
