---
title: 'E1-S04-B Whole-Map Guidance and Unsafe-State Restriction'
type: 'feature'
created: '2026-12-07'
status: 'done'
baseline_commit: '0efcae3'
context:
  - '{project-root}/_bmad-output/implementation-artifacts/epic-1-context.md'
  - '{project-root}/_bmad-output/implementation-artifacts/spec-1-4a-synthetic-campaign-shared-state.md'
  - '{project-root}/_bmad-output/planning-artifacts/prds/prd-the-prophets-2026-12-05/prd.md'
  - '{project-root}/_bmad-output/planning-artifacts/gdds/gdd-the-prophets-2026-12-05/gdd.md'
---

## Intent

Replace the placeholder map with a useful paused whole-map proof for the
synthetic Campaign. The map must communicate current location, registered
sites/markers, the Active Gate, and a legend using text and shape notation, not
color alone. `M` is available only in the safe top-down state and must reject
adventure, pause, dialogue, modal, interaction, and transition states without
damaging any run state.

## Boundaries

**Always**

- Opening a valid map freezes the active world and closing it restores free play.
- The map shows current location, every synthetic route site, marker meaning,
  the Active Gate, and explicit no-fast-travel guidance.
- Availability is decided by one safety policy consumed by input and direct HUD
  calls; unsafe requests show a brief child-readable rejection.
- Opening or rejecting the map does not call save, transition, scene, dialogue,
  selected-slot, or durable/transient mutation APIs.
- Existing `M`, `Esc`, arena, title, slot, completion, and puzzle controls remain
  compatible.

**Never**

- Open from the side-scroll arena, while paused, during dialogue/modal or active
  top-down interaction, or during a transition.
- Add fast travel, Jonah story/content, migration/re-homing, rewards, production
  art, gamepad controls, or a second campaign.

## I/O and Edge-Case Matrix

| Scenario | Input / State | Expected Behavior |
|----------|--------------|-------------------|
| Safe map | `M` in top-down town | Pause world; show current Town, Town/Arena sites, Active Gate, non-color legend |
| Close map | `M` or `Esc` with map open | Hide map and resume the same scene without save/transition |
| Unsafe scene | `M` in arena | Refuse; show safe message; keep scene and state unchanged |
| Blocking UI | `M` during pause, dialogue, modal, or interaction | Refuse without closing/changing the blocker or dialogue |
| Transition | `M` while transition service is busy | Refuse; preserve transition and run state |
| Repeated request | Reopen after a normal close | Same guidance, no slot/save/scene drift |

## Code Map

- `scripts/data/campaign_registry.gd` -- synthetic sites and route guidance data.
- `scripts/ui/map_safety.gd` -- deterministic whole-map availability policy.
- `scripts/ui/graybox_hud.gd` and `scenes/graybox/hud.tscn` -- open/reject,
  pause-safe presentation, and accessible map content.
- `tests/test_map_safety.gd` -- policy, scene, preservation, input, and
  no-fast-travel regressions.
- `README.md` -- whole-map guidance proof and state restrictions.

## Tasks

- [x] Add synthetic Campaign map metadata and a deterministic safety policy.
- [x] Replace the text stub with rendered whole-map guidance and non-color legend.
- [x] Route keyboard and direct requests through rejection-safe behavior.
- [x] Prove all blockers and state preservation with automated tests.
- [x] Run Godot 4.7.2 import and the full headless suite.

## Acceptance

- The safe-town map clearly identifies `[YOU]`, both named sites, `[GATE]`, and
  a shape/text legend while the world remains paused.
- Arena and every unsafe UI/interactor/transition request are rejected without
  changing save, scene, dialogue/transient data, or selected-slot identity.
- The map has no fast travel and requires only the existing `M`/`Esc` keyboard
  controls.

### Review Findings

- [x] [Review][Patch] Map close released pause ownership it did not own
  [scripts/ui/graybox_hud.gd:99]
- [x] [Review][Patch] Unsafe-state blockers were not connected to a real
  top-down interaction [scripts/ui/graybox_hud.gd:111]

## Spec Change Log

- 2026-12-07: Implemented the synthetic whole-map view, safe top-down
  availability policy, real interaction locking, no-save/no-state-mutation
  rejection behavior, and accessible route legend. Adversarial review fixed
  pause ownership and actual interaction-state wiring. Final suite passes
  70/70.
