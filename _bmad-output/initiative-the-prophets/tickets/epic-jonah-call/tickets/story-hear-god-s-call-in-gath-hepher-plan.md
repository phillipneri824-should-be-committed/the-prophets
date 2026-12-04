---
title: "Hear God's call in Gath-hepher"
type: feature
ticket: '3'
created: '2026-12-04'
status: built
baseline_revision: '9491ae62438965a5c7a09a869f0ef140e3bc33b4'
route: full
route_source: pinned
risk: high
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
  - '{project-root}/_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/tickets/story-hear-god-s-call-in-gath-hepher.md'
  - '{project-root}/_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md'
  - '{project-root}/_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/DESIGN.md'
  - '{project-root}/_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/mockups/call-scene.html'
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** A new Jonah game opens in a quiet Gath-hepher where nothing happens. The call must play there, and its scene pattern (lines, emotes, God's heaven balloon, a remembered reply) is the one every later beat reuses.

**Approach:** A data-driven story scene player: a JSON script of steps, played by a director in the town that locks Jonah, uses the existing speaker bubble and reply list, and adds an emote chip and a heaven balloon with light. The call is its first script.

## Boundaries & Constraints

**Always:**
- Story ACs 1–8 hold. Visuals and pace follow DESIGN.md (heaven-balloon, emote) and EXPERIENCE.md (Story scene, Heaven balloon, Emote, F1 steps 3–5, F3).
- No bars, panels, dimmer or "Story" tag. No figure with God's words. The light fades about 0.6 s and never flashes.
- The scene's results (stored reply, "played" flag) are committed only when the scene ends. While a scene plays, the window-close autosave writes nothing.
- Hub chats (6.2), Gath-hepher's map entry and its saves (6.1) behave as before. Existing smoke suites stay green.

**Never:**
- No reaction to the reply, walk west, chapter clear or arrow change: story 6.4 (Run for Joppa).
- No quiz, voice, text sounds or longer acting than emotes. No new font (default font until the OFL serif PR).
- No skip button or skip key, and no `get_tree().paused` for the scene itself.

**Decisions (2026-12-04):**
- Wording approved as written (AC7). Neighbour: "Morning, Jonah! Fine day in Gath-hepher." Jonah: "It is! Not a cloud in the sky." God: "Jonah, son of Amittai." / "Get up and go to Nineveh, that great city. Tell them I have seen the wrong they do." Jonah's replies: "Nineveh? But they're our enemies!" (id `enemies`) · "…" (id `silent`).
- The neighbour reuses the Harbor Friend sprite, as the mockup does. No new art.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected |
|----------|--------------|----------|
| New game | campaign jonah, chapter the_call, not played | Scene starts after the fade-in and "Saved" |
| Already played | flag set | No scene; Jonah free |
| No campaign / old save | Gath-hepher from the map | No scene |
| Mash or hold | Enter/Space, echoes, other keys | One step per press; emote and light steps ignore presses; echoes ignored |
| Esc mid-type | pause menu, Resume | Type-out, emote and light frozen, then continue the same step |
| Window closed mid-scene | quit | Autosave not written; Continue replays from the start and asks again |
| Continue or Load mid-scene | pause menu | Scene stops cleanly, state reloads, and it replays if the loaded campaign has not played it |
| Pick reply | Enter on a reply | Reply id stored under its key in campaign replies when the scene ends; Jonah unlocked |

</frozen-after-approval>

## Code Map

All under `game/`.

- `scripts/dialogue_ui.gd` -- reuse for every bubble line and the reply list. `open_dialogue(tree, speaker)`, `dialogue_closed`, `choice_action`, `advance()`, `is_*` helpers. `_lock_player` already skips a Jonah locked by someone else. `add_farewell` is an export. `_pick` writes `remember` straight to SaveGame, so the scene must not use `remember`; it uses an `action` instead.
- `scripts/speaker_bubble.gd` -- styling constants (PAPER, INK, OUTLINE, RADIUS, TYPE_CPS, the ▼ bob) to copy for the heaven balloon and emote chip.
- `scripts/player.gd` -- `set_controls_locked`, `_facing_dir`, `_update_animation`, `plane_facing_name`, and the `Sprite` node (for the hop). There is no public facing setter yet.
- `scripts/hub_town.gd` -- `_ready` order: quiet-town strip, then `try_entry_autosave` (the chapter-start autosave on a new game). Gath-hepher is quiet: no NPCs.
- `scenes/town_gath_hepher.tscn` -- an inherited `hub_town.tscn` with `town_id = "gath_hepher"`. Player spawns at (120, 260) with the camera on him; the viewport is 640×360.
- `scripts/save_game.gd` -- `_notification` WM_CLOSE → `autosave_from_scene()`. `apply_payload` sets `_campaign` (Continue and Load call it, sometimes in the same scene without a reload). `set_campaign_flag`, `campaign_flag`, `set_campaign_reply`, `campaign()`.
- `scripts/title_screen.gd` `_add_fade_in` -- 0.1 s plus a 0.5 s fade over the new scene.
- `scripts/pause_menu.gd` -- `_on_continue_pressed` / `_on_load_slot_pressed` call `_close_open_chat()` after a same-scene restore.
- `scripts/campaign.gd` -- campaign shape: `flags`, `replies`, `chapter`.
- `art/characters/npcs/harbor_friend.tres` -- the only NPC sprite.
- Smoke pattern: `scripts/smoke_verify_bubble_replies.gd` (backs up the autosave and campaign, drives the UI with `advance()`).

## Tasks & Acceptance

**Execution:**
- [x] `game/scripts/player.gd` -- `face(dir: Vector2)` sets the facing and idle animation, and `hop(px)` bounces the Sprite. Used while locked.
- [x] `game/scripts/emote.gd` -- an emote chip spawned over a Node2D: "!" or "?" in a white rounded-3 chip, popping in with a 4 px hop and holding 0.8 s. A pausable `play()` the director awaits.
- [x] `game/scenes/heaven_balloon.tscn` + `game/scripts/heaven_balloon.gd` -- a light overlay (glow and rays from the top edge) plus the balloon per DESIGN.md: 300 px, 22 px from the top, 10 px corners, gold and outline border, tail up off the screen, two slow sparkles, 12 px heaven ink at 30 cps, ▼. Provides `light_in()` / `light_out()` (0.6 s tweens), `show_line(text)`, `advance()`, `is_typing()`, `is_line_done()`, `line_text()`, `abort()`. Handles its own Enter/Space/E input while a line shows. Pausable.
- [x] `game/scripts/dialogue_ui.gd` -- `open_dialogue` accepts an options dictionary with `farewell: false`. A node with empty `text` goes straight to its replies (with the input guard). Hub behaviour is unchanged.
- [x] `game/scripts/story_scene.gd` -- the director (Node). `play(script: Dictionary)` runs the steps `say`, `face`, `emote`, `light`, `heaven`, `ask` and `wait` in order, with Jonah locked. `ask` buffers the pick. At the end it commits the replies and the `played_flag`, unlocks Jonah and emits `finished`. `abort()` cancels through a run token, hides everything and unlocks Jonah. `is_playing()`. While it plays, it tells SaveGame that a scene is active. Test helpers: `current_step()`, `step_kind()`.
- [x] `game/scripts/story_trigger.gd` -- in a town, loads a script path. After about 0.8 s (pausable), it plays the script if the campaign's prophet and chapter match and its flag is unset. It restarts that check when SaveGame says a payload was applied.
- [x] `game/scripts/save_game.gd` -- `set_story_scene_active(bool)`, so `autosave_from_scene()` returns false while a scene plays, and a `payload_applied` signal emitted at the end of `apply_payload`.
- [x] `game/data/scenes/jonah_call.json` -- the call script, with the approved wording.
- [x] `game/scenes/town_gath_hepher.tscn` (and `hub_town.gd` if the quiet strip needs it) -- add a Neighbour (a non-interactive sprite near Jonah's spawn, in frame), StoryScene and StoryTrigger nodes, and HeavenBalloon. Joppa and Jerusalem are unchanged.
- [x] `game/scripts/smoke_verify_story_scene.gd` (new) -- an inline test-only script (lines, emote, heaven, ask) driven with no person, plus the call itself from new game to the stored reply. Covers the matrix rows: lock, ignored presses on emote and light, echoes, no skip, pause freeze and resume, the window-close guard, abort plus replay on a same-scene Continue, the flag preventing a replay, no campaign meaning no scene, the stored reply, and unlock at the end.
- [x] `README.md` -- add the new smoke command.

**Acceptance Criteria:**
- Given a new Jonah game, when Gath-hepher has faded in and saved, then the call plays from the greeting to the reply list with no on-screen frame, and God's balloon appears top-centre with light and no figure.
- Given a reply was picked, when the scene ends, then Jonah walks freely and the reply survives an autosave and Continue.

## Implementation Notes

- `jonah_call.json` opens with `{"face": "jonah", "dir": "right"}` so Jonah turns to the neighbour (placed at (164, 260), just right of his spawn) before the greeting.
- Awaited timing lives on tweens bound to the town's nodes (emote chip, balloon, director, trigger), never on `SceneTree` timers, so the pause menu freezes them and a scene change frees them without resuming a dead coroutine.
- The heaven balloon's outline and glow are two panels behind the gold-bordered body (expand margins), and the sparkles are drawn as 5 px pixel crosses rather than glyphs. The light is a radial gradient from above the top edge plus five faint rays, faded with `modulate.a`.
- `smoke_verify_title` now expects the call to be playing after the new game's fade-in and "Saved", then aborts it before its walk check (Jonah is locked by the call otherwise). Behaviour change by design, not a regression.

## Plan Change Log

## Review Triage Log

Pre-review (step 3 matrix audit): the "Continue or Load mid-scene" row had no Load test. `_check_load_mid_scene` was added, saving and loading slot 5 mid-call; the slot is backed up and restored.

Pass 1 (thorough; lenses: blind-hunter, edge-case-hunter, verification-gap, intent-alignment). Verdicts: high 0, medium 4, low 8, false 13, maybe-false 0. Routes: patch 6, reject 19.

| # | Lens | Finding | Verdict | Route | Evidence |
|---|------|---------|---------|-------|----------|
| 1 | edge-case, blind | Aborted heaven step's coroutine resumes on the replay's `line_closed` and hides the balloon between back-to-back heaven lines | medium | patch | `heaven.abort()` never emits `line_closed`, and `_heaven_line` has no token check. Aborting at God's 2nd line (as the smoke does) then replaying makes the old coroutine hide the balloon after the 1st line, and it pops in again. Fix: token check after the await |
| 2 | verification-gap | No check that a hub chat after a story scene still ends with the farewell | medium | patch | Pre-verified gap: `_farewell` is per-chat state, and no smoke opens a farewell chat on a UI that ran a scene. Add the check |
| 3 | verification-gap | `_exit_tree` clearing the scene-active flag on a cross-scene Load is untested | medium | patch | Pre-verified gap. A broken `_exit_tree` would stop window-close autosaves for the session. Add a cross-scene Load check |
| 4 | verification-gap | Heaven type-out and light fade never checked under pause | medium | patch | Pre-verified gap: the pause check only reads the speaker bubble. Add pause checks on the heaven and light steps |
| 5 | blind | `_ask` hard-codes `"__end__"` | low | patch | Direct correction to `DialogueTreeLoader.END_ID` |
| 6 | blind | README entry is one long sentence and doesn't say the smoke borrows slot 5 | low | patch | It touches a user slot (restored), which other entries note. Direct rewrite |
| 7 | blind | The call's result isn't autosaved when the scene ends | low | reject | By design: saves happen at chapter moments (the chapter-clear autosave is story 6.4) and on window close, which now saves the flag and reply. A crash before then replays the call, as F3 allows |
| 8 | blind, edge-case | Trigger may start the scene over an open NPC chat or the map view | false | reject | Gath-hepher has no talkable NPC (quiet town strips the Harbor Friend; the neighbour is a prop), and the map view is blocked in towns (`smoke_verify_map_view`). A Continue mid-chat elsewhere changes scene, freeing the chat |
| 9 | edge-case | Scene unlocks a player another owner locked | false | reject | Only DialogueUI locks Jonah besides scenes, and no chat can be open in Gath-hepher when the trigger fires (row 8) |
| 10 | blind | Fixed 0.8 s delay isn't tied to the fade or the save | false | reject | The chapter-start autosave runs synchronously in `hub_town._ready`, the same frame the trigger's tween starts. The fade is 0.6 s on the same tween clock, and the smoke asserts the fade is gone before the call starts |
| 11 | blind, edge-case | `hop()` caches a wrong base Y if a plane hop is in the air | false | reject | `_plane_hop` needs `allow_plane_jump` (off) and an unlocked player. `hop()` runs only while the scene has Jonah locked |
| 12 | blind | Emote runs about 1.1 s, not 0.8 s; hop constant defined twice | false | reject | The spec is pop (0.2 s), hold about 0.8 s, then go: that's what it does. Two named constants for two separate hops (sprite and chip) cause no named harm |
| 13 | blind | Scene scripts aren't validated at load | low | reject | One authored script, and bad steps `push_error`. A validator adds complexity for no reachable case today |
| 14 | blind | Neighbour is a prop with harbour art, can't be talked to after the call | false | reject | The sprite was the user's choice (option a). The neighbour's reaction and later lines are story 6.4 |
| 15 | blind | `abort()` leaves Jonah facing up, wait tweens and suspended coroutines | false | reject | Replay's first step faces him right. A finished wait tween resumes into the token check and returns. Killed light tweens leave inert suspended frames. The only harmful case is row 1 |
| 16 | blind | Scene-active guard is narrower than its comment | false | reject | The comment and plan claim only the window-close autosave. Entry and arrival autosaves can't happen with Jonah locked in town, and a slot save mid-scene holds nothing from the scene (replies are buffered; asserted in `_load_mid_scene`) |
| 17 | blind | Smoke misses old-save Continue, other keys opening overlays, quit to title | false | reject | Old saves are covered in `smoke_verify_title`, and overlays are blocked in towns (`smoke_verify_map_view`). The pause menu has no quit to title |
| 18 | blind | Smoke checks depend on order | low | reject | Developer friction only; the suite runs as one fixed sequence |
| 19 | blind | Heaven balloon grows past 5 lines; `layer` set twice | low | reject | Writers split long lines (EXPERIENCE.md State Patterns), and the approved lines fit. The duplicated layer is harmless |
| 20 | blind | Emote spawn uses `load` in a static function; fallback font | false | reject | It works and is cached. Speaker bubbles also use `ThemeDB.fallback_font`, so the fonts match |
| 21 | blind, intent | Diff leaves out project.godot, .uid files and the plan | false | reject | project.godot differs only in line endings, .uid files are generated ids, and the plan isn't code |
| 22 | edge-case | Script with no `played_flag` replays on every entry | low | reject | Only one script, and it has the flag. Authoring-time concern |
| 23 | edge-case | Empty-text shortcut changes hub nodes with no text | low | reject | No hub data has an empty `text`, and the old behaviour (an empty bubble) wasn't wanted. Hub smokes stay green |
| 24 | intent | Reuse is proven at the format and director layer only; the reply is stored but nothing reads it | false | reject | Descriptive. The plan scopes reuse to scripts and director (AC8), and reading `call_reply` is story 6.4 |
| 25 | intent | Shared DialogueUI change has no hub regression check | false | reject | The four hub chat smokes exercise the default path and pass. Row 2 adds the after-scene check |

Pass 2 (quick). Verdicts: high 0, medium 0, low 0, false 1. Rejected.

| # | Lens | Finding | Verdict | Route | Evidence |
|---|------|---------|---------|-------|----------|
| 26 | quick | A new game can walk out the west gate during the 0.8 s delay, before the call locks Jonah | false | reject | `_schedule_check` calls `_hold_player` as soon as `should_play()` is true, which a new game is. Jonah is locked at the spawn for the whole delay, so he cannot reach the gate |

## Design Notes

- Script shape (`jonah_call.json`):
  ```json
  {"id": "jonah_call", "prophet": "jonah", "chapter": "the_call", "played_flag": "heard_call",
   "actors": {"neighbour": "World/Neighbour"},
   "steps": [{"say": "neighbour", "text": "Morning, Jonah! …"}, {"face": "jonah", "dir": "up"},
     {"emote": "jonah", "mark": "!"}, {"light": "in"}, {"heaven": "Jonah, son of Amittai."},
     {"light": "out"}, {"ask": "jonah", "remember": "call_reply",
      "replies": [{"id": "enemies", "label": "…"}, {"id": "silent", "label": "…"}]}]}
  ```
- `say` and `ask` each open a one-node DialogueUI tree (no farewell) and await `dialogue_closed`. `ask` uses an empty-text node, and each reply carries `action: "story_reply:<id>"`.
- A step's `"jonah"` actor is the Player. Other actors are node paths from the town root.
- The director lives in the town scene, not as an autoload, so a scene change frees it.

## Verification

**Commands** (repo root, Godot console exe per README):
- `smoke_verify_story_scene` -- prints OK, exit 0
- `smoke_verify_dialogue`, `_bubble_replies`, `_title`, `_saves`, `_hub`, `_top_down`, `_town_art` and every other README suite -- OK, exit 0

**Manual checks:**
- Run windowed at 1280×720: New game → Jonah. Watch the call, mash Enter, press Esc mid-line and Resume, then pick a reply. Screenshot the heaven balloon and compare it with DESIGN.md and the mockup.
