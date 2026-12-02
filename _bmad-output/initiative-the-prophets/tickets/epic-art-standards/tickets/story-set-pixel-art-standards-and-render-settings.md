---
id: 1
type: story
title: "Set pixel-art standards and render settings"
parent: epic-art-standards
covers: [R1, R2]
after: []
refined: true
hitl: false
risk: medium
---

# Set pixel-art standards and render settings

## Description

Write down the rules every sprite and tile in the game follows, and set up Godot so art drawn to those rules renders crisp at common window sizes. This story ships no new art, only the contract and the render setup.

## Requirements

1. **Standards doc** (R1)
   **Given** a builder is about to add a character, prop or tile
   **When** they open `docs/art-standards.md`
   **Then** it states, with numbers:
   - the tile grid
   - the internal resolution and how it scales
   - frame sizes per class (person, animal, demon, prop, large prop)
   - the facing rules (four drawn facings for top-down with eight-direction movement, and left/right mirroring for side-scroll)
   - the required animations per class, with names, frame counts and fps
   - palette rules, including reserved demon accents (initiative C2)
   - file and folder naming under `game/art/`
   - the Godot import preset
   - the license whitelist

   **And** it marks which numbers are calibration that playtests may change.

2. **Pixel-perfect render** (R2)
   **Given** the project runs at 1280×720 or 1920×1080
   **When** the overworld, a town and the adventure stub are on screen and the player moves
   **Then** the game renders at the internal resolution scaled by a whole number, with nearest-neighbour filtering and no half-pixel shimmer on moving sprites or tile seams
   **And** cameras and existing zoom values are adjusted so the visible play area stays about the same as today

3. **Nothing else breaks** (C4)
   **Given** the new render settings
   **When** every smoke suite runs
   **Then** all pass, and HUD, pause menu, dialogue and gate arrow remain readable and correctly placed

## Boundaries

- No pack import and no sprite swaps (4.2–4.5).
- Do not change the renderer away from GL Compatibility (C5).
- Do not move gameplay colliders or interact zones.

## References

- parent — `_bmad-output/initiative-the-prophets/tickets/epic-art-standards/epic-art-standards.md`, R1 R2, C1 C2 C4 C5
- `game/project.godot` — `[display]` stretch settings; `textures/canvas_textures/default_texture_filter=0` is already nearest

## Notes

- Starting proposal (calibration):
  - 16 px tiles, with a 640×360 internal resolution (`viewport` stretch, integer scale: 2× at 720p, 3× at 1080p).
  - People 16×24 frames, animals 16×16 or 24×16, demons 24×24 up to 32×32 (bigger and odd-shaped on purpose).
  - Walk cycles 4 frames at 8 fps; idle 2–4 frames at 4 fps.
- If the user's own art arrives later, it must fit the same doc. Any change to the doc is a deliberate decision, not drift.
