---
title: '3-6 Demon Behavior Cadence Loop'
type: 'feature'
created: '2026-12-12'
status: 'ready-for-dev' # draft | ready-for-dev | in-progress | in-review | done
baseline_commit: '3a6a5dd'
context:
  - '_bmad-output/implementation-artifacts/epic-3-context.md'
  - '_bmad-output/implementation-artifacts/spec-3-5-demon-acquire-close-hunt.md'
  - '_bmad-output/planning-artifacts/gdds/gdd-the-prophets-2026-12-05/gdd.md'
  - '_bmad-output/planning-artifacts/gdds/gdd-the-prophets-2026-12-05/decision-log.md'
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** Even after 3-5 adds hunt, combat behavior is still split between ad-hoc movement and a freestanding `DemonAttackState` that was designed as IDLE → WARNING → ACTIVE → COOLDOWN. The GDD wants one universal cadence — **Acquire → Close → Telegraph → Commit → Recover** — with type-skinned Close/Telegraph/Commit later, without freezing the roster to one Demon design.

**Approach:** Add a headless behavior/orchestration layer (name open: e.g. `DemonBehaviorState`) that drives Acquire → Close → existing `DemonAttackState` as Telegraph/Commit → Recover (map COOLDOWN / remaining 1.2–1.6 s cadence). Wire `target_actor.gd` through that loop for `attacks_enabled` Demons. Keep Close/Telegraph/Commit skin hooks minimal (parameters or stub methods) so future Demon types can vary without a second fairness model. Depends on **3-5** hunt/pathing landing first (or land both on one branch only if 3-5 ACs are already satisfied).

## Boundaries & Constraints

**Always:**
- Universal cadence for attacks-enabled Demons: Acquire → Close → Telegraph → Commit → Recover.
- Telegraph uses existing **0.6–0.8 s** warn + gold ring readability bar; common Commit stays ≤ **2 tile** lunge budget and existing active window; Recover waits out the remaining common cadence (**1.2–1.6 s** attack spacing via current warn+active+cooldown totals unless dials change).
- Type openness: do not hardcode a single attack animation as the forever law; placeholder art may remain, but the loop must allow type-specific Close/Telegraph/Commit skins later.
- Preserve Innocent safety, restore-grace warning cancel, dialogue/control locks, list_push, wave/Checkpoint invariants, non-gory defeat.
- Arena `attacks_enabled` false Demons stay outside this loop.

**Ask First:**
- Replacing `DemonAttackState` wholesale instead of composing it under the behavior loop.
- Shipping a second Demon art type or new telegraph VFX language in this story (framework hooks only unless playtest blocks readability).

**Never:**
- No jump/climb/fly/perch implementation.
- No storm-wave crowding redesign, sailor/ship pressure AI, or HP tier rebalance.
- No RPG systems, combos, loot, or farming.
- Do not break 3-5 soft-awareness gating or grounded pathing baseline.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Outside soft-awareness | Behavior loop running | Stays pre-Acquire / no Telegraph | N/A |
| Acquire → Close | Player beyond Commit range | Close phase; no Telegraph until Commit range | Pathing from 3-5 |
| Close → Telegraph | Player in Commit range | WARNING 0.6–0.8 s; ring readable | Cancel on grace/dialogue/lock |
| Telegraph → Commit | Warning completes | ACTIVE hit window; contact rules unchanged | One hit flag per attack as today |
| Commit → Recover | Active ends | Recover/COOLDOWN until cadence elapses; then Acquire/Close again | No permanent IDLE telegraph spam |
| Player hit during loop | Stagger 0.15 s common | Short stagger; no combos; loop resumes fairly | Match existing stagger if present / do not invent combos |
| Headless | Phase script advances | Phase order and gating asserted without Godot scene art | N/A |

</frozen-after-approval>

## Code Map

- `scripts/actors/demon_behavior_state.gd` (new, preferred) — Headless Acquire → Close → Telegraph → Commit → Recover orchestration; compose `DemonAttackState` for Telegraph/Commit/Recover timings.
- `scripts/actors/demon_attack_state.gd` — Keep WARNING/ACTIVE/COOLDOWN math; may expose helpers for Recover remaining time.
- `scripts/actors/target_actor.gd` — Drive hunt + attack through behavior loop instead of IDLE-always-`request_attack`.
- `scripts/graybox_config.gd` — Shared dials from 3-5; document cadence totals vs GDD 1.2–1.6 s spacing.
- `tests/test_demon_behavior_state.gd` (new) — Phase order, awareness gate, Commit-range gate, Recover before re-Acquire.
- `tests/test_demon_acquire_close_hunt.gd` / `tests/test_demon_attack_state.gd` — Stay green.
- `tests/run_tests.gd` — Register new file.

## Tasks & Acceptance

**Execution:**
- [ ] Headless `DemonBehaviorState` (or equivalent) — Acquire → Close → Telegraph → Commit → Recover composing `DemonAttackState`. — GDD cadence.
- [ ] Wire `target_actor.gd` — attacks-enabled Demons use the loop; no permanent idle telegraph stance. — Playable hunters.
- [ ] Minimal type-skin hooks — parameters/stubs for Close/Telegraph/Commit without new art types. — Roster stays open.
- [ ] Tests — behavior phase coverage + prior demon/hunt/storm tests green; register in `run_tests.gd`. — Regression.
- [ ] Playtest — storm waves: acquire, close, readable telegraph, commit, recover, re-hunt. — Feel gate; numbers may change.

**Acceptance Criteria:**
- Given an attacks-enabled Demon, when combat runs, then it follows Acquire → Close → Telegraph → Commit → Recover rather than telegraphing from permanent idle.
- Given Close has reached Commit range, when it attacks, then existing 0.6–0.8 s warning and common Commit/Recover cadence still apply with a readable gold ring.
- Given headless behavior tests, when the suite runs, then phase transitions and awareness/Commit gating are covered without jump/climb/fly.
- Given the full headless suite, when `run_tests.gd` completes, then 0 failed.

## Spec Change Log

## Design Notes

Depends on 3-5 for hunt/pathing. GDD: type-fitting production tells can come later; this story locks the loop, not the full art roster. Playthrough is the real test — any phase timing may change.

## Verification

- [ ] Headless behavior + attack + hunt tests green
- [ ] Playtest: Demons hunt, telegraph in Commit range, recover, hunt again
