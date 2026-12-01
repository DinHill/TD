# BaseGame - rules for Claude

BaseGame is ItsnotHiu's reusable Roblox base. New games start as a copy of it and add their own
systems. `README.md` explains the structure and the "how to..." steps.

## Read before working

| Working on | Read first |
|---|---|
| Any Luau code | `.claude/rules/luau.md` (loads automatically in `src/`) |
| Server code, remotes, purchases | `.claude/rules/server.md`, `docs/roblox/security.md` |
| UI | `.claude/rules/ui.md` |
| A game feature or system | `docs/README.md` → the matching `docs/systems/` and `docs/genres/` doc |
| A new game | the `new-game` skill |
| Something odd in the engine | `docs/roblox/engine-gotchas.md` |
| Docs | `.claude/rules/docs.md` |

`docs/` holds game knowledge from past projects (genres, systems with real numbers, design,
Roblox notes, lessons). Before designing a feature, look for a doc and follow it. If a doc and the
code disagree, say so.

## Stack (don't swap without asking)

Rojo, Wally, Blink (networking), Loader (start-up), Charm + CharmSync + ReactCharm (state),
React-lua + ReactSpring (UI), ProfileStore (saving, server-only), Signal, Trove.
No Knit, Roact, Rodux, ProfileService, and no private registry packages: everything must install
from the public Wally index without a key. Past projects used Knit/Roact - translate their patterns,
don't copy them.

## Commands (project root)

```bash
wally install                          # after editing wally.toml - wipes and reinstalls Packages/
blink network/net                      # after editing network/net.blink (or ~/.rokit/bin/blink.exe)
selene src                             # lint
stylua src                             # format (stylua.toml matches the existing style)
rojo build -o BaseGame.rbxlx           # check the project builds
rojo sourcemap default.project.json -o sourcemap.json   # after adding/moving files (luau-lsp types)
```

A change is done when `rojo build` succeeds and luau-lsp shows no new errors.

## Workflow

- Keep exploration short; when the task is clear, make the first edit within a few tool calls.
- Follow existing patterns. Before adding a new service, check if an existing one should own it.
- Ask when a game-design number is missing; put it in `shared/Data/` with `-- TODO: tune`.
- Update the matching doc in the same change as the code.
- Something reusable learned while working → offer to save it with the `add-knowledge` skill.

## Quick reference (most important rules)

1. Owner header on every file we write; `--!strict` on new files.
2. Type function parameters and returns.
3. PascalCase modules/methods/types, camelCase locals, UPPER_SNAKE constants.
4. `task.*` only; `game:GetService()` only.
5. Server-authoritative: the client sends intents with ids, the server validates, rate-limits
   (`RateLimit`) and computes. Currency only through `GrantService`.
6. Balance numbers in `shared/Data/`; images through `Data/Images`; sounds through `Data/Sounds`.
7. UI: Theme tokens, Scale over Offset, closed screens unmounted, no remotes in components.
8. Remotes only through Blink; saved data only through `DataService:Update`.
9. Comments in English, explain why, no emojis, no commented-out code.

## Hard rules

- Owner header:
  ```lua
  --[=[
  	Owner: ItsnotHiu
  	Version: 1.0.0
  	Contact owner if any question, concern or feedback

  	What this file does, in a sentence or two.
  ]=]
  ```
  Third-party code (Packages/, ServerPackages/, `client/Modules/VFX`) keeps its original author -
  never add our header to it.
- Never edit `Packages/`, `ServerPackages/`, `src/server/Net.luau`, `src/client/Net.luau`.
- Never sync, playtest or edit any other place open in Studio. Test BaseGame only in a new
  Baseplate via `rojo serve`.
- Ask before adding a Wally package or a tool, and before trusting any new tool binary.
- Don't put the user's email or personal details in code, docs or requests to outside services.
- Don't copy code from projects the user doesn't personally own; take ideas only.

## Agents and skills

- Skills: `new-game`, `add-feature`, `add-knowledge`, `roblox-studio`.
- Agent: `audit` - read-only check of the code against one rule file (`audit luau`, `audit ui`,
  `audit server`).
