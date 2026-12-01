---
id: 1
type: story
title: "Enter, explore, and leave the hub"
parent: epic-hub-town
covers: [R1, R2]
after: ["epic-godot-core-loop"]
refined: true
hitl: false
risk: medium
---

# Enter, explore, and leave the hub

## Description

The player can enter a hub between chapters, walk the encampment, get an auto-save on entry, and take a clear path toward the next adventure beat without the hub becoming the whole game.

## Requirements

1. **Enter and explore the hub** (R1)
   **Given** the playable Godot project from the core loop
   **When** the playtester enters the hub scene
   **Then** they can walk a bounded encampment-style space (not open world)
   **And** the hub reads as between chapters, not the whole campaign

2. **Hub-entry auto-save** (R2)
   **Given** the player enters the hub with progress worth keeping
   **When** hub entry completes
   **Then** progress is auto-saved so continue can pick it up without a parent repairing files
   **And** existing quit autosave and ≤5 named slots from the core loop still work

3. **Clear path onward** (R1)
   **Given** the player is in the hub
   **When** they look for the way to the next adventure beat
   **Then** a clear onward path or exit is available
   **And** that exit does not require treating exclusive fixed platformer courses as the only identity of adventure levels

## Boundaries

- Must not change: core-loop traversal, soft-fail, named saves, demon-only combat.
- Not NPC conversation trees (story 2); not odd-jobs (story 3); not upgrades (story 4).
- Not Jonah narrative beats; not chapter start/clear autosave.
- Not procedural generation inside the hub (authored encampment).
- Light hints/easter eggs OK; not required for Done when of this story alone.

## References

- parent — `_bmad-output/initiative-the-prophets/tickets/epic-hub-town/epic-hub-town.md`, Requirements R1 R2; Constraints C1–C4; Done when (explore, exit, autosave)
- after — epic-godot-core-loop (closed)

## Notes

- Waits on Godot core loop because: needs playable Godot scene, player, and SaveGame.
- Decision: 2026-12-01 — Story split places NPCs/quests/upgrades in later tickets.
