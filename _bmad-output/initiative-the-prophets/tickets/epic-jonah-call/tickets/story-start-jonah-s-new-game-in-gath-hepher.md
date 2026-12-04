---
id: 1
type: story
title: "Start Jonah's new game in Gath-hepher"
parent: epic-jonah-call
covers: [R1, R2]
after: []
refined: true
hitl: false
risk: high
---

# Start Jonah's new game in Gath-hepher

## Description

The game boots to a title screen; New game and Jonah open Gath-hepher, now an enterable home town, with campaign progress saved and a chapter-start autosave. Continue names the saved prophet and chapter, and saves from before this epic still load.

This is the front door and the save shape every later story builds on: the call (story 3) plays in this town, and stories 2 and 4 write replies and the chapter clear into the campaign progress made here.

## Requirements

1. **Title screen at boot** (R1)
   **Given** the game is launched
   **When** it finishes loading
   **Then** the title screen shows the game title, the tagline "walk with the called", "New game" and, only when a save exists, "Continue", over the Gath-hepher scene dimmed
   **And** the ▶ cursor moves with Up and Down and Enter or Space picks; with no save, Continue is hidden and New game is selected

2. **Prophet selection** (R1)
   **Given** the title screen
   **When** the player picks New game
   **Then** prophet selection shows one open card per prophet whose story is built, each with sprite, name and chapter count, none locked and no one-line hook; in this epic the only card is Jonah
   **And** Esc goes back to the title screen

3. **Jonah's new game opens Gath-hepher** (R1, R2)
   **Given** prophet selection
   **When** the player picks Jonah
   **Then** the screen fades into Gath-hepher, Jonah's top-down home town built on the hub town pattern, and the player can walk it
   **And** campaign progress records Jonah as the prophet and "The call" as the chapter, and the chapter-start autosave runs with "Saved" showing at the bottom right for about a second

4. **Gath-hepher from the map** (R1)
   **Given** the player is on the overworld
   **When** they walk onto the Gath-hepher marker
   **Then** they enter Gath-hepher, and leaving by its west gate returns them to the map beside the marker, as with Joppa and Jerusalem

5. **Campaign progress saves and restores** (R2)
   **Given** Jonah's new game has started
   **When** the player saves to a named slot, or quits, and later loads that slot or picks Continue
   **Then** the same prophet, chapter, story flags, stored replies and guidance come back, and the slot label and Continue name them ("Jonah · The call")

6. **Story progress sets site states** (R2)
   **Given** campaign progress that sets a site's state (test data in the smoke)
   **When** the overworld is shown, and again after save and Continue
   **Then** that site shows the state campaign progress set, not the registry default

7. **New game over a save** (R2)
   **Given** a Continue save exists
   **When** the player picks New game and then Jonah
   **Then** the game asks "Start a new game? Your Continue save will be replaced. Saves in your slots are kept." with No selected
   **And** No returns to the menu with the save untouched; Yes starts Jonah's new game and the named slots are still there

8. **Saves that can't be read or are old** (R2)
   **Given** a Continue save that can't be read
   **When** the player picks Continue
   **Then** "That save couldn't be loaded." shows on the title screen and New game still works
   **And** given a save from before this epic, Continue loads it into its saved scene with Jonah's story not started and the arrow pointing to Gath-hepher

9. **Autosave failure** (R2)
   **Given** the autosave can't be written
   **When** the chapter-start autosave runs
   **Then** "Couldn't save" shows in the same spot and play goes on

## Boundaries

- Must not change: Joppa, Jerusalem and the overworld keep their portals, odd job, upgrade, map view, locked-site "not yet" lines and named-slot saves (epic C4).
- Must not change: the hub conversation box; story 2 replaces it.
- No story scene yet: Gath-hepher is walkable and quiet; the call is story 3.
- The pause menu still opens with Esc in towns and on the map, and its five named slots keep working.

## References

- parent — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/epic-jonah-call.md, R1 R2, C3 C4
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md#screens (S1, S12, S2, S3, S9, S10)
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md#key-flows (F1 steps 1–2, F2)
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md#component-patterns (Title menu, Prophet selection, Autosave note)
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md#state-patterns
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/DESIGN.md (Title screen, Saved note)
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/mockups/title-and-select.html
- art — docs/art-standards.md; map — docs/world-map.md

## Notes

- Decision: 2026-12-03 — The title tagline is "walk with the called" for now (the mockup shows the old "stories you can walk into"); prophet cards keep the chapter count.
- Assumption: Gath-hepher's registry default becomes active so it is enterable from the map; no site changes state through play in this epic, so criterion 6 is proven with test registry data in a smoke.
- Decision: 2026-12-03 — The boot scene moves from the overworld to the title screen (epic R1).
- Risk high: it changes the boot flow and the save format every later beat relies on. Extra check: load a save written by the current develop build and confirm it lands where it was saved.
