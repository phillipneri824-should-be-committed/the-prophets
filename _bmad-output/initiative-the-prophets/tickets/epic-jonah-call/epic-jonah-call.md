---
tracker_id: ""
id: 6
type: epic
title: "Jonah: the call"
parent: initiative-the-prophets
covers: ["R1", "R2", "R4"]
sources:
  - "_bmad-output/initiative-the-prophets/initiative-the-prophets.md"
  - "_bmad-output/initiative-the-prophets/tickets/epic-jonah-tutorial/epic-jonah-tutorial.md"
companions:
  - "_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/ux-epic-jonah-call.md"
  - "_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md"
  - "_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/DESIGN.md"
after: ["epic-godot-core-loop", "epic-hub-town", "epic-art-standards", "epic-near-east-map"]
risk: high
refined: true
status: done
---

# Jonah: the call

## Description

The opening beat of Jonah's campaign. A new Jonah game opens in his home town of Gath-hepher. God calls him to go to Nineveh, and he runs the other way, toward Joppa. Because this is the first time the game tells a story, this epic also settles what every later beat reuses: in-world story scenes, conversation choices the game remembers, and campaign progress that survives quitting.

## Outcome

A child starts Jonah's story, hears God's call, and chooses to run, and the game makes clear both what was asked and that Jonah is going the wrong way.

## Requirements

- **R1 (parent R1, R2) — The call in Gath-hepher:** The game boots to a title screen. New game leads to prophet selection, which lists every prophet whose story is built and locks none (only Jonah in this epic). A new Jonah game opens in Gath-hepher, now an enterable home town. Jonah receives God's call to go to Nineveh, then runs away, and the guidance arrow points him to Joppa. Met when New game and Jonah open Gath-hepher, Gath-hepher can be entered from the map, the call plays there, and the arrow then points to Joppa.
- **R2 (parent R4) — Campaign progress and chapter saves:** The game keeps campaign progress (the beat reached and story choices) in named slots and Continue restores it. It autosaves when a chapter starts and when it is cleared. Story progress changes what happens at a site, never whether it can be entered (initiative C7). Saves from before this epic still load. Met when quitting and resuming after the call keeps Jonah's progress and the arrow toward Joppa.
- **R3 (parent R1) — In-world story scenes:** Story moments play in the world itself. Player control pauses, characters move and act in the town view with short "!" and "?" emotes, and lines appear in speaker bubbles over the speaker's head. Control returns when the scene ends. The player can advance lines quickly but cannot skip a scene. Later Jonah beats reuse the same kind of scene. Met when the call plays as an in-world scene that can be sped through but not skipped.
- **R4 (parent R1) — God's voice:** When God speaks, His words come in a heaven balloon pinned to the top of the screen, with light, its tail pointing up off the screen and no figure shown. Jonah answers in his own speaker bubble. Met when the call shows God's words in the heaven balloon and Jonah's replies in his speaker bubble.
- **R5 (parent R2) — Remembered conversation choices:** Choices in conversations are saved and change later lines and reactions. They never change the main story path. Met when a choice made in Gath-hepher changes a later line, still does after quitting and Continue, and either choice still leads to Joppa.

## Constraints

- **C1 — Enactment, not quiz (initiative C1):** The call is played, not lectured. No quizzes.
- **C2 — Scripture text (initiative C4):** God's call is paraphrased. No copyrighted Bible text appears on screen.
- **C3 — Art standards:** Gath-hepher and the call scene follow epic-art-standards.
- **C4 — Hub and map intact:** Joppa, Jerusalem and the Near East map keep everything their epics built, except that conversations there move to the speaker bubble and reply list.

## Done when

- From a new game, the player enters Gath-hepher, hears the call, and leaves with the arrow pointing to Joppa.
- The call plays as an in-world scene with God's heaven balloon. It can be sped through but not skipped, and the same kind of scene is ready for the later Jonah beats.
- A remembered conversation choice in Gath-hepher changes a later line without changing the story path.
- Quitting and Continue after the call keep campaign progress, and older saves still load.

## Boundaries

- Not the ship, the storm or anything after Joppa (epic-jonah-storm onward).
- Not overworld encounters (epic-overworld-encounters).
- Not voice acting or a full cinematic system; story scenes stay Lego-game weight.

## References

- parent — `_bmad-output/initiative-the-prophets/initiative-the-prophets.md`, Requirements R1 R2 R4, Constraints C1 C4
- source — `_bmad-output/initiative-the-prophets/tickets/epic-jonah-tutorial/epic-jonah-tutorial.md` (beat design settled 2026-12-03; R1 and the save part of R8 moved here)
- art — `docs/art-standards.md`; map — `docs/world-map.md`
- design — `_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/ux-epic-jonah-call.md` (how the design was decided)
- design — `_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md` (behaviour contract: screens, flows, components, states)
- design — `_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/DESIGN.md` (visual specs)
- design — `_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/mockups/call-scene.html`, `_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/mockups/title-and-select.html`

## Notes

- Decision: 2026-12-03 — Jonah is split into beat epics: the call → ship and storm → inside the great fish → road to Nineveh → the Jonah tutorial campaign epic (Nineveh, epilogue, full playthrough). The user prefers small stories and expects requirements to change between beats.
- Decision: 2026-12-03 — This is the opening Jonah epic. It owns the decisions every later beat adopts: how story scenes look and play, conversations with choices, and campaign progress with chapter autosaves.
- Decision: 2026-12-03 — Draft story cut, to be confirmed when this epic is sliced: start a new game in Gath-hepher (home town, campaign progress, saves) · play an in-world story scene (to Sally's look) · make conversation choices the game remembers · hear the call in the heaven bubble and run for Joppa.
- Decision: 2026-12-03 — A new Jonah game starts in Gath-hepher (R1). Jerusalem stays an optional hub.
- Decision: 2026-12-03 — Story scenes play in-world, not as letterboxed cutscenes or storybook panels. Scenes cannot be skipped, but lines can be advanced quickly.
- Decision: 2026-12-03 — Conversation choices are remembered: saved, and changing later lines and reactions, but never the story's main path. This builds on the choice-and-action conversation trees from the hub epic.
- Decision: 2026-12-03 — God speaks in a heaven bubble from above, with no figure shown, following the 2026-12-01 overworld decision.
- Decision: 2026-12-03 — The UX run (`ux-epic-jonah-call/`) is adopted. Where it differed from R1, R3, R4 and C4 (title screen and prophet selection; speaker bubbles replacing the conversation box everywhere, hubs included), the epic follows the UX run.
- Decision: 2026-12-03 — No epic PRD: the parent initiative and the UX run settle how the call works, at hobby stakes.
- Decision: 2026-12-03 — The title tagline is "walk with the called" for now, not the mockup's "stories you can walk into". Prophet cards keep their chapter count.
- Decision: 2026-12-03 — Story split agreed: start Jonah's new game in Gath-hepher → talk in speaker bubbles → hear God's call in Gath-hepher → run for Joppa. One lane in that order, kept small by the user's preference.
- Decision: 2026-12-03 — No site is ever locked (initiative C7). Story 1 drops its site-state criterion and waits on map story 5.4, which opens every site.
- Parked: allowing OFL fonts in art standards §10 and choosing God's serif font are a separate PR; the default font stands in until then (UX System impact).
