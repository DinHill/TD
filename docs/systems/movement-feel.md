---
title: Movement - feel (haptics, VFX, sound, animation)
type: system
tags: [movement, feel, juice, haptics, vfx, sound, animation, trails, wind]
summary: The feedback layer on top of movement - haptic templates, speed-driven trails, wind and run sounds, landing feedback and animation rules - with numbers.
---

# Movement - feel

Small feedback on every move, mostly **driven by speed** rather than fired once. Camera is in its
own doc ([movement camera](movement-camera.md)). Reference numbers, from a past parkour game.

## Shared thresholds

Use the same number for everything that describes one moment, so all feedback agrees:

| Speed | Meaning |
|---|---|
| fall 25 | fall animation starts (before the apex); wind is silent below it |
| fall 90 | landing roll possible; fall camera framing; wind fully on |
| fall 120 | hard landing: 1 s pin, landing shake, wind fully "hard" |

## Haptics

A template is a list of steps (`intensity` or `from → to`, `duration`), optionally looped or held.
Drives gamepad and touch motors. Two layers: a loop and one-shots that mask it, then the loop
resumes. Write the motor only when the value changes. Nothing shorter than one frame (~16 ms) is felt.

| Moment | Template |
|---|---|
| Footstep at top sprint | 0.12 for 0.02 s, **every 14 studs travelled** (paced by distance, not time) |
| Jump, double jump, dash, air dash | 0.3 for 0.03 s |
| Leap, any wall jump | 0.55 for 0.045 s |
| Wall slide | 0.05 → 0.35 over 0.8 s, then held |
| Knocked down | 1 for 0.12 s, then 0.7 → 0 over 0.5 s |
| Downed loop | heartbeat: 0.45/0.06, 0/0.1, 0.3/0.06, 0/0.7 |

## VFX

- **Speed trails** on hands and feet, intensity 0 → 1 from speed: wall run horizontal 20 → 60,
  falling 35 → 90; fade rate 6. A `Burst(intensity, duration)` snaps on and decays linearly: dash
  1 for 0.6 s, leap 1 for 0.6 s, landing roll 1 for 0.55 s.
- **One-shot bursts** cloned and auto-cleaned: double jump at the root, leap trigger, wall impact at
  the hit point facing the wall normal (wall catch and wall kick).
- **Wall-run smoke** on the hand and foot touching the wall. Clone emitters once per character and
  toggle `Enabled`; the side comes from geometry (wall normal vs run right), not the animation.
  On disable, let particles trail off.
- **Landing roll**: trail burst + dust at the feet + white body flash + a "perfect" sound - makes
  a timed input readable. Keep the flash short (1.5 s was too long).
- **Grapple speed lines** in front of the camera, rate by speed (see [grapple](movement-grapple-and-swing.md)).
- Ground impact dust on landings with fall speed > 35.

## Sound

- All movement one-shots 2D at volume 0.5, each stops its previous copy (spammable): jump, double
  jump (reused for leap), ground dash, air dash, wall jump (all wall jump-offs), vault, hard landing.
- **Run loop replaces default footsteps**: playback speed = ground speed / 32, clamped 0.5-4.
  Silent in the air, dashing or sliding. Use FadeTime 0 (a running fade stops a restarted clip).
- **Wind**: from fall speed only - silent at 25 (a hop never whistles), full at 90; equal-power
  crossfade (cos/sin) soft → hard between 60 and 120, so *the wind warns before the floor does*.
  Attack 0.15, release 0.2 (short, so wind doesn't outlive the impact).
- Grapple ready / cast / pull: random from small lists, cast ±8% pitch.
- Zipline ride: a 3D loop in the character.

## Animation

- Remove the default Animate script's idle/walk/run so nothing fights the movement code.
- Slots (action, equip, upper body): a new clip in a slot cancels the old one.
- **8-way directional locomotion** relative to the camera: crossfade the two compass clips around
  the input angle (fade 0.15). Round blend weights to 0.1 steps - every change replicates.
- Clips don't speed up with velocity; the run sound pitch does. For pole swings, speed comes from
  angular velocity, rounded to 0.1 steps.
- Air: fall clip from vertical speed ≤ +25. Blends: jump start 0.08, air 0.12, landing 0.12,
  roll exit 0.1, jump out of a landing 0.07.
- Drive air/landing clips from your own grounded signals, not Humanoid states - with PlatformStand
  on, Humanoid Freefall/Landed events fire erratically.
- No animation markers were used; all timing lived in code. Markers would have made retiming
  clips easier (unverified) - see [animation gotchas](../roblox/engine-gotchas.md#animation).

## Pitfalls

- Thresholds that claim to match but don't (trail fall threshold 35 vs camera 90) - share one
  constant in `shared/Data`.
- Debug flags left on in shipping code (shake offset debug) and placeholder animation ids left in
  at launch - see [production lessons](../design/production.md#cost-time).

## Related

- [Movement system](movement-abilities.md), [Movement camera](movement-camera.md),
  [Ground and air moves](movement-ground-air.md)
