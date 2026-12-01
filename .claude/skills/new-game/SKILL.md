---
name: new-game
description: Plan a new Roblox game on top of BaseGame using the knowledge in docs/. Use when the user wants to start, design or scope a new game (for example "let's make a tycoon", "plan an obby with pets").
disable-model-invocation: true
---

# Start a new game

## 1. Gather what we already know

- Read `docs/README.md`. A game usually mixes 2-3 genres (for example survival + tower defense +
  roguelite): read every matching `genres/` doc, the systems they link, and the `design/` docs
  (monetization, retention, onboarding, production).
- Write down which parts are covered by docs and which aren't.

## 2. Ask only what the docs don't answer

Keep it short, for example: genre and core loop, target players and devices, session length,
how it makes money, and the smallest version worth playtesting.

## 3. Write the game plan

Save it as `GAME_PLAN.md` at the root of the new game's own copy of BaseGame (not in BaseGame's
`docs/`, which stays general). Include:

- **Core loop** in one sentence, and the minutes 0 to 5 of a new player.
- **Systems list**. For each one: already in the base / build new (link the doc it follows).
- **Data**: the new `DataTemplate` fields.
- **Monetization**: products and game passes. They go in `shared/Data/Products.luau`. Flag anything
  policy-gated (paid random items, paid-item trading, ads) - it needs a `ComplianceService` check.
- **Launch checklist**: maturity questionnaire filled in (unrated games can't be played), the
  experience doesn't assume every player can chat (age checks), and Studio API access is enabled
  for saving tests.
- **MVP scope**: what ships first and what waits. Order the build so something is playable early.
- **Open questions** for the user.

## 4. Set up the copy

When the new game is a fresh copy of BaseGame (no `Packages/` yet), do this once before building:

- Rename the game: `name` in `default.project.json`, the `[package] name` in `wally.toml` (and the
  title in `README.md`).
- Run the setup from the README: `rokit install`, `wally install`, `blink network/net`,
  `rojo sourcemap default.project.json -o sourcemap.json`.
- Run `rojo build`, `selene src` and `stylua --check src`: all must pass before adding anything.
- Replace the placeholder ids (`Products.luau`, `Images/`, `Sounds/`) as the game needs them.

## 5. Hand off

Ask the user to confirm the plan, then build one system at a time with the `add-feature` skill.
The new game normally lives in its own copy of BaseGame. If we are inside BaseGame itself, confirm
before adding game-specific code here, because BaseGame should stay generic.
