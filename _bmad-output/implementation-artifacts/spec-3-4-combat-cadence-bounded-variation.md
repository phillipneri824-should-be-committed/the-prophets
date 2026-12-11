---
title: '3-4a Player Attack Cadence (split from 3-4 Combat Cadence and Bounded Variation)'
type: 'feature'
created: '2026-12-11'
status: 'done' # draft | ready-for-dev | in-progress | in-review | done
baseline_commit: 'f8349d9'
context:
  - '_bmad-output/implementation-artifacts/epic-3-context.md'
  - '_bmad-output/planning-artifacts/ux-epic-3-jonahs-storm.md'
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** Jonah's side-scroll attack is a single 0.2 s hit window with a 0.16 s cooldown and a 36 × 28 hit shape that reaches 42 px from origin. The storm design needs the 0.20 / 0.18 / 0.22 s cycle and a 1.5-tile reach (E3-S04-AC01, decision D4) before Demon telegraphs (deferred 3-4b) can be read.

**Approach:** Add a headless `PlayerAttackState` (STARTUP 0.20 s, ACTIVE 0.18 s, RECOVERY 0.22 s) and drive the side-scroll hit area from it. The hit area spans 24 px forward and is live only during ACTIVE. Movement is allowed during RECOVERY, and attack input is accepted only in IDLE.

## Boundaries & Constraints

**Always:**
- Side-scroll attack timing is 0.20 / 0.18 / 0.22 s (0.60 s cycle). Attack input is accepted only in IDLE. Movement is allowed in RECOVERY, and attack is not (D4).
- The hit zone spans 24 px (1.5 tiles) forward of Jonah's origin and is monitored only during ACTIVE.
- Keep `ATTACK_DURATION_SECONDS` and `ATTACK_COOLDOWN_SECONDS` unchanged. `top_down_player.gd` uses `ATTACK_DURATION_SECONDS` for the Epic 1/2 overworld, and `TargetState` uses the cooldown.
- Sailors stay `hit_inert`. Attacks pass through them with no damage and no reaction.
- Existing side-scroll behavior outside the attack (walk, jump, gravity, hit feedback, dialogue lock) is unchanged.

**Ask First:**
- Any change to the top-down attack or to `TargetState`.

**Never:**
- No Demon telegraph, Demon attacks, or HP pips (deferred 3-4b). No deck variation (deferred 3-4c).
- No knockback, screen shake, or hit-stop added.
- No changes to Checkpoints, SaveSchema, or wave data.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Attack press in IDLE | Attack pressed | STARTUP 0.20 s, then ACTIVE 0.18 s with the hit area live, then RECOVERY 0.22 s, then IDLE | N/A |
| Attack press mid-cycle | Attack pressed in STARTUP, ACTIVE, or RECOVERY | Ignored. No restart and no extra swing | N/A |
| Move during RECOVERY | Left or right held in RECOVERY | Jonah moves at 110 px/s | N/A |
| Jump during swing | Jump pressed in any phase | Jump proceeds, cadence continues | N/A |
| Sailor in hit zone | Attack ACTIVE overlaps a `hit_inert` sailor | No damage and no reaction | N/A |
| Hit area facing | Jonah faces left | Hit zone is 24 px to the left of origin | N/A |

</frozen-after-approval>

## Code Map

- `scripts/graybox_config.gd` -- Holds `ATTACK_DURATION_SECONDS` (shared with top-down) and `ATTACK_COOLDOWN_SECONDS` (TargetState). Add startup, active, recovery, and reach constants here.
- `scripts/actors/side_scroll_player.gd` -- Current attack: `_attack_timer` (L12, L63, L95-98, L129), `attack_area.monitoring` toggle, `_on_attack_area_body_entered` (L102). Replace the timer with `PlayerAttackState`. Movement and jump code (L53-60) stays.
- `scripts/actors/player_attack_state.gd` -- New. Headless state machine.
- `scenes/graybox/side_scroll_player.tscn` -- `AttackArea` at (24, -16) with `AttackShape` 36 × 28. Re-fit to a 24 px forward reach.
- `tests/test_player_attack_state.gd` -- New headless tests.
- `tests/run_tests.gd` -- Register the new test file.

## Tasks & Acceptance

**Execution:**
- [x] `scripts/graybox_config.gd` -- Add `ATTACK_STARTUP_SECONDS := 0.20`, `ATTACK_ACTIVE_SECONDS := 0.18`, `ATTACK_RECOVERY_SECONDS := 0.22`, `ATTACK_REACH_PX := 24.0`. Keep the existing constants. -- Single source for cadence values.
- [x] `scripts/actors/player_attack_state.gd` -- New RefCounted state machine with `request_attack() -> bool`, `advance(delta: float)`, `phase`, `hitbox_active() -> bool`, `can_move() -> bool`. Attack is accepted only in IDLE. -- Headless, testable cadence (D4).
- [x] `scripts/actors/side_scroll_player.gd` and `scenes/graybox/side_scroll_player.tscn` -- Drive `attack_area.monitoring` from `PlayerAttackState.hitbox_active()`. Fit `AttackShape` to the 24 px forward reach. Keep `_on_attack_area_body_entered`. -- Wires cadence into play.
- [x] `tests/test_player_attack_state.gd` -- Phase durations (0.20 / 0.18 / 0.22 s, within float tolerance), input ignored outside IDLE, hitbox live only during ACTIVE, movement allowed only in RECOVERY and IDLE. -- Cadence regression.
- [x] `tests/run_tests.gd` -- Register `res://tests/test_player_attack_state.gd`. -- Run inclusion.

**Acceptance Criteria:**
- Given an attack press in IDLE, when the swing runs, then STARTUP 0.20 s, ACTIVE 0.18 s, and RECOVERY 0.22 s play in order, the hit area is live only during ACTIVE, and Jonah can move but cannot attack during RECOVERY.
- Given an attack press during STARTUP, ACTIVE, or RECOVERY, when the press is handled, then no new swing starts.
- Given a `hit_inert` sailor overlapping the hit area during ACTIVE, when the swing lands, then the sailor takes no damage and reacts with no hop.
- Given the full headless suite, when `run_tests.gd` completes, then all prior tests and the new tests pass with 0 failed.

## Spec Change Log

## Design Notes

The 24 px reach replaces the current 36 × 28 `AttackShape`, which reaches 42 px from origin and is wider than the GDD target. The hit zone sits at `facing × 12` with width 24, so its front edge is at 24 px.

## Verification

**Commands:**
- `& "$HOME\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --script res://tests/run_tests.gd` -- expected: 0 failed.

**Manual checks (if no CLI):**
- Side-scroll arena: a swing feels like 0.6 s per cycle, and the hit zone matches the swing arc.

## Suggested Review Order

**Cadence state machine**

- Headless swing phases; attack accepted only in IDLE, hit area live only in ACTIVE
  [player_attack_state.gd:17](../../scripts/actors/player_attack_state.gd#L17)

- Facing lock and mid-swing cancel helpers added in review
  [player_attack_state.gd:42](../../scripts/actors/player_attack_state.gd#L42)

**Wiring into the side-scroll player**

- Control-lock cancels the swing so the hitbox cannot stay armed during dialogue
  [side_scroll_player.gd:53](../../scripts/actors/side_scroll_player.gd#L53)

- Facing locked during a swing; attack starts only when the state machine accepts it
  [side_scroll_player.gd:61](../../scripts/actors/side_scroll_player.gd#L61)

- One hit per target per swing, keyed by instance id
  [side_scroll_player.gd:100](../../scripts/actors/side_scroll_player.gd#L100)

**Config and scene**

- Cadence and reach constants; top-down and cooldown constants unchanged
  [graybox_config.gd:21](../../scripts/graybox_config.gd#L21)

- Hit area re-fit to 24 px forward (AttackArea x=12, shape 24 px)
  [side_scroll_player.tscn:10](../../scenes/graybox/side_scroll_player.tscn#L10)

**Verification**

- Cadence, cancel, facing lock, and scene-vs-reach regression tests
  [	est_player_attack_state.gd:1](../../tests/test_player_attack_state.gd#L1)
