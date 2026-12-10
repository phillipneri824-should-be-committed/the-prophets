---
baseline_commit: 95989a7
---

# Story 2.4: Town fallback and reward boundary

Status: done

## Story

As a child exploring Gath-hepher and Near East sites,
I want whole-map requests inside towns/sites to keep local guidance available without opening the whole map, fallback sites to enter and exit cleanly from either direction with valid state, and chapter optional rewards to stay within the two-trophy non-required boundary,
so that town hubs, fallback sites, and optional rewards remain safe, predictable, and faithful to the GDD.

## Acceptance Criteria

1. **E2-S04-AC01:** Given Gath-hepher or another Town/Site hub (`gath_hepher`, `blank_site`), when whole-map is requested, then local guidance remains available but the whole map does not open.
2. **E2-S04-AC02:** Given an authored (`gath_hepher`) or fallback (`blank_site`) Site, when it is entered and exited from either direction, then its name, safe exit, marker-side return, and chapter state remain valid.
3. **E2-S04-AC03:** Given all optional rewards in the chapter, then no more than two trophies/cosmetics exist and none is required.

## Tasks / Subtasks

- [x] **Whole-map hub boundary (E2-S04-AC01):**
  - Update `scripts/ui/map_safety.gd` and/or `scripts/ui/graybox_hud.gd` (and `scripts/data/campaign_registry.gd` if needed) so requesting the whole map in a Town/Site hub (`gath_hepher`, `blank_site`) refuses to open the whole map while keeping local guidance (HUD guidance text / active gate info) intact and leaving state unchanged.
  - Ensure whole-map still opens on the `overworld` when safe, and remains blocked during dialogue, pause, interaction, transition, or unsafe states.
- [x] **Authored & fallback site round-trip (E2-S04-AC02):**
  - Verify `scripts/map/blank_site.gd`, `scenes/graybox/blank_site.tscn`, `scripts/campaigns/jonah/overworld_hub.gd`, and `scripts/campaigns/jonah/gath_hepher_hub.gd` for entering and exiting both authored (`gath_hepher`) and fallback (`blank_site`, e.g. Joppa/Jerusalem/Nineveh) sites from either direction.
  - Ensure site display name, walkable safe exit, marker-side return spawn (`WorldMap.return_spawn`), and chapter/durable state (`site`, `chapter_clear`, `active_gate`, `flags`) remain valid across round-trips.
- [x] **Reward boundary (E2-S04-AC03):**
  - Verify `scripts/data/item_registry.gd` and Jonah chapter reward definitions (`jonah-*` trophies/cosmetics) stay at `<= 2` optional trophies/cosmetics and none is required for chapter progression or completion.
  - Add an explicit boundary check/helper or test assertion enforcing the `<= 2` non-required trophy/cosmetic cap for the chapter.
- [x] **Tests & verification:**
  - Add `tests/test_town_fallback_reward_boundary.gd` covering E2-S04-AC01, E2-S04-AC02, and E2-S04-AC03.
  - Run the full test suite (`res://tests/run_tests.gd`) and ensure no regressions in `test_departure_and_map.gd` or existing map/save tests.

## Dev Notes

- **Current state to update:**
  - `scripts/ui/graybox_hud.gd` (`_set_map`) currently passes `safe_scene_ids` (`["gath_hepher", "overworld", "blank_site"]`) to `MapSafety.evaluate`, which allows opening `WholeMapView` in `gath_hepher` and `blank_site`. E2-S04-AC01 requires that whole-map does NOT open in Town/Site hubs while local guidance remains available.
  - `scripts/map/blank_site.gd` already sets `name_label.text` from `SiteRegistry.display_name(site)` and sets `exit_portal`'s `target_spawn` to `WorldMap.return_spawn(site)`. Verify both directions (overworld -> site -> overworld, and starting/resuming in site -> overworld -> site) preserve chapter state.
  - `scripts/data/item_registry.gd` currently defines `jonah-sheep-aid-trophy` (1 trophy for Jonah) and `synthetic-keepsake-trophy` (synthetic campaign). Neither is required for progression.
