---
title: 'Open a whole-map view'
type: feature
ticket: '3'
created: '2026-12-02'
status: built
baseline_revision: '346ab09'
route: full
risk: low
review: quick
---

## Intent

**Problem:** The overworld only shows one screen at a time, so a child cannot see where they are in the Near East or where the road leads.

**Approach:** A map key on the overworld opens the whole map at one pixel per tile, with "you are here", every registry site named, and the active gate ringed. The map key or Esc closes it. It is only a view: no travel and no quiz.

## Decisions

- **Picture from the generator:** `build_near_east_map.py` also writes `game/data/near_east/overview.png` (384 × 340, flat terrain colours, the same palette as the preview). At 1 px per tile it fits the 640 × 360 screen with a frame, and the left margin holds the legend.
- **Input:** a new `map` action: **M**, and gamepad **Back** (button 4).
- **Node:** `WholeMapView` (CanvasLayer, layer 20, process always) lives only in `overworld.tscn`, so towns and the adventure never have it.
- **Opening rules:** not while the tree is paused (pause menu, dialogue), not with an open `DialogueUI`. While open it pauses the tree, so the player stands still, and it writes nothing.
- **Esc precedence:** `pause_menu.gd` closes an open map view first, just as it does for dialogue and the upgrade panel, so Esc never opens the menu over the map.
- **Labels:** greedy placement round each dot (right, left, above, below, then the diagonals) against every dot, both rings and the names already placed. The order is the active gate, then active sites, then Jonah's, then the rest. Big region names (size ≥ 10) show where they fit. No hand-tuned offsets, so new registry rows place themselves.
- **Guidance:** the gold ring and "Go to <gate>" follow `SaveGame.active_gate_id()`. The charge shows as its own line when set (C8).

## Code Map

- `tools/map/build_near_east_map.py`: `overview()`; writes `overview.png` (the preview reuses it).
- `game/scripts/whole_map_view.gd` (new), `game/scenes/overworld.tscn` (WholeMapView node), `game/scripts/overworld.gd` (doc line).
- `game/scripts/pause_menu.gd`: Esc closes the map view first.
- `game/project.godot`: `map` action.
- `game/scripts/smoke_verify_map_view.gd` (new).
- Docs: `docs/world-map.md` (Whole-map view), `README.md` (controls, smoke).

## Acceptance

- [x] R1: M opens the view on the overworld, with you-are-here at the player, all 15 registry names with no overlaps, and the gold ring on the active gate. M or Esc closes it, the game unpauses and the player walks again.
- [x] R2: M does nothing over the pause menu or a dialogue, or in Joppa, Jerusalem or the adventure. Esc on the map does not open the pause menu. The autosave is byte-identical after opening and closing.
- [x] It follows a guidance change (gate ring and legend) and shows the charge separately.
- [x] Rendered in-engine: the full view and a close-up of the Israel cluster.
- [x] All 14 suites pass.
