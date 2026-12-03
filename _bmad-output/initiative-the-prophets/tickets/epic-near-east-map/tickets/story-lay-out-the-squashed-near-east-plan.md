---
title: 'Lay out the squashed Near East'
type: feature
ticket: '1'
created: '2026-12-02'
status: built
baseline_revision: '2d5a8a10032f4546b2cad4e32753198918185e67'
route: full
risk: medium
review: quick
---

## Intent

**Problem:** The overworld is a two-town calibration strip of coloured rects. It is not the world of the game.

**Approach:** Generate one squashed-scale Near East map from real coordinates. The data is warped so the land of Israel is fine-grained and the rest is compressed, then painted with the 4.2 TileSet. Sites are placed from the same data, and the hub loop and saves are kept intact.

## Decisions

- **Data-driven map:** `tools/map/build_near_east_map.py` (uv + Pillow) defines the geography in lon/lat and writes `game/data/near_east/{ground,relief}.png` (one pixel per tile, with a blocked flag) and `map.json` (sites, spawns, labels, measured times). Nothing is hand-painted, so geography edits are one generator run.
- **Warp:** piecewise-linear per axis, with 64 tiles/° over Israel and 13–14 tiles/° outside. The grid is 384 × 340 tiles. Near Israel that is about 1.5–1.7 km per tile, finer than the epic's 4–6 km assumption, so the land of Israel has room. This is recorded in `docs/world-map.md`.
- **Blocking from data, not TileSet collision:** the painter merges blocked cells into about 640 rectangles on one StaticBody2D, instead of about 77,000 per-tile shapes. The TileMapLayers are visual only, as in the towns. Dunes (open desert) block on the map, and the TileSet is unchanged.
- **Rivers are fords:** shallow water stays walkable. The blockers that shape the route are the sea, the open desert and the mountains.
- **`WorldMap` helper:** one lookup for site positions, return spawns, blocking and `safe_position`. The overworld, `hub_town.gd` return spawns, saves and smokes all use it, so there are no more hard-coded coordinates.
- **Saves:** the payload gains `overworld_map: 2`. `SaveGame.apply_payload` asks the level to `adjust_loaded_position`:
  - legacy overworld saves land at Joppa's return spawn
  - blocked positions move to the nearest open ground
- **Gates:** the `World/Gates/{Joppa,Jerusalem}Marker` node names are kept, so the gate arrow is unchanged until 5.2. The painter moves the markers and portals onto their sites. The portals are 32 × 32, and return spawns sit at least 3 tiles out.
- **Markers:** in-house 16 × 16 town, great city and port frames (`tools/art/draw_map_markers.py`).
- **Labels:** plain spelling with outlines. Jonah sites are in gold.

## Code Map

- `tools/map/build_near_east_map.py` (new) writes `game/data/near_east/*`. `tools/art/draw_map_markers.py` (new) writes `game/art/props/site_markers.png`.
- `game/scripts/world_map.gd` (new, `WorldMap`), `game/scripts/near_east_map.gd` (new, `@tool` painter).
- `game/scenes/overworld.tscn`: rects, sea and hills removed. Adds `World/Map` with the `Ground` and `Relief` layers.
- `game/scripts/overworld.gd`: Joppa default spawn, camera limits, `adjust_loaded_position`.
- `game/scripts/save_game.gd`: `overworld_map` key and the level re-home hook. `game/scripts/hub_town.gd`: return spawns from `WorldMap`.
- `game/scripts/smoke_verify_world_map.gd` (new). `smoke_verify_hub.gd`: return spawns, legacy re-home and sea re-home.
- `docs/world-map.md` (new, plus a preview PNG), `docs/art-standards.md`, `README.md`, `CREDITS.md`.

## Acceptance

- [x] R1 geography is present in the right relative positions: the Great Sea coast, Nile and delta, Sinai, Negev, Galilee, Jordan, Dead Sea, Lebanon, Hermon, Judean hills, the deserts, Euphrates, Tigris, Zagros and the Persian Gulf. Labels are checked by the smoke.
- [x] R2: all 15 sites and the "toward Tarshish" edge are labelled. 19 relative-position rules pass in the smoke.
- [x] R4: sea, desert and mountains block. Joppa → Jerusalem takes 5.1 s and Joppa → Nineveh 46 s, and the route bends north of Damascus. Both are recorded in `docs/world-map.md`.
- [x] R6 and C3: the hub loop, gate arrow and Continue work. Legacy and blocked saves load at a safe spawn. All 12 suites pass.
- [x] Rendered in-engine at Joppa, Galilee, Sidon, Damascus, the Dead Sea, Memphis, Nineveh and the desert edge.
- [ ] Playtest: walk Joppa → Nineveh and tune the warp or desert if it feels long or short (manual).
