---
id: 3
type: story
title: "Open a whole-map view"
parent: epic-near-east-map
covers: [R5]
after: [2]
refined: true
hitl: false
risk: low
---

# Open a whole-map view

## Description

A big map the player can pull up any time on the overworld: "you are here", the site labels, and where to go next. It helps kids learn the lay of the land by using it.

## Requirements

1. **Open and close** (R5)
   **Given** the player is walking the overworld
   **When** they press the map key (and press it or Esc again to close)
   **Then** a whole-map view of the Near East appears with a "you are here" marker, site labels from the registry and the active gate highlighted
   **And** closing it returns straight to free walking

2. **Only where it makes sense** (R5)
   **Given** the player is in a town, an adventure, a dialogue or the pause menu
   **When** they press the map key
   **Then** nothing happens, and the pause menu and saves are unaffected

## Boundaries

- No fast travel from the map view.
- No quiz or "name this place" prompts (initiative C1).

## References

- parent — `_bmad-output/initiative-the-prophets/tickets/epic-near-east-map/epic-near-east-map.md`, R5
- code — `game/project.godot` (new input action), `game/scripts/pause_menu.gd` (input precedence)
