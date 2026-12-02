---
title: 'Set pixel-art standards and render settings'
type: feature
ticket: '1'
created: '2026-12-02'
status: built
baseline_revision: 'aed0346dd529eee78c14efe5019aa5c244c23142'
route: full
risk: medium
review: quick
---

## Intent

**Problem:** Nothing defines how art should look or how big it is, and the project renders at 1280×720 logical with a 1.25 camera zoom. Pixel art drawn to any grid would scale unevenly.

**Approach:** Write `docs/art-standards.md` and switch the project to a 640×360 internal resolution, integer-scaled. That makes **1 world unit = 1 art pixel**, so the whole world (scenes, physics, spawns, smoke coordinates) is rescaled by 0.5 in proportion. Old saves are migrated on load.

## Decisions

- **`canvas_items` plus integer scale, not `viewport` stretch:** sprites still scale by whole numbers (2×/3×), while fonts and UI rasterize at window resolution and stay readable for kids. Transform and vertex snapping are on.
- **Camera zoom 1, not 1.25:** a non-integer zoom would make uneven pixels. The view now shows about 25% more of the world than before (640×360 art px, which was 1280×720 old units, versus 1024×576 before). This is accepted as "about the same play area".
- **Proportional rescale:** every position, size, offset and collision shape was halved by a script. Speeds and gravity halved, jump −420→−210 for the same arc in proportion, and font overrides halved with a minimum of 8. The default theme scale is 0.5. The layout is unchanged relative to itself.
- **Save migration:** payloads now carry `world_units: 2`. Payloads without it (all saves before this story) have their positions multiplied by 0.5 on load.
- **Clear colour** set to near-black, so view edges past a scene's backdrop aren't default grey.

## Code Map

- `docs/art-standards.md` (new) — the standards (grid, resolution, units/physics table, class sizes, facing, animations, palette and demon accents, folders, import preset, license whitelist, how to add a pack).
- `game/project.godot` — viewport 640×360, window override 1280×720, `scale_mode="integer"`, snapping, gravity 490, `gui/theme/default_theme_scale=0.5`, clear colour.
- `game/scenes/*.tscn` — halved world-unit values; player camera zoom 1.
- `game/scripts/player.gd`, `npc.gd`, `innocent.gd`, `gate_arrow_hud.gd`, `overworld.gd`, `hub_town.gd` — halved constants and spawns.
- `game/scripts/save_game.gd` — `WORLD_UNITS_VERSION`, legacy ×0.5 on load, default checkpoint halved.
- `game/scripts/smoke_verify_*.gd` — halved coordinates and thresholds. The hub legacy-Continue test now writes an old-units save and checks the migration.
- `README.md` — resolution note and link to the standards.

## Acceptance

- [x] `docs/art-standards.md` states every R1 rule with numbers and marks the calibration values
- [x] 1280×720 renders at exactly 2× and 1920×1080 at exactly 3× (checked with rendered frames). Text, dialogue and pause menu are readable.
- [x] All smoke suites pass: smoke_verify, _saves, _hub, _combat, _dialogue, _odd_job, _upgrade, _top_down
- [ ] Playtester check at 720p and 1080p in a real window (manual)
