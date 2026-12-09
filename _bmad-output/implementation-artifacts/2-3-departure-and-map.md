---
baseline_commit: 00a2cbc
---

# Story 2.3: Departure and map

Status: review

## Story

As a child who has heard the call in Gath-hepher,
I want to leave through the west gate toward Joppa so Chapter clear saves and opens the overworld pointing to Joppa, while keeping the whole map safe and unavailable during dialogue, pause, interaction, or unsafe states,
so that departure follows the prototype (`5bbaa74`) and hands off cleanly to Joppa boarding without marking arrival complete.

## Acceptance Criteria

1. **E2-S03-AC01:** Given the completed call, when the player follows the Active Gate toward Joppa, then Chapter clear saves (`cleared_the_call`, clears `chapter_clear_pending_the_call`) and the next state is boarding (`joppa_boarding`, Active Gate -> `joppa`), not completed arrival.
2. **E2-S03-AC02:** Given a map-open attempt during dialogue, pause, top-down interaction, or active unsafe adventure state, then the map remains unavailable without state loss.
3. **Prototype parity (`5bbaa74`):** Leaving Gath-hepher via the west gate after `heard_call` transitions to the overworld; re-entering Gath-hepher does not replay `jonah_call`; leaving a second time does a normal arrival save without re-clearing the chapter; Continue after clear resumes on the overworld with Active Gate pointing to `joppa`.

## Tasks / Subtasks

- [x] Register `overworld` scene in `graybox_config.gd` and `campaign_registry.gd` (`safe_scene_ids`, `scenes`, spawn/save positions)
- [x] Add `JoppaGate` `Area2D` exit trigger in `scenes/campaigns/jonah/gath_hepher.tscn` + chapter-clear departure handler in `scripts/campaigns/jonah/gath_hepher_hub.gd`
- [x] Create Jonah overworld hub (`scenes/campaigns/jonah/overworld.tscn` + `scripts/campaigns/jonah/overworld_hub.gd`) with `GathHepher` return portal, `Joppa` boarding marker, and Active Gate arrow indicator
- [x] Add `tests/test_departure_and_map.gd` covering E2-S03-AC01, E2-S03-AC02, and prototype departure/re-entry/Continue invariants
- [x] Run full test suite (`res://tests/run_tests.gd`)
- [x] Port the prototype whole Near East map (`5bbaa74`) at 32 px on Brown Rock production terrain, replacing the greybox overworld (see Whole-map port notes)
- [x] Port the whole-map view (story 5.3) through `MapSafety`, keeping M and Esc behaviour
- [x] Document the map and its gaps in `docs/world-map.md`

## Whole-map port notes

- **Source and scope:** the whole overworld from the prototype, not the greybox. The Joppa and Gath-hepher departure, the Gath-hepher portal and the Active Gate arrow are kept. Every registry site (15 rows) has a marker and a portal; only Gath-hepher has its own place, and the others open the shared blank place (`scenes/graybox/blank_site.tscn`).
- **Art:** `assets/terrain/near_east/terrain_atlas.png` is built from `assets/golden/terrain/production/` (Brown Rock) by `tools/map/build_terrain_atlas.py`. 84 roles; 31 are mirrored or rotated from existing tiles and flagged `"derived": true` in `terrain_atlas.json`.
- **Map:** `tools/map/build_near_east_map.py` writes `ground.png`, `relief.png`, `overview.png` and `map.json` (384 × 340 tiles of 32 px). Measured walking times: Joppa to Jerusalem 10.0 s (smoke target 30 s), Joppa to Nineveh 90.7 s (smoke target 180 s), Joppa to Memphis 36.6 s, Nineveh to Babylon 49.3 s.
- **Derived transitions:** where Brown Rock has no edge or corner for a transition, the atlas uses a mirrored or rotated tile (the 31 flagged roles). Check these when the art changes.
- **Saves:** an overworld save from the greybox (spawn not on a site) is re-homed to Joppa's return spawn, and its checkpoint is rewritten to `overworld-arrival` (a save's scene must match its checkpoint's scene). `<scene>-arrival` checkpoints are accepted at safe positions, so an arrival save at a site validates.
- **Known gaps:**
  - No snow tile in the production set: snow falls back to `mountain_1..3`.
  - Dunes use the dirt tiles, which are blocked, so the deserts are not walkable.
  - Grass/sand, grass/dirt, grass/hill and stone/hill transitions are not used (hard edges). Coast caps are not used.
  - The `terrain_*` families in the terrain manifest are stale from the earlier atlas task. The atlas JSON drives the map, not the manifest.
  - Site markers are drawn shapes (`SiteDot`); the prototype's `site_markers.png` was not ported.
  - Visited sites look the same as active ones.
