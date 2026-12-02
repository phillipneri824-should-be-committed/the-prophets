---
id: 3
type: story
title: "Animate the player to the standard"
parent: epic-art-standards
covers: [R4]
after: [2]
refined: true
hitl: false
risk: medium
---

# Animate the player to the standard

## Description

The prophet stops being a blue rectangle. One player sprite set, drawn to the standards, animates correctly on the top-down plane and in side-scroll adventures.

## Requirements

1. **Top-down facing and walk** (R4)
   **Given** the player is on the overworld or in a town
   **When** they walk in any of eight directions or stop
   **Then** the sprite shows the right one of four facings (diagonals use the standards' rule), plays walk while moving and idle while still
   **And** the facing matches the direction the attack hitbox uses

2. **Side-scroll set** (R4)
   **Given** the player is in an adventure scene
   **When** they idle, run, jump, fall and attack
   **Then** each plays its standards-named animation, mirrored for left and right

3. **Behaviour unchanged** (C4)
   **Given** the new sprite
   **When** the player collides, interacts, attacks, soft-fails or loads a save
   **Then** collision shape, interact reach, attack hitbox and respawn behave exactly as before, and all smoke suites pass

## Boundaries

- No new player abilities and no change to speed or blessing numbers.
- Plane jump stays a stub. If `allow_plane_jump` is turned on, a hop animation is optional.

## References

- parent — `_bmad-output/initiative-the-prophets/tickets/epic-art-standards/epic-art-standards.md`, R4, C4
- code — `game/scripts/player.gd` (`top_down`, `get_facing_dir`), `game/scenes/player.tscn`
