---
id: 2
type: story
title: "Talk to NPCs with conversation trees"
parent: epic-hub-town
covers: [R1]
after: [1]
refined: true
hitl: false
risk: medium
---

# Talk to NPCs with conversation trees

## Description

The hub has at least one NPC the player can talk to through a real conversation tree (branch and close), not a single frozen line.

## Requirements

1. **NPC is present and approachable** (R1)
   **Given** the player is in the hub from story 1
   **When** they approach a designated NPC
   **Then** they can start a conversation
   **And** the NPC reads as a person (or friendly animal), not an enemy target

2. **Conversation tree** (R1)
   **Given** a conversation has started
   **When** the playtester chooses among offered lines
   **Then** at least one real branch is available (not a single frozen caption)
   **And** the conversation can be closed/finished cleanly

3. **Innocents stay unharmable** (epic / initiative C2)
   **Given** the same light combat action from the core loop
   **When** used against the NPC
   **Then** the NPC is not defeated or treated as an enemy
   **And** a short non-harmful reaction is allowed

## Boundaries

- Must not change: hub explore/exit and hub-entry autosave from story 1.
- Not odd-jobs/side-quests (story 3); not upgrade touchpoints (story 4).
- Not a full dialogue tooling product; one working tree in the sample hub is enough.
- No on-screen copyrighted Bible text.

## References

- parent — `_bmad-output/initiative-the-prophets/tickets/epic-hub-town/epic-hub-town.md`, Requirement R1; Done when (NPC interaction)
- sibling — `story-enter-explore-and-leave-the-hub.md`

## Notes

- Waits on story 1 because: needs the hub scene and player presence.
- Odd-jobs and upgrades intentionally later so they can hang off dialogue.
