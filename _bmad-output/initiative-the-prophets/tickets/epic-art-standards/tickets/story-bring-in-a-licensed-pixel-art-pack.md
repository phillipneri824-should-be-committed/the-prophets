---
id: 2
type: story
title: "Bring in a licensed pixel-art pack"
parent: epic-art-standards
covers: [R3]
after: [1]
refined: true
hitl: true
risk: medium
---

# Bring in a licensed pixel-art pack

## Description

Pick free, permissively licensed pixel-art packs that fit the standards and the setting: ancient Near East, so desert, coast, tents, stone towns and robed people. Import them through a repeatable pipeline and build the shared terrain TileSet that the towns and the Near East map paint with.

## Requirements

1. **Pack choice approved** (R3, HITL)
   **Given** a shortlist of 2–4 candidate packs
   **When** each shows a preview, its license and its fit with the standards (grid, sizes, palette, setting)
   **Then** the user picks which pack or packs to import
   **And** every chosen pack is CC0, or CC-BY with an attribution line (C3)

2. **License hygiene** (R3, C3)
   **Given** a pack is imported
   **When** someone opens its folder under `game/art/`
   **Then** the original license text sits next to the files
   **And** a top-level `CREDITS.md` lists the pack, author, source URL, license and the files used

3. **Repeatable import** (R3)
   **Given** the standards' import preset
   **When** pack PNGs are imported
   **Then** they use nearest filtering, no mipmaps, and the standards' folder and naming layout
   **And** the steps to add another pack are written in the standards doc

4. **Shared terrain TileSet** (R3)
   **Given** the imported tiles
   **When** a builder paints a TileMapLayer
   **Then** one shared TileSet offers ground, grass, sand and desert, shallow and deep water, coast edges, hills, mountains, road and town wall tiles
   **And** blocking tiles (deep water, mountains, walls) carry collision on layer 1

## Boundaries

- No scene repainting here. Towns are 4.4 and the overworld is epic-near-east-map.
- No assets with NC, ND or no-redistribution terms, nothing ripped from games, and nothing styled after a specific existing game's characters.
- Gaps in the pack (for example camels, robed elders or tents) may be listed as follow-ups or filled with simple in-house sprites drawn to the standards.

## References

- parent — `_bmad-output/initiative-the-prophets/tickets/epic-art-standards/epic-art-standards.md`, R3, C3
- sibling — 4.1 standards doc; epic-near-east-map 5.1 consumes the TileSet

## Notes

- Decision: 2026-12-02 — First pass uses free packs (user choice), with licenses recorded in the repo.
- The builder downloads candidate packs only after the user OKs the shortlist and sources.
