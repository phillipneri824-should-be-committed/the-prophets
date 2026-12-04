---
tracker_id: ""
id: 4
type: epic
title: "Art standards and pipeline"
parent: initiative-the-prophets
covers: ["R2", "R3", "R6", "R7"]
sources:
  - "_bmad-output/initiative-the-prophets/initiative-the-prophets.md"
  - "_bmad-output/initiative-the-prophets/forge-the-prophets/forge-the-prophets.md"
companions: []
after: ["epic-hub-town"]
risk: medium
refined: true
status: done
---

# Art standards and pipeline

## Description

Retire the ColorRect placeholders. The game gets one written set of chunky pixel-art standards: grid, resolution, sizes, facing, animation timing, palette and file layout. It also gets a repeatable path from a licensed asset pack into Godot, and a first pass of real sprites and tiles on the player, the hub towns and the core-loop cast. Every later art piece (the Near East map, the Jonah beats) follows these standards instead of inventing its own.

## Outcome

Playtesters see a coherent pixel-art game rather than coloured boxes. A builder can add a new character, prop or tile by following one document, with no style guesswork.

## Requirements

- **R1 — Written standards:** One art-standards doc fixes the tile grid, internal resolution and scaling, sprite frame sizes per class (people, animals, demons, props), facing rules for top-down and side-scroll, animation names, frame counts and fps, palette rules, file and folder naming, and the Godot import preset. Numbers are a starting calibration that playtests can revise.
- **R2 — Pixel-perfect rendering:** Project settings render the standards cleanly at 1280×720 and 1920×1080: integer scaling, nearest-neighbour filtering, no shimmer or half-pixel seams on tiles or moving sprites.
- **R3 — Licensed asset pipeline:** Third-party art comes only from packs whose licenses allow commercial redistribution (CC0 preferred, CC-BY with credit). Each pack's license and attribution is recorded in the repo next to the files, and the pack is imported per the standards.
- **R4 — First real art pass:** The player (top-down and side-scroll), hub towns (ground, walls, tents, campfire, crate), Harbor Friend, and the core-loop demon and innocent use standards-conforming sprites and tiles with their required animations.

## Constraints

- **C1 — Chunky and readable:** Chunky readable pixel art (forge Art). Silhouettes read at a glance for 6–12 year olds.
- **C2 — Demons unmistakable (initiative C2):** Demons use reserved non-human silhouettes and palette accents that people and animals never use. Innocents never look like enemies.
- **C3 — License hygiene:** No NC (non-commercial), ND (no-derivatives) or "no redistribution" assets, no unlicensed rips, and nothing that imitates another game's characters or look.
- **C4 — No behaviour regressions:** Collision shapes, interact zones, portals, saves and soft-fail keep working. Every existing smoke suite stays green.
- **C5 — Portable habits (initiative R6):** Settings and imports must not block later web or mobile exports. GL Compatibility renderer stays.

## Done when

- `docs/art-standards.md` exists and every art asset in the game follows it.
- One or more licensed packs are imported with license files and a credits list.
- The player, towns, Harbor Friend, demon and innocent are real sprites with their required animations, and the overworld can use the imported terrain tileset (painted in the Near East map epic).
- All smoke suites pass. A playtester confirms the game reads as pixel art at 1280×720 and 1920×1080.

## Boundaries

- Not the Near East overworld layout (epic-near-east-map).
- Not Jonah-specific art (ship, storm, great fish, Nineveh). That waits for the Jonah epic and follows these standards.
- Not final art: packs are a first pass, and a commissioned or hand-drawn replacement can come later under the same standards.
- Not UI theme or typography polish beyond what the sprites need.

## References

- parent — `_bmad-output/initiative-the-prophets/initiative-the-prophets.md`, R2 R3 R6 R7, C2
- forge — Art: chunky readable pixel art; demons unmistakably non-human
- sibling — epic-hub-town (placeholder art being replaced), epic-near-east-map (consumes the terrain tileset)

## Notes

- Decision: 2026-12-02 — First-pass art comes from free, permissively licensed pixel-art packs, with licenses recorded in the repo. The user may replace pieces later.
- Decision: 2026-12-02 — Art standards and the Near East map land before the Jonah tutorial epic, so Jonah is built on the real map and to the sprite specs.
- Assumption: A 16 px grid with a 640×360 internal resolution, integer-scaled, is the starting point. Story 4.1 confirms or adjusts it against the chosen pack.
- Assumption: Top-down sprites are drawn in four facings, while movement stays eight-direction (diagonals show the nearest horizontal facing, FF / Shining Force style).
