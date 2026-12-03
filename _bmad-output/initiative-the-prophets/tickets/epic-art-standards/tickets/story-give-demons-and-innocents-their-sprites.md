---
id: 5
type: story
title: "Give demons and innocents their sprites"
parent: epic-art-standards
covers: [R4]
after: [3]
refined: true
hitl: false
risk: medium
---

# Give demons and innocents their sprites

## Description

The core-loop demon and innocent get real sprites. A child can tell at a glance which one is the enemy, with no labels needed.

## Requirements

1. **Unmistakable demon** (R4, C2)
   **Given** a demon is on screen
   **When** a playtester looks without a tutorial
   **Then** it reads as clearly supernatural and non-human: an odd silhouette plus the standards' reserved demon accents
   **And** it plays idle, hit and defeat animations (defeat may be a puff or fade, never gore)

2. **Clearly innocent** (R4, C2)
   **Given** an innocent person or animal is on screen
   **When** the player hits it
   **Then** it plays only a harmless react animation and never uses demon palette accents or poses

3. **Combat behaviour unchanged** (C4)
   **Given** the new sprites
   **When** smoke_verify_combat and smoke_verify_saves run
   **Then** both pass with demon defeat, innocent react and soft-fail intact

## Boundaries

- No new enemy types or combat mechanics.
- Kids-primary tone: scary-silly, not frightening.

## References

- parent — `_bmad-output/initiative-the-prophets/tickets/epic-art-standards/epic-art-standards.md`, R4, C2
- code — `game/scenes/demon.tscn`, `game/scenes/innocent.tscn`, `game/scenes/sample_space.tscn`
