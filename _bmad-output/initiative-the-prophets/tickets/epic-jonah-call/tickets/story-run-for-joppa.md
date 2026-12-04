---
id: 4
type: story
title: "Run for Joppa"
parent: epic-jonah-call
covers: [R1, R2, R5]
after: [3]
refined: true
hitl: false
risk: medium
---

# Run for Joppa

## Description

After his reply, Jonah walks west and the neighbour reacts to what he said; stepping onto the map clears the chapter with an autosave and the arrow points to Joppa. The reply still shapes the neighbour's line after quitting and Continue.

It closes the call: the remembered choice (R5) is proven here, and Jonah in flight toward Joppa is the hand-off to epic-jonah-storm.

## Requirements

1. **The neighbour reacts to the reply** (R5)
   **Given** Jonah has picked his reply in the call
   **When** he turns and walks west
   **Then** the neighbour says a line that depends on the reply, and each reply gives a different line

2. **Control returns, the call is over** (R1)
   **Given** the neighbour's reaction has played
   **When** the scene ends
   **Then** player movement returns, Gath-hepher is in its after-the-call state, and the call never plays again in this game

3. **Chapter clear on the map** (R1, R2)
   **Given** the call is over
   **When** Jonah leaves by the west gate onto the overworld
   **Then** the chapter-clear autosave runs with "Saved" showing, and the guidance arrow points to Joppa

4. **Either reply leads to Joppa** (R5)
   **Given** each of the replies, in two playthroughs
   **When** the call ends
   **Then** both reach the same state: Jonah on the map with the arrow to Joppa

5. **Remembered after Continue** (R2, R5)
   **Given** the chapter has cleared
   **When** the player quits, launches again and picks Continue, then walks back into Gath-hepher and talks to the neighbour
   **Then** Continue shows "Jonah · The call" and returns to the last save with the arrow still on Joppa, and the neighbour's line still matches the stored reply

## Boundaries

- Must not change: Joppa's content and the ship (epic-jonah-storm owns everything after Joppa).
- Nineveh's story doesn't start; it stays in its before-the-story state.
- Must not change: the call scene from story 3 and the hub conversations from story 2.

## References

- parent — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/epic-jonah-call.md, R1 R2 R5, Done when
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md#key-flows (F1 steps 6–7, F2)
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md#state-patterns
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md#component-patterns (Title menu, Autosave note)
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/DESIGN.md (Saved note)
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/mockups/title-and-select.html
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/mockups/call-scene.html
- next — _bmad-output/initiative-the-prophets/tickets/epic-jonah-storm/epic-jonah-storm.md (hand-off)
