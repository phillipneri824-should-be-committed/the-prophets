---
id: 2
type: story
title: "Talk in speaker bubbles"
parent: epic-jonah-call
covers: [R3, R5]
after: [1]
refined: true
hitl: false
risk: medium
---

# Talk in speaker bubbles

## Description

Every conversation in the game, hub NPCs, odd job and upgrade included, uses the speaker bubble and reply list in place of the old conversation box. A picked reply is stored in campaign progress.

It builds the conversation pieces the call scene (story 3) uses and proves them on the hub conversations that already ship, before the story depends on them.

## Requirements

1. **Speaker bubble over the speaker** (R3)
   **Given** the player is in Joppa or Jerusalem
   **When** they talk to an NPC
   **Then** the NPC's line appears in a speaker bubble over their head with its tail pointing at them, and the old bottom-centre box and its 35 % dimmer no longer appear anywhere

2. **Pace controls** (R3)
   **Given** a line is typing out
   **When** the player presses Enter or Space
   **Then** the first press finishes the line and shows the ▼, and the next press advances
   **And** holding the button or mashing it moves one step per press, never more

3. **Reply list** (R5)
   **Given** a conversation step has replies
   **When** they appear
   **Then** 2 to 4 one-line options show inside the player's bubble with the ▶ cursor on the first; Up and Down move it and wrap; Enter or Space picks
   **And** input is ignored for about 0.25 s after the list appears, so a mashed press doesn't pick a reply

4. **Bubble placement at the edges** (R3)
   **Given** a speaker near the left, right or top edge of the screen
   **When** their line shows
   **Then** the bubble stays fully on screen with its tail still pointing at them, flipping below them near the top

5. **Ending a chat** (R3)
   **Given** a hub chat is open
   **When** the player picks "Shalom and farewell", or walks away from the NPC
   **Then** the chat ends and the player walks on; there is no "Leave (Esc)" button

6. **Pause during a chat** (R3)
   **Given** a hub chat is open
   **When** the player presses Esc
   **Then** the pause menu opens with the type-out frozen, and Resume continues the same line

7. **Odd job and upgrade still work** (R5)
   **Given** the hub odd job and the upgrade offered in conversation
   **When** the player accepts, completes and takes them through the reply list
   **Then** they behave as before (epic C4)

8. **Replies are remembered** (R5)
   **Given** a reply marked to be remembered
   **When** the player picks it, then saves and Continues
   **Then** campaign progress holds that reply, and a line written to depend on it shows the matching text (proven by a smoke with test dialogue)

## Boundaries

- Must not change: the conversation trees' content and branches in Joppa and Jerusalem, apart from the added "Shalom and farewell" exit reply, the odd job, the upgrade, and the saves (epic C4).
- No story scene, emotes or heaven balloon yet; those are story 3.
- Keyboard only; no text sounds or text-speed setting (UX deferred).

## References

- parent — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/epic-jonah-call.md, R3 R5, C4
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md#component-patterns (Speaker bubble, Reply list)
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md#key-flows (F4)
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md#state-patterns
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md#voice-and-tone
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/DESIGN.md (speaker-bubble, reply-list)
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/mockups/call-scene.html
