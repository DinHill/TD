---
paths:
  - "docs/**"
---

# Rules for docs/

- One topic per file, kebab-case names (`tycoon.md`, `daily-rewards.md`). Keep each doc under ~300
  lines; split when it grows (a 2,500-line doc in a past project was useless as context).
- Every doc starts from `docs/_template.md`: keep the frontmatter (`title`, `type`, `tags`,
  `summary`) filled, skills search docs by it.
- Put the doc in the folder matching its `type` and add a line to the index in `docs/README.md` in
  the same change.
- **Docs change in the same change as the code they describe.** Past projects' docs drifted (wrong
  paths, stale numbers) and became harmful. If code and doc disagree, fix the doc or flag it.
- Docs stay general: broad genres and reusable systems, never a doc per game. Don't name past
  games, studios or companies - say "a past simulator" or "one example". A game's own plan lives in
  that game's `GAME_PLAN.md`, not here.
- Exact tuning numbers belong in `src/shared/Data/`; docs record reference values and *why*, and
  say where they come from ("used in a past game", "guess", or `(unverified)`).
- Write facts and numbers the user gave or confirmed. Mark anything unverified with
  `(unverified)`. Never invent player counts, revenue or retention numbers.
- Keep the user's knowledge in their words; fix spelling and structure, not meaning. English only.
- Link other docs with relative links instead of repeating them.
- Code sketches must match this base's stack (Loader, Blink, Charm, React, ProfileStore) and stay
  short; no code copied from other companies' projects.
