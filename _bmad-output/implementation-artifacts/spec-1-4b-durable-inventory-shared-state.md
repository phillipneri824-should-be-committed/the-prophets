---
title: 'E1-S04-B Durable Inventory and Shared-State Protection'
type: 'feature'
created: '2026-12-07'
status: 'done'
baseline_commit: '31b858e3b9b04cc34f9ba41ac108fac8aa80bcb7'
context:
  - '{project-root}/_bmad-output/implementation-artifacts/epic-1-context.md'
  - '{project-root}/_bmad-output/implementation-artifacts/spec-1-4a-synthetic-campaign-shared-state.md'
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** The synthetic Campaign proves named-slot identity and completion, but lacks a durable inventory/reward contract. Optional capacity could consume space needed by story-critical items, and Checkpoint recovery lacks coverage for newly earned progress.

**Approach:** Add a data-driven durable-state foundation, separate optional inventory from protected keys, persist rewards, flags, and Reply Memory, and prove a no-reward synthetic completion path. Make durable writes transactional so failed saves restore live state.

## Boundaries & Constraints

**Always:**
- Optional inventory has finite capacity; a full bag cannot reject a registered required key.
- Keys, optional items, trophies, flags, replies, and rewards are durable shared state.
- Checkpoint failure restores only transient challenge state.
- Durable operations are idempotent, validate save shape, preserve other slots, and roll back failed writes.
- Synthetic completion remains viable with zero optional items or rewards.

**Ask First:**
- Any save-schema version, migration/re-homing, visual production, or whole-map rule change.

**Never:**
- Make optional content required for completion.
- Store transient state durably or rewind durable progress during recovery.
- Implement migration, cloud saves, Jonah production, non-test map behavior, or crafting.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Full bag + key | Optional capacity is full; acquire a registered key | Protected key persists; optional items are unchanged | Unknown IDs and class mismatches make no change |
| Optional overflow | Duplicate or extra optional item/reward is earned | First award persists; duplicate is idempotent and overflow is refused | Live state stays unchanged on refusal |
| Failed durable write | Item, flag, reply, or reward mutation cannot save | Previous live and disk state survive | Report the write failure |
| Checkpoint failure | Durable progress exists; local challenge state fails | HP/enemies/puzzle revert; items, flags, replies, and rewards survive | Recovery ignores optional capacity |
| No-reward baseline | Key and arena are earned; optional state is empty | Stable Campaign completion succeeds | Missing key cannot complete |

</frozen-after-approval>

## Code Map

- `scripts/data/item_registry.gd` -- optional/key/trophy definitions and capacity.
- `scripts/autoload/run_state_logic.gd` -- pure durable normalization, acquisition, recording, and recovery.
- `scripts/autoload/run_state.gd`, `scripts/autoload/save_service.gd` -- live state, transactional saves, and completion prerequisite.
- `scripts/autoload/save_schema.gd` -- current-schema durable validation/defaults.
- `scripts/actors/durable_pickup.gd`, `scenes/graybox/top_down_town.tscn` -- synthetic acquisition fixtures.
- `scripts/ui/graybox_hud.gd`, `tests/`, `README.md` -- visible proof, regressions, and instructions.

## Tasks & Acceptance

**Execution:**
- [x] `scripts/data/item_registry.gd` -- Add registry-owned definitions and capacity.
- [x] `scripts/autoload/run_state_logic.gd` -- Add durable normalization, idempotent acquisition, recording, and recovery.
- [x] `scripts/autoload/run_state.gd`, `scripts/autoload/save_service.gd` -- Add transactional mutations and key-gated completion.
- [x] `scripts/autoload/save_schema.gd` -- Validate optional/key/reward/flag/reply shape.
- [x] `scripts/actors/durable_pickup.gd`, `scenes/graybox/top_down_town.tscn`, `scripts/ui/graybox_hud.gd` -- Integrate synthetic keyboard acquisition and diagnostics.
- [x] `tests/` -- Prove full-bag keys, no-reward completion, invalid/duplicate behavior, rollback, recovery, and Continue round trips.
- [x] `README.md` -- Document the proving loop and remove the obsolete deferred limitation.

**Acceptance Criteria:**
- Given a full optional bag, when a required key is acquired, then protected inventory persists without changing optional capacity.
- Given saved durable progress, when its named slot Continues, then all values round-trip without touching neighbors.
- Given durable progress and failed challenge state, when recovery runs, then only transient state rolls back.
- Given the required synthetic key and arena visit but no optional reward, when completion runs, then it is valid and safely resumable.

## Spec Change Log

## Design Notes

Classify from registry metadata, never display names, scene nodes, or order. Required keys bypass the optional cap. Trophies live in durable rewards rather than bag capacity, so persistence does not make optional content a progression resource.

## Verification

**Commands:**
- `Godot_v4.7.2-stable_win64.exe --headless --path . --editor --quit` -- expected: clean import.
- `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/run_tests.gd` -- expected: full suite passes.

## Suggested Review Order

**Durable-state contract**

- Start with registry-owned classes and the protected optional-capacity boundary.
  [`item_registry.gd:4`](../../scripts/data/item_registry.gd#L4)

- Follow acquisition, reward, flag, and Reply Memory mutation semantics.
  [`run_state_logic.gd:40`](../../scripts/autoload/run_state_logic.gd#L40)

**Persistence boundary**

- Inspect current-schema normalization and strict saved-state classification.
  [`save_schema.gd:198`](../../scripts/autoload/save_schema.gd#L198)

- Verify one-shot spawns are separated from durable Safe Resume Point storage.
  [`run_state.gd:139`](../../scripts/autoload/run_state.gd#L139)

- Confirm failed durable writes roll live mutations back atomically.
  [`save_service.gd:388`](../../scripts/autoload/save_service.gd#L388)

**Synthetic campaign proof**

- See the optional fixtures and required-key completion route.
  [`top_down_town.tscn:134`](../../scenes/graybox/top_down_town.tscn#L134)

- Verify acquisition remains shared and keyboard-driven.
  [`durable_pickup.gd:10`](../../scripts/actors/durable_pickup.gd#L10)

**Regression evidence**

- Review full-bag, no-space, and protected-key edge coverage.
  [`test_durable_state.gd:8`](../../tests/test_durable_state.gd#L8)

- Finish with post-Continue and post-recovery named-slot persistence.
  [`test_durable_state.gd:158`](../../tests/test_durable_state.gd#L158)
