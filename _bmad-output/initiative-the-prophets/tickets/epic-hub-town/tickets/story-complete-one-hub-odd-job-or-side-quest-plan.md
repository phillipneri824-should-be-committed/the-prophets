---
title: 'Complete one hub odd-job or side-quest'
type: feature
ticket: '3'
created: '2026-12-01'
status: built
baseline_revision: '173fa69265da29241a88adc337267b3414c3fe79'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context: []
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** Towns have talkable NPCs but no small odd-job—nothing to accept, finish once, and leave without feeling like an open-world quest dump.

**Approach:** Hang one short hub-weight job off Harbor Friend dialogue (accept → clear in-hub objective → done signal); cancel/leave/overworld exit abandons; completion is once per town visit and never gates map or adventure exit.

## Boundaries & Constraints

**Always:**
- Odd-job is offered via the existing hub NPC conversation (story 2)
- Objective is clear, short, and hub-local (not a campaign chapter)
- Job can be started, soft-fail canceled/abandoned, and completed once per town visit
- Completing shows a clear done signal
- Overworld return and adventure onward exit stay available whether the job is idle, active, or done
- Preserve overworld↔town loop, autosave, and conversation trees from stories 1–2

**Never:**
- Equipment / upgrade systems (story 2.4 / ticket 4)
- Quest log UI, reputation meter, or open-world quest board
- Persisting active or completed job state in SaveGame / autosave payload
- Jonah story deeds or multi-job content packs
- Breaking portals, gate arrow, Continue, or NPC unharmable contract

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Offer + accept | Talk to Harbor Friend; choose accept | Job becomes active; objective prompt/hint is clear | Decline / Leave → idle, free explore |
| Complete | Job active; finish hub objective | Clear done signal; job marked completed for this visit; cannot re-accept until re-enter | Objective while idle → no-op |
| Cancel talk | Esc / Leave mid-offer dialogue | Dialogue closes; job stays idle | — |
| Abandon | Leave town (overworld or adventure) with job active | Scene change abandons job; portals still work | — |
| Resume | Continue into town mid prior visit | Free explore; no restored mid-job (runtime-only state) | — |
| Re-offer | Job already completed this visit | Dialogue does not re-accept; lore/hello still OK | — |

</frozen-after-approval>

## Code Map

- `game/data/harbor_friend_dialogue.json` — extend greeting with accept/decline odd-job branch + optional “already helped” / idle lines; keep existing lore/hello paths.
- `game/scripts/dialogue_ui.gd` + `dialogue_tree_loader.gd` — today choices only have `label`/`next`. Add optional choice `action` string fired on press (before navigate), or emit a signal with the action so hub/NPC can start/complete bookkeeping. Keep Esc/Leave cancel unchanged.
- `game/scripts/npc.gd` — `get_dialogue_tree()` always loads static JSON; for state-aware start node / filtered choices, either patch tree in NPC/hub before `open_dialogue`, or pass a small context into the loader. Prefer minimal: hub/odd-job builds or mutates the tree dict for this visit’s state.
- `game/scripts/hub_town.gd` + `hub_town.tscn` — own odd-job runtime (`idle` / `active` / `completed`); place objective on existing `World/SupplyCrate` (~820,612) via Area2D interact (mirror NPC `interact` + prompt). Host a short done toast/label (CanvasLayer or Label). Wire OverworldExit/AdventureExit unchanged.
- `game/scenes/town_joppa.tscn` / `town_jerusalem.tscn` — thin wrappers; shared hub gets the job so either town works for smoke.
- `game/scripts/save_game.gd` / `scene_portal.gd` — **do not** add quest fields; scene free on travel = natural abandon; Continue restores scene/position only.
- `game/scripts/smoke_verify_dialogue.gd` — keep green; adjust only if greeting choice indices shift (prefer keeping lore/hello indices stable or update smoke).
- **New:** `game/scripts/hub_odd_job.gd` (and/or objective Area2D script) — accept / complete / status API used by dialogue actions + crate interact.
- **New:** `game/scripts/smoke_verify_odd_job.gd` — accept via talk, complete objective, done signal; leave mid-job still reaches overworld; completed visit cannot re-accept.
- `README.md` — document the one town odd-job + smoke command.
- Continuity: story 2 plan — Harbor Friend + DialogueUI + interact; story 1 — portals/autosave/gate arrow stay.

## Tasks & Acceptance

**Execution:**
- [x] `game/scripts/hub_odd_job.gd` (+ objective on `World/SupplyCrate` in `hub_town.tscn`) — runtime idle/active/completed; interact completes when active; short objective prompt + done signal; never gates portals
- [x] `game/scripts/dialogue_ui.gd` (+ tiny loader touch if needed) — optional choice `action` on press; still branch/close/cancel as today
- [x] `game/data/harbor_friend_dialogue.json` + `npc.gd` / `hub_town.gd` wiring — offer accept/decline from talk; state-aware tree so completed visits do not re-accept; lore/hello remain
- [x] `game/scripts/smoke_verify_odd_job.gd` + README — prove accept → complete → done; abandon via leave; no SaveGame quest fields; keep dialogue/hub/combat/saves/traverse smokes green (update dialogue smoke only if choice indices change)

**Acceptance Criteria:**
- Given the hub with Harbor Friend conversation, when the playtester accepts the offered odd-job, then the objective is clear and short (hub-weight)
- Given the odd-job is active, when they finish its objective, then they get a clear done signal and can still return to the overworld or take the adventure exit
- Given an active job, when they leave town or Continue into a fresh load, then the job is abandoned/not restored mid-progress and free explore works

## Implementation Notes

- Added hub-local `HubOddJob` (idle/active/completed) with supply-crate `InteractZone`, `choice_action` dialogue hook (`odd_job_accept`), state-patched Harbor Friend tree, and done toast. No SaveGame fields.
- New `smoke_verify_odd_job.gd`; lore/hello dialogue smoke indices unchanged (0/1). All plan verification Godot headless commands exit 0.
- Matrix audit: extended odd-job smoke for cancel mid-offer (Esc → idle) and resume (payload has no quest keys; remount stays idle).
- Review patches: `abandon_if_active` after Continue/slot load; same-scene Continue smoke; `_wire_odd_job` push_error.

## Plan Change Log

## Review Triage Log

- 2026-12-01 quick — verdicts: high 0 / medium 3 / low 2 / false 0 / maybe-false 0
  - medium → patch — `save_game.gd` same-scene Continue/`load_from_slot` leaves `HubOddJob` ACTIVE (`_payload_scene_already_active` skips reload; `apply_payload` never cancels mid-job)
  - medium → patch — `smoke_verify_odd_job.gd` `_resume_does_not_restore_job` remounts a fresh town; does not exercise same-scene Continue (carried with above)
  - medium → patch — `load_from_slot` same defect class as Continue (carried with above)
  - low → patch — `hub_town.gd` `_wire_odd_job` silent return if nodes missing; add `push_error`
  - low → reject — `hub_odd_job.gd` toast timer may not tick while tree paused; unlikely everyday and not worth process-mode complexity

## Design Notes

- **Job flavor:** “Check the supply crate” — Harbor Friend asks the player to inspect/secure the existing `SupplyCrate`; approach + `interact` while active completes. Placeholder Label/ColorRect feedback is enough.
- **State:** Hub-local enum only. Leaving the scene abandons. Re-entering a town starts idle again (persistence across visits set aside by epic elicitation). Within one visit, completed blocks re-accept.
- **Dialogue hook:** Optional `action` on choices (e.g. `"odd_job_accept"`). Hub listens (DialogueUI signal or NPC forwards) and starts the job. Do not invent a quest framework.
- **Done signal:** Brief on-screen “Odd-job done!” (or similar) + optional NPC thank-you line on next talk; toast alone satisfies “clear done signal.”
- **Story 2.4:** Do not add upgrade hooks here.

## Verification

**Commands:**
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless --quit-after 1` — exit 0
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify.gd` — OK
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_saves.gd` — OK
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_combat.gd` — OK
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_hub.gd` — OK
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_dialogue.gd` — OK
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_odd_job.gd` — OK (accept + complete + abandon)
