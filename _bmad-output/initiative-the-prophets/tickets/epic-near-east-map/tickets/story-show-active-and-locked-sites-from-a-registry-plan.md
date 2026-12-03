---
title: 'Show active and locked sites from a registry'
type: feature
ticket: '2'
created: '2026-12-02'
status: built
baseline_revision: 'acfdd83'
route: full
risk: medium
review: quick
---

## Intent

**Problem:** In 5.1, site names and markers lived in the generator, and the Joppa and Jerusalem gates and portals were wired by hand in `overworld.tscn`. Nothing was locked, nothing was "visited", and the arrow always pointed at a fixed node.

**Approach:** One hand-edited registry, `game/data/sites.json`, drives every site. The painter builds markers, labels, portals and friendly "not yet" areas from it. Guidance (charge and active gate) and visited state live in `SaveGame` and are saved.

## Decisions

- **Registry file:** `game/data/sites.json` has one row per site (id, name, lon/lat, group, marker, scene, default state, optional `not_yet`), plus `active_gate` and a default `not_yet` line. `SiteRegistry` (static, `@tool`) reads it.
- **Placement stays generated:** the generator reads lon/lat from the registry and writes only `tile` and `spawn_tile` per id to `map.json`. A row the generator has not placed yet still shows: `WorldMap` warps its lon/lat with the map.json knots and snaps to the nearest open block. So adding a site is one data row, and a generator run makes the placement exact.
- **States:** `active` needs an existing scene (else it is treated as locked). `visited` = active + entered; earned in play, never in data. No unlocking rules (boundary).
- **Locked sites:** `locked_site.gd` is a 30 px circle Area2D with a world-space bubble (name in gold, the line in cream, on the palette's dark navy). It shows on enter and hides on exit. No collision, no travel.
- **Portals:** built in code from the registry (ScenePortal with a new `site_id`). The portal marks the site visited before changing scene, so the arrival autosave in the town records it. `World/Gates` and the hand-placed `*Enter` nodes are gone. Portals are now `World/Map/Sites/<Pascal>/Portal`.
- **Guidance (hub C8):** `SaveGame` keeps `_charge` and `_active_gate_override` as separate fields, saved under `guidance`. `active_gate_id()` = an override, if enterable, else the registry's gate. `guidance_changed` re-points the arrow.
- **Saves:** `visited_sites` and `guidance` keys. Older saves load with defaults.
- **Locked look:** the marker is slightly greyed. Visited has no separate look yet (follow-up with 5.3).

## Code Map

- `game/data/sites.json` (new). `tools/map/build_near_east_map.py` reads it; `map.json` loses label/group/marker.
- `game/scripts/site_registry.gd` (new), `game/scripts/locked_site.gd` (new).
- `game/scripts/world_map.gd`: `site_cell`, `spawn_cell`, `lon_lat_to_cell`, `nearest_clear`; site ids come from the registry.
- `game/scripts/near_east_map.gd`: sites, portals and not-yet areas from the registry; `site_node(id)`.
- `game/scripts/overworld.gd`, `gate_arrow_hud.gd`: the arrow follows guidance; `gate_target()`.
- `game/scripts/save_game.gd`: visited sites, charge, active gate, `guidance_changed`, payload keys.
- `game/scripts/scene_portal.gd`: `site_id`. `hub_town.gd`: registry check.
- `game/scenes/overworld.tscn`: Gates and Enter nodes removed.
- Smokes: `smoke_verify_sites.gd` (new); `smoke_verify_hub.gd` and `smoke_verify_world_map.gd` use the new portal paths.
- Docs: `docs/world-map.md` (Sites, Guidance, Saves), `README.md`.

## Acceptance

- [x] R1: every site comes from `sites.json`. A new row appears as a locked site with its label, on open ground, with a standable return spawn (smoke adds a made-up row).
- [x] R2: standing next to or on Nineveh shows "Nineveh / Not yet! …". No travel, the player walks away, and the bubble hides. Rendered at Nineveh and Jericho.
- [x] R3: the arrow points at the registry's active gate. A changed registry gate or a story override moves it. Setting the charge leaves the gate alone. A locked override falls back.
- [x] R4: entering Joppa marks it visited. The arrival autosave and a named slot record it, Continue and slot load restore it, and a save without the keys loads defaults.
- [x] All 13 suites pass.
