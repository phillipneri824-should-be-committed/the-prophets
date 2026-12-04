---
title: "Start Jonah's new game in Gath-hepher"
type: feature
ticket: '1'
created: '2026-12-03'
status: built
baseline_revision: 'de09461c0f95993bba1c626bbd61968062c034fb'
route: full
route_source: pinned
risk: high
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
  - '{project-root}/_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/tickets/story-start-jonah-s-new-game-in-gath-hepher.md'
  - '{project-root}/_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md'
  - '{project-root}/_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/DESIGN.md'
  - '{project-root}/_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/mockups/title-and-select.html'
  - '{project-root}/docs/art-standards.md'
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** The game boots straight onto the overworld with no title, no way to pick a prophet, and a save that knows nothing about story progress. Every Jonah beat after this one needs a front door, a home town, and campaign progress that survives quitting.

**Approach:** Boot to a title screen with prophet selection. Make Gath-hepher a real hub-pattern town that Jonah's new game opens in. Add a backward-compatible `campaign` block to every save, a chapter-start autosave, and a "Saved"/"Couldn't save" note.

## Boundaries & Constraints

**Always:**
- Old saves (no `campaign` key) load into their saved scene. Jonah's story counts as not started, and the arrow points to Gath-hepher.
- Joppa, Jerusalem, the overworld, every site's map entry, the pause menu (Esc) and its five named slots keep working. Every existing smoke suite stays green, updated only where it asserts the old boot or Gath-hepher's blank scene.
- Follow the UX contract (EXPERIENCE.md, DESIGN.md) and the art standards: 640×360 canvas, palette colours only, ▶ cursor, keyboard only.
- Text is exactly: tagline "walk with the called"; "New game"; "Continue" with "Jonah · The call" under it; "Start a new game? Your Continue save will be replaced. Saves in your slots are kept." (No/Yes, No selected); "That save couldn't be loaded."; "Saved"; "Couldn't save".

**Never:**
- No story scene, speaker bubble, heaven balloon or reply list. Those are story 6.2 (speaker bubbles) and 6.3 (the call). The hub conversation box stays as it is.
- No chapter-clear autosave and no arrow change to Joppa (story 6.4).
- No locked sites or locked prophet cards, and no one-line hooks on cards.
- New game never deletes or rewrites named slot files.

**Decisions (2026-12-03):**
- Gath-hepher is a quiet home town: hub layout with tiles, tents, campfire, crate, signs and the west gate to the map. No Harbor Friend, odd job, upgrade shrine or east adventure exit.
- Jonah's card shows "5 chapters", one per Jonah beat: The call, Ship and storm, The great fish, Road to Nineveh, Nineveh.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| First launch | no autosave | Title shows New game only, selected | — |
| Has save | readable autosave with campaign | Continue shown first, labelled "Jonah · The call" | — |
| Old save | autosave without `campaign` | Continue shown with no second line; loads saved scene; arrow → Gath-hepher | — |
| Unreadable save | autosave exists but bad JSON / missing position | Continue picked → message on title; New game still works | No crash, no scene change |
| New game, no save | New game → Jonah | Fade into Gath-hepher, campaign = Jonah / The call, autosave written, "Saved" ~1 s | — |
| New game over save | New game → Jonah with autosave | Confirm prompt, No selected; No → title, save untouched; Yes → new game, slots untouched | — |
| Autosave write fails | write error at chapter start | "Couldn't save" chip, play continues | push_error only |
| Esc | prophet selection / confirm | Back to title | — |

</frozen-after-approval>

## Code Map

All paths under `game/`.

- `project.godot` -- `run/main_scene` is `res://scenes/overworld.tscn`; change it to the title scene. The only autoload is `SaveGame`. The `pause` action is Esc. The `ui_*` actions use Godot's defaults: Enter and Space are ui_accept.
- `scripts/save_game.gd` (autoload `SaveGame`):
  - `AUTOSAVE_PATH` (L6) is the Continue save; slots are `slot_path(i)` (L306).
  - `capture_payload` (L217) and `apply_payload` (L237): every newer key falls back to a default. Add `campaign` the same way.
  - `continue_from_autosave` (L426) and `load_from_slot` (L318) go through `_ensure_scene_for_payload` (L389). They need a player in the tree, so add a title-safe Continue entry point.
  - `try_entry_autosave` (L100) has a first-boot branch. `_write_json` (L285) returns false on failure. `active_gate_id` (L179) and `set_active_gate` emit `guidance_changed`.
- `data/sites.json` -- `active_gate: "jerusalem"`; the `gath_hepher` row (L6) has no `scene`. Add `"scene": "res://scenes/town_gath_hepher.tscn"`.
- `scripts/site_registry.gd` -- `scene(id)` (L92) falls back to `BLANK_SCENE`; `active_gate()` (L111). Reuse; no change expected.
- `scenes/hub_town.tscn` and `scripts/hub_town.gd` -- the hub pattern:
  - `town_id`, the `_apply_signage` match (L52-65), `_apply_town_look`.
  - `_apply_overworld_return_portal` (L80) returns the player through the west gate to `WorldMap.return_spawn(town_id)`.
  - The scene also holds HarborFriend, HubOddJob, HubUpgrade (the campfire), the east AdventureExit, PauseMenu and DialogueUI.
- `scenes/town_joppa.tscn` and `scenes/town_jerusalem.tscn` -- 6-line inherited scenes that set `town_id`; copy this for Gath-hepher.
- `scripts/town_tiles.gd` -- L67 treats `town_id()=="joppa"` as coastal; Gath-hepher is inland.
- `scripts/pause_menu.gd` -- `_refresh_slot_labels` shows "Slot N (display name)". Make the label carry the campaign label when one is present.
- `scripts/hub_odd_job.gd` L91-102 -- the toast pattern (Label plus Timer) to model the Saved chip on.
- `art/characters/player/player.tres` -- the player sprite is Jonah. There is no separate Jonah art; use it on the prophet card.
- Smoke suites (`scripts/smoke_verify*.gd`, each run on its own; commands in `README.md` L32-130). Ones that will need updating:
  - `smoke_verify_sites.gd` L82-84 asserts Gath-hepher opens the blank scene.
  - `smoke_verify_hub.gd` L41-75 checks the overworld first-boot autosave, and L241-272 the legacy save.
  - `smoke_verify_town_art.gd` L9-10 lists the towns.
  - `smoke_verify_map_view.gd` L51/101 byte-compares the autosave.
- `README.md` L22 says the game boots into the overworld; update it.

## Tasks & Acceptance

**Execution:**
- [x] `game/scripts/campaign.gd` (new, `class_name Campaign`) -- a static prophet table (Jonah: id, name, sprite, chapters list, home site `gath_hepher`) plus default/new-campaign dicts `{prophet, chapter, flags:{}, replies:{}}` and `label(campaign)` → "Jonah · The call" -- one source for cards, labels and saves.
- [x] `game/scripts/save_game.gd` -- add campaign state with `capture_payload`/`apply_payload` round-trip (absent → not started, active gate falls back to `gath_hepher`); `has_autosave()`, `autosave_label()`; `start_new_campaign(prophet_id)` that resets session state (visited sites, guidance, blessing) but never touches slots; `continue_from_title()` returning an error string; a chapter-start autosave that emits a `save_noted(ok: bool)` signal -- saves carry story progress.
- [x] `game/data/sites.json` -- `active_gate` → `gath_hepher`; Gath-hepher row gets its town scene -- arrow and map entry point at the home town.
- [x] `game/scenes/town_gath_hepher.tscn` + `game/scripts/hub_town.gd` -- inherited hub town with `town_id="gath_hepher"`, signage case, quiet contents per the Decisions (remove or disable HarborFriend, HubOddJob, HubUpgrade, AdventureExit for this town) -- the real home town.
- [x] `game/scenes/save_note.tscn` + script -- CanvasLayer chip bottom-right (note-surface/note-ink, 8 px), listens to `SaveGame.save_noted`, shows ~1 s; instance in hub town and overworld -- chapter-start save feedback.
- [x] `game/scenes/title_screen.tscn` + `game/scripts/title_screen.gd` -- dimmed Gath-hepher backdrop (tiles only, no gameplay nodes, no autosave), title, tagline, menu with ▶ cursor, confirm prompt, error message, prophet selection cards; fade to Gath-hepher on Jonah -- the front door.
- [x] `game/project.godot` -- main scene → title screen.
- [x] `game/scripts/pause_menu.gd` -- slot labels include the campaign label when present.
- [x] `game/scripts/smoke_verify_title.gd` (new) + updates to the suites listed in the Code Map -- cover the I/O matrix and the old-save fixture.
- [x] `README.md` -- boot description and the new smoke command.

**Acceptance Criteria:**
- Given the game boots, when loading finishes, then the title screen shows over the dimmed Gath-hepher scene, and Up/Down move the ▶ cursor while Enter or Space picks.
- Given prophet selection, then exactly one open Jonah card shows the sprite, the name and the chapter count, with no lock and no hook.
- Given Jonah's new game, when it starts, then the player walks Gath-hepher, and the west gate returns them to the map beside the Gath-hepher marker. Walking onto that marker enters the town again.
- Given a Jonah save in a named slot, when it is loaded from the pause menu, then the prophet, chapter, flags, replies and guidance all come back, and the slot label reads "Jonah · The call".
- Given a save written by the baseline build (`de09461`), when Continue is picked, then it lands where it was saved.

## Design Notes

- Campaign dict shape (saved under key `campaign`; absent = not started):
  ```gdscript
  {"prophet": "jonah", "chapter": "the_call", "flags": {}, "replies": {}}
  ```
  Guidance stays in its existing `guidance` key. The new game sets `active_gate` to Gath-hepher until story 6.4 points it to Joppa.
- `continue_from_title()`: read the autosave. If it is unreadable or has no position, return "That save couldn't be loaded." Otherwise set the pending payload, change to its `scene_path`, and apply it once the scene's player exists. Reuse `_ensure_scene_for_payload` instead of writing a second loader.
- The first-boot branch of `try_entry_autosave` can no longer fire from the overworld on a fresh launch. Keep it, but make sure the chapter-start autosave and the entry autosave don't both write on a new game. Exactly one write happens, and it carries the campaign.
- Title backdrop: instance the town tile layer for `gath_hepher` with a dark overlay. Don't instance the full hub scene, because its `_ready` autosaves.

## Verification

**Commands** (from repo root; Godot console exe per README):
- `Godot_v4.7.2-stable_mono_win64_console.exe --path game --headless -s res://scripts/smoke_verify_title.gd` -- expected: "smoke_verify_title: OK", exit 0
- every suite listed in README (smoke_verify, _saves, _hub, _combat, _dialogue, _odd_job, _upgrade, _top_down, _art, _player_anim, _town_art, _world_map, _sites, _map_view) -- expected: each prints OK, exit 0

**Manual checks:**
- Launch the game windowed: the title, the cards, the confirm prompt and the Saved chip match the mockup's intent at 1280×720.
- Write a save on baseline `de09461` and Continue from it on this branch. It lands where it was saved, and the arrow points to Gath-hepher.


## Implementation Notes

- Implemented by a fresh subagent from this plan. All 14 existing smoke suites and the new `smoke_verify_title` pass (exit 0).
- The old-save fixture in `smoke_verify_title.gd` is an autosave written by the baseline `de09461` build before any change, so the manual baseline-save check is automated.
- Gath-hepher goes quiet at runtime: `hub_town.gd` removes the busy hub nodes for towns in `QUIET_TOWNS`.
- `save_game.gd` gained two test-only hooks: `set_autosave_write_path_for_test` and `autosave_write_count`.
- The 1280×720 manual check was done from screenshots of the title, the card, the confirm prompt and the Saved chip.

## Plan Change Log

## Review Triage Log

Pass 1 (thorough; lenses: blind-hunter, edge-case-hunter, verification-gap, intent-alignment). Verdicts: high 0, medium 1, low 8, false 4, maybe-false 0, plus 6 rejected or deferred low. Routes: patch 8, defer 3, reject 10.

| # | Lens | Finding | Verdict | Route | Evidence |
|---|------|---------|---------|-------|----------|
| 1 | blind | New game keeps the stale checkpoint position | false | reject | `hub_town.gd` `_ready` calls `initialize_start_checkpoint(player.global_position, town_id)` before `try_entry_autosave`, so the position is reset before the chapter-start save |
| 2 | blind | A failed `start_new_campaign` leaves state half reset | low | reject | It fails only when `change_scene_to_file` fails after `ResourceLoader.exists` passed, which is unlikely; a fix needs snapshot and restore logic |
| 3 | blind, edge, vgap | A late Continue failure strands the player after the title is freed | medium | patch | Reachable through a save with non-numeric position values: `check_autosave` passes, then `apply_payload` fails after the scene change. Fixed by type-checking the position in `_payload_has_position`, so the failure stays on the title. Plus a smoke case |
| 4 | blind, edge | A stale `_chapter_start_save_pending` fires on a later scene | low | reject | Only reachable if the home scene has no Player, which the shipped scene always has; the fix adds state guards |
| 5 | blind, edge | `set_campaign_chapter` accepts unknown ids that silently reset on load | low | patch | Real harm for stories 6.3 and 6.4 code; validating against `Campaign.chapter_name` is a direct correction |
| 6 | blind | The smoke backup of the user's saves lives only in memory | low | defer | The existing suites already overwrite `user://` saves; this is a pre-existing test pattern |
| 7 | blind, edge | A null title from `_open_title` is dereferenced in three checks | low | patch | Direct guard |
| 8 | blind | Smoke coverage gaps (Space key, scene missing, error returns) | low | reject | Space is Godot's default `ui_accept`; the other branches are defensive. The `smoke_verify_hub` claim is false: it ran and passed unchanged |
| 9 | blind | `docs/world-map.md` says adding `scene` is all a site needs | low | patch | Gath-hepher also needed signage and the quiet list; doc correction |
| 10 | blind | Save files re-parsed on every menu render | low | reject | At most 6 small files per keypress; negligible |
| 11 | blind, edge | The slot label drops the slot display name when there is a campaign | false | reject | Pause-menu saves use the display name "Slot N", so the old label repeated the slot number; the campaign label is what the story asks for |
| 12 | blind | The unreadable-save title stays awkward (Continue kept, confirm shown) | low | reject | Follows the story: the confirm appears whenever a Continue save exists (AC6), and the unreadable case keeps Continue (AC7) |
| 13 | blind | No way back to the title from the pause menu | low | defer | Not asked for by the story or the UX contract; noted for later |
| 14 | blind | The title backdrop duplicates hub layout and palette literals | low | defer | Drift risk when story 6.3 dresses Gath-hepher; needs a shared sub-scene, not a small fix |
| 15 | blind | `smoke_verify_title.gd.uid` missing | low | patch | Godot generates it; added so the change is complete |
| 16 | blind | Plan bookkeeping stale | false | reject | About the plan file only; no code defect |
| 17 | edge | A failed chapter-start write leaves the session inactive, so arrival autosaves are skipped | low | reject | Same pattern as the pre-existing entry autosave; later writes to the same path would fail too |
| 18 | edge | SaveNote layer 95 sits under the TitleFadeIn cover (layer 120) | low | patch | The chip is hidden for the first ~0.35 s of its ~1.1 s; the fix is a direct layer change |
| 19 | vgap | Title Continue of a pre-towns save (no `scene_path`) is untested | gap | patch | Pre-verified; add a smoke case |
| 20 | vgap | The slot-label fallback to the display name for a no-campaign save is untested | gap | patch | Pre-verified; add an assertion |
| 21 | intent | The tests exercise the API surface (injected actions, `_travel()`), not real boot, keys or relaunch | false | reject | Descriptive; this is the project's established smoke style, and the manual checks cover boot and visuals |

Pass 2 (quick). Verdicts: high 0, medium 0, low 1, false 1. Both rejected.

| # | Lens | Finding | Verdict | Route | Evidence |
|---|------|---------|---------|-------|----------|
| 22 | quick | The "Couldn't save" chip is too narrow, so the text draws past the note background | false | reject | Default font at size 8 measures 52×12 for "Couldn't save". The chip is 54×14 with 5 px horizontal and 2 px vertical padding, so the overflow past the 44×10 content box stays inside the panel |
| 23 | quick | The title ▶ cursor never nudges 1 px the way the reply-list cursor does | low | reject | The cursor is on screen and moves with Up/Down, which is the acceptance criterion. A missing 1 px twitch is unlikely to be met as a defect in play, and the fix adds an animation loop rather than a direct correction |
