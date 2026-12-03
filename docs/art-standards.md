# The Prophets — art standards

Every sprite, tile and prop in the game follows this document. It applies to licensed packs, in-house placeholders and any future hand-drawn or commissioned art alike. If something here doesn't fit, change this document on purpose, in its own PR. Don't drift.

Numbers marked **(calibration)** are a starting point that kids' playtests may change. Everything else is a rule.

## 1. Look

- **Chunky, readable pixel art** for kids aged 6–12. Silhouettes must read at a glance, with no tiny detail that only shows up in screenshots.
- **Demons are unmistakably non-human** (initiative C2). People and animals are never drawn like enemies.
- **Scary-silly, never frightening.** No gore. Defeat is a puff, a fade or a squash.
- **Original look.** Nothing that imitates another game's characters, art or style.
- **Base style: Kenney Tiny** (story 4.2). The first-pass art uses Kenney's Tiny Town and Tiny Dungeon packs: flat colours, a 1 px dark outline, and little or no dithering. In-house art matches that style.

## 2. Grid, resolution and scaling

| Rule | Value |
|------|-------|
| Tile grid | **16 × 16 px** (calibration) |
| Internal resolution | **640 × 360** art pixels |
| World units | **1 world unit = 1 art pixel**. Positions, sizes, speeds and collision shapes are all in art pixels. |
| Window | 1280 × 720 by default (`window_width/height_override`) |
| Scaling | `canvas_items` stretch with **integer** scale mode: 2× at 720p, 3× at 1080p, letterboxed at other sizes |
| Filtering | Nearest (`default_texture_filter=0`), no mipmaps |
| Snapping | `snap_2d_transforms_to_pixel` and `snap_2d_vertices_to_pixel` on |
| Camera | `Camera2D.zoom = 1`. Never use a non-integer zoom on gameplay cameras, because it makes uneven pixels. |
| UI | Lives in the same 640 × 360 logical space. The default theme is scaled by `gui/theme/default_theme_scale = 0.5`. Text renders crisp at the window's resolution because `canvas_items` stretch rasterizes fonts at full size. |

Why `canvas_items` instead of `viewport` stretch: sprites still scale by whole numbers, while text and UI stay sharp at the window's real resolution. Kids need to read the text.

### Physics in art pixels

| Constant | Value | Where |
|----------|-------|-------|
| Gravity | 490 px/s² | `project.godot` `physics/2d/default_gravity` |
| Player walk speed | 110 px/s (×1.15 with the campfire blessing) | `player.gd` `MOVE_SPEED` |
| Player jump velocity | −210 px/s | `player.gd` `JUMP_VELOCITY` |
| Player attack reach | 14 px | `player.gd` `ATTACK_REACH` |

Saves record `world_units: 2`. Saves without the key were written in the old 1280 × 720 units and are scaled by 0.5 when loaded (`save_game.gd`).

## 3. Sprite sizes by class

The frame is the PNG cell. The body is the visible pixels inside it. Anchor every sprite at its **feet, bottom-centre**, which is where the node origin sits.

| Class | Frame (w × h) | Notes |
|-------|---------------|-------|
| Person (player, NPCs, innocents) | **16 × 16** (calibration) | Kenney Tiny scale. Body about 10–12 px wide, the head about half the height. Was 16 × 24 before 4.2 chose the pack. |
| Animal, small (sheep, dog) | 16 × 16 | |
| Animal, large (camel, donkey) | 24 × 24 or 32 × 24 | |
| Demon | **24 × 24 to 32 × 32** | Deliberately larger and odd-shaped next to people. |
| Prop, small (crate, jar) | 16 × 16 | |
| Prop, large (tent, well, gate) | multiples of 16 (e.g. 32 × 32, 48 × 32) | Snap footprints to the 16 px grid. |
| Map site marker | 16 × 16 or 32 × 32 | Used on the overworld. |

Collision shapes are smaller than the art. They cover the feet or footprint, not the whole sprite, so characters can overlap props visually in top-down views.

## 4. Facing

| Mode | Rule |
|------|------|
| Top-down plane (overworld, towns) | **Four drawn facings**: down, up, left, right. Movement stays **eight-direction**. Diagonals show the horizontal facing (left or right), FF / Shining Force style. Right may be a mirror of left. |
| Side-scroll (adventures) | Draw right-facing only and **mirror** for left. |

## 5. Animations

Names are lowercase snake_case. Top-down animations add a facing suffix (`walk_down`, `idle_left`). Side-scroll animations have none.

| Class | Required animations | Frames | FPS |
|-------|--------------------|--------|-----|
| Player, top-down | `idle_*`, `walk_*` | idle 2–4, walk 4 | idle 4, walk 8 |
| Player, side-scroll | `idle`, `run`, `jump`, `fall`, `attack` | 2–4 / 4–6 / 1–2 / 1–2 / 3 | 4 / 10 / 8 / 8 / 12 |
| NPC / innocent | `idle_*` (top-down) or `idle`, plus `react` | idle 2–4, react 2 | 4 / 10 |
| Demon | `idle`, `hit`, `defeat` | 2–4 / 2 / 3–5 | 6 / 12 / 12 |
| Animated prop (campfire, water) | `default` | 3–6 | 6–8 |

FPS values are calibration. Frame counts are the minimum. More frames are fine if they keep the same timing.

### The player (story 4.3)

The prophet's sheet is `game/art/characters/player/player.png` (16 × 16 cells, drawn facing right). `tools/art/draw_player.py` generates it, and `game/tools/build_player_frames.gd` builds `player.tres` (SpriteFrames) from it. `player.gd` picks the animation from movement state and mirrors left with `flip_h`. Side-scroll `idle` and `run` reuse the `idle_right` and `walk_right` frames.

```powershell
uv run tools/art/draw_player.py
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless --import
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://tools/build_player_frames.gd
```

### Demon and innocent (story 4.5)

- The core-loop demon is an **imp**: a floating horned blob with one big glowing eye, a goofy grin and an ember-tipped tail. It is 24 × 32 frames, drawn facing right. Animations: `idle` ×4 (bob and tail sway), `hit` ×2 (white flash, squash), `defeat` ×4 (a puff of smoke, never gore).
- The innocent is a **sheep**: 16 × 16, `idle` ×2 (chewing) and `react` ×2 (a startled hop), in friendly whites and greys only.
- Neither carries a text label. They must read on silhouette and colour alone.
- `tools/art/draw_combat_art.py` draws both. `game/tools/build_sprite_frames.gd` builds their SpriteFrames, along with the hub props and Harbor Friend.

## 6. Palette

- One shared master palette for the whole game: **the 46 colours of Kenney Tiny Town/Tiny Dungeon** plus **deep water `#12508A`**, an in-house addition. Read colours off the pack sheets. Add a new colour only with a note here.
- Key colours: outline `#3F2631`; shallow water `#0099DB` and highlight `#75E3FF`; sand `#EAA56C`, light `#F7C282` and dark `#CF8254`; grass `#84C669`, `#65A556` and `#479F4A`; rock `#C0CBDC`, `#8B9BB4` and `#5A6988`.
- **Reserved demon accents:** saturated magenta, acid green and ember orange-red glows are for demons only. People, animals and friendly props never use them. The exact colours are magenta `#D176D0`, acid green `#43E1B3` / `#69FFD4`, and ember `#E84537` / `#FF706D`. `smoke_verify_combat` checks that the demon sheet uses them and that the player, Harbor Friend and sheep sheets don't.
- Friendly people use warm, earthy robes and skin tones with readable contrast against sand and grass.
- Every sprite has a 1 px darker outline, or enough edge contrast to separate it from the ground.

## 7. Files and folders

```
game/art/
  characters/   player/, npcs/, innocents/, demons/
  tiles/        terrain/ (shared TileSet sheets)
  props/
  ui/
  packs/<pack_slug>/   original pack files, untouched, plus LICENSE
```

- Names are lowercase snake_case: `player_walk_down.png`, `harbor_friend_idle.png`.
- Sheets are horizontal strips or grids, one cell per frame at the class's frame size, with no padding unless a pack ships with padding.
- Keep pack originals under `packs/`. Put the cuts or recolours the game uses into the class folders.
- Godot resources (`SpriteFrames`, `TileSet`) sit next to their PNGs with matching names (`player.tres`, `terrain.tres`).

## 8. Terrain TileSet

`game/art/tiles/terrain/terrain.tres` is the one shared TileSet for the towns and the overworld. It has 16 × 16 tiles. Physics layer 0 collides on layer **1**, the same layer as the scenes' StaticBody2D walls. A String custom data layer `kind` names the in-house terrain.

| Source id | Sheet | Contents |
|-----------|-------|----------|
| 0 | `kenney_tiny_town.png` | grass, dirt roads, trees, houses, fences, props |
| 1 | `kenney_tiny_dungeon.png` | stone walls, floors, sandy floor, props |
| 2 | `tiny_dungeon_extras.png` | wall joins (1 px spacing) |
| 3 | `prophets_terrain.png` (in-house) | shallow and deep water, sand, dunes, hill, mountains, coast 9-slice and inner corners, rivers, cobbled street (6,1) |

Source ids are stable, because scenes paint with them. Add new sheets as new ids.

Blocking: deep water, open sea and the water side of coast pieces, river channels, mountains, house and stone walls, fences, and tree trunks. Shallow water (fords), sand, grass, roads and hills are walkable. The collision tables live in `game/tools/build_terrain_tileset.gd`.

Rebuild after changing a sheet or the tables:

```powershell
uv run tools/art/draw_prophets_terrain.py
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless --import
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://tools/build_terrain_tileset.gd
```

`smoke_verify_art.gd` checks the TileSet, collision and licenses.

### Hub towns (story 4.4)

- `game/scripts/town_tiles.gd` (a `@tool` script on `HubTown/Tiles`) paints the `Ground` and `Palisade` TileMapLayers from code, so the editor shows the dressed town too. Use its **Repaint In Editor** checkbox after changing it.
- The tile layers are **visual only** (`collision_enabled = false`). The walls, tents, campfire and crate keep their own StaticBody2D colliders, so the town pattern doesn't move when the art changes.
- Joppa is sand with tufts and a cobbled street. Jerusalem is grass with flowers and a dirt road. `hub_town.gd` also swaps the tent canvas per `town_id`.
- In-house props (tents, animated campfire, gates) and Harbor Friend come from `tools/art/draw_hub_art.py`. `game/tools/build_sprite_frames.gd` builds their SpriteFrames (`campfire.tres`, `harbor_friend.tres`).
- The supply crate is Kenney art: a Tiny Dungeon chest (5,7) and a Tiny Town barrel (10,10).
- The campfire uses warm yellows and orange only, never the demon ember red (§6).

### Overworld (story 5.1)

- `game/scripts/near_east_map.gd` paints the overworld's `Ground` and `Relief` TileMapLayers from the generated `game/data/near_east/` images. The layers are visual only, like the towns.
- Blocking comes from the map data, not the TileSet: sea and coast, lakes, open desert (dunes) and mountains block, and the painter merges them into rectangles. Rivers are shallow water, so they are fords.
- Site markers are 16 × 16 in-house frames (town, great city, port) from `tools/art/draw_map_markers.py`. Labels use the town labels' outline colour.
- See `docs/world-map.md` for the scale, the warp and the TileSet gaps the map found.

## 9. Godot import preset

For every PNG under `game/art/`:

- Texture filter: **Nearest**. The project default covers this, so don't override it per node.
- Mipmaps: **off**.
- Compression: **Lossless**.
- Fix alpha border: on.

## 10. Licenses (asset whitelist)

- **Allowed:** CC0 (preferred), and CC-BY 3.0/4.0 with attribution in `CREDITS.md`.
- **Not allowed:** NC (non-commercial), ND (no-derivatives), "no redistribution" or "personal use only" terms, ripped or extracted game assets, or anything with unclear provenance.
- Every pack keeps its original license file in `game/art/packs/<pack_slug>/LICENSE*`. `CREDITS.md` at the repo root lists each pack: name, author, source URL, license, and which files are used.

### Adding a pack

1. Get the user's OK on the pack and its license.
2. Copy the originals into `game/art/packs/<pack_slug>/` with the license. If the download has no license file, write a `LICENSE.txt` recording the author, source URL, license and the date it was checked. `packs/` has a `.gdignore`, so Godot does not import the originals.
3. Copy or cut what the game uses into the class folders, following sections 3–6 (terrain sheets go in `tiles/terrain/`, and get a new source id in section 8).
4. Add the pack to `CREDITS.md`.
5. Run every smoke suite.
