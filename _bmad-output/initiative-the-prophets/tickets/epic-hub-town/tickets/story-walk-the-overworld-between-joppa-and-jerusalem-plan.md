---
title: 'Walk the overworld between Joppa and Jerusalem'
type: feature
ticket: '1'
created: '2026-12-01'
status: draft
baseline_revision: ''
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: []
review_loop_iteration: 0
context: []
renegotiated: '2026-12-01'
supersedes_plan: 'story-enter-explore-and-leave-the-hub-plan.md (hub-as-main_scene build — assets reusable)'
---

## Renegotiation (2026-12-01)

Human renegotiated story 1: epic front door is the **pilgrimage overworld** (Joppa ↔ Jerusalem), not hub-as-`main_scene`. Prior hub encampment + adventure stub + scene_path autosave remain reusable assets. This plan is **draft** — needs a fresh Code Map / tasks pass before build. Prior frozen intent preserved below for archaeology only.

<details><summary>Superseded frozen intent (hub-as-main_scene, 2026-12-01)</summary>

**Problem:** The playable Godot shell has no between-chapters hub—nothing to enter, walk as an encampment, auto-save on entry, or leave toward the next adventure beat.

**Approach:** Add an authored hub scene the playtester can enter and walk, auto-save progress when hub entry completes (keeping quit autosave and ≤5 named slots), and provide a clear exit into a next-adventure stand-in without NPC/quest/upgrade work.

**Decision then:** Hub is `run/main_scene`; hub exit loads adventure stub.

</details>

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** The game boots into a single hub and has no pilgrimage overworld tying towns together—no walkable map, no Joppa↔Jerusalem travel, no gate guidance.

**Approach:** Make a readable Biblical overworld the front door; place Joppa and Jerusalem as enterable towns reusing the hub scene pattern; upper-left HUD arrow points at the active gate on the overworld and hides in town; autosave on overworld and hub entry via the existing quit/autosave path.

## Boundaries & Constraints

**Always:**
- Overworld reads as a map (labels, relative geography)—not a bare node menu
- Joppa (coast-ish) and Jerusalem (inland/highland) are distinctly named and enterable both ways
- Leaving a town returns near that town’s map marker
- Upper-left directional arrow on overworld toward active gate; hidden in town
- Overworld arrival and hub entry write autosave on quit/autosave path; ≤5 named slots still work
- Preserve core-loop traversal, soft-fail, named saves, demon-only combat
- Map scale is calibration (tunable)—not a frozen “final” size for this story

**Never:**
- NPC conversation trees (story 2)
- Odd-jobs / side-quests (story 3)
- Upgrade touchpoints (story 4)
- Map-demon spice / farm loop
- Multi-prophet select, meta-memory, novel guidance presenters beyond the corner arrow
- Jonah full flee narrative (stub call OK)
- Changing player move/jump/attack feel or soft-fail semantics

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Boot / post-stub-call | Project launches | Land on overworld (or town then leave) with readable map | Missing overworld scene → fail loud in log |
| Travel Joppa→Jerusalem | Walk overworld | Enter Joppa, leave to map, walk, enter Jerusalem, leave | Portal missing → stay put, log |
| Gate arrow | On overworld | Upper-left arrow points at active gate | No gate → hide or idle |
| In town | Inside hub instance | Arrow hidden; clear exit back to overworld | — |
| Autosave | Overworld or hub entry | `user://autosave.json` updated with scene | Write failure logged; no crash |
| Continue | Esc→Continue after quit | Restores saved overworld or town scene | Older save without scene_path → safe fallback |

</frozen-after-approval>

## Code Map

_(To be filled when this story is planned for build — start from existing `hub_town.tscn`, `adventure_stub.tscn`, `scene_portal.gd`, `save_game.gd` scene_path Continue, and `smoke_verify_hub.gd`.)_

## Tasks & Acceptance

**Execution:**
- [ ] Overworld scene as `run/main_scene` (or immediate post-call landing) with Joppa + Jerusalem markers
- [ ] Town enter/exit via hub instances + return anchors
- [ ] Upper-left gate arrow HUD (show overworld / hide in town)
- [ ] Autosave on overworld + hub entry; Continue round-trip
- [ ] Smoke + README update for overworld front door

**Acceptance Criteria:**
- Given the playable Godot project, when the playtester is on the overworld, then they can walk between labeled Joppa and Jerusalem, enter each town, and return to the map
- Given an active gate on the overworld, when they view the HUD, then an upper-left arrow points at the gate and hides in town
- Given overworld or hub entry, when arrival completes, then autosave on the quit/autosave path works with Continue and named slots still intact

## Plan Change Log

- 2026-12-01 — Original hub-as-main_scene plan built (see superseded plan / archaeology above).
- 2026-12-01 — Renegotiated to overworld front door; status reset to `draft`; prior hub assets kept for town instances.

## Design Notes

- Placeholder atlas art OK (chunky coastline, labels).
- Guidance tracks active gate only.
- Reuse hub scene with `town_id` for signage.

## Verification

**Commands:** _(update when tasks land)_
- Existing smokes must stay green: `smoke_verify.gd`, `smoke_verify_saves.gd`, and an overworld/hub smoke replacing or extending `smoke_verify_hub.gd`
