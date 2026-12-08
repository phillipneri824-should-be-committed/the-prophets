---
title: 'E1-S03 Combat, Target Safety, and Puzzle Foundation'
type: 'feature'
created: '2026-12-07'
status: 'done'
baseline_commit: 'a396931b4f0ee53d977fb620742dece1a57581c9'
context:
  - '{project-root}/_bmad-output/implementation-artifacts/epic-1-context.md'
  - '{project-root}/_bmad-output/implementation-artifacts/spec-graybox-systems-proving-loop.md'
  - '{project-root}/_bmad-output/implementation-artifacts/spec-1-2-five-named-save-slots.md'
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** The graybox proves basic attack and recovery, but player health is 3, protection is 0.65 seconds, and there is no reusable local-puzzle hint or reset foundation for Epic 1.

**Approach:** Upgrade the graybox to an 8-HP combat/recovery baseline, provide exactly 1.5 seconds of post-hit protection, preserve harmless innocent and safe demon behavior, and add one disposable puzzle with penalty-free 30/60/90-second hint escalation and local-only reset.

## Boundaries & Constraints

**Always:**
- Standard harmful hits remove exactly 1 HP and begin 1.5 seconds of post-hit protection.
- Failure restores the checkpoint's local player, enemy, and puzzle state while durable run/slot progress survives.
- Innocents react without taking damage; demons lose readable HP and leave safely when defeated.
- Puzzle progress is local to the challenge; reset affects no slot, checkpoint identity, story flag, or durable item.
- Hints escalate from contextual, to directional, to explicit at 30/60/90 seconds, and can be requested immediately.
- Z/F attack, current movement dials, five-slot saves, and safe scene transitions remain compatible.

**Ask First:**
- Any change to 8 HP, 1.5-second protection, damage amount, hint thresholds, or durable/transient recovery boundary.

**Never:**
- Add combat upgrades, combos, loot, score pressure, RPG progression, or Jonah story content.
- Turn the puzzle into a quest, maze, or global-state reset.
- Regress five named slots, safe Continue, or current keyboard controls.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Protected damage | Hit player, then hit again before 1.5s | First hit removes 1 HP; protected hit is ignored | Exact timer expiry accepts the next hit |
| Failure | Player reaches 0 HP at a checkpoint | HP, demon, and puzzle state restore locally | Durable run/slot state remains unchanged |
| Innocent attack | Z/F hits innocent | Harmless reaction occurs; HP and target persist | No defeat path is exposed |
| Demon attack | Z/F hits demon repeatedly | Visible HP falls and safe defeat occurs at zero | One attack is rate-limited |
| Puzzle no progress | 30/60/90 seconds pass | Contextual, directional, then explicit hint becomes available | No moral, score, or progress penalty |
| Hint request | Player requests help early | Current allowed hint or next level is shown | Repeated request cannot skip irreversible content |
| Puzzle reset | Reset activated | Local puzzle arrangement restarts | Slot, checkpoint, durable progress, and HP outside local challenge remain stable |

</frozen-after-approval>

## Code Map

- `scripts/graybox_config.gd` -- shared HP, protection, attack, and hint timing constants.
- `scripts/autoload/run_state_logic.gd` -- fresh/recovered transient combat and local puzzle state.
- `scripts/actors/side_scroll_player.gd` -- damage, protection, recovery entry, and readable hit feedback.
- `scripts/actors/target_actor.gd` and `scripts/actors/target_state.gd` -- innocent/demon safety and defeat behavior.
- `scripts/challenges/` -- reusable local puzzle state, progress timer, hint escalation, and reset boundary.
- `scenes/graybox/side_scroll_arena.tscn` and `scenes/graybox/hud.tscn` -- disposable puzzle, hint controls, HP, and reset feedback.
- `tests/` -- exact protection timing, durable checkpoint overlay, target safety, hint timing/request, and reset isolation.
- `README.md` -- new HP, hint, and reset proving-loop instructions.

## Tasks & Acceptance

**Execution:**
- [x] `scripts/graybox_config.gd`, `scripts/autoload/run_state_logic.gd`, and `scripts/actors/side_scroll_player.gd` -- Centralize 8 HP and 1.5-second protection; restore local transient state after failure.
- [x] `scripts/actors/target_actor.gd` and `scripts/actors/target_state.gd` -- Preserve innocent immunity and safe demon defeat with readable feedback.
- [x] `scripts/challenges/` -- Add reusable puzzle progress, 30/60/90-second hint states, immediate hint request, and local-only reset.
- [x] `scenes/graybox/side_scroll_arena.tscn` and `scenes/graybox/hud.tscn` -- Add one short puzzle, hint controls/presentation, reset prompt, and current HP/protection feedback.
- [x] `tests/` -- Cover exact protection boundary, failure overlay, target safety, hint escalation/request, and reset isolation.
- [x] `README.md` -- Document the new combat and puzzle proving actions.

**Acceptance Criteria:**
- Given 8 HP, when standard harmful hits occur 1.5 seconds apart, then each accepted hit removes 1 HP and earlier hits do not remain stackable.
- Given a second hit during protection, when it reaches the player, then it causes no damage and no recovery state change.
- Given an innocent and demon, when attacked, then only the innocent reacts harmlessly and the demon alone takes damage and defeats safely.
- Given a failed arena challenge, when recovery runs, then HP, demon, and puzzle state return to their checkpoint values while durable save/slot progress survives.
- Given a local puzzle with no progress, when 30/60/90 seconds pass or help is requested, then the matching hint level appears without penalty.
- Given a puzzle reset, when activated, then only local puzzle state restarts.

## Spec Change Log

- 2026-12-07: Implemented and verified centralized 8-HP combat, exact 1.5-second protection, checkpoint-local combat/puzzle recovery, reusable 30/60/90 hints with local reset, graybox feedback, and 49 passing console tests.
- 2026-12-07: Adversarial review fixed defeated-demon reconstruction, pause-safe hint/reset controls, and overlapping relay interaction tracking. Final suite passes 52/52.

## Dev Agent Record

### Debug Log

- Followed red-green-refactor: added the new combat, puzzle, and recovery suites before implementation; the red run failed on the absent player-combat and puzzle foundations, then the full suite was brought green.
- Used the installed Godot 4.7.2 GUI executable for headless editor import and the matching console executable for the final full test run.

### Completion Notes

- Centralized the 8 HP baseline, exact one-HP standard damage, 1.5-second post-hit protection, and hint thresholds. Added a deterministic player combat state used by the arena actor and HUD.
- Added checkpoint-local transient snapshots so failure restores HP, demon HP, and puzzle state at the checkpoint while durable save, slot, and checkpoint metadata remain untouched.
- Preserved innocent immunity and demon-only damage/safe defeat, with actor state synchronized into the transient recovery overlay.
- Added a reusable three-relay local puzzle with 30/60/90-second no-progress hints, immediate H requests, visible progress, and an R reset that changes puzzle state only.
- Added arena/HUD controls and readable HP, protection, relay, target, hint, and recovery feedback without changing Z/F attack, movement, saves, viewport, or transitions.
- Added unit, integration, scene, input, save-boundary, and recovery coverage; final headless console result is 49 passed, 0 failed.

### File List

- `_bmad-output/implementation-artifacts/spec-1-3-combat-target-puzzle-foundation.md`
- `README.md`
- `project.godot`
- `scenes/graybox/hud.tscn`
- `scenes/graybox/side_scroll_arena.tscn`
- `scripts/actors/checkpoint.gd`
- `scripts/actors/danger_zone.gd`
- `scripts/actors/player_combat_state.gd`
- `scripts/actors/player_combat_state.gd.uid`
- `scripts/actors/side_scroll_player.gd`
- `scripts/actors/target_actor.gd`
- `scripts/autoload/run_state.gd`
- `scripts/autoload/run_state_logic.gd`
- `scripts/challenges/local_puzzle.gd`
- `scripts/challenges/local_puzzle.gd.uid`
- `scripts/challenges/puzzle_state.gd`
- `scripts/challenges/puzzle_state.gd.uid`
- `scripts/graybox_config.gd`
- `scripts/ui/graybox_hud.gd`
- `tests/run_tests.gd`
- `tests/test_combat_puzzle_flow.gd`
- `tests/test_combat_puzzle_flow.gd.uid`
- `tests/test_player_combat_state.gd`
- `tests/test_player_combat_state.gd.uid`
- `tests/test_project_contract.gd`
- `tests/test_puzzle_state.gd`
- `tests/test_puzzle_state.gd.uid`
- `tests/test_run_state.gd`

## Design Notes

Keep the challenge reusable by separating hint eligibility and resettable puzzle state from scene art. The disposable puzzle should teach one simple interaction in one or two minutes; it is evidence for the foundation, not campaign content.

## Verification

**Commands:**
- `Godot_v4.7.2-stable_win64.exe --headless --path . --editor --quit` -- expected: project imports without errors.
- `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/run_tests.gd` -- expected: all combat, protection, recovery, puzzle, save, input, and UI tests pass.

**Manual checks:**
- Start a named-slot run, verify 8 HP, take rapid and spaced hits, recover after failure, attack innocent and demon, complete/request/reset the puzzle, and Continue after the safe boundary.

## Suggested Review Order

**Combat contract**

- Start with the centralized 8 HP, one-HP damage, and 1.5-second protection values.
  [`graybox_config.gd:6`](../../scripts/graybox_config.gd#L6)

- Review exact timer-boundary behavior and protected-hit immutability.
  [`player_combat_state.gd:12`](../../scripts/actors/player_combat_state.gd#L12)

**Checkpoint recovery and targets**

- Follow checkpoint snapshots into local failure recovery.
  [`run_state.gd:75`](../../scripts/autoload/run_state.gd#L75)

- Verify zero-HP demons reconstruct as finalized, non-colliding actors.
  [`target_actor.gd:76`](../../scripts/actors/target_actor.gd#L76)

**Puzzle and hint boundary**

- Review the 30/60/90 escalation and immediate penalty-free requests.
  [`puzzle_state.gd:19`](../../scripts/challenges/puzzle_state.gd#L19)

- Confirm H/R cannot mutate local state while paused or mapped.
  [`graybox_hud.gd:120`](../../scripts/ui/graybox_hud.gd#L120)

**Regression evidence**

- Check the exact 1.5-second acceptance boundary.
  [`test_player_combat_state.gd:14`](../../tests/test_player_combat_state.gd#L14)

- Verify no-progress hint thresholds without skipped content.
  [`test_puzzle_state.gd:6`](../../tests/test_puzzle_state.gd#L6)

- Finish with reconstructed demon, pause, and overlapping-relay scene cases.
  [`test_combat_puzzle_flow.gd:81`](../../tests/test_combat_puzzle_flow.gd#L81)
