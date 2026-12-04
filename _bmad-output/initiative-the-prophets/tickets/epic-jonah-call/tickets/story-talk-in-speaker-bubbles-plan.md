---
title: 'Talk in speaker bubbles'
type: feature
ticket: '2'
created: '2026-12-03'
status: built
baseline_revision: 'c354f3c724894ce380d6eb64ac101ffcd5eaa233'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
  - '{project-root}/_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/tickets/story-talk-in-speaker-bubbles.md'
  - '{project-root}/_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md'
  - '{project-root}/_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/DESIGN.md'
  - '{project-root}/_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/mockups/call-scene.html'
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** Hub chats use a bottom box with buttons, a 35 % dimmer and "Leave (Esc)". The campfire blessing has its own panel. Story 6.3 needs speaker bubbles, a reply list and remembered replies, proven here first.

**Approach:** Replace the box with a speaker bubble over the speaker and a reply list in Jonah's bubble. Move the blessing into the Harbor Friend's chat. Let a reply be remembered in campaign progress and a line vary by it.

## Boundaries & Constraints

**Always:**
- Story ACs 1–8 hold as amended by the decisions below. Visuals and pace follow DESIGN.md (speaker-bubble, reply-list) and EXPERIENCE.md.
- "Shalom and farewell" is the last reply of every hub chat step and ends it. No Leave button, "Bye" fallback or dimmer anywhere.
- Tree content and branches are unchanged apart from the farewell and the blessing offer. The odd job, the blessing's unlock rule and effect, and saves behave as before.
- Existing smoke suites stay green, changed only where they drive the old box, panel or campfire zone.

**Never:**
- No story scene, emotes or heaven balloon (6.3). No arrow or chapter-save change (6.4). No gamepad, text sounds or text speed.
- No `get_tree().paused` for chats: Jonah is locked instead, so the pause menu can freeze the chat.

**Decisions (2026-12-03):**
- Jonah is frozen during a chat (no walking, attacking or hopping). A chat ends only through a reply that ends the tree. Walking away is dropped from AC5.
- The Harbor Friend offers the blessing once this visit's odd job is done and it isn't taken. The campfire is inert; the panel, its dimmer and the "Already blessed" view go.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected |
|----------|--------------|----------|
| Pace | Enter/Space mid-type | Line completes, ▼ shows; next press shows Jonah's replies |
| Mash/hold | echo events; presses <0.25 s after list shows | Ignored |
| Cursor | Up on first / Down on last | Wraps |
| Edges | speaker near left/right/top | Bubble on screen, tail under speaker; flips below near top |
| Esc mid-type | pause menu, then Resume | Type-out frozen, then continues the same line |
| Load/Continue mid-chat | pause menu | Chat closed, Jonah unlocked |
| Remembered reply | pick, save, Continue | `campaign.replies[key]` restored; dependent line matches. No campaign started → nothing stored, fallback text |
| >3 own replies | step data | First 3 + farewell; push_error |

</frozen-after-approval>

## Code Map

All under `game/`.

- `scripts/dialogue_ui.gd`, `scenes/dialogue_ui.tscn` -- the box to replace. Keep its API: `open_dialogue(tree, default_speaker)`, `is_open`, `close_dialogue`, `get_current_node_id`, `choose_option_by_index`, signals `dialogue_closed`, `choice_action`. It currently pauses the tree, uses `PROCESS_MODE_ALWAYS`, and adds a "Bye" fallback.
- `scripts/dialogue_tree_loader.gd` -- `node_for`, `resolve_next`, `END_ID`.
- `scripts/npc.gd` -- `_try_open_dialogue` opens the UI. `get_dialogue_tree` patches through HubOddJob.
- `scripts/hub_odd_job.gd` -- the `patch_dialogue_tree` / `handle_dialogue_action` pattern to copy.
- `scripts/hub_upgrade.gd` -- keep `is_taken`, `is_available`, `accept_blessing` and the toast; drop the panel code and `panel_closed`.
- `scripts/hub_upgrade_shrine.gd` and `scenes/hub_town.tscn` nodes `World/Campfire/InteractZone`, `UpgradeHud/UpgradeDimmer`, `UpgradeHud/UpgradePanel` -- remove; keep `UpgradeToast`.
- `scripts/hub_town.gd` -- `_wire_odd_job` connects `choice_action`; `QUIET_REMOVED` lists the campfire zone.
- `scripts/pause_menu.gd` `_unhandled_input` -- Esc currently closes the dialogue or panel. The load and continue handlers call `_abandon_active_hub_odd_job`.
- `scripts/player.gd` -- no control lock; it reads Input in `_physics_process` and `_physics_top_down`.
- `scripts/save_game.gd` -- `set_campaign_reply` / `campaign_reply` already round-trip, and they store only while a campaign is started.
- The viewport is 640×360 with `canvas_items` stretch.
- Suites touched: `smoke_verify_dialogue`, `_upgrade` (campfire and panel throughout), `_odd_job`, `_map_view` (opens a dialogue).

## Tasks & Acceptance

**Execution:**
- [x] `game/scripts/player.gd` -- `set_controls_locked(bool)` / `is_controls_locked()`. While locked: zero velocity, idle, no move, jump, hop or attack. Story 6.3 reuses it.
- [x] `game/scenes/speaker_bubble.tscn` + `game/scripts/speaker_bubble.gd` -- a reusable bubble that types the line, bobs the ▼ and holds the reply list. `place(anchor, viewport_rect)` clamps it 6 px inside the screen, moves the tail and flips it below the speaker.
- [x] `game/scripts/dialogue_ui.gd` + `.tscn` -- rebuild on the bubble. Pausable; no dimmer, Leave or tree pause; Jonah locked while a chat is open. Per step: the speaker's line, then ▼, then Jonah's replies with the farewell last. Handles `remember`. Test helpers: `advance()`, `is_typing()`, `is_showing_replies()`, `reply_labels()`, `selected_reply()`, `bubble_rect()`. `choose_option_by_index` skips the input guard.
- [x] `game/scripts/dialogue_tree_loader.gd` -- `text_for(node)` applies `text_by_reply`.
- [x] `game/scripts/npc.gd` -- pass itself as the speaker; chain the HubUpgrade patch after the odd-job one.
- [x] `game/scripts/hub_upgrade.gd`, `hub_town.gd`, `scenes/hub_town.tscn`; delete `hub_upgrade_shrine.gd` and its `.uid` -- the blessing goes through the chat.
- [x] `game/scripts/pause_menu.gd` -- Esc opens the menu (the map-view branch stays); load and continue close an open chat.
- [x] `game/scripts/smoke_verify_dialogue.gd` -- rewrite to cover the I/O matrix rows 1–6, the bubble over the NPC, the missing Dimmer and Leave, and the lock and unlock.
- [x] `game/scripts/smoke_verify_bubble_replies.gd` (new) -- I/O row 7 with an inline test tree; covers AC8.
- [x] `game/scripts/smoke_verify_upgrade.gd`, `_odd_job.gd`, `_map_view.gd` -- drive them through the Harbor Friend's replies, keeping every behavioural assertion (AC7).
- [x] `README.md` -- add the new smoke command and drop any mention of the box or the panel.

**Acceptance Criteria:**
- Given Joppa or Jerusalem, when Jonah talks to the Harbor Friend, then his line shows in a bubble with its tail at him, with no dimmer and no bottom box.
- Given the odd job done and no blessing, when Jonah accepts the blessing reply, then the speed bump applies, "Blessing taken!" shows, it survives save and load, and the offer stops appearing.

## Implementation Notes

- `open_dialogue(tree, default_speaker)` takes the speaking Node2D or a name; with no node the bubble anchors on Jonah. A node whose `speaker` is "Jonah" or "player" anchors on the Player (for 6.3).
- Enter, Space and E (interact) advance; Up/Down (arrows or W/S) move the cursor. Up/Down are ignored inside the 0.25 s guard too.
- The Harbor Friend's name tag hides while a chat is open, since the bubble tail sits where it was.
- `smoke_verify_top_down` drops the campfire zone from its poke targets (the zone is gone).

## Plan Change Log

## Review Triage Log

Pass 1 (quick; lens: quick). Verdicts: high 0, medium 0, low 3, false 1, maybe-false 0. Routes: patch 2, reject 2.

| # | Lens | Finding | Verdict | Route | Evidence |
|---|------|---------|---------|-------|----------|
| 1 | quick | Closing a chat unlocks a player lock it didn't set | low | patch | `dialogue_ui.gd` `_lock_player`/`_unlock_player` are unconditional on a single bool. Not reachable in 6.2, but story 6.3 scenes lock Jonah and then open chats. Fix: skip lock and unlock when Jonah is already locked |
| 2 | quick | I/O row 6 "Load mid-chat" untested | low | patch | `smoke_verify_dialogue.gd` only calls `_on_continue_pressed`. Fix: add a load-slot-mid-chat check |
| 3 | quick | `_map_view` task ticked but file unchanged | false | reject | The suite opens a dialogue by name, which `open_dialogue` still accepts, and asserts the map is blocked. No change was needed, and it passes |
| 4 | quick | Tail can't point at speakers left of screen x≈17 | low | reject | The tail clamps 11 px inside a bubble held 6 px from the edge, so it is off by at most ~11 px, only for a speaker within 17 px of the left edge. That's rare in hubs; the fix needs a corner-tail shape, more than a direct correction |

Pass 2 (quick). Verdicts: high 0, medium 0, low 1, false 1, plus 1 carried reject. Routes: patch 1, reject 2.

| # | Lens | Finding | Verdict | Route | Evidence |
|---|------|---------|---------|-------|----------|
| 5 | quick | `_check_pause_mid_type` deadlocks on a timer that does not run while paused | false | reject | `smoke_verify_dialogue` exits 0 and prints OK, including the pause-freeze check, in about 4 seconds. The awaited timer returns while the tree is paused |
| 6 | quick | Side-view lock keeps vertical speed, so Jonah keeps falling and stays on jump or fall | low | patch | The lock cleared only `velocity.x`, then gravity and `move_and_slide` still ran. Top-down already stopped. Hop-while-locked is what story 6.3 asks for, so the tween stays. Fix: zero velocity before gravity, and show idle while locked |
| 7 | quick | The tail cannot sit under a speaker in the outer 17 px, and the edge check skips that | low | reject | carried. Same clamp as row 4; the code still holds the body 6 px in and the tail 11 px inside it. Still rare, and the fix is still a corner tail |

## Design Notes

- Tree additions (optional):
  ```json
  {"label": "Nineveh? But they're our enemies!", "next": "x", "remember": "call_reply", "id": "refuse"}
  "text_by_reply": {"key": "call_reply", "lines": {"refuse": "You look cross…"}}
  ```
  The stored value is `id`, or the label when there's none. `text` is the fallback.
- Anchor: the speaker's `get_global_transform_with_canvas().origin + Vector2(0, -20)`. Jonah's reply bubble anchors on the Player.
- The UI adds the farewell `{"label": "Shalom and farewell", "next": "__end__"}`. Leave an option to turn it off for story 6.3.
- Blessing patch, only when `is_available()`: `greeting_helped` gains "Could you bless me for the road?", leading to `blessing_offer`. The Harbor Friend says "Rest by the fire, friend, and take a blessing for the road: a lasting spring in your step." The replies are "I'll take the blessing." (action `upgrade_accept`, ends the chat) and "Not right now." (ends the chat).

## Verification

**Commands** (repo root, Godot console exe per README):
- `smoke_verify_dialogue`, `_bubble_replies`, `_upgrade`, `_odd_job` -- each prints OK, exit 0
- every other suite in README -- OK, exit 0

**Manual checks:**
- Run windowed at 1280×720 in Joppa. Talk to the Harbor Friend, then do the odd job and the blessing. Screenshot the bubble and the reply list and compare them against DESIGN.md.
