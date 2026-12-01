---
id: 3
type: story
title: "Complete one hub odd-job or side-quest"
parent: epic-hub-town
covers: [R1]
after: [2]
refined: true
hitl: false
risk: medium
---

# Complete one hub odd-job or side-quest

## Description

The player can take and finish one small town odd-job or side-quest offered in a hub (typically via an NPC), without the hub becoming an open-world quest dump.

## Requirements

1. **Offer one odd-job / side-quest** (R1)
   **Given** the hub with NPC conversation from story 2
   **When** the playtester accepts the offered odd-job or side-quest
   **Then** the objective is clear and short (hub-weight, not a campaign chapter)

2. **Complete and resolve** (R1)
   **Given** the odd-job / side-quest is active
   **When** the playtester finishes its objective
   **Then** they receive a clear done signal
   **And** return to the overworld and any story path onward still exist (hub does not optionalize the campaign)

## Boundaries

- Must not change: overworld↔town loop, autosave, or conversation trees from stories 1–2.
- Not equipment/upgrade systems (story 4).
- Not a quest log product, reputation meter, or open-world quest board.
- Not Jonah story deeds (sibling epic).

## References

- parent — `_bmad-output/initiative-the-prophets/tickets/epic-hub-town/epic-hub-town.md`, Requirement R1; Done when (odd-job or upgrade touchpoint — this story covers the odd-job half)
- sibling — `story-talk-to-npcs-with-conversation-trees.md`

## Notes

- Waits on story 2 because: quests should hang off NPC conversation, not float as unlabeled triggers.
- Epic Done when “odd-job or upgrade” is satisfied by this story or story 4; both are in scope for the full R1 promise.
