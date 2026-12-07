---
title: 'E1-S04-A Synthetic Campaign Shared-State Proof'
type: 'feature'
created: '2026-12-07'
status: 'done'
baseline_commit: 'ad8b6587662f026087103ec4a8fc9149061fae91'
context:
  - '{project-root}/_bmad-output/implementation-artifacts/epic-1-context.md'
  - '{project-root}/_bmad-output/implementation-artifacts/spec-1-3-combat-target-puzzle-foundation.md'
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** The graybox is playable and save-safe, but “campaign” is a hard-coded save identity rather than a data-driven selection/start/resume/complete flow, so the shared campaign architecture is not proven.

**Approach:** Add one synthetic Campaign definition and a keyboard-only Campaign Selector before named-slot New Game. Prove select, start, save, Continue, and completion using the existing graybox systems, while showing future Campaign capacity with unselectable entries.

## Boundaries & Constraints

**Always:**
- Campaign identity, display name, availability, start scene, and initial chapter/state come from one registry consumed by save, title, and run-state systems.
- Only the synthetic Campaign is selectable; future-capacity entries are visible but disabled with a clear reason.
- New Game is Campaign selection → named-slot selection → playable start.
- Continue restores the selected slot's campaign and safe state without Campaign-specific save code.
- Completion is recorded durably after an in-game completion action, persists through Continue, and presents a safe final state.
- Existing five slots, controls, combat, puzzle, checkpoint, transitions, and save validation remain shared and functional.

**Ask First:**
- Any second playable Campaign, campaign-specific scene, new slot schema version, or completed-Campaign UI outside a simple safe completion state.

**Never:**
- Add Jonah story or production content, legacy migration/re-homing, reward inventory, protected-key capacity, cloud saves, or map/story scripting.
- Rewrite common systems per Campaign or make unavailable Campaign entries interactive.
- Reopen a partial transition or scene on Continue.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| New Game | Choose available synthetic Campaign, then empty slot | Named slot stores campaign identity and starts in town | Cancel returns to the prior selector state without writes |
| Unavailable choice | Focus future Campaign entry | Entry shows unavailable; Enter/Space performs no navigation | Focus remains usable and clearly explains why |
| Continue | Select a valid slot | Registry validates campaign and restores its saved safe state | Unknown/unavailable campaign remains on title and preserves slot |
| Completion | Player activates synthetic completion marker | Durable completion flag saves at a Safe Resume Point | Repeated activation is idempotent |
| Completed Continue | Continue a completed slot | Opens a stable completed summary/state, not partial gameplay | No transition or dialogue midpoint is restored |

</frozen-after-approval>

## Code Map

- `scripts/data/` -- data-driven campaign registry and lookup validation.
- `scripts/autoload/save_schema.gd`, `scripts/autoload/save_service.gd`, and `scripts/autoload/run_state.gd` -- campaign-aware validation, selected metadata, durable completion, and shared save/Continue routing.
- `scripts/ui/title_screen.gd` and `scenes/graybox/title.tscn` -- keyboard Campaign Selector before the slot flow and completion-state presentation.
- `scenes/graybox/` and `scripts/actors/` -- synthetic in-game completion action and stable safe completion scene/state.
- `tests/` -- registry, unavailable choice, start/save/resume/complete, unknown campaign, and shared-state regressions.
- `README.md` -- synthetic campaign proving-loop path and current non-goals.

## Tasks & Acceptance

**Execution:**
- [x] `scripts/data/` -- Add one data-defined synthetic campaign and visible unavailable capacity entries with common metadata.
- [x] `scripts/autoload/save_schema.gd` -- Validate campaign IDs through the registry and persist durable campaign completion state.
- [x] `scripts/autoload/save_service.gd` and `scripts/autoload/run_state.gd` -- Route selected campaign metadata and completion through shared save/Continue behavior.
- [x] `scripts/ui/title_screen.gd` and `scenes/graybox/title.tscn` -- Add keyboard Campaign Selector, unavailable labels, New Game handoff, and completed-slot safe presentation.
- [x] `scenes/graybox/` and `scripts/actors/` -- Add one completion action that records a final Safe Resume Point in the existing graybox campaign.
- [x] `tests/` -- Prove selection/start/save/resume/complete, unavailable capacity, unknown-campaign preservation, idempotent completion, and compatibility with prior systems.
- [x] `README.md` -- Document the synthetic campaign flow and deferred E1-S04-B/C scope.

**Acceptance Criteria:**
- Given the title flow, when New Game is chosen, then one selectable synthetic Campaign and clearly unavailable future capacity appear before slot selection.
- Given a valid Campaign and empty slot, when the player completes naming, then the existing graybox starts with that Campaign and slot identity.
- Given a safe save, when Continue is selected, then the shared save flow restores the matching Campaign and playable state without Campaign-specific code.
- Given the synthetic completion action, when activated once or repeatedly, then completion is durable, idempotent, and resumes only at its safe final state.
- Given an unknown campaign ID in one slot, when the title lists it, then that slot remains preserved and unavailable without affecting other slots.

## Spec Change Log

- 2026-12-07: Implemented and verified the registry-driven synthetic Campaign selector, campaign-aware five-slot saves and Continue, durable idempotent completion, stable completion scene, future-capacity preservation, and 59/59 console tests.
- 2026-12-07: Adversarial review made completion transactional, required the synthetic arena-visit prerequisite, synchronized programmatic selector state, and added rollback/focus regressions. Final suite passes 61/61.

## Dev Agent Record

### Debug Log

- Followed red-green-refactor: added campaign registry and flow suites first; the red run failed on the missing registry, run-state campaign metadata, completion scene, and completion service, then the full suite was brought green.
- Verified the requested Godot 4.7.2 GUI executable with `--headless --path . --editor --quit`, then the matching console executable with the full `tests/run_tests.gd` suite.

### Completion Notes

- Added one shared campaign registry with exactly one available synthetic Campaign and visible unavailable future-capacity entries. Title, save validation, and run state consume the same campaign definitions.
- Preserved the five named slots and schema version while routing selected campaign metadata, chapter/state, unknown or unavailable Campaign handling, completion, and Continue through shared services.
- Added the keyboard Campaign Selector before New Game slot selection, completed-slot labels, unavailable-choice focus behavior, and cancel handoff without writes.
- Added an in-town synthetic completion action that atomically stores a final Safe Resume Point and transitions to a stable completion scene. Repeated completion and repeated Continue preserve the same durable state.
- Added registry, selector, unknown/unavailable preservation, durable/idempotent completion, completed-slot presentation, repeated Continue, scene, and full-regression coverage.

### File List

- `_bmad-output/implementation-artifacts/spec-1-4a-synthetic-campaign-shared-state.md`
- `README.md`
- `scenes/graybox/campaign_complete.tscn`
- `scenes/graybox/title.tscn`
- `scenes/graybox/top_down_town.tscn`
- `scripts/actors/campaign_completion.gd`
- `scripts/actors/campaign_completion.gd.uid`
- `scripts/autoload/run_state.gd`
- `scripts/autoload/save_schema.gd`
- `scripts/autoload/save_service.gd`
- `scripts/data/campaign_registry.gd`
- `scripts/data/campaign_registry.gd.uid`
- `scripts/graybox_config.gd`
- `scripts/ui/campaign_complete.gd`
- `scripts/ui/campaign_complete.gd.uid`
- `scripts/ui/title_screen.gd`
- `tests/run_tests.gd`
- `tests/test_campaign_flow.gd`
- `tests/test_campaign_flow.gd.uid`
- `tests/test_campaign_registry.gd`
- `tests/test_campaign_registry.gd.uid`

## Design Notes

The “synthetic Campaign” is an architecture fixture, not a lore beat. Use existing graybox town/arena scenes and one clearly labeled completion marker. Registry data should be sufficient to add a later Campaign definition without changing title/save branches.

## Verification

**Commands:**
- `Godot_v4.7.2-stable_win64.exe --headless --path . --editor --quit` -- expected: project imports without errors.
- `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/run_tests.gd` -- expected: all campaign, title, save, Continue, completion, and existing graybox tests pass.

**Manual checks:**
- Create a synthetic Campaign slot by keyboard, play to the completion marker, Continue twice, attempt the unavailable Campaign entry, and verify other named slots and prior controls remain functional.

## Suggested Review Order

**Campaign registry contract**

- Start with the single data source for available and future campaign metadata.
  [`campaign_registry.gd:6`](../../scripts/data/campaign_registry.gd#L6)

- Verify save validation accepts only registry-known playable scenes and states.
  [`save_schema.gd:58`](../../scripts/autoload/save_schema.gd#L58)

**Campaign selection and slot handoff**

- Enter the keyboard selector and unavailable-entry behavior.
  [`title_screen.gd:146`](../../scripts/ui/title_screen.gd#L146)

- Follow campaign confirmation into existing named-slot creation.
  [`title_screen.gd:193`](../../scripts/ui/title_screen.gd#L193)

**Completion persistence boundary**

- Review the durable/idempotent completion state and arena prerequisite.
  [`run_state.gd:142`](../../scripts/autoload/run_state.gd#L142)

- Verify failed disk writes roll live state back before returning.
  [`save_service.gd:164`](../../scripts/autoload/save_service.gd#L164)

**Regression evidence**

- Check unknown and unavailable campaigns remain preserved.
  [`test_campaign_registry.gd:43`](../../tests/test_campaign_registry.gd#L43)

- Verify repeated completed Continue always reaches the safe completion scene.
  [`test_campaign_flow.gd:51`](../../tests/test_campaign_flow.gd#L51)

- Finish with completion rollback and selector-state regressions.
  [`test_campaign_flow.gd:112`](../../tests/test_campaign_flow.gd#L112)
