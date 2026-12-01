---
title: 'Enter, explore, and leave the hub'
type: feature
ticket: '1'
created: '2026-12-01'
status: draft
baseline_revision: '6209951a1b72c55fecbc41d94401a084e70e811f'
route: full
route_source: auto
risk: medium
review: ''
review_source: ''
lenses_ran: []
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

- `game/project.godot` — `run/main_scene` currently `res://scenes/sample_space.tscn`; only autoload `SaveGame`
- `game/scenes/sample_space.tscn` + `game/scripts/sample_space.gd` — Pattern for World/StaticBody2D+ColorRect, root `Player`, `PauseMenu`, `SaveGame.initialize_start_checkpoint` in `_ready`
- `game/scenes/player.tscn` + `game/scripts/player.gd` — Reuse as-is for hub walk (move/jump/attack unchanged)
- `game/scenes/pause_menu.tscn` + `game/scripts/pause_menu.gd` — Esc Continue / slots / Resume; Continue calls `SaveGame.continue_from_autosave`
- `game/scripts/save_game.gd` — `autosave` / `autosave_from_scene` / `continue_from_autosave` / `capture_payload` / `apply_payload`; quit via `NOTIFICATION_WM_CLOSE_REQUEST`; **no scene path field yet**; **no hub-entry hook**
- `game/scripts/checkpoint.gd` / `fail_volume.gd` — Do not require in hub for this story; leave sample_space soft-fail intact
- `game/scripts/smoke_verify.gd` / `smoke_verify_saves.gd` — Headless traversal + save smokes; extend or add hub-entry / scene-transition smoke
- `README.md` — Controls docs to update for hub enter/exit
- _(new)_ hub scene + script — Authored encampment; entry hook calls hub-entry autosave
- _(new)_ portal/exit script — Area2D (or equivalent) `change_scene_to_file` toward onward target

## Tasks & Acceptance

**Execution:**
- [ ] `game/scenes/hub_town.tscn` + `game/scripts/hub_town.gd` -- Authored bounded encampment with Player + PauseMenu; on entry complete call hub-entry autosave + start checkpoint -- AC1 AC2
- [ ] `game/scenes/adventure_stub.tscn` (+ tiny script if needed) -- Minimal next-adventure stand-in (ground + labeled landmark) -- AC3
- [ ] `game/scripts/scene_portal.gd` (+ exit node in hub targeting adventure stub) -- Clear onward exit via scene change -- AC3
- [ ] `game/scripts/save_game.gd` -- Hub-entry autosave API; persist optional `scene_path` in payload so Continue lands in the right scene; keep quit + slots -- AC2 matrix
- [ ] `game/project.godot` -- Set `run/main_scene` to hub_town -- AC1
- [ ] `game/scripts/smoke_verify_hub.gd` (or extend existing smokes) + `README.md` -- Headless hub-entry autosave + exit; document enter/exit -- Verification
- [ ] Keep `smoke_verify.gd` / `smoke_verify_saves.gd` green -- They instantiate `sample_space` directly; do not break core-loop smokes when main scene changes -- Verification

**Acceptance Criteria:**
- Given the playable Godot project, when the playtester enters the hub scene, then they can walk a bounded encampment-style space that reads as between chapters
- Given the player enters the hub with progress worth keeping, when hub entry completes, then progress is auto-saved so Continue can pick it up without repairing files, and quit autosave + ≤5 named slots still work
- Given the player is in the hub, when they look for the way to the next adventure beat, then a clear onward path/exit is available and does not require treating exclusive fixed platformer courses as the only identity of adventure levels

## Implementation Notes

## Plan Change Log

## Review Triage Log

## Design Notes

- Placeholder art only (ColorRect / simple props / Labels)—matches epic assumption.
- Hub-entry autosave: call from hub `_ready` after Player is available (same timing spirit as `initialize_start_checkpoint`), writing through existing `autosave(player)` path once payload can record scene.
- Multi-scene Continue needs `scene_path` (res://…) in JSON; older saves without it keep current-scene apply behavior (backward compatible).
- Prefer one small reusable `scene_portal.gd` with exported target path over one-off scripts.
- Keep repeating ColorRect+StaticBody2D pattern from sample_space rather than consolidating into a tile system this story.
- Stub adventure scene is the exit target; label it “Next adventure” so it reads as a stand-in, not product identity. Keep `sample_space` for core-loop smokes/combat demos.

## Verification

**Commands:**
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify.gd` -- expected: exit 0 (traversal still OK)
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_saves.gd` -- expected: exit 0 (slots + quit-path autosave still OK)
- New/extended hub smoke -- expected: exit 0 (hub entry writes autosave; exit reaches onward scene)

**Manual checks:**
- Enter hub → walk encampment → confirm autosave; Esc→Continue restores hub progress
- Use clear exit → land in onward stand-in
- Quit from hub; relaunch; Continue still coherent with scene_path
- Named slot save/load still works from pause menu
