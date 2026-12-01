---
name: add-knowledge
description: Save the user's game knowledge (notes, genre breakdowns, system designs, monetization ideas, Roblox tips, lessons from past games) as a doc in docs/. Use when the user shares knowledge to keep, pastes notes, or says "remember this for future games" / "add this to docs".
---

# Add knowledge to docs/

1. **Find where it belongs.** Read `docs/README.md`. Pick the `type` (genre, system, design,
   roblox). If a doc on the same topic already exists, update it instead of creating a new one.
   Docs stay general: no doc per game, and no names of past games, studios or companies (say
   "a past simulator"). A specific game's plan goes in that game's `GAME_PLAN.md`.
2. **Split if needed.** If the notes cover several topics (for example a genre plus a system that
   could be reused in other genres), make one doc per topic and link them together.
3. **Write it** from `docs/_template.md`:
   - Fill in the frontmatter. `summary` is one line saying what the doc helps decide or build.
   - Keep the user's facts and numbers. Fix spelling and structure, not meaning.
   - Leave out template sections that have nothing in them. Don't pad them.
   - Anything you add that the user didn't say is marked `(unverified)`, or left out.
   - "Build notes" maps the idea onto this base: which Service, Controller, data fields, Blink
     events and UI screens it would need.
4. **Update the index** in `docs/README.md` (one line: link and summary).
5. **Report back** with the file(s) created or changed, and the gaps worth filling (for example
   "no numbers for rebirth costs yet").
