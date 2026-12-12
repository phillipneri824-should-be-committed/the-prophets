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

**Problem:** Storm Demons with `attacks_enabled` stand still and immediately telegraph from idle (`target_actor.gd` requests attack whenever `DemonAttackState` is IDLE). That fails the 2026-12-12 GDD rule that Demons are hunters, not punching bags.

**Approach:** Add soft-awareness **Acquire** and grounded **Close** for attacks-enabled Demons. Outside soft-awareness they do not hunt or start a telegraph. Inside awareness, they move toward the player using walkable grounded routing around props and short gaps. Soft-awareness distance and close aggression are GrayboxConfig tuning dials (provisional common band 6–10 tiles). Gate far-range auto-telegraphs so Close must happen before Commit range. Full Acquire → Close → Telegraph → Commit → Recover orchestration is story **3-6**.

## Boundaries & Constraints

**Always:**
- Only `target_kind == "demon"` with `attacks_enabled == true` hunts. Epic 1 arena Demon (`attacks_enabled` false) stays a stationary proving target.
- Soft-awareness gates hunting. Outside range: no chase velocity toward the player and no new telegraph/`request_attack`.
- After Acquire, while beyond Commit range, the Demon Closes — it must not remain a permanent idle punching bag.
- Pathing baseline: walkable/grounded routing around props and short gaps only.
- Preserve list_push storm slide, restore-grace cancel of warnings, dialogue/control locks, Innocent `hit_inert` sailors, wave counts, Checkpoints, and non-gory defeat.
- Keep existing `DemonAttackState` warn/active/cooldown numbers unless 3-6 renames Recover mapping.

**Ask First:**
- Hardening soft-awareness or close-speed outside the provisional 6–10 tile / playtest dial bands into non-tunable constants.
- Navigation that rebuilds the ship deck collision model or adds a full navmesh dependency without a simpler CharacterBody2D experiment first.

**Never:**
- No jump, climb, fly, perch, or yardarm traversal in this story (type-specific later).
- No new Demon art types, telegraph redesign, HP tier changes, wave composition changes, or sailor/ship pressure AI.
- No RPG combat, combos, loot, or farming.
- Do not enable hunting on Innocents or `attacks_enabled == false` Demons.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Player outside soft-awareness | Attacks-enabled Demon active | No hunt move toward player; no new `request_attack` | N/A |
| Player enters soft-awareness beyond Commit range | Acquire triggers | Demon Closes toward player on grounded route | Blocked by walls/props → route around or stop at blocker without teleport |
| Player inside Commit range | Close complete enough to attack | May begin telegraph (interim) or wait for 3-6 orchestration — must not require standing forever out of range | Prefer: only `request_attack` when within Commit/lunge budget range |
| Arena Demon | `attacks_enabled` false | No hunt; existing interact/HP proving behavior unchanged | N/A |
| Restore grace / dialogue / control lock | Grace > 0 or controls blocked | Cancel/prevent new warnings; hunt should not shove the player during locks (match attack cancel policy) | Cancel attack state as today |
| List push | Storm deck `list_push` nonzero | Hunt move combines with list slide without launching Demons through the deck | Keep floor gravity pattern from `_apply_list_push` |
| Short gap / prop | Prop or short gap between Demon and player | Walkable route around prop / across short gap when possible | If blocked, do not leap; remain grounded |

</frozen-after-approval>

## Code Map

- `scripts/graybox_config.gd` — Add soft-awareness tiles/px, close speed, and Commit-range constants (tunable). `WORLD_TILE` is 16.0. Provisional: soft-awareness **6–10 tiles** `[ASSUMPTION]`.
- `scripts/actors/target_actor.gd` — Today: `_physics_process` only runs attack + list_push; IDLE always `request_attack()`. Add Acquire/Close hunt when `attacks_enabled`. Gate telegraphs until player is in Commit range (or hand that gate cleanly to 3-6 if split mid-impl — prefer gate here so hunt is playable alone).
- `scripts/actors/demon_attack_state.gd` — Keep as-is in 3-5 unless a tiny helper is needed; cadence orchestration is 3-6.
- `scripts/campaigns/jonah/ship_deck.gd` — Spawns Demons with `attacks_enabled` true; verify hunt works with wave spawns and world `collision_mask`.
- `tests/test_demon_attack_state.gd` — Existing attack-state tests must stay green.
- `tests/test_demon_acquire_close_hunt.gd` (new) — Headless or scene-backed tests for awareness gate, close motion, no-hunt on `attacks_enabled` false.
- `tests/run_tests.gd` — Register new tests.

## Tasks & Acceptance

**Execution:**
- [ ] `scripts/graybox_config.gd` — Soft-awareness, close-speed, Commit-range dials with documented provisional defaults. — Tuning without code edits each playtest.
- [ ] `scripts/actors/target_actor.gd` — Acquire/Close hunt for attacks-enabled Demons; no hunt/telegraph outside awareness; Close when beyond Commit range; preserve list_push + attack cancel locks. — Kill the punching-bag stance.
- [ ] Grounded routing experiment — CharacterBody2D move toward player with collision; walk around props / short gaps; no jump/climb/fly. — Match GDD pathing baseline.
- [ ] `tests/test_demon_acquire_close_hunt.gd` + `tests/run_tests.gd` — Awareness gate, close occurs, arena Demon unchanged, prior demon attack tests pass. — Regression net.
- [ ] Playtest seed on storm waves — Confirm Demons close instead of planted telegraphs from spawn. — Feel gate (values may change).

**Acceptance Criteria:**
- Given an attacks-enabled Demon outside soft-awareness, when the player stays outside, then it does not hunt or begin a telegraph.
- Given Acquire while beyond Commit range, when the frame loop runs, then the Demon Closes with grounded walkable routing rather than standing still.
- Given soft-awareness / close-speed dials, when values change within the authored bands, then hunt updates without changing waves, Checkpoints, or Innocent safety.
- Given `attacks_enabled` false, when the arena Demon runs, then prior proving behavior is unchanged.
- Given the headless suite, when `run_tests.gd` completes, then new and prior tests pass with 0 failed.

## Spec Change Log

## Design Notes

GDD source: `gdd.md` **Demon Combat Behavior (General Rules)** (updated 2026-12-12). Aggression is a dial. Jump/climb/fly are type-specific and out of scope. Storm crowding and sailor/ship pressure stay deferred. Playthrough can change every number.

## Verification

- [ ] Headless: new hunt tests + existing `test_demon_attack_state` / storm tests green
- [ ] Playtest: wipe/seed storm → Demons close on Jonah instead of planted spam telegraphs from far away
