---
title: 'Walk the overworld between Joppa and Jerusalem'
type: feature
ticket: '1'
created: '2026-12-01'
status: built
baseline_revision: '288f41eb9389fcd608ed854813217af87eb32f76'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context: []
renegotiated: '2026-12-01'
supersedes_plan: 'story-enter-explore-and-leave-the-hub-plan.md (hub-as-main_scene build — assets reusable)'
---

## Renegotiation (2026-12-01)

Human renegotiated story 1: epic front door is the **pilgrimage overworld** (Joppa ↔ Jerusalem), not hub-as-`main_scene`. Prior hub encampment + adventure stub + scene_path autosave remain reusable assets.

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

- `game/project.godot` — today `run/main_scene="res://scenes/hub_town.tscn"`; switch to overworld. Inputs are left/right/jump/attack only (no up/down)—overworld must reuse side-scroller controls. Autoload: `SaveGame`.
- `game/scenes/hub_town.tscn` + `game/scripts/hub_town.gd` — reusable encampment. `_ready` sets start checkpoint; skips autosave on `consume_entry_autosave_suppress()` or when `has_autosave()` (cold-boot Continue safety). Sign labels `"Encampment"`. Keep `World/AdventureExit` → `adventure_stub.tscn`. Add `town_id` + overworld return portal; update signage from `town_id`.
- `game/scripts/scene_portal.gd` — `Area2D` + `@export_file target_scene`; Player `body_entered` → deferred `change_scene_to_file`. Extend lightly for travel handoff (pending spawn / arrival-autosave request) before scene change—do not break adventure stub path.
- `game/scripts/save_game.gd` — `scene_path` in payload; `continue_from_autosave` / slot load via `_ensure_scene_for_payload` + `_suppress_entry_autosave`. Quit hook still writes. **Add** small travel handoff: pending overworld spawn + arrival-autosave request so mid-session town/overworld entries write without cold-boot clobber. Do not change slot count, soft-fail, or payload field names used by Continue.
- `game/scenes/adventure_stub.tscn` + `adventure_stub.gd` — keep as adventure-onward exit; not the focus of verify.
- `game/scripts/player.gd` / `player.tscn` — **do not change** move/jump/attack feel.
- `game/scripts/pause_menu.gd` — Continue → `continue_from_autosave`; leave as-is unless a one-line path fix is required.
- `game/scripts/smoke_verify_hub.gd` — replace/extend into overworld+town smoke (boot overworld, enter/leave both towns near markers, arrow show/hide, arrival autosave + Continue). Keep hub adventure-portal coverage or fold it in.
- `game/scripts/smoke_verify.gd`, `smoke_verify_saves.gd`, `smoke_verify_combat.gd` — must stay green; do not retarget them onto overworld.
- `README.md` — still documents hub-as-front-door; update boot/smoke wording for overworld.
- **New:** `game/scenes/overworld.tscn` + `game/scripts/overworld.gd` — front door: coast-left Joppa / inland-right Jerusalem labels + markers + enter portals; ground strip; Player; PauseMenu; applies pending spawn on return; arrival autosave; owns/hosts gate-arrow HUD.
- **New:** `game/scripts/gate_arrow_hud.gd` (+ scene or nodes under overworld) — fixed upper-left CanvasLayer arrow; points at active gate `Node2D`; only present/visible on overworld (absent or hidden in towns).
- No existing overworld/HUD/town_id code under `game/` today.

## Tasks & Acceptance

**Execution:**
- [x] `game/scripts/save_game.gd` — add travel handoff (`request_arrival_autosave` / pending overworld spawn consume) so mid-session arrivals write autosave while cold boot with existing autosave still skips clobber — Continue + quit path stay intact
- [x] `game/scripts/scene_portal.gd` (+ callers) — before deferred travel, optionally set arrival-autosave request and pending return spawn for town↔overworld hops — adventure stub portal still works
- [x] `game/scenes/overworld.tscn` + `game/scripts/overworld.gd` — pilgrimage strip map (labels, coast vs highland), Joppa/Jerusalem markers + enter portals into hub instances, apply pending spawn near exited town, arrival autosave, host gate arrow; set as `run/main_scene`
- [x] `game/scenes/hub_town.tscn` + `game/scripts/hub_town.gd` — `@export town_id` (`joppa`/`jerusalem`) for signage; overworld return portal; arrival autosave via handoff; keep AdventureExit stub; reuse one hub scene (thin wrappers or packed instances OK)
- [x] `game/scripts/gate_arrow_hud.gd` — upper-left arrow toward active gate (day-one: Jerusalem marker); hide/absent in towns
- [x] `game/project.godot` — `run/main_scene` → overworld
- [x] `game/scripts/smoke_verify_hub.gd` (or successor smoke) — overworld boot, Joppa↔Jerusalem enter/exit near markers, arrow on overworld / off in town, arrival autosave + Continue; keep adventure-exit coverage green
- [x] `README.md` — front door is overworld; smoke/boot instructions match

**Acceptance Criteria:**
- Given the playable Godot project, when the playtester launches, then they are on a labeled overworld with Joppa (coast) and Jerusalem (inland) and can walk between them, enter each town, and return near that town’s marker
- Given an active gate on the overworld, when they view the HUD, then an upper-left arrow points at the gate and is hidden while inside a town
- Given overworld or hub entry mid-session (and first boot with no autosave), when arrival completes, then `user://autosave.json` updates with `scene_path`; Continue and ≤5 named slots still work; cold boot does not clobber an existing quit autosave before Continue

## Implementation Notes

- 2026-12-01 — Implemented overworld front door: `save_game.gd` travel handoff (`request_arrival_autosave`, pending spawn, `try_entry_autosave`); `scene_portal.gd` exports for arrival + return spawn; new `overworld.tscn` / `overworld.gd`, `gate_arrow_hud.gd`; `hub_town` parameterized via `town_id` + `town_joppa.tscn` / `town_jerusalem.tscn`; main scene → overworld; `smoke_verify_hub.gd` expanded; README updated. All plan verification commands exit 0.
- 2026-12-01 — Review patches: `_session_active` gates arrival autosave; default spawn x=280 outside Joppa portal; portal handoff flags only set when travel proceeds.

## Plan Change Log

- 2026-12-01 — Original hub-as-main_scene plan built (see superseded / renegotiation notes).
- 2026-12-01 — Renegotiated to overworld front door; status reset to `draft`; prior hub assets kept for town instances.
- 2026-12-01 — Draft filled: Code Map, tasks, design notes, verification from codebase investigation.

## Review Triage Log

- 2026-12-01 quick — verdicts: high 0 / medium 2 / low 1 / false 1 / maybe-false 0
  - medium → patch — `save_game.gd` `try_entry_autosave`: arrival request overwrites existing quit autosave on first portal after cold F5 before Continue; verified request path ignores `has_autosave()`
  - medium → patch — `overworld.gd` / `overworld.tscn` default spawn x=220 sits inside JoppaEnter AABB (~132–228); can auto-enter town on boot
  - low → patch — `scene_portal.gd` sets SaveGame handoff flags before `is_inside_tree()`; abort leaves stale request/spawn
  - false — missing AGENTS.md/CLAUDE.md is not a code defect; no rule file to violate

## Design Notes

- **Controls:** Keep the existing side-scroller player. Overworld is a horizontal pilgrimage strip (Joppa west/left, Jerusalem east/right)—not a top-down map requiring new axes.
- **Town reuse:** One `hub_town.tscn` parameterized by `town_id`. Prefer two thin scene wrappers or export overrides that instance the same hub rather than duplicating props. Return portal targets overworld; AdventureExit stays stub.
- **Return anchors:** Town→overworld portal sets `SaveGame` pending spawn to that town’s overworld marker (slight offset so the player is not immediately re-entering). Overworld `_ready` consumes it. Missing pending → default spawn near Joppa (pilgrimage start).
- **Arrival autosave:** Portals set arrival-autosave request immediately before a successful `change_scene`. Scene `_ready` via `try_entry_autosave`: suppress → skip; first boot writes when no autosave; arrival writes only when `_session_active` (set after first entry write or Continue/slot load). Cold F5 never clobbers quit autosave before Continue.
- **Active gate:** Day-one fixed to the Jerusalem marker (pilgrimage destination). Arrow tracks that `Node2D`. No glow path / minimap.
- **Art:** Placeholder ColorRects + Labels OK (coast tint left, highland tint right).
- **Stub call:** Optional; do not block Done when. Do not hardcode call-only-in-hub.

## Verification

**Commands:**
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless --quit-after 1` — exit 0, no parse errors
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify.gd` — `smoke_verify: OK`
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_saves.gd` — `smoke_verify_saves: OK`
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_combat.gd` — `smoke_verify_combat: OK`
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_hub.gd` — `smoke_verify_hub: OK` (overworld + towns + arrow + autosave; adventure stub still covered)
