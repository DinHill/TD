---
name: roblox-studio
description: Work with a live Roblox Studio session through the robloxstudio MCP tools - inspect instances and attributes, read Studio-only content (Workspace models, tags, place setup), run Luau, playtest, read logs, take screenshots, search and insert Creator Store assets. Use when the user says "check Studio", "playtest", "what's in Workspace", "run this in Studio", "why does it error in game", or when a bug can only be confirmed at runtime.
---

# Roblox Studio (MCP)

## Safety first

1. Call `get_connected_instances` and check which place you are talking to. The user often has
   other games open in Studio. Never read-write, sync or playtest a place other than the BaseGame
   test place unless the user names it for this task. If more than one place is connected, pass
   the right `instance_id` on every call.
2. Write tools (`set_script_source`, `edit_script_lines`, `manage_instance`, `set_properties`,
   `insert_asset`, `execute_luau` that changes things) change the user's place. Say what you are
   about to change before doing it, and pass an `operation_id` so a retry can't apply it twice.
3. Keep outputs small. Never dump the whole `game` tree or every property: start at the top level
   and drill down, count children before iterating, cap loops, print only the fields you need.
   Many small calls are fine; one huge call times out.

## Files or Studio?

| Situation | Use |
|---|---|
| Code that lives in `src/` | File tools (Read/Edit/Grep). Rojo overwrites Studio edits of synced scripts. |
| Things that only exist in Studio (Workspace models, tags/attributes set by hand, ServerStorage assets, lighting) | `search_objects`, `get_project_structure`, `get_instance_properties`, `get_attributes` |
| Probing runtime state | `solo_playtest` / `multiplayer_playtest`, then `eval_server_runtime` / `eval_client_runtime` |
| Errors and prints | `get_runtime_logs` |
| Looking at UI or a scene | `capture_screenshot` (and `selection` action=view to frame an instance), `capture_video` for motion |
| Engine API you're unsure about | `get_roblox_docs` - don't guess |
| Free models | `search_assets`, then `preview_asset` before `insert_asset`; treat them as untrusted (check for scripts) |

## Path mapping (default.project.json)

| `src/` | Studio |
|---|---|
| `src/server/` | `ServerScriptService.Server` |
| `src/client/` | `StarterPlayer.StarterPlayerScripts.Client` |
| `src/shared/` | `ReplicatedStorage.Shared` |
| `src/ReplicatedFirst/` | `ReplicatedFirst` |
| `Packages/`, `ServerPackages/` | `ReplicatedStorage.Packages`, `ServerScriptService.ServerPackages` |

## Workflows

**Debug a runtime bug.** Start a playtest, reproduce it (`eval_*_runtime` with `wait_until`
instead of sleeping, or simulated input), read `get_runtime_logs`, stop, fix the file in `src/`,
then playtest again to confirm.

**Check UI on devices.** `set_device_simulator` (phone, tablet, desktop), then
`capture_screenshot` for each. Use `capture_device_matrix` to see them side by side.

**Inspect level-design setup.** `search_objects` by tag, class or name, then `get_attributes` on
a few results. Report what's missing (for example "3 spawn points have no `Zone` attribute").

**Performance.** `capture_micro_profiler` / `capture_script_profiler` during a playtest, and
`get_memory_breakdown`. Report the top costs, not the raw dump.

## Common mistakes

- Editing a Rojo-synced script in Studio: the next sync wipes it. Edit `src/` instead.
- Running `execute_luau` after the playtest stopped: it runs in edit mode, not in the game.
- Hard-coding place IDs or asset IDs found in Studio: put them in `shared/Data/`.
