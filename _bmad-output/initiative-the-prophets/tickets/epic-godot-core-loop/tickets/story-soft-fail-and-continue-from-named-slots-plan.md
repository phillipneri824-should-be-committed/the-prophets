---
title: 'Soft-fail and continue from named slots'
type: feature
ticket: '2'
created: '2026-12-01'
status: built
baseline_revision: 'c57a1c7b82f7a7576cb46f108e9606ff4a3f3429'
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

**Problem:** The sample shell has traversal but no stress-free fail path or durable progress—falling or quitting loses the run in a harsh way.

**Approach:** Add checkpoint soft-fail (respawn, no ability drain, no title game-over), up to 5 named save slots with continue across quit/relaunch, and auto-save on quit, layered onto the existing sample space and player.

## Boundaries & Constraints

**Always:**
- Soft-fail respawns at last checkpoint without title-screen game-over
- Failures do not permanently reduce movement or other abilities
- Up to 5 named slots; continue restores saved progress after quit/relaunch
- Auto-save on quit so continue works without hand-fixing files
- Keep story 1 traversal working after soft-fail and continue
- **Decision:** Esc opens a simple pause overlay with Continue (last/auto), 5 named slots (save + load), and Resume.
- **Decision:** Soft-fail trigger is a kill pit / fail volume below the ground (falling off platforms).

**Never:**
- Hub-entry / chapter start/clear auto-save triggers (sibling epics)
- Combat, demons, innocents (story Fight only clearly supernatural demons, ref 1.3)
- Karma / energy / hard game-over loop
- Jonah or hub content

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Soft-fail | Player past a checkpoint enters fail volume (e.g. pit) | Respawn at last checkpoint; same move/jump ability | No title boot; velocity cleared |
| Soft-fail before any checkpoint | Fail at start | Respawn at start/default checkpoint | Still no title boot |
| Save named slot | Progress exists; save to one of ≤5 named slots | Slot stores progress; at most 5 slots | Refuse 6th or overwrite only via explicit slot pick |
| Continue after quit | Saved slot exists; quit and relaunch; continue that slot | Player/checkpoint progress restored | Missing slot → clear message, no crash |
| Auto-save on quit | Progress since last save; quit playable | Progress persisted for continue | Write failure logged; no silent corrupt |

</frozen-after-approval>

## Code Map

- `game/scenes/sample_space.tscn` — Extend with checkpoint marker(s), fail volume, keep START/END/platforms; do not break traversal
- `game/scenes/player.tscn` + `game/scripts/player.gd` — Hook respawn position / velocity reset; do not remove move/jump
- `game/project.godot` — May add input actions (`pause`, etc.); keep Compatibility renderer
- _(new)_ `game/scripts/checkpoint.gd` / fail volume — Detect fail; notify progress/respawn
- _(new)_ `game/scripts/save_game.gd` (autoload) — 5 named slots + autosave via `user://`; save/load position + last checkpoint id
- _(new)_ `game/scenes/pause_menu.tscn` (+ script) — Esc pause overlay: Continue, 5 slots save/load, Resume
- `game/scripts/smoke_verify.gd` — Extend or add `smoke_verify_saves.gd` for soft-fail + save round-trip headless
- `README.md` — Document pause/save/soft-fail controls
- Story 1 plan Code Map / Design Notes — Continuity: CharacterBody2D player, sample_space layout, Godot 4.7.2 path

## Tasks & Acceptance

**Execution:**
- [x] Checkpoint + kill-pit fail volume in `game/scenes/sample_space.tscn` (+ small scripts) -- Soft-fail path in sample space -- AC1
- [x] `game/scripts/player.gd` (+ scene if needed) -- Respawn at checkpoint without ability drain -- AC1
- [x] `game/scripts/save_game.gd` autoload -- Persist ≤5 named slots + quit autosave under `user://` -- AC2 AC3
- [x] `game/scenes/pause_menu.tscn` (+ script) -- Esc overlay: Continue, 5 slots save/load, Resume -- AC2
- [x] Wire quit auto-save -- Progress survives quit -- AC3
- [x] Headless smoke + `README.md` -- Verify soft-fail/save and document Esc/pit controls -- Matrix + playtest

**Acceptance Criteria:**
- Given the player is past a checkpoint, when a fail condition triggers, then they respawn at the last checkpoint with no title game-over and no permanent ability loss
- Given progress exists, when the playtester saves to a named slot (≤5) and continues after quit/relaunch, then that progress is restored
- Given progress since last save, when the playtester quits, then progress is auto-saved for continue

## Implementation Notes

- 2026-12-01: SaveGame autoload, checkpoints, kill pit, Esc pause menu, quit autosave. Smokes: smoke_verify + smoke_verify_saves exit 0. Implementer committed on `cursor/soft-fail-named-slots-182c` @ 50ad26b.
- 2026-12-01 review patch: fail pit below ground; checkpoint respawn on Platform B; strict apply_payload; ground-walk smoke.

## Plan Change Log

## Review Triage Log

- 2026-12-01 quick: high=1 medium=2 low=2 false=1 maybe-false=0
- high | patch | FailPit overlapped walkable ground — walking soft-failed. Fixed: pit lowered below ground.
- medium | patch | Checkpoint respawn in air above Platform B — fixed respawn_offset onto platform top.
- medium | patch | apply_payload accepted incomplete JSON — now requires x/y for player and checkpoint.
- low | patch | smoke_verify extended to walk past x≈150 without soft-fail.
- low | rejected | Missing EOF newlines — cosmetic.
- false | rejected | No AGENTS.md — not a defect.
- deferred note | Continue after relaunch is Esc→Continue (by design); no auto-boot resume.

## Design Notes

- Progress payload (minimal): player global position, last checkpoint id/position, slot display name. No combat state yet.
- Use Godot `user://` JSON or ConfigFile — portable, no Windows-only paths in code.
- Autoload singleton for save/load so pause UI and quit hook share one API.
- Checkpoint: Area2D or marker the player touches to set last checkpoint; start spawn is the initial checkpoint.
- Soft-fail must not change `MOVE_SPEED` / `JUMP_VELOCITY` constants.
- Keep combat hooks out of scenes (story 1.3).

## Verification

**Commands:**
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify.gd` -- expected: still OK (traversal)
- New headless smoke for save/soft-fail -- expected: exit 0 (fail→respawn position; save→load round-trip)
- Manual: Esc save/load/continue; fall into pit → checkpoint; quit and continue from slot
