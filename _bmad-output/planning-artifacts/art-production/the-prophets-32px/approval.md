---
title: '32px Production Package Approval'
status: 'golden-signed-off'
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
- [x] Tony confirms proposed palette against Brown Rock + Lively review sheets (2026-12-08).
- [x] Golden assets pass dimensions, anchors, palette, provenance, tile neighbors, animation contact, and Godot-scale review (2026-12-08) — `tools/validate_golden_assets.py` → `assets/golden/validation_report.json`; reviews `godot_scale_*.png`.
- [x] Provisional Jonah/NPC/imp baselines selected from SpriteAI cast32_v2 option #2 (strength 0.8, seed 202).
- [x] Jonah facings/walk/attack sheet signed off 2026-12-08 (`assets/golden/selected/cast32_v2_option2/jonah_sheet/`, review `assets/golden/review/jonah_facings_walk_attack.png`).
- [x] Jonah jump/fall frames signed off 2026-12-08 from signed-off side baseline (no run — not a game mechanic).
- [x] Sheep regenerated via `gen` + pxl32_v2 — picked **#1** (`gen_202_1`, 76% sil / 39 colours) 2026-12-08; installed as `animal_sheep.png` (old restyle kept as `animal_sheep_old_restyle.png`).
- [x] Production terrain autotiles produced (tile32 @ 0.8) — interiors + grass↔sand/dirt + sand↔water signed off 2026-12-08 under `assets/golden/terrain/production/` (water enriched to 4-colour teal/cyan).
- [x] Mountain/hill + full coast/road follow-on signed off 2026-12-08 — hill/mountain interiors, grass/stone foothills, full sand↔water + grass↔water, road H/V/bend/cross/tee/cap; reviews `terrain_followon_*.png` + `neighbor_proof_followon.png`.
- [x] Architecture + animated-prop golden rows signed off 2026-12-08 — **retain all staged variants** as coastal/highland building clutter + campfire A/B/C (+ 4-frame anim from A); see `assets/golden/architecture/`, `assets/golden/props/`.
- [x] `assets/manifest.json` family policies moved from `draft` to `locked` 2026-12-08 (confirmed palette_proposed_hex stamped; water families also include enrichment band).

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
- `assets/golden/review/architecture_production_contact.png`
- `assets/golden/review/prop_campfire_options.png`
- `assets/golden/review/prop_campfire_anim_contact.png`
- `assets/golden/review/godot_scale_actors.png`
- `assets/golden/review/godot_scale_terrain.png`
- `assets/golden/review/godot_scale_architecture.png`
- `assets/golden/validation_report.json`
- `assets/golden/architecture/`
- `assets/golden/props/`
- `assets/golden/review/actor_contact.png`
- `assets/golden/review/actor_authority_walk.png`
- `assets/golden/review/jonah_facings_walk_attack.png`
- `assets/golden/review/sheep_regen_contact.png`
- `assets/golden/review/terrain_autotile_interiors.png`
- `assets/golden/review/terrain_autotile_transitions.png`
- `assets/golden/review/terrain_followon_interiors.png`
- `assets/golden/review/terrain_followon_foothill.png`
- `assets/golden/review/terrain_followon_coast.png`
- `assets/golden/review/terrain_followon_roads.png`
- `assets/golden/review/neighbor_proof.png`
- `assets/golden/review/neighbor_proof_followon.png`
- `assets/golden/terrain/production/`
- `assets/golden/selected/cast32_v2_option2/jonah_sheet/`
- `assets/golden/selected/cast32_v2_option2/sheep_regen/`
- `assets/golden/authority/jonah_seed/`
- `assets/golden/authority/spriteai_cast32_v2_s2500/` (if present)

## Approval Decision

**Current decision:** GOLDEN SET SIGNED OFF — core goldens + mountain/hill/full coast/road follow-on signed off 2026-12-08; validation pass recorded; `assets/manifest.json` family policies `locked`. Broad library generation may proceed under locked family rules.
