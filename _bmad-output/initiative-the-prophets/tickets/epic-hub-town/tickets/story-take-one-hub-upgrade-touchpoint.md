---
id: 4
type: story
title: "Take one hub upgrade touchpoint"
parent: epic-hub-town
covers: [R1]
after: [3]
refined: true
hitl: false
risk: medium
---

# Take one hub upgrade touchpoint

## Description

The player can use one clear upgrade touchpoint in a hub town (for example a simple power or item step) without RPG depth or breaking stress-free progress.

## Requirements

1. **Upgrade touchpoint is clear** (R1)
   **Given** the hub after odd-job support from story 3
   **When** the playtester finds the upgrade touchpoint
   **Then** it is unmistakable as an upgrade/offer in the hub (not a hidden debug cheat)

2. **Light lasting benefit** (R1)
   **Given** the playtester uses the upgrade touchpoint once
   **When** they continue playing
   **Then** they get a clear, light benefit at Lego/Mario weight
   **And** soft-fail and named saves from the core loop still work with no ability drain on fail

## Boundaries

- Must not change: overworld↔town loop, autosave, NPCs/dialogue, or the odd-job from stories 1–3.
- Not a combat RPG tree, loot grind, or karma meter.
- Not chapter-cap bosses or Jonah-specific rewards.
- Must not design out later comedy chains involving innocents from the core loop.

## References

- parent — `_bmad-output/initiative-the-prophets/tickets/epic-hub-town/epic-hub-town.md`, Requirement R1; Done when (odd-job or upgrade touchpoint — this story covers the upgrade half)
- sibling — `story-complete-one-hub-odd-job-or-side-quest.md`

## Notes

- Waits on story 3 by approved build order so upgrade can sit after quest hooks; both still after NPCs.
- High-risk check if build goes wrong: confirm soft-fail still does not drain the upgrade permanently (stress-free progress).
