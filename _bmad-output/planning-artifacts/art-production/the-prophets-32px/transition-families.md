---
title: '32px Terrain Transition Families'
status: 'full-set-signed-off'
owner: 'Tony DaWundaful'
approver: 'Tony DaWundaful'
---

# Transition Families

## Required Families

1. Grass ↔ sand.
2. Grass ↔ dirt/road.
3. Sand ↔ coast/water.
4. Grass/stone ↔ foothill.
5. Road straight, bend, tee, crossing, cap, and dead-end.
6. Water channel straight, bend, source/end, and coast.
7. Interior-to-boundary tile variants for 3 local terrain variants per family.

## Complete Case Set

For each pair of base terrains, validate:

- `N`, `E`, `S`, `W`.
- `NE`, `NW`, `SE`, `SW` corners.
- two-edge combinations.
- concave corners.
- convex corners.
- isolated interior.
- repeated 3x3 neighborhood.
- bend/crossing where route geometry applies.

## Neighbor Proof

A tile passes only in a rendered grid containing:

```text
same terrain  | transition | neighbor terrain
transition    | corner     | transition
same terrain  | transition | neighbor terrain
```

The reviewer must inspect at 1x and intended game scale. No isolated-tile approval is valid.

## Palette Continuity

- Edge colors belong to the locked transition palette band.
- Interior marks never continue across boundaries unless intentionally authored.
- Coast foam, river flow, road dust, and hill shade preserve direction and loop.
- The same color ID has the same semantic role across a family.

## Manifest Mapping

Every transition family maps to the corresponding `tile_transition_tests` entry in `assets/manifest.json`. A family policy cannot move to `locked` until every listed case is `pass`.
