---
id: 1
type: story
title: "Walk the overworld between Joppa and Jerusalem"
parent: epic-hub-town
covers: [R2, R3]
after: ["epic-godot-core-loop"]
refined: true
hitl: false
risk: medium
---

# Walk the overworld between Joppa and Jerusalem

## Description

The player boots onto a readable Biblical overworld, travels between Joppa and Jerusalem with an upper-left gate arrow, enters and leaves both towns, and gets autosave on overworld/hub arrival—without freezing final map scale.

## Requirements

1. **Overworld front door** (R3)
   **Given** the playable Godot project from the core loop
   **When** the playtester launches the game (after any brief stub call if present)
   **Then** they are on a pilgrimage overworld that reads as a map (labels, relative geography—not a bare node menu)
   **And** Joppa and Jerusalem are distinctly named sites with roughly honest relative placement (coast vs inland/highland)

2. **Travel between two towns** (R3)
   **Given** the player is on the overworld
   **When** they walk from one town marker to the other
   **Then** they can enter Joppa, return to the overworld, walk to Jerusalem, enter it, and return again
   **And** exit from a town returns them near that town’s map marker (not a false teleport to a single global spawn)

3. **Upper-left gate arrow** (R3; epic C7)
   **Given** the player is on the overworld with an active gate (e.g. the other town)
   **When** they view the HUD
   **Then** a directional arrow is fixed in the upper-left and points toward the active gate
   **And** the arrow is hidden while inside a town

4. **Autosave on overworld and hub entry** (R2)
   **Given** the player arrives on the overworld or enters a town with progress worth keeping
   **When** that arrival/entry completes
   **Then** progress is auto-saved on the quit/autosave path so Continue can restore without hand-editing files
   **And** existing quit autosave and ≤5 named slots from the core loop still work

5. **Stub call allowed** (epic C8)
   **Given** a brief divine-call stub may run at start
   **When** it completes
   **Then** control returns to play on the overworld or in a town without hardcoding “call only inside hub forever”
   **And** full Jonah flee narrative is not required for this story’s Done when

## Boundaries

- Must not change: core-loop traversal, soft-fail, named saves, demon-only combat.
- Not NPC conversation trees (story 2); not odd-jobs (story 3); not upgrades (story 4).
- Not map-demon spice encounters; not final map scale / anti-tarry systems.
- Not multi-prophet select, meta-memory, or glow-path/minimap presenters (arrow only).
- Not Jonah chapter narrative; not chapter start/clear autosave.
- Reuse existing hub scene as `town_id` instances; placeholder atlas art OK.
- Adventure-onward exit from a town may remain the existing stub if already present; not the focus of this story’s verify.

## References

- parent — `_bmad-output/initiative-the-prophets/tickets/epic-hub-town/epic-hub-town.md`, Requirements R2 R3; Constraints C2 C3 C7 C8
- after — epic-godot-core-loop (closed)
- prior build — hub encampment scene from renegotiated “Enter, explore, and leave the hub” work (reuse as town)

## Notes

- Waits on Godot core loop because: needs playable Godot scene, player, and SaveGame.
- Decision: 2026-12-01 — REPLAN promotes overworld walk + two-town enter/exit to story 1; prior hub-as-main_scene intent renegotiated.
- Dropped: prior story title/intent “Enter, explore, and leave the hub” as the epic front door (hub boot). Hub asset kept.
