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
