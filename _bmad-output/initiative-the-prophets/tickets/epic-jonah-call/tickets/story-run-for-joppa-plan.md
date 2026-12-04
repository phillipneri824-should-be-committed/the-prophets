---
title: "Run for Joppa"
type: feature
ticket: '4'
created: '2026-12-04'
status: built
baseline_revision: '44cd39c95bf86a299ca3a0b1ef4dc090b23855f1'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
  - '{project-root}/_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/tickets/story-run-for-joppa.md'
  - '{project-root}/_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md'
  - '{project-root}/_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/DESIGN.md'
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** The call ends at Jonah's reply. Nothing reacts to it, Jonah stays in town, the chapter never clears, and the arrow still points at Gath-hepher, so R5 (a remembered choice changes a later line) and the hand-off to Joppa are unproven.

**Approach:** Extend the call's script: Jonah turns, walks west, and the neighbour reacts with a line chosen by the reply. At the scene's end the arrow moves to Joppa and a chapter clear is queued in campaign progress. The first overworld arrival after that writes the chapter-clear autosave with "Saved". After the call the neighbour becomes talkable, with a line that depends on the stored reply.

## Boundaries & Constraints

**Always:**
- Story ACs 1–5 hold. The scene keeps 6.3's rules: Jonah locked, no skip, pausable, results committed only at the end (the reply, the played flag, the arrow and the chapter-clear request).
- Either reply ends in the same state: arrow to Joppa, chapter "the_call" cleared, and Continue still labelled "Jonah · The call".
- The chapter-clear autosave is the only write on that arrival (no extra arrival autosave) and happens once per campaign.
- The neighbour can be talked to only after the call (played flag set), ends with "Shalom and farewell", and can't be opened while Jonah is locked.
- Existing smokes stay green. The story-scene smoke is updated for the call's new tail.

**Never:**
- Nothing in Joppa, the ship or after it (epic-jonah-storm). No change to Nineveh. No chapter advance to "ship_and_storm".
- No change to the call's first 11 steps or their wording (story 6.3), or to hub chats (story 6.2).
- No new art: the neighbour keeps the Harbor Friend sprite.
- No charge text change: the charge stays empty (user decision 2026-12-04).

**Decisions (2026-12-04, draft wording, hitl false):**
- Reaction as Jonah walks west: `enemies` → "Nineveh? Jonah, that road goes east!" · `silent` → "Jonah? Where are you off to in such a hurry?"
- Later talk: `enemies` → "You shouted about Nineveh, then ran off west. Joppa is the other way!" · `silent` → "You went so quiet this morning, Jonah. Then off you ran!" · fallback "Morning, Jonah!"

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected |
|----------|--------------|----------|
| Reply `enemies` / `silent` | pick in the call | Jonah faces left, walks ~24 px west (short of the gate), neighbour "?" then its reply line; scene ends, Jonah unlocked |
| Scene end | either reply | Flag `heard_call`, reply stored, arrow → `joppa`, flag `chapter_clear_pending` = "the_call" |
| Leave by the west gate | pending set | Overworld: one autosave, "Saved" chip, arrow on Joppa, pending cleared, `cleared_the_call` set |
| Re-enter the map later | already cleared | Ordinary arrival autosave, no "Saved" chip |
| Quit after the scene, before leaving | window close | Autosave holds the reply, flag, arrow and pending; Continue → Gath-hepher, no replay; leaving still clears |
| Continue after clear | title | "Jonah · The call", arrow on Joppa; neighbour's talk line matches the reply |
| Abort mid-walk (Continue/Load) | scene playing | Walk tween stopped, nothing committed, scene replays |
| Talk to neighbour before or during the call | flag unset or Jonah locked | No prompt, no chat |

</frozen-after-approval>

## Code Map

All under `game/`.

- `scripts/story_scene.gd` -- director. Add a `walk` step and `text_by_reply` on `say` (reads `_pending_replies` first, then the campaign via `DialogueTreeLoader.text_for`). `_finish` applies the script's `on_finish`. `abort()` must also stop a walk.
- `scripts/player.gd` -- add `walk_to(target, speed) -> Tween`: faces the direction, plays `walk_*` while the tween runs, then idle. Works while locked (`_physics_top_down` returns early when locked, so set the animation directly). Reuse `face`, `plane_facing_name`, `_sprite`.
- `scripts/save_game.gd` -- add `clear_campaign_flag(key)` and `try_chapter_clear(player) -> bool`. If `chapter_clear_pending` is set, it consumes the suppress and arrival requests, clears pending, sets `cleared_<chapter>`, autosaves and emits `save_noted`. Reuse `chapter_start_autosave`'s shape. `set_active_gate` already persists in `guidance`.
- `scripts/overworld.gd` `_ready` -- call `SaveGame.try_chapter_clear(player)` before `try_entry_autosave`; skip the entry save when it returns true. The arrow already follows `guidance_changed` and `active_gate_id`.
- `scripts/npc.gd` -- add exports `requires_flag` (talk only when that campaign flag is true) and `name_tag`; ignore interact while the Player is controls-locked.
- `scripts/dialogue_tree_loader.gd` `text_for` -- already supports `text_by_reply` (story 6.2). Reuse it.
- `scenes/town_gath_hepher.tscn` -- the Neighbour (StaticBody2D at 164,260) becomes an `npc.tscn` instance with a blocking StaticBody2D child, `requires_flag = "heard_call"` and a new dialogue path. The actor path `World/Neighbour` stays.
- `scenes/hub_town.tscn` -- `World/OverworldExit` at (50,250) is 48×60 (x 26–74). Jonah spawns at (120,260), so the walk stops at x 96.
- `data/scenes/jonah_call.json` -- append the tail steps and `on_finish`.
- `scripts/smoke_verify_story_scene.gd` -- `_check_the_call` expects the scene to end right after the reply. Drive through the walk and reaction instead.

## Tasks & Acceptance

**Execution:**
- [x] `game/scripts/player.gd` -- `walk_to(target: Vector2, speed := 48.0) -> Tween` (pausable tween on the player).
- [x] `game/scripts/story_scene.gd` -- `walk` step (`{"walk": "jonah", "to": [x, y]}`, awaits the tween, token-checked; abort kills it), `text_by_reply` on `say` resolved against pending replies, `on_finish` (`active_gate`, `clear_chapter`) applied in `_finish`. Update the header doc.
- [x] `game/scripts/save_game.gd` -- `clear_campaign_flag`, `try_chapter_clear`, `is_chapter_cleared(chapter)`.
- [x] `game/scripts/overworld.gd` -- chapter clear before the entry autosave.
- [x] `game/scripts/npc.gd` -- `requires_flag`, `name_tag`, locked-player guard.
- [x] `game/data/scenes/jonah_call.json` -- tail: face left, walk to (96,260), neighbour "?" emote, reaction `say` with `text_by_reply`; `"on_finish": {"active_gate": "joppa", "clear_chapter": true}`.
- [x] `game/data/gath_hepher_neighbour_dialogue.json` (new) -- one node, speaker "Neighbour", `text_by_reply` on `call_reply`, no own choices (the farewell is added).
- [x] `game/scenes/town_gath_hepher.tscn` -- Neighbour as an NPC instance per Code Map.
- [x] `game/scripts/smoke_verify_story_scene.gd` -- follow the new tail (CALL_KINDS gains walk, emote, say).
- [x] `game/scripts/smoke_verify_run_for_joppa.gd` (new) -- both replies: reaction line, walk west, unlock, the end state. Leave by the gate: one write, "Saved", arrow node is Joppa, pending cleared. Second arrival: no chip. Window close before leaving, then Continue: no replay, leaving still clears. Continue after the clear: the label and the arrow. Neighbour talk line per reply, with the farewell. No talk before the call. Abort mid-walk replays.
- [x] `README.md` -- add the new smoke.

**Acceptance Criteria:**
- Given either reply, when the call ends and Jonah leaves west, then the map shows "Saved" with the arrow on Joppa, and Continue later shows "Jonah · The call" with the arrow still on Joppa.
- Given the stored reply, when Jonah walks back into Gath-hepher and talks to the neighbour, then the line matches that reply and the call does not replay.

## Implementation Notes

- `player.walk_to` keeps the walk animation while locked: `_update_animation` treats a running walk tween as moving. `stop_walk()` is used by the director's `abort()`.
- `try_chapter_clear` does nothing while a Continue or Load arrives on the overworld (entry suppress set), so the save being loaded decides, not the campaign in memory.
- The Neighbour is an `npc.tscn` instance, so like every townsperson he reacts to Jonah's attack.
- Review fix: `story_trigger.gd` holds Jonah still while a scene is about to start (the start delay, and the replay after a mid-scene Continue or Load). This guarantees he stands at his spawn when the walk step runs. `smoke_verify_title`'s "Couldn't save" walk check now stops the call first, and the mid-scene Continue and Load checks expect Jonah held for the replay.

## Plan Change Log

## Review Triage Log

Pass 1 (quick; lens: quick). Verdicts: high 0, medium 1, low 2, false 0, maybe-false 0. Routes: patch 1, reject 2.

| # | Lens | Finding | Verdict | Route | Evidence |
|---|------|---------|---------|-------|----------|
| 1 | quick | The walk to the fixed (96,260) starts from wherever Jonah stands. He is free during the 0.8 s start delay, so the walk can go east, through scenery, or toward the gate | medium | patch | Jonah was not locked before `play()`. At 110 px/s he can move about 88 px. Fix: the trigger holds Jonah while the scene is pending, and the smoke asserts it |
| 2 | quick | The neighbour, now an `npc.tscn`, can be hit before the call | low | reject | It reacts the way every townsperson (innocent) does (`smoke_verify_combat`), and nothing is stored or blocked. Gating the reaction would add a guard for no named harm. With fix 1, Jonah can't attack during the start delay anyway |
| 3 | quick | No Load-mid-walk test; "no talk during the call" checked via `can_talk()` | low | reject | A slot Load reaches the same `payload_applied` → `abort()` → `stop_walk` path the Continue-mid-walk check exercises, and 6.3's Load-mid-scene check covers the Load half. The interact handler returns on `can_talk()`, so checking it is the guard itself |

Pass 2 (quick). No findings.

## Design Notes

- The chapter-clear request is a campaign flag (`chapter_clear_pending`), not session state. It then survives a window-close save between the scene's end and the gate, and it can't fire on an unrelated map entry.
- `on_finish` stays in the script data, so later beats reuse it (story scenes are the epic's reusable pattern):
  ```json
  {"face": "jonah", "dir": "left"}, {"walk": "jonah", "to": [96, 260]},
  {"emote": "neighbour", "mark": "?"},
  {"say": "neighbour", "text": "Jonah?", "text_by_reply": {"key": "call_reply", "lines": {"enemies": "…", "silent": "…"}}}
  ...
  "on_finish": {"active_gate": "joppa", "clear_chapter": true}
  ```

## Verification

**Commands** (repo root; Godot console exe per README):
- `smoke_verify_run_for_joppa` -- prints OK, exit 0
- `smoke_verify_story_scene`, `_title`, `_saves`, `_hub`, `_dialogue`, `_bubble_replies`, `_world_map`, `_sites`, `_map_view` and every other README suite -- OK, exit 0

**Manual checks:**
- Run windowed: New game → Jonah, pick each reply in turn, watch the walk and reaction, leave west, see "Saved" and the arrow on Joppa.
