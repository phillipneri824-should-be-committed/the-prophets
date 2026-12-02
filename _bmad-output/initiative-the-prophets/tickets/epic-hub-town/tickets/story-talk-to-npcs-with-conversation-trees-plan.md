---
title: 'Talk to NPCs with conversation trees'
type: feature
ticket: '2'
created: '2026-12-01'
status: built
baseline_revision: '5139a189a05e87b7395d2b57da732c0a3210a840'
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

**Problem:** Town hubs have no approachable people to talk to—nothing that feels like a Lego-town poke with a real conversation branch.

**Approach:** Place at least one friendly NPC in a sample hub town with an interactable conversation tree (branch + clean close/cancel); keep the same light attack from harming them like other innocents.

## Boundaries & Constraints

**Always:**
- At least one NPC in a town entered from the overworld is approachable and starts a conversation
- NPC reads as a person/friendly animal, not an enemy
- Conversation offers a real branch (not a single frozen line) and can be closed/finished cleanly
- Cancel/leave returns to free town explore
- Light attack does not defeat the NPC; short non-harmful reaction OK
- Preserve overworld↔town enter/exit and autosave from story 1 / ticket 1

**Never:**
- Odd-jobs / side-quests (story 2.3 / ticket 3)
- Upgrade touchpoints (story 2.4 / ticket 4)
- Full dialogue authoring product / multi-town dialogue content pack
- On-screen copyrighted Bible text
- Changing player move/jump/attack feel or demon combat semantics
- Breaking overworld travel, gate arrow, or hub autosave/Continue

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Approach + interact | In town near NPC, press interact | Dialogue UI opens with first line + choices | No NPC in range → no-op |
| Branch | Choose a non-terminal option | Follows branch to next line/choices | Missing node id → close + log |
| Finish / cancel | Choose end option or cancel/leave | UI closes; free explore resumes | — |
| Attack NPC | Light attack hits NPC | Not defeated; brief react allowed | Must not call `receive_hit` / free |
| Pause mid-talk | Esc while dialogue open | Treat as cancel → free explore (pause menu may open after) | No stuck modal |
| Leave town | Overworld/Adventure exit still works | Portals/autosave unchanged | — |

</frozen-after-approval>

## Code Map

- `game/scenes/hub_town.tscn` + `hub_town.gd` — town template; place NPC under `World/` on walkable ground (avoid OverworldExit ~180 / AdventureExit ~1100). Prefer one default NPC in the shared hub so both Joppa/Jerusalem wrappers get it, or override only `town_joppa.tscn` if sample-town-only is clearer—story needs “a sample town.”
- `game/scenes/town_joppa.tscn` / `town_jerusalem.tscn` — thin `town_id` wrappers; do not break `town_id` / return spawns.
- `game/scenes/innocent.tscn` + `innocent.gd` — pattern for unharmable: Area2D group `innocents`, `react_to_hit()` only (no `receive_hit`). **Do not** reuse as the talk NPC if that conflates sample-space sheep with dialogue; copy the hit-react contract onto the NPC.
- `game/scripts/player.gd` — attack hitbox mask 8; `_apply_hit` prefers `receive_hit` else `react_to_hit`. Leave feel alone; NPC must expose `react_to_hit` (and not `receive_hit`).
- `game/scenes/pause_menu.tscn` + `pause_menu.gd` — CanvasLayer modal + `get_tree().paused` pattern to mirror for dialogue UI (layer below pause 100 or coordinate Esc).
- `game/project.godot` — inputs today: move/jump/pause/attack. **Add** `interact` (e.g. E). `run/main_scene` is overworld—leave it.
- `game/scripts/smoke_verify_hub.gd` / `smoke_verify_combat.gd` / saves / traverse — must stay green; combat stays on `sample_space`.
- `README.md` — document interact + talk in town.
- **New:** `game/scenes/npc.tscn` + `game/scripts/npc.gd` — approachable friendly body + interact Area2D + `react_to_hit`.
- **New:** `game/scenes/dialogue_ui.tscn` + `game/scripts/dialogue_ui.gd` — modal choices UI; branch/close/cancel.
- **New:** small tree data (Resource or JSON under `game/`) for one branching conversation.
- **New:** `game/scripts/smoke_verify_dialogue.gd` — headless: open tree, take a branch, close; attack does not free NPC.

Continuity from ticket 1 plan: keep portals, `SaveGame` travel handoff, gate arrow absent in towns, hub autosave behavior.

## Tasks & Acceptance

**Execution:**
- [x] `game/project.godot` — add `interact` input (E / optional gamepad face button)
- [x] `game/scenes/npc.tscn` + `game/scripts/npc.gd` — friendly NPC with interact zone; `react_to_hit` only; prompt when player in range
- [x] Dialogue tree data + `dialogue_ui.tscn` / `dialogue_ui.gd` — at least one real branch; finish + cancel/leave close cleanly; Esc cancels to free explore
- [x] `game/scenes/hub_town.tscn` (and/or `town_joppa.tscn`) — instance one sample NPC on walkable ground; wire dialogue UI in town
- [x] `game/scripts/smoke_verify_dialogue.gd` + README — prove branch/close + unharmable; document interact
- [x] Keep green: existing hub/combat/saves/traverse smokes

**Acceptance Criteria:**
- Given the player is in a town from the overworld, when they approach the NPC and press interact, then a conversation starts and the NPC reads as friendly (not an enemy)
- Given a conversation is open, when they choose among offered lines, then at least one real branch is available and the talk can be finished or canceled back to free explore
- Given the core-loop light attack, when used on the NPC, then the NPC is not defeated and may show a short non-harmful reaction

## Implementation Notes

- Added `interact` (E / gamepad A), `npc.tscn` + `npc.gd` (interact zone, `[E] Talk`, `react_to_hit` only), `dialogue_ui` modal (pauses tree, branch choices, Leave/Esc via pause menu), `data/harbor_friend_dialogue.json`, **Harbor Friend** at campfire in shared `hub_town.tscn` for Joppa/Jerusalem.
- `pause_menu.gd` closes open dialogue on Esc before opening pause; finds `DialogueUI` on current scene or root child.
- `smoke_verify_dialogue.gd` pre-positions player away from exit portals before tests to avoid deferred portal travel.

## Plan Change Log

## Review Triage Log

- 2026-12-01 quick — verdicts: high 0 / medium 2 / low 2 / false 1 / maybe-false 0
  - medium → patch — `npc.gd` prompt not refreshed on dialogue open/close (`dialogue_closed` unwired); `[E] Talk` can stay visible over modal
  - medium → patch — `npc.gd` `is_action_pressed("interact")` without echo filter can re-open talk on key-repeat after close
  - low → patch — `smoke_verify_dialogue.gd` opens UI directly; does not exercise approach+`interact` path
  - low → patch — `dialogue_ui.gd` non-array `choices` closes without `push_error` (matrix expects log)
  - false — no AGENTS.md/CLAUDE.md is not a code defect

## Design Notes

- **Sample town:** Put the NPC in the shared `hub_town` template (both towns) OR Joppa-only; prefer shared hub so either town works for smoke. Placeholder ColorRect + Label name (e.g. “Harbor Friend”) is enough.
- **Tree shape:** Minimal graph—start node → ≥2 choices → at least one path with a second node before end; explicit End/Bye and Cancel.
- **Input:** New `interact`; do not overload `attack`. While dialogue open, ignore move/attack or pause the tree; Esc = cancel dialogue (then normal pause behavior on a subsequent Esc is OK).
- **Unharmable:** NPC implements `react_to_hit` like `innocent.gd`; never `receive_hit`. Optional membership in `innocents` group.
- **Modality:** Dialogue CanvasLayer modeled on pause_menu but dedicated; cancel must not leave a stuck paused tree.
- Later stories (2.3 / 2.4) may hang jobs/upgrades off dialogue—do not add hooks beyond a clean close.

## Verification

**Commands:**
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless --quit-after 1` — exit 0
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify.gd` — OK
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_saves.gd` — OK
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_combat.gd` — OK
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_hub.gd` — OK
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_dialogue.gd` — OK (branch + close + unharmable)
