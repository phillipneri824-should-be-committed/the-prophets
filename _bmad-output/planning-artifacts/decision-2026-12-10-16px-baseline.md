# Decision: return to the 16px prototype baseline

> **Status:** accepted by johnh, 2026-12-10
> **Supersedes:** `docs/next-iteration-seed.md` §1 (executive decision), §2 (display, in part), §8.2 (display), §11 (what not to carry forward), and §14 items 1–2 in part.
> **Owner:** UX (Sally), with product sign-off from johnh.

## Decision

The v6 implementation returns to the prototype's 16px baseline. The 32px track is paused, not deleted.

- **Grid:** 16 × 16 px terrain tiles. One world unit = one art pixel, matching the prototype (`docs/art-standards.md` §2).
- **Art:** the prototype's 16px assets (Kenney Tiny Town / Tiny Dungeon cuts and the in-house sheets), look, and palette.
- **Map:** the prototype's Near East map. Same 384 × 340 cell grid, now `tile_px: 16`.
- **Feel:** the prototype's movement, jump, attack, and scripted-walk values in art pixels, unchanged.
- **Removed from the repo (2026-12-10, johnh's approval):** the 32px golden set (except three Jonah-track sprites still used by scenes), `assets/vendor/` (119 third-party 32px pack files), `assets/manifest.json` and its schema, and the Brown Rock terrain atlas. Copies are kept outside the repo.
- **Temporarily kept, to be removed with steps 2b and 3:** `assets/golden/selected/cast32_v2_option2/{jonah,npc_harbor_friend,animal_sheep}.png` (used by `overworld.tscn`, `gath_hepher.tscn`, `blank_site.tscn`, `story_npc.tscn`), and `assets/visual_foundation/` (player, friendly, and demon sprites plus the 32px town ground used by `terrain_patch`).
- **Stale references to clean up:** `README.md` (asset manifest link), `docs/asset-pipeline.md`, `docs/world-map.md` (32px atlas), and the tools `validate_golden_assets.py`, `build_terrain_atlas.py`, `curate_golden_from_library.py`, and `stage_*.py`, which read the removed inputs. The SpriteAI 32px generation plan is also parked.

## Viewport and camera

- **Virtual viewport:** 640 × 360, `canvas_items` stretch, integer window scale, letterboxed. Letterboxing is the deliberate choice because the game must run on varied hardware, not just high-end ultrawide monitors.
- **Camera zoom:** `1.0×` on the overworld, `1.5×` in towns and side-scroll chapters. Set by `camera_zoom` on the player (`1.5` default, `1.0` override on the overworld instance).
- **Tiles on screen at 640 × 360:** `1.5×` is 24 virtual px per tile (about 26.7 tiles across). `1.0×` on the overworld is 16 px per tile (40 tiles across).
- **Pixel steps by window height:** 720p (2×) and 1440p (4×) give whole-pixel art at 1.5× zoom. 1080p (3×) gives 4.5 screen px per art pixel, which may shimmer slightly during scrolling. The player accepted this tradeoff.

### Deliberate exception

`docs/art-standards.md` §2 says "Never use a non-integer zoom on gameplay cameras." The `1.5×` town zoom breaks that rule on purpose. It is accepted because the playtest favored the framing and the shimmer is faint. Any future use of non-integer zoom must be recorded here first.

## Why

- The 32px art on hand did not give the team a workable production path, and commissioning or generating a large new 32px library was not affordable.
- The 16px prototype already has art, map, and feel that playtesters responded to. The "too small" feedback was about screen presence, which the camera rule addresses.

## Accepted consequences

- The seed's LoRA-mutation rationale (§7.1, "16px does not give enough pixels to mutate silhouettes") no longer drives the art pipeline. Asset generation returns to the prototype's art standards.
- Any 32px-specific work (`WORLD_TILE := 32`, the 32px atlas, 32px collision and footprints) must be ported or rebuilt at 16px. Nothing is silently scaled.
- Saves created on the 32px track are not compatible. The save schema records `world_units` and must migrate or re-home.

## Progress

- **Step 1 (map and terrain): done on `pivot/16px-baseline`, uncommitted.** Test suite: 142 passing, same as the 32px baseline. Joppa's return spawn computes to (1664, 3724), the prototype's overworld start.
- `WORLD_LAYOUT_VERSION` bumped to 2. Overworld saves from the 32px track are refused, not misread.
- **Known gap:** `tools/map/build_near_east_map.py` still generates the 32px Brown Rock map. Do not rerun it on this branch until it's ported to 16px, or it will overwrite the 16px map.
- **Step 2, feel values: done.** `GrayboxConfig` now uses the prototype's playtested values: walk 110, side-scroll 110, jump −210, gravity 490, attack 0.2 s. Still 142 passing. The side-scroll wall-contact test allows one frame of travel (110 / 60 px), since contact resolves within a frame at the new speed.
- **Step 2, sprites and animation: done.** Imported the prototype's 16px `SpriteFrames` (`player.tres`, `harbor_friend.tres`, `sheep.tres`, `imp.tres`) into `art/characters/`, switched all 5 actor scripts and scenes from static `Sprite2D` to `AnimatedSprite2D` with prototype animation state machines and colliders, removed the unused 32px actor PNGs (`assets/golden/` and `assets/visual_foundation/actors/`), and updated `test_visual_foundation.gd` (143 passing).
- **Step 3, towns and camera: partly done.**
  - Done: the `camera_zoom` rule. `top_down_player.gd` and `side_scroll_player.gd` export `camera_zoom` (1.5 default) and apply it to their Camera2D in `_ready`. The overworld Player instance sets it to 1.0.
  - Done: Gath-hepher ground. The 32 px ColorRect `Ground` and `Path` are replaced by a 16 px TileMapLayer painted from `art/tiles/terrain/terrain.tres` by `scripts/presentation/town_ground.gd` (grass with variants, a two-row dirt street at y 240..272 as in the prototype's hub). Collision is off.
  - Open, needs a decision: (a) Joppa has no layout in v6; it is a map site that opens `blank_site`. (b) Gath-hepher's buildings, signs and gate are still graybox ColorRects. (c) `top_down_town.tscn` and `side_scroll_arena.tscn` still paint from the 32 px `terrain_patch` and `assets/visual_foundation/terrain/`, so that folder cannot be removed yet. (d) `blank_site.tscn` still has a ColorRect ground.
  - Tests: 145 passing (adds the camera-zoom rule and the Gath-hepher ground checks).

## Next steps

1. Map and terrain (done, see Progress): bring the prototype's `near_east` data and the 16px terrain tileset into v6, set `WorldMap.TILE` to 16.
   - Finding (2026-12-10): the prototype's `ground.png` and `relief.png` encode a TileSet source id in the red channel (source id = `(r & 0x7F) - 1`), with atlas coordinates in green and blue. The prototype paints from a four-source `terrain.tres` (Kenney Tiny Town, Tiny Dungeon, dungeon extras, in-house `prophets_terrain.png`). v6 paints from one Brown Rock atlas (`red - 0` only, single source). Step 1 therefore ports the multi-source TileSet and painter, not just the PNGs and `tile_px`.
   - The prototype map is 384 × 340 cells at 1 px per cell, the same grid as v6, so the geography carries over unchanged.
   - Constants that move with the tile size: `WorldMap.TILE`, `BODY_HALF_WIDTH`, `BODY_HEIGHT`, `FEET_Y`, `PORTAL_SIZE`, `Graybox config OVERWORLD_BOUNDS`, and `SAFE_SPAWNS`.
2. Actors: port the prototype's player, NPC, and sheep sprite sheets, and their collision and attack values.
3. Scenes: port the Gath-hepher and Joppa town layouts and the overworld camera rule.
4. Tests: update the smoke suite for 16px assumptions and run it against the Godot 4.7.2 console build.
5. Review with johnh at each step before merging to `develop`.
