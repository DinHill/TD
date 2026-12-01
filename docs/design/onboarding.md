---
title: Onboarding (first-time user experience)
type: design
tags: [onboarding, ftue, tutorial, funnels, new-players]
summary: How past games guided new players through the first minutes - step lists, rigged early odds, guidance arrows, force-complete rules and funnel tracking.
---

# Onboarding (FTUE)

## Patterns

- **A short list of concrete steps**, each one a single action: a past collection idle had 5 (buy →
  place → open → claim → buy more), a past survival game 12 (find machine → get tools → eat →
  gather → craft → build → survive night 1 → upgrade). Save `{currentStepIndex, completedSteps,
  isComplete}`.
- **Point at the target**: beam arrows + billboards to the next object.
- **Rig the early luck**: the collection idle's conveyor showed 90 / 9 / 1 cheap/mid/rare packs
  during the tutorial so the first opens are affordable and feel good.
- **Start with enough currency** for the first 3 actions (the collection idle: 300 coins = 3 packs).
- **Make the first enemy die in one hit** (a past simulator) - success in the first 10 seconds.
- **Keep guiding after the tutorial** until a real milestone (the collection idle: while income <
  100/s, with a 10 s cooldown between hints). The simulator showed "you can afford an upgrade" up
  to 3 times.
- **Force-complete for co-op**: if any teammate finishes the key step, everyone's tutorial ends -
  nobody is stuck behind someone else.
- **Reward completion** (50 Gems) and mark it so returning players skip it. The reward is paid by
  the server and only counts steps the **server** saw happen (a purchase it processed, an item it
  placed, a state it validated). A client saying "step done" never pays.
- **Track each step as a funnel** with
  `AnalyticsService:LogOnboardingFunnelStepEvent(player, step, stepName)` to see where players
  quit.
- Tutorial / cutscene text from [remote config](economy-balancing.md#tuning-workflow) lets you fix
  wording without a release.

## Teaching movement and skills with a guide NPC

From a parkour game where a ghost guide taught every move along a course.

- **One move per station, unlocked by chapter**, in order of difficulty: jump → double jump → air
  dash → wall run → (chest, potion) → pole swing → slide → lock-on → wall kick → gauntlet →
  zipline. Each verb is locked until its chapter, so players can't skip into confusion. Leave one
  advanced move (leap) for players to discover.
- **The guide demonstrates with the real tuning**: closed-form arcs from real jump speeds and
  gravity, so what it shows is exactly what the player can do. A dev check flags route sections
  the real move can't reach.
- **Station flow**: lead → talk (player within 60 studs) → demo (within 30) → wait. Call the
  player after 4 s, then every 15 s; nudge after 20 s idle; re-show after 60 s or 3 fails;
  celebrate 1.8 s. If the player already did the move, skip with a nod; if they start while the
  guide talks, it goes quiet.
- Guide speeds slightly above the player's (20 / 38 / 54 vs 16 / 32 / 46), leads by 18 studs,
  teleports only on one-way sections and only while unseen.
- **Success = area reached + the server saw the move state** (e.g. wall run). Moves the server
  can't see are reported by the client - fine for tutorial progress, never for rewards.
- **Teach each input once**: key hints and glowing touch buttons only on the first station that
  needs them. Lines never name a key ("Hold Dash"); the hint row shows the actually bound key.
  On touch the glowing button text changes by phase ("Jump" → "Again!" → "At the wall!").
- Show hints only near the lesson (within ~8 studs of the guide), and touch buttons appear by
  chapter (jump and attack first, dash at chapter 3, lock-on at 10, ability at 13).
- Allow skilled players through: a player already at full sprint can clear the air-dash gap with
  two jumps and isn't held up.

See [Movement system](../systems/movement-abilities.md).

## Related

- [Retention](retention.md), [Monetization](monetization.md) (starter pack on milestone)
