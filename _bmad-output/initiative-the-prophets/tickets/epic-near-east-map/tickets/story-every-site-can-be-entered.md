---
id: 4
type: story
title: "Every site can be entered"
parent: epic-near-east-map
covers: [R3, R6]
after: [2]
refined: true
hitl: false
risk: medium
---

# Every site can be entered

## Description

No site on the map is ever locked: every site can be entered at any time, and a site with nothing built yet opens a blank default place with its name and a way back to the map.

Story 2 built locked sites with a "not yet" bubble. The user's rule of 2026-12-03 (initiative C7) replaces that: what happens at a site may depend on a prophet's progress, but whether it can be entered never does. Jonah story 6.1 builds the real Gath-hepher on top of this.

## Requirements

1. **Every site opens** (R3)
   **Given** any site in the registry, such as Gath-hepher, Nineveh, Tyre or Babylon
   **When** the player walks onto its marker
   **Then** they enter that site, with no "not yet" bubble, no error and no stuck state

2. **Blank default place** (R3)
   **Given** a site with nothing built yet
   **When** the player enters it
   **Then** they arrive in a plain, empty, walkable place that shows the site's name and has no people or story
   **And** leaving it returns them to the map beside that site's marker, as with Joppa and Jerusalem

3. **No locked state** (R3)
   **Given** the registry and the map doc
   **When** a site's row is read
   **Then** its state is active or visited, never locked; a site gets its own place by naming a scene, and without one it uses the blank default

4. **Joppa and Jerusalem unchanged** (R3)
   **Given** Joppa and Jerusalem
   **When** the player enters, explores and leaves them
   **Then** everything the hub epic built still works, and the gate arrow still follows the registry's active gate

5. **Saves still load** (R6)
   **Given** a save made in a blank default place, or a save from before this story
   **When** the player picks Continue or loads a slot
   **Then** it loads where it was saved, and entering a blank default place counts as visiting that site

## Boundaries

- Must not change: map layout, routes, walk times, the whole-map view and the gate arrow (stories 1–3).
- No content in any blank place, and no story at any site; Jonah's towns come from the Jonah epics.
- The whole-map view keeps showing every site; it may stop marking any as locked.

## References

- parent — `_bmad-output/initiative-the-prophets/tickets/epic-near-east-map/epic-near-east-map.md`, R3 R6, C3
- parent — `_bmad-output/initiative-the-prophets/initiative-the-prophets.md`, C7
- map — `docs/world-map.md` (site registry and states sections to update)
- sibling — `_bmad-output/initiative-the-prophets/tickets/epic-near-east-map/tickets/story-show-active-and-locked-sites-from-a-registry.md` (what this replaces)

## Notes

- Decision: 2026-12-03 — The user's rule: no overworld site is ever locked; any player can visit any location at any time. "Not yet implemented" locations use a blank default.
- Assumption: the blank default is a plain, empty, walkable place showing the site's name with a way back to the map; no people, no story.
