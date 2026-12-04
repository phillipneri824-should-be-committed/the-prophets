# World map: the squashed Near East

The overworld is one top-down map of the ancient Near East, from the Nile to the Persian Gulf (story 5.1). It is drawn on a squashed scale. The land of Israel is large enough to walk around in, and Egypt, the desert and Mesopotamia are compressed so they stay a short walk away.

![Map preview: sea, grass, sand, dunes, mountains, rivers, roads; red = Jonah's sites, dark = other sites](world-map-preview.png)

## How it is built

The map is made from data. Nothing is hand-painted in the editor.

1. `tools/map/build_near_east_map.py` holds the geography in real longitude and latitude: coastlines, lakes, rivers, mountain ranges, hills, fertile land, open desert and roads. It reads the sites from the registry, `game/data/sites.json` (see [Sites](#sites)). It warps everything onto the tile grid, decides what kind of terrain each tile is, autotiles the coasts and writes:
   - `game/data/near_east/ground.png` and `relief.png`: one pixel per tile. R = TileSet source + 1, G = atlas x, B = atlas y. In `ground.png`, R also gets +128 when the cell blocks walking.
   - `game/data/near_east/overview.png`: one pixel per tile in flat terrain colours, the picture in the whole-map view.
   - `game/data/near_east/map.json`: size, the warp, where each registry site landed (marker tile and return-spawn tile), region labels, and the walking times measured by the generator.
2. `game/scripts/near_east_map.gd` (a `@tool` script on `Overworld/World/Map`) paints the `Ground` and `Relief` TileMapLayers from those images, in game and in the editor. It turns the blocked cells into merged rectangles on one StaticBody2D (about 640 shapes rather than about 77,000 per-tile ones) and adds walls round the map edge. It builds every site from the registry: marker, label and a portal (no site is ever locked).
3. `game/scripts/world_map.gd` (`WorldMap`) is the shared lookup for placement, and `game/scripts/site_registry.gd` (`SiteRegistry`) for names and states. It provides site positions, return spawns, `is_blocked`, `is_standable` and `safe_position`. The overworld, the hub towns' return spawns, saves and the smokes all use it.

After changing the geography:

```powershell
uv run tools/map/build_near_east_map.py --preview $env:TEMP\near_east_preview.png
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless --import
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_world_map.gd
```

Site markers come from `tools/art/draw_map_markers.py` (`game/art/props/site_markers.png`). The frames are town, great city and port.

## Scale and warp

The grid is **384 × 340 tiles** of 16 px, so 6144 × 5440 px. Longitude and latitude are mapped piecewise-linearly. Each axis has a fine middle band over the land of Israel and squashed bands outside it:

| Axis | Range | Tiles | Tiles per degree | About km per tile |
|------|-------|-------|------------------|-------------------|
| x | 29.5°E – 34.2°E (Egypt, Sinai, sea) | 0 – 66 | 14 | 7 |
| x | 34.2°E – 36.8°E (coast to Damascus) | 66 – 232 | 64 | 1.5 |
| x | 36.8°E – 48.5°E (desert, Mesopotamia, Zagros) | 232 – 384 | 13 | 7.5 |
| y | 38.5°N – 34.8°N (Taurus, north Syria) | 0 – 52 | 14 | 8 |
| y | 34.8°N – 30.8°N (Lebanon to the Negev) | 52 – 308 | 64 | 1.7 |
| y | 30.8°N – 28.5°N (Sinai, Egypt) | 308 – 340 | 14 | 8 |

The epic assumed about 4–6 km per tile near Israel. The map is finer than that, about 1.5–1.7 km per tile, so that Galilee, the Jordan, the Judean hills and the coast towns each have room. The walking times below still sit well inside R4.

The axes are warped separately, so Mesopotamia comes out tall and narrow: the 30.8–34.8°N band is fine everywhere. The relative positions stay right, which is all the story asks for.

## Walking times (R4)

Times are at normal walking speed (110 px/s). The route search uses the player's 2 × 2 tile footprint in eight directions. `smoke_verify_world_map` repeats the search in GDScript and fails if the times leave the target.

| Route | Time | Target |
|-------|------|--------|
| Joppa → Jerusalem | **5.1 s** | well under a minute (smoke: ≤ 30 s) |
| Joppa → Nineveh | **46 s** | a few minutes at most (smoke: ≤ 180 s) |
| Joppa → Memphis | 18.8 s | none |
| Nineveh → Babylon | 25.1 s | none |

These are shortest open-ground times. Following the roads takes longer, and so does walking without a map. The route to Nineveh has to bend north round the open desert, past Damascus, Hamath, Aleppo and Carchemish to Harran. The smoke checks that the best route reaches north of Damascus.

Playtest dials, in order of effect:

1. the knots `X_KNOTS` and `Y_KNOTS` in the generator (the overall size)
2. the dune polygons (how wide the desert detour is)
3. the player's speed

## What blocks

| Blocks | Walkable |
|--------|----------|
| sea and coast tiles, the Sea of Galilee, the Dead Sea, the gulfs | sand, grass, roads, hills |
| open desert (dunes) | rivers (shallow water: fords everywhere) |
| mountains and snowy peaks (Taurus, Lebanon, Anti-Lebanon and Hermon, Zagros, south Sinai) | |
| the map edge | |

Blocking comes from the map data (`ground.png` flag), not from the TileSet's per-tile collision. The TileMapLayers have collision off, like the hub towns.

## Sites

Every site is one row of the registry, **`game/data/sites.json`** (story 5.2):

| Field | Meaning |
|-------|---------|
| `id` | key, also the node name `World/Map/Sites/<PascalId>` and the save key |
| `name` | label on the map, plain spelling |
| `lon`, `lat` | real position; the generator snaps it to open ground |
| `group` | `jonah` (gold label) or `major` |
| `marker` | `town`, `city` or `port` (frame of `site_markers.png`) |
| `scene` | its own place (Joppa, Jerusalem, Gath-hepher); without one the site opens the shared blank place |

The file also names the **`active_gate`**, the site the guidance arrow points at (Gath-hepher, Jonah's home town, today; Jonah's new game also sets it as the story override until the call points the arrow on).

**No site is ever locked** (story 5.4): any player can enter any site at any time. Every site gets a 32 × 32 portal. A row with a `scene` opens that scene. Any other row opens the shared blank place, `game/scenes/blank_site.tscn` (`SiteRegistry.BLANK_SCENE`): a plain, empty, fenced, walkable place showing the site's name, with an exit ("TO MAP") back to the overworld beside that site's marker. It has no people, props or story. When an epic builds a site, it adds `scene` to the row; the registry, map and portals need nothing else. A town built on the hub pattern also needs its `town_id` cases in `hub_town.gd` (signage, and `QUIET_TOWNS` for a quiet town such as Gath-hepher in 6.1).

The blank place is one scene for every site. It learns which site it is from `SaveGame.current_site()`: the site portal sets it before travel, and Continue or a slot load sets it from the save's `site_id` before the scene change. A save whose `site_id` is missing or unknown loads the blank place named "Somewhere", whose exit returns to Joppa.

States in play:

- **active**: a site the player has not entered yet.
- **visited**: a site the player has entered, blank place or not. Saved as `visited_sites` in every payload.

**Adding a site** is one row. Rerun the generator to place it exactly (and to record its return spawn). Until then, `WorldMap` warps its lon/lat at run time and snaps it to the nearest open block, so the row still shows. `smoke_verify_sites` tries this with a made-up row.

The Jonah sites are Gath-hepher, Joppa, Jerusalem and Nineveh, plus the sea edge "toward Tarshish" in the far west (a region label, not a site). The other sites are Tyre, Sidon, Damascus, Samaria, Bethel, Jericho, Hebron, Beersheba, Gaza, Memphis and Babylon.

Each site has two tiles:

- a **marker tile**: the 2 × 2 open block nearest its real position, where the marker and portal sit
- a **return-spawn tile**: open ground at least 3 tiles away, on a road if there is one, so leaving a town never drops the player into the portal

## Guidance

The arrow in the upper left points at the **active gate**: `SaveGame.active_gate_id()`. That is a story override (`set_active_gate`), if it names a registry site (every site can be entered), and otherwise the registry's `active_gate`. The **charge** (what the player is called to do, `set_charge`) is a separate field (hub epic C8). Both are saved under `guidance`, and both are empty by default. Changing either emits `guidance_changed`, and the overworld re-points the arrow.

## Whole-map view

On the overworld, **M** (gamepad **Back**) opens `WholeMapView` (`game/scripts/whole_map_view.gd`, story 5.3). It shows:

- the whole map from `overview.png`, at one pixel per tile (384 × 340 fits the 640 × 360 screen)
- a dot and a name for every registry site (Jonah's names in gold)
- the big region names where they fit
- "you are here" (a pulsing red ring) and the active gate (a pulsing gold ring)
- a legend on the left: "Go to <active gate>", and the charge when there is one

Names are placed automatically: each tries right, left, above, below, then the diagonals of its dot, and takes the first spot clear of every dot, ring and name already placed. The active gate goes first, then Jonah's, then the rest, so a new registry row finds its own spot. `smoke_verify_map_view` fails if any name overlaps or runs off the map.

**M** or **Esc** closes it. While it is open the game is paused, so the player stands still, and nothing is saved. It opens only when nothing else is open: not over the pause menu or a dialogue. It is not in the towns or the adventure at all. `pause_menu.gd` routes Esc to it first, so Esc never opens the menu over the map. There is no fast travel and no quiz.

## Saves

Payloads carry `"overworld_map": 2`, `"visited_sites"` (sorted ids) and `"guidance"` (`charge`, `active_gate` override). Saves without the last two load with nothing visited and default guidance. When a save is applied, the level can re-home the position through `adjust_loaded_position` (`overworld.gd`):

- An overworld save from before this map (no key) lands at Joppa's return spawn.
- A current save whose position is blocked moves to the nearest open ground (`WorldMap.safe_position`). If there is none within 24 tiles, it goes to Joppa.

`smoke_verify_hub` covers both cases.

## Follow-ups (gaps in the 4.2 TileSet)

- **Roads** use only the Tiny Town dirt centre, drawn 2 tiles wide in steps. There are no road edges or diagonal pieces, and the dirt is close to the sand colour, so roads fade in the desert. A road autotile or a paved-road tile would read better.
- **Rivers** are shallow water lines, so they can be forded anywhere. The straight river-channel tiles (5,1) and (5,2) do not fit diagonal rivers. Diagonal and corner river tiles would allow real fords.
- **Relief** repeats one hill tile and one mountain tile, so ranges read as rows of identical peaks. Two or three variants each, plus a mountain edge, would soften this.
- **Tarshish** is a label at the west sea edge. A sign or ship-route marker can come with the Jonah ship beat.
- **Visited** sites look the same as active ones, on the map and in the whole-map view. A small mark could show where the player has been.
- The whole-map view uses flat colours. A parchment frame or drawn coastline would suit it better once the art has time.
