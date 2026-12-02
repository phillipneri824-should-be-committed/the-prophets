# The Prophets — art standards

Every sprite, tile and prop in the game follows this document. It applies to licensed packs, in-house placeholders and any future hand-drawn or commissioned art alike. If something here doesn't fit, change this document on purpose, in its own PR. Don't drift.

Numbers marked **(calibration)** are a starting point that kids' playtests may change. Everything else is a rule.

## 1. Look

- **Chunky, readable pixel art** for kids aged 6–12. Silhouettes must read at a glance, with no tiny detail that only shows up in screenshots.
- **Demons are unmistakably non-human** (initiative C2). People and animals are never drawn like enemies.
- **Scary-silly, never frightening.** No gore. Defeat is a puff, a fade or a squash.
- **Original look.** Nothing that imitates another game's characters, art or style.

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
| Person (player, NPCs, innocents) | **16 × 24** (calibration) | Body about 12–14 px wide. The head takes a third of the height for chunky readability. |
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

## 6. Palette

- One shared master palette for the whole game. 32–48 colours is the target (calibration). Story 4.2 sets it from the chosen pack.
- **Reserved demon accents:** saturated magenta, acid green and ember orange-red glows are for demons only. People, animals and friendly props never use them.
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

## 8. Godot import preset

For every PNG under `game/art/`:

- Texture filter: **Nearest**. The project default covers this, so don't override it per node.
- Mipmaps: **off**.
- Compression: **Lossless**.
- Fix alpha border: on.

## 9. Licenses (asset whitelist)

- **Allowed:** CC0 (preferred), and CC-BY 3.0/4.0 with attribution in `CREDITS.md`.
- **Not allowed:** NC (non-commercial), ND (no-derivatives), "no redistribution" or "personal use only" terms, ripped or extracted game assets, or anything with unclear provenance.
- Every pack keeps its original license file in `game/art/packs/<pack_slug>/LICENSE*`. `CREDITS.md` at the repo root lists each pack: name, author, source URL, license, and which files are used.

### Adding a pack

1. Get the user's OK on the pack and its license.
2. Copy the originals into `game/art/packs/<pack_slug>/` with the license.
3. Cut or recolour what the game uses into the class folders, following sections 3–6.
4. Add the pack to `CREDITS.md`.
5. Run every smoke suite.
