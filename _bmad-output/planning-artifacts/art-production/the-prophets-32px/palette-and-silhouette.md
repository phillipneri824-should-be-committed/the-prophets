---
title: '32px Palette and Silhouette Locks'
status: 'palette-confirmed'
owner: 'Tony DaWundaful'
approver: 'Tony DaWundaful'
proposed_lock_date: '2026-12-08'
confirmed_date: '2026-12-08'
palette_source: 'Brown Rock + Lively NPCs review crops'
---

# Palette and Silhouette Locks

## Palette Architecture

Proposed hexes are sampled from the current Brown Rock + Lively authority review set in `assets/golden/contract.json` → `palette_proposed_hex`. **Tony confirmed 2026-12-08.** Golden set signed off (including mountain/hill + full coast/road) and validation passed (`assets/golden/validation_report.json`). Family policies in `assets/manifest.json` are `locked` with these hexes stamped (water/coast also include the water enrichment band).

SpriteAI also maintains pack palettes under `G:\SpriteAI\pipeline\palettes\` (`pxl32v2.hex`, `tile32.hex`) for generative runs; those inform generation but do not by themselves lock game palettes.

| Semantic role | Required behavior | Current source |
| --- | --- | --- |
| Outline/dark contact | 1–2 source pixels; never pure-noise texture | Sampled from Brown Rock / Lively darks |
| Grass / rock / earth | Readable stepped bands, no interpolation mush | Brown Rock grass/rock sheets |
| Friendly skin/cloth | Warm readable; no Demon accents | Lively NPC sheets |
| Demon reserved accents | Supernatural-only | Keep package reserved band until demon goldens exist |
| Jonah robe/identity | Distinct costume silhouette | Restyle from the-prophets player seed |

## Silhouette Locks

### Friendly Human

- Readable big-head / chibi direction for production (`pxl32_v2`).
- Lively NPCs remain the clear NPC readability reference.
- Jonah costume comes from the the-prophets player seed, not a Lively outfit clone.

### Animal / Demon / Terrain

Unchanged from package rules: harmless animals, unmistakable non-gory demons, terrain passability before detail, architecture on 32px footprints.
