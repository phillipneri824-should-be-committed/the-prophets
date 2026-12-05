---
id: 1
type: story
title: "Board the ship at Joppa"
parent: epic-jonah-storm
covers: [R1, R2]
after: ['6.4']
refined: true
hitl: false
risk: medium
---

# Board the ship at Joppa

## Description

After the completed call, Jonah follows the arrow to the Joppa dock. A sailor hails him, Jonah chooses one of three spoken replies, and he boards the ship sailing toward Tarshish whichever reply the player chooses.

Boarding starts the ship chapter, opens a bare side-scrolling deck for the next story to build out, and makes Continue return to the unfinished dock-to-deck hand-off under the chapter name "Jonah · The ship".

## Requirements

1. **The dock scene starts after the call** (R1)
   **Given** the call chapter has cleared and the guidance arrow points to Joppa
   **When** Jonah enters Joppa and reaches the ship at the dock
   **Then** the boarding scene starts in the world, Jonah's movement is locked, and the sailor says "This ship is bound for Tarshish. Coming aboard?" in a speaker bubble
   **And** the scene does not start before the call is cleared

2. **Every reply boards Jonah** (R1)
   **Given** the sailor's line has finished
   **When** the player chooses each of "Yes. Far from Nineveh.", "I need to get away.", or "…" in separate playthroughs
   **Then** the reply appears in Jonah's bubble, Jonah boards the ship, and no reply changes the route or ends the story at the dock
   **And** the answer Jonah gave God in Gath-hepher does not change the dock lines

3. **Boarding starts the ship chapter** (R1, R2)
   **Given** the sailor has hailed Jonah
   **When** Jonah finishes choosing a reply and boarding completes
   **Then** the campaign chapter is the ship chapter and Jonah enters a bare side-scrolling deck
   **And** Continue names the save "Jonah · The ship"
   **And** the existing call chapter is no longer replayed

4. **The unfinished hand-off survives Continue** (R2)
   **Given** Jonah has boarded but has not reached the first safe footing on the deck
   **When** the player quits or Continue reloads that save
   **Then** Continue opens the saved ship chapter as "Jonah · The ship" and replays the dock talk from its start
   **And** no partial choice from the abandoned scene survives

5. **Pause preserves the scene** (R2)
   **Given** the boarding scene is playing
   **When** the player presses Esc
   **Then** the pause menu opens without ending or advancing the scene

6. **A failed save does not block boarding** (R2)
   **Given** boarding needs to write the Continue save and the write fails
   **When** the failure is reported
   **Then** the game stays playable and shows "Couldn't save"

7. **Existing behavior remains intact**
   **Given** the completed call save and the existing town, dialogue, story-scene, save, and side-scroller smoke suites
   **When** the suites run after boarding is added
   **Then** every suite remains green

## Boundaries

- Must not change: Joppa's existing town, shops, odd job, upgrade, or overworld route.
- Story 2 owns the first safe footing and the deck crossing; this story stops at a bare playable deck.
- Stories 5 and 3 own storm hazards and the devil fight; none appear here.
- Story 4 owns the overboard scene, and story 6 owns the fish.
- Must not change: the call scene, its remembered reply, or the prior chapter-clear save.

## References

- parent — _bmad-output/initiative-the-prophets/tickets/epic-jonah-storm/epic-jonah-storm.md
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-storm/ux-epic-jonah-storm/EXPERIENCE.md#foundation
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-storm/ux-epic-jonah-storm/EXPERIENCE.md#screens
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-storm/ux-epic-jonah-storm/EXPERIENCE.md#key-flows
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-storm/ux-epic-jonah-storm/EXPERIENCE.md#voice-and-tone
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-storm/ux-epic-jonah-storm/EXPERIENCE.md#state-patterns
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/DESIGN.md
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-storm/ux-epic-jonah-storm/wireframes/staging.html
- design — docs/art-standards.md

## Notes

- Risk reason: Medium — if the hand-off or replay state is wrong, the campaign can strand or replay the player in the wrong chapter.
- Source conflict: The campaign currently labels `ship_and_storm` as "Ship and storm", while the adopted epic UX requires "Jonah · The ship". The existing 2026-12-04 UX decision settles the correction: this story changes the chapter's Continue display name to "The ship".
