---
title: 'E1-S04-B Save Migration and Safe Exit Proof'
type: 'feature'
created: '2026-12-07'
status: 'done'
baseline_commit: '0efcae36961a311181fbdbbe0502912879c7ea9f'
context:
  - '{project-root}/_bmad-output/implementation-artifacts/epic-1-context.md'
  - '{project-root}/_bmad-output/implementation-artifacts/spec-1-4a-synthetic-campaign-shared-state.md'
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** Current saves have no explicit world-layout version or migration path, scene handoff depends on one-way assumptions, and close/quit, title return, map, or extra-slot attempts can abandon or request unsafe state without one consistent child-readable recovery decision.

**Approach:** Make schema/layout compatibility and slot-local migration atomic; prove bidirectional scene Continue restoration; and centralize safe exit, map, and save prompts so only confirmed Safe Resume Points can be persisted.

## Boundaries & Constraints

**Always:**
- Persist explicit save-schema and world-layout versions. Compatible old records migrate or re-home from identifiers without trusting prototype coordinates; unsupported/corrupt records remain untouched and unavailable.
- Preserve every other slot and its backup/temp artifacts when one slot migrates or fails. Never partially overwrite a slot.
- Save only at a registered Safe Resume Point: safe transitions, Story/Chapter boundaries, checkpoints, completion, or a confirmed safe close/quit boundary.
- Continue restores the saved scene, checkpoint, and safe spawn in either direction between town and arena and never resumes partial dialogue, menus, map, or transitions.
- Sixth-slot, unavailable map, and unsafe close/save attempts use a clear prompt with a safe cancel/no-write path.

**Ask First:** Any new campaign/save-slot capacity, migration from a version with no identifier-safe re-home target, platform-level cloud save behavior, or player-facing art pass.

**Never:** Add inventory, visual-art generation, Jonah content, whole-map fast travel, prototype coordinate conversion, autosaves during unsafe states, or cross-slot repair that can overwrite a healthy slot.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Legacy/current load | Supported old schema/layout or current fixture | Explicit migration/re-home result returns current safe state and records current versions | Failed migration leaves original slot bytes/artifacts unchanged |
| Mixed slots | One valid, one corrupt, one migratable slot | Each slot is resolved independently; healthy and failed slots remain intact | No other slot is deleted, renamed, or rewritten |
| Bidirectional Continue | Safe save in town or arena | Continue restores that exact scene and safe spawn/control state | Invalid scene/spawn preserves slot and returns safely to title |
| Unsafe exit/save/map | Active dialogue, menu, transition, or transient-only state | Do not write; prompt explains current state and offers safe cancel/back | Repeated requests cannot queue writes |
| Sixth slot | Five occupied slots and New Game/save request | Prompt directs user to choose/delete an existing slot; no sixth file exists | Cancel performs no write |
| Safe close/quit | Last stable Safe Resume Point exists | Save succeeds before scene/title/quit continues | Write failure keeps prior save and reports no completed exit |

</frozen-after-approval>

## Code Map

- `scripts/autoload/save_schema.gd` -- record versions, migration fixtures, strict semantic validation, and identifier-safe re-homing.
- `scripts/autoload/save_service.gd` -- per-slot atomic recovery/write rollback, migration, Continue, and safe close/quit orchestration.
- `scripts/autoload/run_state.gd` and `scripts/autoload/transition_service.gd` -- safe boundary state, bidirectional transition handoff, partial-state locking, and saved-scene restoration.
- `scripts/ui/title_screen.gd`, `scripts/ui/graybox_hud.gd`, and `scenes/graybox/title.tscn` -- sixth-slot, unsafe-save, unsafe-map, close/quit, and unsafe-return prompt decisions.
- `scripts/actors/top_down_player.gd`, `scripts/actors/side_scroll_player.gd`, and relevant graybox scenes -- consume restored spawn once and expose no control during unsafe states.
- `tests/` -- schema migration/re-home, slot isolation/failure, close/quit matrix, map/save prompt decisions, and two-way Continue regressions.

## Tasks & Acceptance

**Execution:**
- [x] `scripts/autoload/` -- Define current schema/layout versions, explicit fixture migrations/re-homing, per-slot atomicity, safe-boundary eligibility, and close/quit save policy.
- [x] `scripts/ui/`, `scenes/graybox/title.tscn`, and relevant prompt scenes -- Add one reusable unsafe-state decision prompt and route sixth-slot, map, save, return, and quit decisions through it.
- [x] `scripts/autoload/transition_service.gd`, `scripts/autoload/run_state.gd`, and `scripts/actors/` -- Make scene/spawn restoration symmetric and prevent transient state/control during transitions or Continue.
- [x] `tests/` -- Prove supported and failed migrations, mixed-slot preservation, partial-write rollback, unsafe no-save matrix, safe writes, two-way restoration, and all prompt choices.
- [x] `README.md` -- Document the migration fixture, safe-write boundaries, close/quit semantics, and scope exclusions.

**Acceptance Criteria:**
- Given a supported legacy save, when Continue or slot recovery runs, then only that slot is atomically migrated/re-homed and remains playable at a safe point.
- Given one failed migration among mixed slots, when title recovery finishes, then all prior slot bytes and recovery artifacts remain recoverable and healthy slots are unchanged.
- Given either graybox travel direction, when a safe Continue is requested, then the saved scene, checkpoint/spawn, and control are restored without a partial modal or transition.
- Given an unsafe partial state, when map, save, return-to-title, close, or quit is requested, then no write occurs and the prompt offers an effective safe cancellation.
- Given a safe stable boundary, when close/quit commits, then a successful write permits exit while a failed write preserves the previous slot and blocks a false successful exit.

## Design Notes

Migration is a record conversion plus explicit re-home, not coordinate arithmetic. Use a registered anchor such as `town:start` or `arena:entry` for legacy records; the original bytes remain the rollback source until the converted record validates. Safe-exit callers request a write; only the save service decides whether the captured boundary is eligible and may complete the exit.

## Verification

**Commands:**
- `Godot_v4.7.2-stable_win64.exe --headless --path . --editor --quit` -- expected: Godot 4.7.2 imports the project without errors.
- `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/run_tests.gd` -- expected: all migration, slot, transition, prompt, close/quit, and prior regression tests pass.

## Review Triage Log

| Finding | Verdict | Evidence and route |
| --- | --- | --- |
| Blind 1 / Edge 1 | high | `RunState.apply_save()` stored normalized inspection data without schema/layout fields, so a continued save could not validate on its next write. Patch the registered snapshot. |
| Blind 2 / Verification 1 | high | Pause entered `menu` before HUD Save, Title, and Quit called the safe-action service, so every exposed button rejected its own request. Patch controlled pause actions to leave the menu state only for the synchronous decision. |
| Blind 3 / Edge 2 / Blind 12 / Verification 2 | medium | With five occupied slots, the disabled Create button made the sixth-slot prompt unreachable and neither its launcher nor confirmation callback was integration-tested. Patch launcher visibility and title-level confirmation coverage. |
| Blind 4 | high | Production combat, puzzle, and interaction updates did not mark transient state unsafe, so operating-system close could save a stale registered snapshot without explanation. Patch unsafe-state registration in production state updates and clear it at stable boundaries. |
| Blind 5 / Edge 3 | high | Artifact rollback ignored open/write failures and could report a restoration that did not occur. Patch restoration to return explicit success and block with a recovery-preservation error on failure. |
| Blind 6 | high | A migrated existing save was committed before the requested write, so a later write failure changed slot bytes despite reporting failure. Patch the normal write path to keep migration and the requested save in one atomic commit. |
| Blind 7 | medium | Current records accepted any nonempty checkpoint identifier when its position was safe. Patch validation to require a registered checkpoint identifier. |
| Blind 8 | high | Scene, spawn, checkpoint scene, and checkpoint position could disagree while each individual value remained valid. Patch validation to require one registered checkpoint tuple. |
| Blind 9 | medium | Campaign completion returned directly to title without the centralized safe-exit request. Patch it to use the safe-action service and preserve the completion screen on failure. |
| Blind 10 | medium | The completion scene had no unsafe-action prompt path if the centralized exit request failed. Patch the scene with a clear no-exit/no-write message. |
| Blind 11 / Verification 3 | medium | Only `town-arrival` migration was exercised although six legacy identifiers are registered. Patch the migration test to cover the complete anchor table. |
| Blind 13 | high | Existing tests did not prove safe UI actions immediately after Continue, allowing the normalized-snapshot defect to ship. Patch a post-Continue safe-action regression. |
| Blind 14 | medium | Failure injection covered only the after-backup stage, leaving staging, backup, rename, and restore failures unproved. Patch deterministic stage coverage through the existing test hook. |

## Spec Change Log

- 2026-12-07: Implemented explicit save-schema 3/world-layout 1 records, supported
  schema-2 identifier re-homing, slot-local atomic rollback, safe exit orchestration,
  shared unsafe-state prompts, symmetric Continue restoration, documentation, and
  16 new focused regression cases. Review hardened post-Continue snapshots, UI-safe
  actions, registered checkpoint tuples, transient-state blocking, migration
  atomicity, rollback reporting, and full-slot prompt reachability. The complete
  Godot suite passes 77/77.

## Dev Agent Record

### Debug Log

- Read the frozen requirements, Epic 1 context, and completed E1-S04-A spec before
  changing the save flow.
- Imported the project to establish Godot's class cache, then confirmed the
  original 61/61 baseline.
- Added migration, rollback, unsafe-state, prompt, close/quit, and two-way
  Continue tests first; the red run reported the missing world-layout/version
  and safe-action contracts.
- Implemented the minimum shared schema/service/run-state/transition/UI changes,
  then re-ran the complete suite through each repair.
- Final import and regression runs completed without test failures.

### Completion Notes

- Current records carry exact schema and world-layout versions. Supported schema-2
  records re-home only through registered checkpoint identifiers and never use
  prototype coordinates.
- Migration and normal writes preserve committed, temporary, and previous artifacts
  per slot on failure, including deterministic after-backup failure injection.
- Save requests use one registered Safe Resume Point snapshot. Dialogue, menus,
  maps, transitions, transient-only states, and partial live positions cannot be
  written; failed safe exits block continuation.
- Town and arena Continue restoration is symmetric and restores fresh playable
  control with no modal or transition state carried into the destination.
- One reusable prompt serves full-five-slot, unavailable-map, unsafe-save,
  title-return, close, and quit cancellation paths.

### File List

- `_bmad-output/implementation-artifacts/spec-1-4b-save-migration-close-quit-safety.md`
- `README.md`
- `scenes/graybox/hud.tscn`
- `scenes/graybox/title.tscn`
- `scenes/graybox/unsafe_state_prompt.tscn`
- `scripts/actors/side_scroll_player.gd`
- `scripts/actors/top_down_player.gd`
- `scripts/autoload/run_state.gd`
- `scripts/autoload/save_schema.gd`
- `scripts/autoload/save_service.gd`
- `scripts/autoload/transition_service.gd`
- `scripts/ui/graybox_hud.gd`
- `scripts/ui/title_screen.gd`
- `scripts/ui/unsafe_state_prompt.gd`
- `scripts/ui/unsafe_state_prompt.gd.uid`
- `tests/run_tests.gd`
- `tests/test_safe_action_flow.gd`
- `tests/test_safe_action_flow.gd.uid`
- `tests/test_save_migration_safety.gd`
- `tests/test_save_migration_safety.gd.uid`
