---
title: 'Enter, explore, and leave the hub'
type: feature
ticket: '1'
created: '2026-12-01'
status: built
baseline_revision: '1bce082e1954ed26dbbc651f7778d075db3e21fd'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: ["quick"]
review_loop_iteration: 0
context: []
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** The playable Godot shell has no between-chapters hub—nothing to enter, walk as an encampment, auto-save on entry, or leave toward the next adventure beat.

**Approach:** Add an authored hub scene the playtester can enter and walk, auto-save progress when hub entry completes (keeping quit autosave and ≤5 named slots), and provide a clear exit into a next-adventure stand-in without NPC/quest/upgrade work.

## Boundaries & Constraints

**Always:**
- Hub is a bounded encampment-style space (not open world) that reads as between chapters
- Hub-entry completion writes autosave so Continue can pick it up without hand-editing files
- Quit autosave and ≤5 named slots from the core loop keep working
- Clear onward path/exit to the next adventure beat
- Preserve core-loop traversal, soft-fail, named saves, and demon-only combat
- **Decision:** Hub is `run/main_scene` — booting the project enters the hub; entry autosave runs on hub ready.
- **Decision:** Hub exit loads a new stub adventure scene (minimal ground + “Next adventure” landmark), not `sample_space`.

**Never:**
- NPC conversation trees (story 2.2)
- Odd-jobs / side-quests (story 2.3)
- Upgrade touchpoints (story 2.4)
- Jonah narrative beats; chapter start/clear autosave
- Procedural generation inside the hub
- Treating exclusive fixed platformer courses as the product identity of the exit destination
- Changing player move/jump/attack feel or soft-fail semantics

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Enter hub | Project boots (hub is main scene) with progress worth keeping | Hub loads; walkable encampment; autosave written on entry complete | Autosave write failure logged; no crash |
| Explore hub | Player in hub | Can walk bounded ground/props; space reads encampment-weight | Camera follows; no open-world travel |
| Continue after hub-entry | Hub-entry autosave exists; Esc→Continue (and after quit/relaunch when multi-scene) | Progress restored including correct scene when payload has it | Missing/invalid autosave → clear message, no crash |
| Quit autosave still works | Player in hub or adventure stub; close window | `user://autosave.json` updated | Same as core loop |
| Named slots still work | Esc save/load slots 0–4 | Round-trip still works | Refuse invalid slot index |
| Exit onward | Player uses clear hub exit | Loads stub adventure scene (not sample_space / not framed as product identity) | Missing target scene → error log; stay in hub |
| Payload without scene field | Older save JSON from before this story | Load still applies position/checkpoint in current scene | No crash; scene stays |

</frozen-after-approval>

## Code Map

- `game/project.godot` — `run/main_scene` is `res://scenes/sample_space.tscn`; sole autoload `SaveGame` → `res://scripts/save_game.gd`
- `game/scenes/sample_space.tscn` + `game/scripts/sample_space.gd` — Reuse layout pattern: `World/` ColorRect+StaticBody2D, root `Player`, root `PauseMenu`; `_ready` → `SaveGame.initialize_start_checkpoint`. Keep intact for core-loop smokes
- `game/scenes/player.tscn` + `game/scripts/player.gd` — Reuse as-is (move/jump/attack / soft_fail_respawn unchanged)
- `game/scenes/pause_menu.tscn` + `game/scripts/pause_menu.gd` — Esc Continue/slots; finds `current_scene/Player`; Continue → `SaveGame.continue_from_autosave` — extend only if Continue must trigger scene change after payload apply
- `game/scripts/save_game.gd` — `autosave` / `autosave_from_scene` / `continue_from_autosave` / `capture_payload` / `apply_payload` / `save_to_slot`; quit via `NOTIFICATION_WM_CLOSE_REQUEST` → same `user://autosave.json`. Payload today: position + checkpoint + slot name only. **No `scene_path` yet; no hub-entry hook.** Hub entry must call `autosave(player)` (or `autosave_from_scene`), never `save_to_slot`
- `game/scripts/checkpoint.gd` / `fail_volume.gd` — Soft-fail in sample_space; not required in hub this story
- `game/scripts/smoke_verify.gd` / `smoke_verify_saves.gd` — Instantiate `sample_space` directly; must stay green when main scene changes
- `README.md` — Controls / how to run; update for hub enter/exit
- _(new)_ `game/scenes/hub_town.tscn` + `game/scripts/hub_town.gd` — Authored encampment; entry → hub-entry autosave + start checkpoint
- _(new)_ `game/scenes/adventure_stub.tscn` (+ tiny script if needed) — Minimal onward stand-in
- _(new)_ `game/scripts/scene_portal.gd` — Exported target; `change_scene_to_file` for hub exit

## Tasks & Acceptance

**Execution:**
- [x] `game/scenes/hub_town.tscn` + `game/scripts/hub_town.gd` -- Authored bounded encampment with root Player + PauseMenu; on ready call `initialize_start_checkpoint` then hub-entry `SaveGame.autosave(player)` (quit/autosave path, not a named slot) -- AC1 AC2
- [x] `game/scenes/adventure_stub.tscn` (+ tiny script if needed) -- Minimal next-adventure stand-in (ground + “Next adventure” landmark); playable walk, not empty/quit stub -- AC3
- [x] `game/scripts/scene_portal.gd` (+ exit Area2D in hub targeting adventure stub) -- Clear onward exit via `change_scene_to_file` -- AC3
- [x] `game/scripts/save_game.gd` -- Persist optional `scene_path` in `capture_payload` / honor in Continue (change scene then apply, or apply in-place when missing/same); hub-entry remains `autosave` → `user://autosave.json`; keep quit + slots -- AC2 matrix
- [x] `game/scripts/pause_menu.gd` -- Only if Continue cannot scene-switch from SaveGame alone; keep Player lookup + slot UX -- AC2
- [x] `game/project.godot` -- Set `run/main_scene` to `res://scenes/hub_town.tscn` -- AC1
- [x] `game/scripts/smoke_verify_hub.gd` + `README.md` -- Headless: hub entry writes autosave with scene_path; portal reaches adventure stub; document enter/exit -- Verification
- [x] Keep `smoke_verify.gd` / `smoke_verify_saves.gd` green -- They load `sample_space` directly; do not break when main scene is hub -- Verification

**Acceptance Criteria:**
- Given the playable Godot project, when the playtester enters the hub scene, then they can walk a bounded encampment-style space that reads as between chapters
- Given the player enters the hub with progress worth keeping, when hub entry completes, then progress is auto-saved on the quit/autosave path so Continue can pick it up without repairing files, and quit autosave + ≤5 named slots still work
- Given the player is in the hub, when they look for the way to the next adventure beat, then a clear onward path/exit is available into a playable adventure stand-in and does not require treating exclusive fixed platformer courses as the only identity of adventure levels

## Implementation Notes

## Plan Change Log

- 2026-12-01 — Resumed draft after hub-town elicitation; Code Map/tasks pinned to quit/autosave path (not named slot), playable adventure stub, and Continue+`scene_path`; baseline moved to `1bce082`.

## Review Triage Log

| finding | verdict | route | evidence |
|---------|---------|-------|----------|
| Hub `_ready` always autosaves on cold boot, overwriting quit autosave before Continue | high | patch | Verified: `hub_town.gd` calls `autosave` unless suppress flag; suppress only set in `_ensure_scene_for_payload`. Relaunch main→hub overwrites `user://autosave.json` before Esc→Continue. |
| Cross-scene Continue/load leaves `get_tree().paused` true after PauseMenu freed | high | patch | Verified: `_open_menu` sets paused; scene change frees menu without `_close_menu`; new PauseMenu starts closed/hidden with tree still paused. |

## Design Notes

- Placeholder art only (ColorRect / simple props / Labels)—matches epic assumption.
- Hub-entry autosave: from hub `_ready` after Player exists, call `SaveGame.autosave($Player)` so a full named-slot set never blocks entry (epic R2 / elicitation round 2).
- Multi-scene Continue needs `scene_path` (res://…) in JSON; older saves without it keep current-scene apply (matrix row).
- Prefer one small reusable `scene_portal.gd` with exported target over one-off scripts; this is the start of the reusable hub pattern (later stories hang NPC/job/upgrade on the same scene).
- Keep repeating ColorRect+StaticBody2D from sample_space rather than consolidating into a tile system this story.
- Stub adventure is the exit target; label “Next adventure” so it reads as a stand-in. Keep `sample_space` for core-loop smokes/combat demos.
- Story 2.2–2.4 own NPC trees, odd-job, and upgrade—do not reach into them here.

## Verification

**Commands:**
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify.gd` -- expected: exit 0
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_saves.gd` -- expected: exit 0
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_hub.gd` -- expected: exit 0 (hub entry autosave + exit to stub)

**Manual checks:**
- Enter hub → walk encampment → confirm autosave; Esc→Continue restores hub progress
- Use clear exit → land in onward stand-in
- Quit from hub; relaunch; Continue still coherent with scene_path
- Named slot save/load still works from pause menu
