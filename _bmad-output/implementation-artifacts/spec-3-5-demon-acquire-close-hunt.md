---
title: '3-5 Demon Acquire and Close Hunt'
type: 'feature'
created: '2026-12-12'
status: 'ready-for-dev' # draft | ready-for-dev | in-progress | in-review | done
baseline_commit: '3a6a5dd'
context:
  - '_bmad-output/implementation-artifacts/epic-3-context.md'
  - '_bmad-output/planning-artifacts/gdds/gdd-the-prophets-2026-12-05/gdd.md'
  - '_bmad-output/planning-artifacts/gdds/gdd-the-prophets-2026-12-05/decision-log.md'
  - '_bmad-output/planning-artifacts/ux-epic-3-jonahs-storm.md'
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** Storm Demons with `attacks_enabled` stand still and wind up attacks from wherever they spawned. Kids can walk up and farm them like punching bags. That fails the GDD rule that Demons should hunt.

**Approach (plain English):** When Jonah gets close enough that a Demon “notices” him (soft-awareness), it walks toward him on the deck. It only starts its gold-ring wind-up when it is within **Commit range** (same ballpark as the 2-tile lunge). Far away and unnoticed = waiting is fine. Noticed but still far = it must walk, not plant and spam rings. Story **3-6** later wraps that into the full attack rhythm machine; **this story owns chase + the “don’t wind up from across the ship” gate.**

## Boundaries & Constraints

**Always:**
- Only storm-style Demons with `attacks_enabled == true` hunt. The Epic 1 arena Demon stays a stationary practice dummy.
- Soft-awareness: outside it → no chase, no new wind-up. Inside it and still beyond Commit range → walk toward Jonah.
- Provisional dials (playtest can change): soft-awareness **8 tiles** default inside a **6–10 tile** band; **close-aggression** = how fast it closes; Commit range **2 tiles** (center-to-center), matching the common lunge budget. Soft-awareness must stay ≥ Commit range.
- One movement pass with the storm tilt slide: chase speed + `list_push`, then a single `move_and_slide` (do not let list_push wipe chase).
- If Jonah leaves soft-awareness while being chased, stop chase and go back to waiting (simple drop is fine; hysteresis can come later if flicker shows up in playtest).
- If blocked by cargo/props with no walk-around, stop moving but stay Acquired — do not jump or teleport. A short stuck timeout before giving up is fine.
- Preserve restore-grace / dialogue / control locks (cancel wind-ups; do not shove Jonah while locked), sailors as Innocents, waves, Checkpoints, non-gory defeat.

**Ask First:**
- Locking soft-awareness / close-aggression / Commit range into non-tunable constants before playtest.
- Adding a full navmesh or rebuilding ship collision just for this experiment (prefer simple CharacterBody2D first).

**Never:**
- No jump, climb, fly, perch, or yardarm traversal.
- No new Demon art types, telegraph redesign, HP/wave changes, or sailor/ship pressure AI.
- No hunting on Innocents or `attacks_enabled == false` Demons.
- Do not build the full Acquire→…→Recover state machine here — that is **3-6**.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Jonah far away (outside soft-awareness) | Attacks-enabled Demon | Waits; no chase; no new wind-up. Idle-at-distance is OK | N/A |
| Jonah enters soft-awareness, still beyond Commit range | Acquire | Walks toward Jonah on the deck | Blocked → walk around or stop; never leap |
| Jonah within Commit range (≤ 2 tiles) | Close done | May `request_attack` / start gold ring only while still in Commit range | Do not wind up outside Commit range |
| Jonah already in Commit range when noticed | Soft-awareness enter | Skip long Close; may wind up immediately | N/A |
| Jonah leaves soft-awareness mid-chase | Was Closing | Stop chase; return to waiting | N/A |
| Arena Demon | `attacks_enabled` false | No hunt; old proving behavior | N/A |
| Restore grace / dialogue / control lock | Grace or lock on | Cancel wind-up; zero chase shove | Match today’s attack cancel |
| Storm list slide | `list_push` nonzero | Chase + slide in one `move_and_slide` | Keep floor gravity pattern |
| Short gap / prop | Obstacle between Demon and Jonah | Walk around / cross short floor gap if possible | If blocked, stay grounded; no leap |

</frozen-after-approval>

## Code Map

- `scripts/graybox_config.gd` — Soft-awareness (default 8 tiles / 128 px), close-aggression speed, Commit range (2 tiles / 32 px). `WORLD_TILE` is 16.0.
- `scripts/actors/target_actor.gd` — Own: hunt motion + Commit-range gate on `request_attack`. Do not leave IDLE-always-attack for far Demons. Merge chase with `list_push` in one physics pass.
- `scripts/actors/demon_attack_state.gd` — Leave timings alone; 3-6 owns orchestration.
- `scripts/campaigns/jonah/ship_deck.gd` — Confirm wave Demons (`attacks_enabled` true) chase with world collision.
- `tests/test_demon_acquire_close_hunt.gd` (new) — Awareness gate, chase when far, wind-up only in Commit range, arena Demon unchanged.
- `tests/test_demon_attack_state.gd` — Stay green.
- `tests/run_tests.gd` — Register new tests.

## Tasks & Acceptance

**Execution:**
- [ ] `graybox_config.gd` — Soft-awareness, close-aggression, Commit-range dials with the defaults above.
- [ ] `target_actor.gd` — Chase when aware + beyond Commit range; wind up only in Commit range; one physics pass with `list_push`; stop chase when awareness drops or controls lock.
- [ ] Grounded walk experiment — collide with props; no jump/climb/fly.
- [ ] Tests + `run_tests.gd` — Awareness, chase, Commit-range gate, arena unchanged, prior demon tests green.
- [ ] Playtest storm seed — Demons walk in instead of planting gold rings from spawn.

**Acceptance Criteria:**
- Given an attacks-enabled Demon outside soft-awareness, when Jonah stays outside, then it does not hunt or begin a telegraph.
- Given Acquire while beyond Commit range, when the loop runs, then the Demon Closes on the ground rather than standing still.
- Given Jonah within Commit range, when a wind-up starts, then distance is ≤ Commit range (2 tiles provisional).
- Given soft-awareness / close-aggression dials, when values change in band, then hunt updates without changing waves, Checkpoints, or Innocent safety.
- Given `attacks_enabled` false, when the arena Demon runs, then proving behavior is unchanged.
- Given the headless suite, when `run_tests.gd` completes, then 0 failed.

## Design Notes

Waiting far away before Jonah is noticed is intentional — that is not the “punching bag” failure. The failure is: noticed (or in fight) and still planted winding up from across the deck. Numbers are experimental; playthrough wins.
