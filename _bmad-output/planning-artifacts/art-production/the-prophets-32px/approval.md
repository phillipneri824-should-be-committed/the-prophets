---
title: '32px Production Package Approval'
status: 'golden-candidates-ready'
owner: 'Tony DaWundaful'
approver: 'Tony DaWundaful'
artifact_path: '_bmad-output/planning-artifacts/art-production/the-prophets-32px/'
actor_authority: 'Lively_NPCs_v3.1'
terrain_authority: 'brown_rock_tileset_v1_1'
library_root: 'E:/libraries/sprites'
spriteai_root: 'G:/SpriteAI'
authorities_selected_date: '2026-12-08'
golden_candidates_path: 'assets/golden/'
---

# Production Approval Record

## Package Checklist

- [x] Golden-set rows cover characters, Innocents, Demon, required terrain, architecture, and animated prop.
- [x] Transition families include cardinal, corner, concave/convex, route, and neighbor-grid proof.
- [x] Pivots, collision, interaction, architecture footprint, and animation contact rules are explicit.
- [x] Mutation and generation metadata rules are explicit.
- [x] Candidate licenses and blocked/conditional statuses are recorded.
- [x] Provenance metadata and hard-fail license classes are explicit.
- [x] Proposed production palette roles and silhouette requirements are explicit.
- [x] Manifest/schema/pipeline paths are linked as the machine-readable source of truth.
- [x] Owner, approver, artifact path, and pending status are explicit.

## Approval Gates Still Required

- [x] Tony selects and signs off the final Jonah/actor authority standard.
- [x] Tony selects and signs off the terrain transition/license family.
- [ ] Tony confirms proposed palette against Brown Rock + Lively review sheets.
- [ ] Golden assets pass dimensions, anchors, palette, provenance, tile neighbors, animation contact, and Godot-scale review.
- [x] Provisional Jonah/NPC/imp baselines selected from SpriteAI cast32_v2 option #2 (strength 0.8, seed 202).
- [x] Jonah facings/walk/attack sheet signed off 2026-12-08 (`assets/golden/selected/cast32_v2_option2/jonah_sheet/`, review `assets/golden/review/jonah_facings_walk_attack.png`).
- [x] Jonah jump/fall frames signed off 2026-12-08 from signed-off side baseline (no run — not a game mechanic).
- [ ] Sheep regenerated (option #2 remains a near-copy at 95% silhouette).
- [ ] Production terrain autotiles produced (tile32 spine / SpriteAI gen, not nearest-neighbor Brown Rock downscales).
- [ ] Architecture + animated-prop golden rows completed.
- [ ] `assets/manifest.json` family policies move from `draft` to `locked` only after the above.

## Authority Selections (2026-12-08)

| Role | Authority | Library path | License |
| --- | --- | --- | --- |
| Actor look | Lively NPCs v3.1 | `E:\libraries\sprites\additional-sources-32\Lively_NPCs_v3.1` | CC BY 4.0 — credit chierit |
| Terrain look | Brown Rock | `E:\libraries\sprites\additional-sources-32\brown_rock_tileset_v1_1` | OGA-BY 3.0 — credit Mushra Games |
| Jonah seed | the-prophets player | `E:\libraries\sprites\the-prophets\characters\player\player.png` | project original |
| Tile generation spine | Lucifer + magecity (+ LA GALIGO in SpriteAI) | `additional-sources-32/` | per SOURCES.txt |

## SpriteAI

Later tweaks use `G:\SpriteAI` (`HANDOFF.md`). Character LoRA: **pxl32_v2** (chibi). Tile LoRA: **tile32** @ 0.8.

## Golden Candidates

Curator: `tools/curate_golden_from_library.py` → `assets/golden/`

Review first:

- `assets/golden/review/terrain_contact.png`
- `assets/golden/review/architecture_contact.png`
- `assets/golden/review/actor_contact.png`
- `assets/golden/review/actor_authority_walk.png`
- `assets/golden/review/jonah_facings_walk_attack.png`
- `assets/golden/selected/cast32_v2_option2/jonah_sheet/`
- `assets/golden/authority/jonah_seed/`
- `assets/golden/authority/spriteai_cast32_v2_s2500/` (if present)

## Approval Decision

**Current decision:** AUTHORITIES RETARGETED — Jonah full motion sheet signed off 2026-12-08 (facings/walk/attack/jump/fall; no run); palette + remaining golden rows still open
