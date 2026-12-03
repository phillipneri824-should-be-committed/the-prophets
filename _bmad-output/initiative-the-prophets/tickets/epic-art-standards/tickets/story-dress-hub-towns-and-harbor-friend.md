---
id: 4
type: story
title: "Dress hub towns and Harbor Friend"
parent: epic-art-standards
covers: [R4]
after: [3]
refined: true
hitl: false
risk: medium
---

# Dress hub towns and Harbor Friend

## Description

Joppa and Jerusalem look like pixel-art encampments instead of coloured boxes, and Harbor Friend looks like a friendly person. Everything still works exactly as the hub epic built it.

## Requirements

1. **Painted town** (R4)
   **Given** the player enters Joppa or Jerusalem
   **When** they look around
   **Then** ground, paths, palisade, tents, gates (TO MAP / TO ADVENTURE), the campfire (animated flame) and the supply crate use TileSet tiles and pack props per the standards
   **And** the two towns can differ in light ways (signage, tint or props) through `town_id`

2. **Harbor Friend sprite** (R4)
   **Given** Harbor Friend is in town
   **When** idle, talking, or lightly hit
   **Then** they show a standards-conforming person sprite with an idle animation and the existing harmless react (initiative C2)

3. **Town pattern intact** (C4)
   **Given** the dressed town
   **When** the player talks, runs the odd-job, takes the blessing, and leaves by both gates
   **Then** every collider, interact zone, prompt and portal still works
   **And** smoke_verify_dialogue, _odd_job, _upgrade, _hub and _top_down pass

## Boundaries

- No new town content (NPCs, jobs, upgrades).
- No new town layout beyond what tiles need. Collider positions move only if the art requires it, and the smoke tests are updated to match.

## References

- parent — `_bmad-output/initiative-the-prophets/tickets/epic-art-standards/epic-art-standards.md`, R4, C2 C4
- code — `game/scenes/hub_town.tscn`, `game/scenes/npc.tscn`
