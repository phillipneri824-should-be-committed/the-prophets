---
id: 1
type: story
title: "Launch and traverse the Windows Godot shell"
parent: epic-godot-core-loop
covers: [R3, R1]
after: []
refined: true
hitl: false
risk: medium
---

# Launch and traverse the Windows Godot shell

## Description

A playtester runs a Windows Godot 4 build and moves through a sample space end to end. Proves the Windows Godot shell and traversal verb so later stories can hang soft-fail, saves, and combat on the same playable space.

## Requirements

1. **Windows Godot 4 project runs** (R3)
   **Given** the project is opened or exported for Windows desktop
   **When** a playtester launches it on the development Windows machine
   **Then** a playable window starts without requiring the editor as the only way to play
   **And** the project is structured so later web/mobile export is not blocked by Windows-only hardwiring

2. **Traverse the sample space** (R1)
   **Given** the playable window is running at the sample space start
   **When** the playtester uses the movement controls
   **Then** the player character moves through the sample space from start toward a clear end landmark
   **And** the space is traversable without combat or puzzle content (those land in later stories / sibling epics)

## Boundaries

- Must not change: later stories still own soft-fail, save slots, and combat rules.
- Not a hub town, Jonah chapter art, or multi-platform shipping pass.

## References

- parent — `_bmad-output/initiative-the-prophets/tickets/epic-godot-core-loop/epic-godot-core-loop.md`, Requirements R3 R1; Done when (Windows build)

## Notes

- R3 = Windows Godot shell; R1 part = traversal only (puzzles/bosses deferred per epic Assumption).
- Risk medium: wrong engine/project layout blocks every later story; confirm a Windows run path in verification.
