---
title: '3-6 Demon Behavior Cadence Loop'
type: 'feature'
created: '2026-12-12'
status: 'backlog' # draft | ready-for-dev | in-progress | in-review | done — stays backlog until 3-5 is done
baseline_commit: '3a6a5dd'
depends_on: '3-5-demon-acquire-close-hunt'
context:
  - '_bmad-output/implementation-artifacts/epic-3-context.md'
  - '_bmad-output/implementation-artifacts/spec-3-5-demon-acquire-close-hunt.md'
  - '_bmad-output/planning-artifacts/gdds/gdd-the-prophets-2026-12-05/gdd.md'
  - '_bmad-output/planning-artifacts/gdds/gdd-the-prophets-2026-12-05/decision-log.md'
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** After 3-5, Demons can chase and only wind up up close, but the brain is still two half-systems: ad-hoc walk + a freestanding attack timer that was built as IDLE → WARNING → ACTIVE → COOLDOWN. The GDD wants one readable loop: notice → walk up → wind up → hit → pause → repeat.

**Approach (plain English):** Add a small headless “behavior loop” (e.g. `DemonBehaviorState`) that runs **Acquire → Close → Telegraph → Commit → Recover**, and plugs the existing gold-ring/`DemonAttackState` in as Telegraph/Commit/Recover. When wind-up starts, **stop or strongly cap chase** so the ring stays readable. Do this **after 3-5 is done**; retarget `baseline_commit` to the 3-5 merge SHA when creating the ready-for-dev story checkout.

## Boundaries & Constraints

**Always:**
- Attacks-enabled Demons only; arena dummy stays out.
- Keep 3-5 soft-awareness, Commit range (2 tiles provisional), grounded chase, and list_push merge.
- Telegraph = existing **0.6–0.8 s** warn + gold ring; Commit = existing active hit window + ≤ **2 tile** lunge budget.
- Recover = today’s COOLDOWN / warn+active+cooldown total. Live timings are about **1.58–1.78 s** end-to-end; the GDD’s older **1.2–1.6 s** band is a feel target to retune in playtest, not a hard fail if current numbers stay until then.
- On Telegraph enter: freeze or cap Close velocity so the ring is readable.
- Type hooks stay stubs/parameters only — no second Demon art type required.
- Common-Demon **0.15 s** hit stagger: **deferred** unless it already exists; do not invent combos. Track as follow-up if still missing after this story.

**Ask First:**
- Throwing away `DemonAttackState` instead of composing it under the loop.
- Shipping new Demon art / telegraph language in this story.

**Never:**
- No jump/climb/fly/perch.
- No wave crowding, sailor/ship pressure AI, or HP rebalance.
- Do not undo 3-5 awareness / Commit-range gates.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Outside soft-awareness | Loop running | Waiting; no Telegraph | N/A |
| Acquire → Close | Beyond Commit range | Close; no Telegraph | Pathing from 3-5 |
| Close → Telegraph | In Commit range | WARNING 0.6–0.8 s; chase frozen/capped; ring readable | Cancel on grace/dialogue/lock |
| Player leaves Commit range during WARNING | Mid-Telegraph | Cancel to Close or Recover (pick one and test it) | No unfair hit into empty space |
| Telegraph → Commit | Warning done | ACTIVE hit window as today | One hit flag per attack |
| Commit → Recover | Active done | Wait out Recover; then Acquire/Close again | No IDLE spam wind-ups |
| Grace ends, Jonah still in awareness | After lock | Resume Close (or Telegraph if already in Commit range) | No instant spam burst |
| Headless | Advance phases | Order + gates asserted without art | N/A |

</frozen-after-approval>

## Code Map

- `scripts/actors/demon_behavior_state.gd` (new) — Acquire → Close → Telegraph → Commit → Recover; compose `DemonAttackState`.
- `scripts/actors/demon_attack_state.gd` — Keep math; helpers for Recover remaining if useful.
- `scripts/actors/target_actor.gd` — Drive through the behavior loop (3-6 owns this rewrite of attack orchestration).
- `scripts/graybox_config.gd` — Document live cadence total vs GDD feel band.
- `tests/test_demon_behavior_state.gd` (new) — Phase order, awareness gate, Commit-range gate, Recover before re-hunt.
- Prior hunt/attack/storm tests — Stay green.
- `tests/run_tests.gd` — Register new file.

## Tasks & Acceptance

**Execution:**
- [ ] Confirm 3-5 is done; update `baseline_commit` / sprint status to `ready-for-dev`.
- [ ] Headless behavior loop composing `DemonAttackState`.
- [ ] Wire `target_actor.gd`; freeze/cap chase during Telegraph.
- [ ] Minimal type-skin stubs; no new art required.
- [ ] Tests + playtest: notice → walk → ring → hit → pause → hunt again.

**Acceptance Criteria:**
- Given an attacks-enabled Demon, when combat runs, then it follows Acquire → Close → Telegraph → Commit → Recover rather than planting wind-ups from idle.
- Given Close has reached Commit range, when it attacks, then existing warn/Commit timings apply and the gold ring stays readable (chase frozen or capped in Telegraph).
- Given headless behavior tests, when the suite runs, then phase transitions and awareness/Commit gating are covered without jump/climb/fly.
- Given the full headless suite, when `run_tests.gd` completes, then 0 failed.

## Design Notes

Depends on 3-5. Playthrough can retune the 1.2–1.6 s feel band against live ~1.58–1.78 s totals. Stagger is deferred if still missing.
