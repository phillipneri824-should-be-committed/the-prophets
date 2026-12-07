---
title: 'Graybox Systems Proving Loop'
type: 'feature'
created: '2026-12-06'
status: 'done'
baseline_commit: 'fa429f3eacb60a7792488bd26c08e8f06ec53d5e'
context:
  - '{project-root}/docs/next-iteration-seed.md'
  - '{project-root}/docs/asset-pipeline.md'
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** The approved 32px restart has no runnable Godot application, so movement, camera, targeting, recovery, and persistence remain untested assumptions.

**Approach:** Initialize a Godot 4.7.2 GDScript project with a disposable 640 x 360 graybox loop that starts in a top-down test town, transitions to a side-scroll arena, proves innocent/demon targeting, supports checkpoint recovery, and saves or continues at one safe boundary. All visuals are temporary ColorRect geometry; no prototype assets or geometry are reused.

## Boundaries & Constraints

**Always:**
- Treat one authored art pixel as one Godot world unit and the standard terrain cell as 32 world units.
- Use a 640 x 360 logical viewport, integer scaling, nearest-neighbor filtering, and pixel-safe camera behavior.
- Support WASD/arrows, E interaction, Z/J attack, Space jump, Escape pause, and M map at the plumbing level.
- Continue only into free-play states; never restore a partial interaction or unsafe transition.
- Keep durable checkpoint state separate from transient challenge state, and reject unreadable save data without deleting it.

**Ask First:**
- Any change to the approved viewport, engine version, world-unit convention, save scope, prototype-reuse boundary, or a dependency beyond Godot.
- Final player movement values, camera framing, attack cadence, or UI art after the first playable feel test.

**Never:**
- Import prototype sprites, collision shapes, positions, scene geometry, generated resources, or copied gameplay code.
- Include Jonah production content, final art, LoRA workflows, five named slots, migration for legacy saves, gamepad input, or broad campaign infrastructure.
- Add external assets or licenses to this milestone.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Top-down loop | Move to the transition while exploring the town | Enter the side-scroll arena and autosave at the safe arrival boundary | Rejected if transition is already in progress |
| Innocent interaction | Attack the harmless actor | Play a harmless reaction without reducing HP or removing the actor | No target mutation |
| Demon interaction | Attack the demon test target | Reduce visible HP and safely remove it at zero HP | Ignore held attacks that exceed the declared cooldown |
| Checkpoint recovery | Player is harmed until HP reaches zero | Restore HP and transient test state at the active checkpoint | Durable save/checkpoint metadata survives |
| Continue | Valid one-slot save exists at launch | Load the saved safe scene and playable spawn position | Invalid schema or position returns to title with a friendly error and preserves the save |
| Corrupt save | Save file is malformed | Continue is unavailable or blocked safely | Do not overwrite or delete the unreadable file |

</frozen-after-approval>

## Code Map

- `project.godot` -- Godot 4.7.2 project, display, renderer, input, and main-scene configuration.
- `scenes/graybox/` -- title, top-down town, and side-scroll arena scenes.
- `scripts/autoload/` -- run-state, checkpoint, transition, and save services.
- `scripts/actors/` -- reusable top-down/side-scroll player and target behavior.
- `scripts/ui/` -- pause, diagnostics, and Continue/error presentation.
- `tests/` -- headless smoke coverage for pure save-state and target-state behavior.

## Tasks & Acceptance

**Execution:**
- [x] `project.godot` -- Configure 640 x 360, integer scaling, nearest-neighbor filtering, GL Compatibility, input actions, and a graybox entry scene.
- [x] `scenes/graybox/` -- Build temporary top-down and side-scroll spaces, actors, checkpoint, transition, and a minimal title/Continue flow.
- [x] `scripts/autoload/` -- Add safe save validation, one autosave path, Continue, checkpoint, transition, and durable/transient state boundaries.
- [x] `scripts/actors/` -- Add normalized top-down movement, side-scroll movement/jump/attack, harmless innocent reaction, and safe demon defeat.
- [x] `scripts/ui/` -- Add discoverable controls, pause behavior, save errors, and visible graybox diagnostics.
- [x] `tests/` -- Add focused tests for save validation, corrupted files, checkpoint durability, and innocent/demon target rules.
- [x] `README.md` -- Document prerequisites, launch command, proving-loop controls, and current milestone boundaries.

**Acceptance Criteria:**
- Given the clean project, when launched in Godot 4.7.2 at 640 x 360, then it renders crisp 32-unit graybox geometry without inherited prototype resources.
- Given either movement plane, when controls are used, then movement is responsive, diagonal speed is normalized, jump works only in side-scroll mode, and Escape pauses safely.
- Given an innocent and demon in the proving scene, when attacked, then only the demon loses HP and defeats without leaving a lingering target.
- Given a completed safe transition and relaunch, when Continue is chosen, then control returns to a valid free-play spawn.
- Given zero HP or a local challenge reset, when recovery occurs, then transient state restores while durable progress and checkpoint identity remain.
- Given malformed save input, when Continue is requested, then the game reports the failure without overwriting or deleting the save.

## Spec Change Log

- 2026-12-06: Implemented and verified the approved graybox proving loop; marked ready for review.
- 2026-12-06: Review fixes added interrupted-write recovery, canonical safe spawns, arena boundaries, and contract/Continue regressions; 16 tests pass.

## Dev Agent Record

### Completion Notes

- Added a clean Godot 4.7.2 GDScript project at the approved 640 x 360 viewport with integer scaling, nearest-neighbor filtering, pixel snapping, GL Compatibility, and keyboard bindings.
- Added title/Continue, top-down town, side-scroll arena, bidirectional guarded transitions, pause/map HUD, innocent and demon target behavior, checkpoint reset, and visible HP/checkpoint diagnostics.
- Added one-slot, schema-validated, temporary-file autosaving at safe free-play boundaries. Corrupt saves are reported and preserved; Continue loads only validated playable spawns.
- Added dependency-free focused tests for save validation and corruption, durable checkpoint recovery, innocent/demon targeting and cooldown, scene loading, and both transition directions.
- Verified with Godot 4.7.2: clean headless editor import, title boot, and 11/11 focused tests passing.

### File List

- `_bmad/.gdignore`
- `_bmad-output/implementation-artifacts/spec-graybox-systems-proving-loop.md`
- `project.godot`
- `README.md`
- `scenes/graybox/hud.tscn`
- `scenes/graybox/side_scroll_arena.tscn`
- `scenes/graybox/side_scroll_player.tscn`
- `scenes/graybox/target_actor.tscn`
- `scenes/graybox/title.tscn`
- `scenes/graybox/top_down_player.tscn`
- `scenes/graybox/top_down_town.tscn`
- `scripts/graybox_config.gd`
- `scripts/actors/checkpoint.gd`
- `scripts/actors/danger_zone.gd`
- `scripts/actors/side_scroll_player.gd`
- `scripts/actors/target_actor.gd`
- `scripts/actors/target_state.gd`
- `scripts/actors/top_down_player.gd`
- `scripts/actors/transition_area.gd`
- `scripts/autoload/run_state.gd`
- `scripts/autoload/run_state_logic.gd`
- `scripts/autoload/save_schema.gd`
- `scripts/autoload/save_service.gd`
- `scripts/autoload/transition_service.gd`
- `scripts/ui/graybox_hud.gd`
- `scripts/ui/title_screen.gd`
- `tests/run_tests.gd`
- `tests/test_run_state.gd`
- `tests/test_save_schema.gd`
- `tests/test_scene_smoke.gd`
- `tests/test_target_state.gd`
- `tests/test_transition_flow.gd`

## Design Notes

The graybox deliberately joins top-down and side-scroll verification in one loop because camera framing and movement feel must be evaluated in the same session, not as isolated infrastructure. Final tuning remains evidence-driven; the first implementation should expose values in one documented constants/configuration surface instead of scattering magic numbers across scenes.

## Verification

**Commands:**
- `godot --headless --path . --editor --quit` -- expected: project imports without scene or script errors.
- `godot --headless --path . --path tests --run` -- expected: all registered smoke tests pass.

**Manual checks:**
- Run the project, complete town-to-arena transition in both directions, verify one innocent and demon interaction, trigger recovery, quit at the safe boundary, relaunch, and Continue.

## Suggested Review Order

**Project contract and entry point**

- Start here to verify the approved engine, viewport, scaling, and pixel settings.
  [`project.godot:15`](../../project.godot#L15)

**Safe state and persistence**

- Review Continue and autosave orchestration at the persistence boundary.
  [`save_service.gd:30`](../../scripts/autoload/save_service.gd#L30)

- Verify journal recovery preserves committed or staged valid saves.
  [`save_service.gd:102`](../../scripts/autoload/save_service.gd#L102)

- Confirm checkpoint identity and durable/transient state remain separate.
  [`run_state.gd:31`](../../scripts/autoload/run_state.gd#L31)

- Check saves resolve only to canonical scene-safe spawn coordinates.
  [`graybox_config.gd:24`](../../scripts/graybox_config.gd#L24)

- Confirm schema validation enforces those approved positions.
  [`save_schema.gd:79`](../../scripts/autoload/save_schema.gd#L79)

**Playable recovery boundaries**

- Verify the arena cannot strand the player beyond left or right limits.
  [`side_scroll_arena.tscn:69`](../../scenes/graybox/side_scroll_arena.tscn#L69)

- Check the bounded hazard still triggers the intended soft recovery.
  [`side_scroll_arena.tscn:125`](../../scenes/graybox/side_scroll_arena.tscn#L125)

**Regression evidence**

- Review the real write, reset, transition, Continue, and spawn round trip.
  [`test_save_service.gd:4`](../../tests/test_save_service.gd#L4)

- Verify an interrupted commit restores the previously valid backup.
  [`test_save_service.gd:35`](../../tests/test_save_service.gd#L35)

- Finish with the frozen display and world-unit contract checks.
  [`test_project_contract.gd:4`](../../tests/test_project_contract.gd#L4)
