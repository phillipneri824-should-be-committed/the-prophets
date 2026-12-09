# World map: the squashed Near East

The overworld is one top-down map of the ancient Near East, from the Nile to the Persian Gulf (story 5.1). It is drawn on a squashed scale. The land of Israel is large enough to walk around in, and Egypt, the desert and Mesopotamia are compressed so they stay a short walk away.

This is the 32 px port of the prototype map (`5bbaa74`, `docs/world-map.md`). It uses the Brown Rock production terrain (`assets/golden/terrain/production/`) instead of the prototype's 16 px tileset.

## How it is built

The map is made from data. Nothing is hand-painted in the editor.

1. `tools/map/build_terrain_atlas.py` builds `assets/terrain/near_east/terrain_atlas.png` and `terrain_atlas.json` from the Brown Rock production tiles. Each map role (sand/water edge, road bend, tee, cross, and so on) points at one atlas cell. Tiles that are missing from the production set are made by mirroring or rotating an existing tile. Those roles are flagged `"derived": true` in `terrain_atlas.json` (31 of 84 roles).
2. `tools/map/build_near_east_map.py` holds the geography in real longitude and latitude: coastlines, lakes, rivers, mountain ranges, hills, fertile land, open desert and roads. It reads the sites from the registry, `scripts/data/sites.json` (see [Sites](#sites)). It warps everything onto the 32 px tile grid, decides what kind of terrain each tile is, autotiles the coasts and roads, and writes:
   - `assets/terrain/near_east/ground.png` and `relief.png`: one pixel per tile. R = TileSet source + 1, G = atlas x, B = atlas y. In `ground.png`, R also gets +128 when the cell blocks walking.
   - `assets/terrain/near_east/overview.png`: one pixel per tile in flat terrain colours, the picture in the whole-map view.
   - `assets/terrain/near_east/map.json`: size, the warp, where each registry site landed (marker tile and return-spawn tile), region labels, and the walking times measured by the generator.
3. `scripts/map/near_east_map.gd` (a `@tool` script on `Map` in `scenes/campaigns/jonah/overworld.tscn`) paints the `Ground` and `Relief` TileMapLayers from those images, in game and in the editor. The painter builds its TileSet at run time from the atlas, so it has no import dependency. It turns the blocked cells into merged rectangles on one StaticBody2D (`Blockers`) and adds walls round the map edge. It builds every site from the registry: marker, label and a portal (no site is ever locked).
4. `scripts/map/world_map.gd` (`WorldMap`) is the shared lookup for placement, and `scripts/map/site_registry.gd` (`SiteRegistry`) for names and states. It provides site positions, return spawns, `is_standable`, `is_clear`, `safe_position` and `is_site_spawn`. The overworld, the saves and the tests all use it.

After changing the geography or the atlas:

```powershell
uv run tools/map/build_terrain_atlas.py
uv run tools/map/build_near_east_map.py --preview $env:TEMP\near_east_preview.png
& "C:\Users\johnh\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --path . --headless --import
& "C:\Users\johnh\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --path . --headless -s res://tests/run_tests.gd
```

The Godot path above is the console build inside the `Godot_v4.7.2-stable_win64.exe` folder.

## Scale and warp

The grid is **384 × 340 tiles** of 32 px, so 12288 × 10880 px (`GrayboxConfig.OVERWORLD_BOUNDS`). Longitude and latitude are mapped piecewise-linearly. Each axis has a fine middle band over the land of Israel and squashed bands outside it:

| Axis | Range | Tiles | Tiles per degree | About km per tile |
|------|-------|-------|------------------|-------------------|
| x | 29.5°E – 34.2°E (Egypt, Sinai, sea) | 0 – 66 | 14 | 7 |
| x | 34.2°E – 36.8°E (coast to Damascus) | 66 – 232 | 64 | 1.5 |
| x | 36.8°E – 48.5°E (desert, Mesopotamia, Zagros) | 232 – 384 | 13 | 7.5 |
| y | 38.5°N – 34.8°N (Taurus, north Syria) | 0 – 52 | 14 | 8 |
| y | 34.8°N – 30.8°N (Lebanon to the Negev) | 52 – 308 | 64 | 1.7 |
| y | 30.8°N – 28.5°N (Sinai, Egypt) | 308 – 340 | 14 | 8 |

The axes are warped separately, so Mesopotamia comes out tall and narrow. The relative positions stay right, which is all the story asks for. The warp knots are stored in `map.json` under `warp`.

The tile size changed from the prototype's 16 px to 32 px to match the rest of the repo (`WorldMap.TILE = 32`, the player's 24 × 12 body). The grid itself is the same as the prototype's, so the walking times below are longer than the prototype's in pixels, not in tiles.

## Walking times (R4)

Times are at normal walking speed (112 px/s, `GrayboxConfig.TOP_DOWN_SPEED`), as measured by the generator and stored in `map.json` under `travel_seconds_at_walk_speed`.

| Route | Time | Smoke target |
|-------|------|--------------|
| Joppa → Jerusalem | **10.0 s** | ≤ 30 s |
| Joppa → Nineveh | **90.7 s** | ≤ 180 s |
| Joppa → Memphis | 36.6 s | none |
| Nineveh → Babylon | 49.3 s | none |

These are shortest open-ground times. Following the roads takes longer. The route to Nineveh has to bend north round the open desert, past Damascus. The 32 px build measures longer than the prototype's 16 px build (5.1 s and 46 s), but both routes are inside the smoke targets.

`test_travel_smoke_targets` in `tests/test_near_east_map.gd` checks the two smoke routes against the targets above.

## What blocks

| Blocks | Walkable |
|--------|----------|
| sea and coast tiles, the Sea of Galilee, the Dead Sea, the gulfs | sand, grass, roads, hills |
| open desert (dunes; the atlas uses the dirt tiles, which are blocked) | rivers (shallow water) |
| mountains and snowy peaks (Taurus, Lebanon, Anti-Lebanon and Hermon, Zagros, south Sinai) | |
| the map edge | |

Blocking comes from the map data (`ground.png` flag), not from the TileSet's per-tile collision. The TileMapLayers have collision off, like the hub towns.

## Sites

Every site is one row of the registry, **`scripts/data/sites.json`** (story 5.2). There are 15 rows: the four Jonah sites (Gath-hepher, Joppa, Jerusalem, Nineveh) and eleven others.

| Field | Meaning |
|-------|---------|
| `id` | key, also the node name `Map/Sites/<PascalId>` |
| `name` | label on the map, plain spelling |
| `lon`, `lat` | real position; the generator snaps it to open ground |
| `group` | `jonah` (gold label) or `major` |
| `marker` | `town`, `city` or `port`, which picks the square, ring or diamond dot in `SiteDot` |
| `scene` | its own place. Only Gath-hepher has one. Without one the site opens the shared blank place |

Each site has two tiles:

- a **marker tile**: the open cell nearest its real position, where the marker and portal sit
- a **return-spawn tile**: open ground beside the site, so leaving a town never drops the player into the portal. Joppa's return spawn is cell (103, 231), feet at (3312, 7418). It is `GrayboxConfig.SAFE_SPAWNS["overworld"]`.

The blank place is `scenes/graybox/blank_site.tscn`, one scene for every site without a `scene`. `scripts/map/blank_site.gd` reads the site from `RunState.durable.site`, shows its name, and points its exit (`ExitPortal`) back to that site's return spawn. If the player has no site on record, it reads "Open ground" and returns to Joppa.

**Adding a site** is one row, then a rerun of the generator to place it exactly (and to record its return spawn). A row with a `scene` opens that scene. Any other row opens the blank place. Until the generator has run, the row is not on `map.json`, so the site has no marker or portal.

States in play (`SiteRegistry.state(id, visited)`):

- **active**: a site the player has not entered yet.
- **visited**: a site the player has entered, blank place or not. Visited ids are kept in `RunState` `visited_sites` (`scripts/autoload/run_state_logic.gd`).

## Guidance

The Active Gate arrow in the upper left (`scripts/map/gate_arrow_hud.gd`, a `CanvasLayer`) points at the active gate. Its target site comes from the run's map guidance (`RunState.map_guidance()`, `active_gate.to_site`). After the call that is Joppa, set by `gath_hepher_hub.gd` (`BOARDING_GATE`, story 2.3). The arrow hides within 110 px of its target, and its label reads "← <site>". `overworld_hub.gd` re-points it on `RunState.state_changed`.

## Whole-map view

On the overworld, **M** opens `WholeMapView` (`scripts/map/whole_map_view.gd`, story 5.3) through `MapSafety` and the HUD's `MapPanel`. It shows:

- the whole map from `overview.png`, at one pixel per tile (384 × 340 scaled into the frame)
- a dot and a name for every registry site (Jonah's names in gold)
- "you are here" (a red ring) at the player's position, and the active gate (a gold ring)
- a legend strip under the frame: "Go to <active gate>" and the keys

Names are placed automatically: each tries right, left, above, below, then the diagonals of its dot, and takes the first spot clear of every dot, ring and name already placed. The active gate goes first, then Jonah's, then the rest. `placement_misses()` reports any name that could not be placed; the test `test_whole_map_view_names_every_site` fails if one can't.

**M** or **Esc** closes it, as before. While it is open the HUD hides its own text nodes (`MAP_TEXT_NODES`) and restores them on close. It opens only when `MapSafety` allows it, so it stays unavailable during dialogue, pause, interaction and unsafe states (story 2.3 AC02). There is no fast travel.

## Saves

The overworld is a registered scene (`GrayboxConfig.scene_path("overworld")`, `campaign_registry.gd` `scenes`), so saves can land on it. Two rules keep old and new saves safe:

- **Re-homing** (`SaveSchema._rehome_overworld`): an overworld save whose spawn is not a site spawn (for example, one from the old greybox overworld) moves to Joppa's return spawn. Its checkpoint is rewritten to `overworld-arrival` at Joppa, because a save's scene must match its checkpoint's scene.
- **Arrival checkpoints**: `_registered_checkpoint` accepts `<scene>-arrival` when the position is a safe save position. The overworld's safe save positions are the site spawns (`WorldMap.is_site_spawn`), so an arrival save at a site always validates.
- **Bounds**: `_validate_position` checks each scene's own bounds (`GrayboxConfig.world_bounds(scene_id)`), so the 12288 × 10880 overworld is valid.

## Known gaps

- **No snow tile in the production set.** Snow maps to the `mountain_1..3` tiles, so the peaks read as rock, not snow.
- **Dunes use dirt tiles, which are blocked.** The desert reads as a blocked dirt plain. Open dune tiles would make the Arabian and Syrian deserts walkable.
- **Unused transitions.** Grass/sand, grass/dirt, grass/hill and stone/hill edges are not used, so those boundaries are hard edges.
- **Derived tiles.** 31 roles are mirrored or rotated from existing Brown Rock tiles, and flagged in `terrain_atlas.json`. Check them when the art is revised.
- **Manifest gap.** The `terrain_*` families in the terrain manifest predate this atlas and are stale. The atlas JSON is the source for the map, so the manifest does not drive the overworld.
- **Caps.** The coast ends (caps) are not used; coasts use the edge pieces.
- **Site markers are drawn shapes** (`SiteDot`: square, ring or diamond). The prototype's `site_markers.png` and `draw_map_markers.py` were not ported.
- **Roads** use the Brown Rock road pieces (straight, bend, tee, cross). Dead ends use straight pieces.
- **Visited sites** look the same as active ones on the map and in the whole-map view.
- **Tarshish** is a label at the west sea edge, not a site.
