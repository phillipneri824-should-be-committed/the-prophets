---
title: 'Transactional Checkpoint and Transition Arrival Saves'
type: 'bugfix'
created: '2026-12-07'
status: 'done'
route: 'dispatch'
baseline_commit: '413c958ac831ce0cff4f072c948ddfd28e85ea81'
review_loop_iteration: 0
context:
  - '{project-root}/_bmad-output/implementation-artifacts/epic-1-context.md'
  - '{project-root}/_bmad-output/implementation-artifacts/deferred-work.md'
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** Checkpoints and transition arrivals currently publish a live `RunState` boundary before the corresponding save is committed. If the disk write fails, recovery state can point at a boundary absent from the committed slot.

**Approach:** Build checkpoint and arrival candidates without publishing their durable boundary, commit the slot first, and publish the candidate only after success. Preserve the previous registered boundary, checkpoint snapshot, and committed slot on every failure.

## Boundaries & Constraints

**Always:**
- Treat checkpoint and transition-arrival boundary adoption as one transaction with its disk commit.
- Preserve the previously committed save and registered recovery boundary on candidate validation or write failure.
- Keep physical scene loading and player spawn separate from Safe Resume Point publication.
- Report failed saves through the existing save-service error path and do not emit a successful transition/boundary state change.

**Never:**
- Add a new save schema, slot, migration, UI, or campaign behavior.
- Roll back durable progress unrelated to the boundary.
- Treat a loaded destination scene as proof that its arrival save committed.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Checkpoint write succeeds | Player enters checkpoint with a writable selected slot | Slot commits, then checkpoint becomes the live registered boundary | No pre-write boundary publication |
| Checkpoint write fails | Atomic test failure or real write failure | Prior durable checkpoint, checkpoint snapshot, and registered save remain; disk slot stays unchanged | Existing error signal reports the failure |
| Arrival write succeeds | Scene loads and remains writable | Arrival is saved and published as the boundary before transition success completes | Transition remains busy until publication |
| Arrival write fails | Destination loads but save cannot commit | Destination remains physically loaded, prior safe boundary remains registered, and transition does not report success | Existing error signal reports blocked arrival save |

</frozen-after-approval>

## Code Map

- `scripts/autoload/run_state.gd` -- `set_safe_boundary` currently mutates live durable/checkpoint state and `_registered_safe_save`; add a non-publishing candidate path plus explicit publication support while preserving campaign rollback behavior.
- `scripts/autoload/save_service.gd` -- `write_safe` and `_commit_atomic` own slot validation and disk commit; add a focused boundary transaction that commits first and publishes second.
- `scripts/actors/checkpoint.gd` -- route checkpoint entry through the transactional boundary service.
- `scripts/autoload/transition_service.gd` -- keep physical scene arrival separate from safe-boundary publication and only finish after a successful arrival commit.
- `tests/test_transition_flow.gd` and `tests/test_campaign_flow.gd` -- reuse transition and atomic-failure fixtures for success/failure coverage.

## Tasks & Acceptance

**Execution:**
- [x] `scripts/autoload/run_state.gd` -- Build boundary candidates without mutating registered recovery state, then publish an accepted candidate.
- [x] `scripts/autoload/save_service.gd` -- Add candidate validation and atomic write-before-publish orchestration.
- [x] `scripts/actors/checkpoint.gd` and `scripts/autoload/transition_service.gd` -- Replace publish-then-save call sequences with the transactional API.
- [x] `tests/` -- Prove checkpoint and arrival failure preserve live and on-disk boundaries, and success publishes only after commit.

**Acceptance Criteria:**
- Given a checkpoint candidate, when its save fails, then the previous durable checkpoint, transient checkpoint snapshot, registered safe save, and committed slot remain unchanged.
- Given a transition arrival candidate, when its save succeeds, then transition success is emitted only after the destination boundary is committed and registered.
- Given a transition arrival candidate, when its save fails, then the destination may load but the prior recovery boundary remains unchanged and transition success is not emitted.

## Implementation Notes

- Boundary candidates capture a stale-state guard and copies of durable, transient, and checkpoint state without mutating the live registered boundary.
- `SaveService.commit_safe_boundary` validates the candidate, commits atomically, publishes the accepted state, then emits the save-written notification.
- Arrival transitions remain busy and suppress `transition_finished` until publication succeeds.

## Spec Change Log

## Review Triage Log

| Finding | Verdict | Evidence and route |
| --- | --- | --- |
| Blind 1 | high | Stale validation covered durable/transient snapshots but not physical scene, spawn, or registered-save identity. Patched candidate source guards for all boundary fields. |
| Blind 2 | low | `set_safe_boundary` still permits direct test/setup publication, but all production checkpoint and transition callers now use the transactional API. Reject: hardening test fixtures into a new transaction protocol exceeds the direct fix and is not an end-user path. |
| Blind 3 | false | `_write_atomic` validates and commits synchronously with notifications suppressed; no RunState mutation can occur between pre-write candidate validation and publication, so the post-commit revalidation cannot fail. |
| Blind 4 / Edge 1 | high | A crafted candidate could replace unrelated durable state or checkpoint snapshots while retaining a valid save. Patched reconstruction checks so only the intended boundary fields and transient reset may change. |
| Blind 5 | false | A failed arrival is intentionally loaded but not completed: the request returns acceptance, `transition_finished` is suppressed, and the prior recovery boundary remains registered, matching the frozen matrix. |
| Blind 6 | medium | Review identified unverified stale/tampered candidates, error signaling, no-state-change failure, and emission ordering. Patched focused tests; atomic stage coverage already exists in the save-migration suite. |
| Edge 2 | defer | A catastrophic failure of both normal commit rollback and all artifact-restoration I/O is a pre-existing storage-device failure outside this boundary transaction; registered state remains on the prior boundary and recovery artifacts are preserved when possible. |
| Edge 3 | false | The same candidate is validated before synchronous commit and cannot become stale before publication because the commit path emits no RunState or user signals with `announce = false`. |
| Verification 1 | medium | Transaction failures now assert `error_reported`, ensuring checkpoint and arrival failures remain user-visible. |
| Verification 2 | medium | `transition_finished` now snapshots the committed and registered destination boundary at signal time. |

## Verification

**Commands:**
- `Godot_v4.7.2-stable_win64_console.exe --headless --path . --editor --quit` -- expected: project imports without errors.
- `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/run_tests.gd` -- expected: all prior and new transactional boundary tests pass.

**Result:** Project import completed without errors. Test suite: 102 passed, 0 failed.
