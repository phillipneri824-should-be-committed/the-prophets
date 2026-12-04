---
title: 'Every site can be entered'
type: feature
ticket: '4'
created: '2026-12-03'
status: built
baseline_revision: '7397ec42ee3e26378a73b32e1f5c93a195c78e74'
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

**Problem:** Story 5.2 made most map sites locked: walking onto them shows a "not yet" bubble and nothing else. The user's rule (initiative C7, 2026-12-03) is that no overworld site is ever locked; any player can enter any site at any time.

**Approach:** Every registry site gets a portal. A site that names its own scene (Joppa, Jerusalem) keeps it; any other site opens one shared blank default place that shows the site's name and has an exit back to the map beside that site's marker. The locked state, the "not yet" lines and the not-yet area are removed.

## Boundaries & Constraints

**Always:** Joppa and Jerusalem behave exactly as before (hub pattern, epic C3). Map layout, routes, walk times, the whole-map view and the gate arrow stay as built in 5.1–5.3. Entering any site marks it visited. Saves and Continue work in the blank place, and saves from before this story still load.

**Never:** No people, props, story or dialogue in the blank place. No per-site blank scenes. No real Gath-hepher or Nineveh town (Jonah epics; Gath-hepher is 6.1). No change to the map generator's geography.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Enter unbuilt site | Player walks onto Tyre's marker | Blank place loads showing "Tyre"; Tyre is visited | No error |
| Leave blank place | Player walks into its exit | Back on the map beside Tyre's marker; arrival autosave | No error |
| Enter built site | Player walks onto Joppa | Joppa town as before | No error |
| Save in blank place | Slot save or quit autosave in "Babylon", then Continue | Loads the blank place named "Babylon" at the saved spot | Missing/unknown site id in the save: blank place falls back to a plain "Somewhere" name and its exit returns to Joppa's spawn |
| Old save | Save from before this story (has `visited_sites`, no blank-site key) | Loads where it was saved | No error |
| Story gate override | Guidance active gate set to Nineveh | Arrow points to Nineveh (now enterable) | No error |
| New registry row | A made-up row with no scene | Shows on the map with a portal to the blank place | No error |

</frozen-after-approval>

## Code Map

- `game/data/sites.json` -- drop every `state` and `not_yet` key and the file-level `not_yet`; update `about`. Gath-hepher keeps no `scene` (6.1 adds it).
- `game/scripts/site_registry.gd` -- remove `LOCKED`, `DEFAULT_NOT_YET`, `default_state`, `not_yet_text`. `state(id, visited)` returns `visited` or `active`, and `""` for an unknown id. Add `const BLANK_SCENE := "res://scenes/blank_site.tscn"`; `scene(id)` returns the row's scene or `BLANK_SCENE`; `is_enterable(id)` = `has_site(id)` and the scene exists. Update header comment.
- `game/scripts/near_east_map.gd` (lines 11–18, 163–199) -- always add `_portal(sid)`; drop `LOCKED_SCRIPT`, `LOCKED_TINT`, the NotYet branch and header lines about locking. `_portal` already uses `SiteRegistry.scene(id)`.
- `game/scripts/locked_site.gd` (+ `.uid`) -- delete; nothing else uses it after the map change.
- `game/scripts/scene_portal.gd` -- before travel, when `site_id` is set call `SaveGame.set_current_site(site_id)`.
- `game/scripts/save_game.gd` -- add `_current_site: String` with `set_current_site`/`current_site`; payload key `"site_id"` written by `capture_payload`; in `_ensure_scene_for_payload` set `_current_site` from `data.site_id` before `change_scene_to_file` (the blank place's `_ready` runs before `apply_payload`); `apply_payload` also restores it. Fix the `site_state` comment (no "locked").
- `game/scripts/blank_site.gd` + `game/scenes/blank_site.tscn` (new) -- small fenced walkable place (reuse `town_tiles.gd` palisade/ground look via a plain ground, or a simple TileMapLayer fill with `terrain.tres`), `Player` instance (`scenes/player.tscn`, top-down like the towns), `PauseMenu` instance, a big `SiteName` label, and `World/OverworldExit` (`scene_portal.gd`) with `target_scene = res://scenes/overworld.tscn`. `_ready`: read `SaveGame.current_site()`, set the label to `SiteRegistry.display_name(id)`, configure the exit like `hub_town.gd::_apply_overworld_return_portal` with `WorldMap.return_spawn(id)` (Joppa's when id unknown), `SaveGame.initialize_start_checkpoint(player.global_position, id)`, `SaveGame.try_entry_autosave(player)`. Model on `hub_town.gd` and `hub_town.tscn` but copy nothing hub-specific (NPCs, odd job, upgrade, dialogue, tents).
- `game/scripts/whole_map_view.gd` (lines 21, 208, 254–255, 301) -- every site dot is CREAM; keep the hint colour as a renamed constant (e.g. `HINT_GREY`); drop the locked check at 301.
- `game/scripts/overworld.gd` (header line 5) -- comment only.
- `game/scripts/smoke_verify_sites.gd` -- replace the locked-site checks with: every row has `Portal` and no `NotYet`; `state()` is never "locked"; Nineveh as story gate override is honoured; walk into Tyre → blank place shows "Tyre", Tyre visited, exit returns beside Tyre's marker; save in the blank place then Continue restores the name; made-up row gets a portal. Keep the Joppa/visited/guidance checks.
- `docs/world-map.md` (lines ~87–100) -- states are active/visited; blank default place; no `not_yet`.
- Do not touch: `hub_town.gd`, town scenes, `tools/map/build_near_east_map.py` (it reads only lon/lat/marker), map data.

## Tasks & Acceptance

**Execution:**
- [x] `game/data/sites.json`, `game/scripts/site_registry.gd` -- no locked state; blank default scene -- registry is the single source
- [x] `game/scripts/save_game.gd`, `game/scripts/scene_portal.gd` -- carry the current site id through travel, saves and Continue -- the shared blank place must know which site it is
- [x] `game/scenes/blank_site.tscn`, `game/scripts/blank_site.gd` -- the blank default place -- AC 2
- [x] `game/scripts/near_east_map.gd`, delete `game/scripts/locked_site.gd` + `.uid`, `game/scripts/whole_map_view.gd`, `game/scripts/overworld.gd` -- portal for every site, no locked visuals -- AC 1, 3
- [x] `game/scripts/smoke_verify_sites.gd` -- rewrite per Code Map -- proves the matrix
- [x] `docs/world-map.md` -- document the new rule -- AC 3

**Acceptance Criteria:**
- Given any registry site (Gath-hepher, Nineveh, Tyre, Babylon), when the player walks onto its marker, then they enter that site with no "not yet" bubble, error or stuck state.
- Given a site with nothing built, when entered, then a plain, empty, walkable place shows the site's name, and leaving it returns the player to the map beside that site's marker.
- Given the registry and the map doc, when a row is read, then its state is active or visited, never locked; a row with a `scene` gets its own place, without one the blank default.
- Given Joppa and Jerusalem, when entered, explored and left, then everything works as before and the gate arrow follows the registry's active gate.
- Given a save made in a blank place, or a save from before this story, when Continue or a slot load runs, then it loads where it was saved, and entering a blank place counts as visiting that site.

## Implementation Notes

- `save_game.gd::_player_after_scene_ensure` took a typed `CharacterBody2D`; after a cross-scene Continue / slot load the caller's player is freed, and passing it raised a script error that skipped `apply_payload` (the player stayed at the scene's default spawn). Made the parameter untyped with an `is_instance_valid` check. Needed for "Continue loads the blank place at the saved spot".
- `_payload_scene_already_active` returns false when the save is for the blank place of a different site than `current_site()`, so a slot load from one blank place into another reloads and renames it.
- Whole-map label order is now: active gate, then Jonah sites, then the rest (the "active before locked" rank is gone).
- The blank place reuses `town_tiles.gd` (grass, dirt road, palisade) and the hub's "TO MAP" gate; nothing else.

## Plan Change Log

## Review Triage Log

### Pass 1 (quick lens) — high 0 · medium 0 · low 2 · false 0 · maybe-false 0

| Verdict | Route | Finding | Evidence / action |
|---------|-------|---------|-------------------|
| low | patch | `smoke_verify_sites.gd` `_check_visited_saves`: the "legacy" save keeps `site_id`, so no test loads a pre-5.4 save | Confirmed: the copy erased only `visited_sites` and `guidance`. Patched: also erases `site_id`, and checks it loads at the saved spot with no current site. |
| low | patch | `save_game.gd` `_ensure_scene_for_payload`: `_current_site` is set before `change_scene_to_file`, and is not restored if it fails | Confirmed by reading the error branch. Patched: the previous value is restored there, next to `_suppress_entry_autosave`. Not exercised by a test (no smoke forces a failed scene change). |

All 14 smoke suites pass after the patches.

## Design Notes

One shared blank scene, not one per site: the site id rides in `SaveGame` (set by the portal on travel and by Continue before the scene change), so the scene can name itself and find its return spawn. This mirrors how `pending_overworld_spawn` already hands state across `change_scene_to_file`. When the Jonah epic gives Gath-hepher a real town, it adds `"scene"` to that row and nothing else changes.

## Verification

Godot console: `C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe` (`$G` below), run from the repo root.

**Commands:**
- `& $G --path game --headless --import` -- expected: imports the new scene without errors
- `& $G --path game --headless -s res://scripts/smoke_verify_sites.gd` -- expected: prints OK
- Every `game/scripts/smoke_verify*.gd` suite, one at a time, as above -- expected: each prints OK (hub, saves, world_map, map_view, top_down, dialogue, odd_job, upgrade, town_art, art, player_anim, combat, base)

**Manual checks:**
- Run the game, walk onto Tyre: blank place named "Tyre"; walk out; you are beside Tyre on the map.
