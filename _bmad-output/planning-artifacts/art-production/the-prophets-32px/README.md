---
title: 'The Prophets 32px Production Package'
project: 'The Prophets'
package_date: '2026-12-05'
owner: 'Tony DaWundaful'
approver: 'Tony DaWundaful'
status: 'pending-approval'
version: '1.0'
artifact_path: '_bmad-output/planning-artifacts/art-production/the-prophets-32px/'
manifest: '../../../../assets/manifest.json'
schema: '../../../../assets/manifest.schema.json'
pipeline: '../../../../docs/asset-pipeline.md'
---

# 32px Production Package

This package is the blocking production baseline for broad Jonah art generation. It defines the golden set, transition families, pivots and bounds, mutation rules, palette and silhouette locks, provenance gates, and approval checks required before family policies move from `draft` to `locked`.

## Production State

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

The package is complete enough for candidate review and golden-set production, but remains **pending approval**. Broad library generation remains blocked until the approval record is signed and the selected family palettes are copied into the locked manifest policies.
