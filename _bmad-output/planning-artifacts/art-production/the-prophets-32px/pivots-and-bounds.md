---
title: '32px Pivots and Bounds Contract'
status: 'architecture-prop-signed-off'
owner: 'Tony DaWundaful'
approver: 'Tony DaWundaful'
---

# Pivots, Anchors, and Bounds

## Character Anchors

| Class | Source anchor | Gameplay body | Interaction |
| --- | --- | --- | --- |
| Jonah top-down | bottom-center feet; source `[16, 32]` for a 32x32 frame | narrow lower-body rectangle; no hair/robe-tail pixels | facing-dependent 20–24px probe |
| Jonah side-scroll | bottom-center feet; source `[16, 32]` | feet/body collision only | attack/contact volume independent of visual swish |
| Friendly NPC | bottom-center feet | lower-body friendly collision | front-facing interaction rectangle |
| Animal | footprint bottom-center | animal body only | 32px interaction envelope, never combat target |
| Small Demon | bottom-center feet | body collision | attack/hurt volumes separate from aura/defeat effect |

Anchor values may vary for larger source frames only by translating the same bottom-center feet principle:

```text
anchor_x = source_width / 2
anchor_y = source_height
```

Do not move feet due to decorative hair, robe, tail, emote, or attack swish.

## Terrain and Architecture

- Terrain origin is the tile's top-left `[0, 0]`.
- Architecture uses footprint bottom-center, not the image bottom center if a roof or overhang extends outside the footprint.
- Visual extent may exceed the gameplay footprint.
- Collision covers passability and solid structure only.
- Interaction bounds are separate and may face an entrance, sign, prop, or person.
- A building's footprint remains on 32px multiples.

## Animation Contact

- Jonah feet, Demon feet, NPC feet, and prop contact positions remain within one source pixel of their family anchor across every frame.
- Attack/hit effects never alter the registered visual anchor.
- Side-scroll jump/fall frames preserve the same foot registration.
- Demon defeat may change the effect silhouette after impact, but the last impact pose remains anchored.

## Validation

- Dimensions pass.
- Anchor check passes.
- Footprint check passes.
- Interaction/collision separation passes.
- All frames measured at 1x reveal no contact jitter.
