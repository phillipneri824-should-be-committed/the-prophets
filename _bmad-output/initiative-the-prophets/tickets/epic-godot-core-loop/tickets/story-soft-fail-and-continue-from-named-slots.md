---
id: 2
type: story
title: "Soft-fail and continue from named slots"
parent: epic-godot-core-loop
covers: [R2]
after: [1]
refined: true
hitl: false
risk: medium
---

# Soft-fail and continue from named slots

## Description

Soft-fail respawns at a checkpoint with no drain or title boot; auto-save and up to 5 named slots survive quit and relaunch. Proves stress-free progress on the sample shell so hub and Jonah chapters inherit the same save/fail feel.

## Requirements

1. **Soft-fail at checkpoint** (R2)
   **Given** the player is past a checkpoint in the sample space
   **When** a fail condition triggers (for example falling or a demo fail volume)
   **Then** the player respawns at the last checkpoint without a title-screen game-over
   **And** movement or other abilities are not permanently reduced by the fail

2. **Named slots and continue** (R2)
   **Given** progress exists in the sample space
   **When** the playtester saves to a named slot (among up to 5) and later continues from that slot after quit/relaunch
   **Then** the continued run restores that progress
   **And** at most 5 named slots are available

3. **Auto-save on quit** (R2)
   **Given** the player has made progress since the last save
   **When** the playtester quits the playable build
   **Then** progress is auto-saved so continue can pick it up without a parent repairing files by hand

## Boundaries

- Must not change: traversal from story 1 still works after soft-fail and continue.
- Hub-entry and chapter start/clear auto-save triggers wait on sibling epics (epic Assumption).
- Not a karma or energy system; not a hard game-over loop.

## References

- parent — `_bmad-output/initiative-the-prophets/tickets/epic-godot-core-loop/epic-godot-core-loop.md`, Requirements R2; Constraints C2; Done when (soft-fail, slots)

## Notes

- Hub-entry and chapter start/clear auto-save triggers wait on sibling epics per epic Assumption.
- Waits on story 1 because: needs the Windows playable sample space and player to attach checkpoints and saves.
