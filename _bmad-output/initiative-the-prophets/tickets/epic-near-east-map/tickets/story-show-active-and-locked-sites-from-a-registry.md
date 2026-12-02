---
id: 2
type: story
title: "Show active and locked sites from a registry"
parent: epic-near-east-map
covers: [R3, R6]
after: [1]
refined: true
hitl: false
risk: medium
---

# Show active and locked sites from a registry

## Description

Every map site comes from one data file, not hand-wired scene nodes. Active sites can be entered, locked sites say a friendly "not yet", and the guidance arrow follows whichever site is the active gate.

## Requirements

1. **One registry** (R3)
   **Given** a data file listing each site's id, display name, map position, scene (if enterable) and default state
   **When** the overworld loads
   **Then** markers, labels and entry portals are built from it, and adding a site needs only a new data row

2. **Locked sites are friendly** (R3)
   **Given** a locked site
   **When** the player walks onto or next to it
   **Then** they see its name and a short kid-friendly "not yet" bubble, with no travel, no error and no stuck state

3. **Active gate drives guidance** (R3)
   **Given** the registry names an active gate
   **When** it changes (by data today, by story progress later)
   **Then** the upper-left arrow points at that site, and the guidance keeps the charge and the active gate as separate fields (hub epic C8)

4. **Visited state saves** (R6)
   **Given** the player has entered an active site
   **When** they autosave, use a named slot, or Continue
   **Then** visited state is restored, and saves without the new key load with defaults

## Boundaries

- No unlocking rules yet. Story progress unlocking sites belongs to the Jonah epic and later campaigns.
- No new towns. Nineveh stays locked until the Jonah epic builds it.

## References

- parent — `_bmad-output/initiative-the-prophets/tickets/epic-near-east-map/epic-near-east-map.md`, R3 R6
- code — `game/scripts/overworld.gd`, `game/scripts/gate_arrow_hud.gd`, `game/scripts/scene_portal.gd`, `game/scripts/save_game.gd`
