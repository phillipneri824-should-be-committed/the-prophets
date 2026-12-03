---
title: 'Dress hub towns and Harbor Friend'
type: feature
ticket: '4'
created: '2026-12-02'
status: built
baseline_revision: '049cecaf2a4642e7f9fef4e4c6f5b71bd0a368f2'
route: full
risk: medium
review: quick
---

## Intent

**Problem:** Joppa and Jerusalem are coloured boxes, and Harbor Friend is two rectangles.

**Approach:** Paint the towns with the shared terrain TileSet from a `@tool` script. Replace every placeholder rect with Kenney art where a fit exists, and in-house art in the Kenney style where it doesn't (tents, animated campfire, gates, Harbor Friend). Leave every collider, interact zone and portal where the hub pattern needs it.

## Decisions

- **Tiles from code:** `town_tiles.gd` (`@tool`) paints `Tiles/Ground` and `Tiles/Palisade` per `town_id`, so the scenes carry no hand-painted tile data and the editor shows the result.
  - The tile layers have `collision_enabled = false`. The existing StaticBody2D colliders stay the source of truth.
- **Per-town look (R4):**
  - Joppa: sand with grass tufts, a cobbled street and mostly striped harbor tents.
  - Jerusalem: grass with flowers, a dirt road and mostly brown tents.
- **Cobbled street:** the packs have no clean paving (Tiny Dungeon's sand floor reads as rails). I added an in-house tile `prophets_terrain` (6,1) "street": walkable, kind=`street`. The TileSet now has 325 tiles.
- **In-house art** (`tools/art/draw_hub_art.py`):
  - Two tent canvases, 48×32.
  - A 4-frame campfire in yellows and orange only, with no demon ember red (§6).
  - Two gates, 48×48: a green banner with a west arrow (TO MAP) and a gold banner with an east arrow (TO ADVENTURE).
  - Harbor Friend 16×16, a fisherman in a blue tunic: `idle_down` ×2 and `react` ×2 (arms up, harmless, C2).
- **Kenney art:** the supply crate is a Tiny Dungeon chest (5,7) plus a Tiny Town barrel (10,10). The palisade is the Tiny Town fence.
- **Collider moved for the art:** `BottomWall` moved from y 492 to y 488 (same size), so it lines up with the bottom palisade row (y 480–496). The story allows a move when the art requires it. No other collider moved.
- **Label legibility:** town, gate, prompt and Harbor Friend labels get a dark outline so they read on sand. Harbor Friend's labels sit closer to the smaller sprite.
- **Better tile hash:** the original linear hash put scattered flowers into diagonal streaks. It now uses a mixed integer hash.

## Code Map

- `tools/art/draw_hub_art.py` (new), `tools/art/draw_prophets_terrain.py` (+ cobbles).
- `game/tools/build_hub_frames.gd` (new), `game/tools/build_terrain_tileset.gd` (street kind).
- `game/art/props/{tent,campfire,gate}.png`, `campfire.tres`; `game/art/characters/npcs/harbor_friend.{png,tres}`.
- `game/scripts/town_tiles.gd` (new). `hub_town.gd`: `_apply_town_look()` swaps the tent canvas.
- `game/scenes/hub_town.tscn`: Tiles layers, sprites for tents, campfire, crate and gates, `BottomWall` y 488, label outlines.
- `game/scenes/npc.tscn` and `npc.gd`: AnimatedSprite2D with idle, and react during the existing hop.
- `game/scripts/smoke_verify_town_art.gd` (new); `smoke_verify_art.gd` adds a cobble walkable check.
- `docs/art-standards.md` §8, `CREDITS.md`, `README.md`.

## Acceptance

- [x] Both towns use TileSet ground, path and palisade, plus sprites for tents, gates, campfire (animated) and crate. They differ through `town_id`.
- [x] Harbor Friend has an idle sprite and the harmless react.
- [x] Every collider, interact zone, prompt and portal works. All 11 smoke suites pass, including dialogue, odd_job, upgrade, hub and top_down.
- [x] Rendered Joppa and Jerusalem at 2× and checked visually.
- [ ] Playtest feel (manual).
