---
title: 'The Prophets 32px Production Package'
project: 'The Prophets'
package_date: '2026-12-05'
owner: 'Tony DaWundaful'
approver: 'Tony DaWundaful'
status: 'authorities-selected'
version: '1.1'
artifact_path: '_bmad-output/planning-artifacts/art-production/the-prophets-32px/'
manifest: '../../../../assets/manifest.json'
schema: '../../../../assets/manifest.schema.json'
pipeline: '../../../../docs/asset-pipeline.md'
actor_authority: 'pipoya-free-rpg-character-sprites-32x32'
terrain_authority: 'ivan-voirol-slates-32x32'
authorities_selected_date: '2026-12-08'
---

# 32px Production Package

This package is the blocking production baseline for broad Jonah art generation. It defines the golden set, transition families, pivots and bounds, mutation rules, palette and silhouette locks, provenance gates, and approval checks required before family policies move from `draft` to `locked`.

## Production State

- Actor authority (provisional): **Pipoya Free RPG Character Sprites 32×32** — proportion/walk/silhouette standard; Jonah costume remains custom.
- Terrain authority (provisional): **Ivan Voirol Slates 32×32** — CC-BY 4.0 orthogonal transition spine.
- No external pack or downloaded candidate is approved production art.
- `assets/vendor/` is a provenance-preserving reference ledger only.
- Final assets must be added to `assets/manifest.json` and satisfy `assets/manifest.schema.json`.
- AI-generated, handmade, and external records follow the same palette, dimensions, anchor, contact-point, and review contract.
- Tony DaWundaful owns and approves the final sign-off.

## Contents

- [Golden set](./golden-set.md)
- [Pivots and bounds](./pivots-and-bounds.md)
- [Transition families](./transition-families.md)
- [Palette and silhouette locks](./palette-and-silhouette.md)
- [Mutation rules](./mutation-rules.md)
- [Candidate and license ledger](./candidate-ledger.md)
- [Provenance metadata contract](./provenance-policy.md)
- [Approval record](./approval.md)

## Blocking Decision

Actor and terrain authorities are selected (2026-12-08) and may evolve. The package is still **not fully approved**: palette hex lock, golden-set review, gap-pack terms, and manifest `draft` → `locked` remain. Broad library generation stays blocked until those gates pass.
