---
title: 'E1-S02 Five Named Save Slots'
type: 'feature'
created: '2026-12-07'
status: 'done'
baseline_commit: 'ee662141b283faaf9b61138e40bcd9f528465498'
context:
  - '{project-root}/_bmad-output/implementation-artifacts/epic-1-context.md'
  - '{project-root}/_bmad-output/implementation-artifacts/spec-graybox-systems-proving-loop.md'
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** The graybox has one crash-safe autosave but cannot create, identify, select, continue, or delete independent player-named sessions, which blocks Epic 1's safe title flow.

**Approach:** Add up to five independently stored named slots and a keyboard-only title slot panel while retaining the existing autosave as the active run's crash-safe recovery copy. New Game requires an available named slot, Continue selects a valid saved slot, and every mutation stays isolated to the chosen slot.

## Boundaries & Constraints

**Always:**
- Support exactly five stable slot identities with display names, campaign identification, saved scene, and last-safe-boundary timestamp.
- Autosave continues only into the selected slot's recovery file and never another slot.
- Title selection, create, rename, delete, cancel, and confirmation remain fully keyboard operable.
- A corrupt, missing, or unsupported slot is visibly unavailable and preserves every other slot.
- A sixth-slot attempt prompts use of an existing slot or deletion; it never overwrites silently.
- Continue and recovery validate the selected slot before applying any state or changing scenes.

**Ask First:**
- Any change to the five-slot limit, campaign model, schema migration policy, or deletion confirmation rule.

**Never:**
- Share one mutable save file across named slots.
- Delete another slot as cleanup for a failed write.
- Add Jonah production content, Campaign Selector content, legacy migration/re-homing, completed-slot replay, gamepad input, or cloud saves.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Create | Choose an empty slot and enter a valid name | Slot is reserved, identified on title, and New Game starts there | Blank or overlong names remain in the name field with a clear error |
| Continue | Select a valid occupied slot | Its safe state is applied and a playable scene opens | Invalid state stays on title; no other slot changes |
| Delete | Select an occupied slot and confirm | Only that slot becomes empty; focus moves safely to the next item | Cancel/Escape performs no write |
| Full list | Attempt New Game when all five slots exist | Prompt reuse or delete a slot | No sixth slot or implicit overwrite is created |
| Corrupt slot | One slot cannot be parsed or validated | It is labeled unavailable and cannot be continued | Other slots remain listable, continuable, and deletable |
| Interrupted write | Crash recovery files exist for one slot | Only that slot is recovered or preserved | Recovery never references another slot's files |

</frozen-after-approval>

## Code Map

- `scripts/autoload/save_schema.gd` -- save record metadata and validation.
- `scripts/autoload/save_service.gd` -- slot isolation, atomic writes, recovery, listing, create, continue, and delete.
- `scripts/autoload/run_state.gd` -- selected-slot identity and active-run save routing.
- `scripts/ui/title_screen.gd` -- New Game, Continue, five-slot panel, naming, confirmation, and keyboard focus flow.
- `scenes/graybox/title.tscn` -- slot list, name entry, action, and error UI.
- `tests/` -- slot isolation, full-list, corrupt-slot, interruption, and title-flow regressions.
- `README.md` -- updated five-slot play and verification instructions.

## Tasks & Acceptance

**Execution:**
- [x] `scripts/autoload/save_schema.gd` -- Add slot-safe metadata for display name, campaign identity, saved scene, timestamp, and schema version.
- [x] `scripts/autoload/save_service.gd` -- Add five stable slot files, independent atomic recovery paths, list/create/rename/select/delete operations, and active-slot write isolation.
- [x] `scripts/autoload/run_state.gd` -- Track the selected slot and build/save each safe boundary against only that slot.
- [x] `scenes/graybox/title.tscn` and `scripts/ui/title_screen.gd` -- Add the keyboard-operable New Game/Continue slot panel, name entry, full-list prompt, corrupt labels, and delete confirmation.
- [x] `tests/` -- Prove independent slot writes, corrupt preservation, interrupted recovery, sixth-slot refusal, safe Continue, deletion isolation, and keyboard title actions.
- [x] `README.md` -- Replace one-autosave-only usage with five-slot and active-autosave behavior.

**Acceptance Criteria:**
- Given an empty title flow, when a player creates and names up to five slots, then every slot is identified and independently selectable, continuable, or deletable.
- Given five occupied slots, when New Game is requested, then no sixth slot is created and the player must select or delete an existing slot.
- Given one corrupt slot, when the title flow or Continue is used, then that slot is unavailable without affecting any other slot.
- Given a selected slot, when autosave occurs, then only that slot and its slot-scoped recovery files change.
- Given a valid selected slot and a relaunch, when Continue is chosen, then control returns at its validated Safe Resume Point.

## Spec Change Log

- 2026-12-07: Implemented and verified the five named-slot save and title flow; final import and 33/33 headless tests pass.
- 2026-12-07: Adversarial review fixed slot-identity recovery loss, modal delete retargeting, stale rename drafts, interrupted-delete resurrection, strict metadata validation, overlong-name handling, and post-delete focus. Final suite passes 37/37.

## Dev Agent Record

### Completion Notes

- Added schema-versioned named-slot metadata and stable internal identities 1-5, with display name, campaign identity, saved scene, and safe-boundary timestamp validation.
- Added independent atomic save, temporary, and recovery files per slot, plus list/create/rename/select/Continue/delete operations, sixth-slot refusal, and corrupt-record preservation.
- Routed all active-run safe-boundary autosaves through the explicitly selected slot and retained validation before run-state application or scene changes.
- Added the keyboard-only title slot panel with New Game and Continue selection, naming, rename, deletion confirmation, cancel/Escape handling, full-list guidance, and unavailable labels.
- Added focused slot, recovery, corruption, deletion, routing, and keyboard-flow coverage while preserving the existing 640 x 360 graybox contract.

### File List

- `_bmad-output/implementation-artifacts/spec-1-2-five-named-save-slots.md`
- `README.md`
- `scenes/graybox/title.tscn`
- `scripts/autoload/run_state.gd`
- `scripts/autoload/save_schema.gd`
- `scripts/autoload/save_service.gd`
- `scripts/ui/title_screen.gd`
- `tests/run_tests.gd`
- `tests/test_project_contract.gd`
- `tests/test_save_service.gd`
- `tests/test_save_slots.gd`
- `tests/test_save_slots.gd.uid`
- `tests/test_title_slots.gd`
- `tests/test_title_slots.gd.uid`

## Design Notes

Keep `slot_id` internal and stable (`1`-`5`); names are display data, never filenames. Store autosave recovery artifacts under a slot-specific prefix. Continue from a named slot copies that slot's validated safe state into the active run rather than applying data directly during UI input.

## Verification

**Commands:**
- `Godot_v4.7.2-stable_win64.exe --headless --path . --editor --quit` -- expected: project imports without errors.
- `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/run_tests.gd` -- expected: all slot, keyboard, save, transition, and existing graybox tests pass.

**Manual checks:**
- Create and name all five slots using only keyboard input, cancel one delete, delete one slot, continue two different slots, corrupt one fixture, and verify the other four remain usable.

## Suggested Review Order

**Slot persistence boundary**

- Start with the five-slot API and stable identity-to-file contract.
  [`save_service.gd:28`](../../scripts/autoload/save_service.gd#L28)

- Review atomic slot-scoped recovery before any artifact cleanup.
  [`save_service.gd:201`](../../scripts/autoload/save_service.gd#L201)

- Verify committed writes protect and restore only the selected slot.
  [`save_service.gd:271`](../../scripts/autoload/save_service.gd#L271)

**Schema and active-run routing**

- Confirm strict metadata, safe position, and timestamp validation.
  [`save_schema.gd:56`](../../scripts/autoload/save_schema.gd#L56)

- Follow selected slot identity into every safe-boundary save.
  [`run_state.gd:73`](../../scripts/autoload/run_state.gd#L73)

**Keyboard title flow**

- Enter the New Game/Continue slot-panel state machine.
  [`title_screen.gd:117`](../../scripts/ui/title_screen.gd#L117)

- Review keyboard create and rename drafts before submission.
  [`title_screen.gd:212`](../../scripts/ui/title_screen.gd#L212)

- Verify deletion is modal, target-stable, cancellable, and focus-safe.
  [`title_screen.gd:288`](../../scripts/ui/title_screen.gd#L288)

**Regression evidence**

- Check five-slot independence and recovery-file preservation.
  [`test_save_slots.gd:4`](../../tests/test_save_slots.gd#L4)

- Verify corrupt identity mismatches cannot destroy a valid backup.
  [`test_save_slots.gd:207`](../../tests/test_save_slots.gd#L207)

- Finish with real keyboard UI flows and modal deletion tests.
  [`test_title_slots.gd:75`](../../tests/test_title_slots.gd#L75)
