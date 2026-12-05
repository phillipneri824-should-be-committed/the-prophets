---
tracker_id: ""
id: 7
type: epic
title: "Jonah: ship and storm"
parent: initiative-the-prophets
covers: ["R1", "R3", "R4"]
sources:
  - "_bmad-output/initiative-the-prophets/initiative-the-prophets.md"
  - "_bmad-output/initiative-the-prophets/tickets/epic-jonah-tutorial/epic-jonah-tutorial.md"
companions:
  - "_bmad-output/initiative-the-prophets/tickets/epic-jonah-storm/ux-epic-jonah-storm/ux-epic-jonah-storm.md"
  - "_bmad-output/initiative-the-prophets/tickets/epic-jonah-storm/ux-epic-jonah-storm/EXPERIENCE.md"
after: ["epic-jonah-call"]
risk: high
refined: true
---

# Jonah: ship and storm

## Description

The second beat of Jonah's campaign and the game's first real side-scrolling chapter. Jonah boards a ship at Joppa, crosses a stormy deck, and beats a devil. The sailors then throw him overboard because he asks them to. It reuses the story-scene pattern and campaign saves from epic-jonah-call and hands the next epic Jonah swallowed by the great fish.

## Outcome

A child gets through a storm that is fun to cross, beats the devil, and sees Jonah choose to go overboard to save the sailors, as in Jonah 1.

## Requirements

- **R1 (parent R1, R3) — Ship and storm:** At Joppa, Jonah boards a ship sailing west toward Tarshish. The storm chapter is a side-scrolling run across a heaving deck (wind, waves, cargo) with platforming and hazards, no ordinary enemies, and sailors who cannot be harmed. It ends with one devil mini-boss in the hold below deck. When the devil is beaten, it vows to come back with more devils and sink the ship. Back on deck, Jonah tells the sailors the storm is after him, not them, and asks them to throw him overboard. They refuse, he insists, and they do, and the great fish swallows him. Met when the chapter plays from boarding to the great fish swallowing Jonah, with the devil the only fight and the sailors throwing Jonah over at his own request.
- **R2 (parent R4) — Storm chapter saves:** The storm chapter autosaves when it starts and when it is cleared, and failing sends the player back to a checkpoint with nothing taken away. Met when quitting and resuming mid-storm keeps progress, and a fall or a loss to the devil retries nearby.

## Constraints

- **C1 — Innocents unharmable (initiative C2):** Sailors cannot be harmed. Only the devil can be fought. Throwing Jonah over is his own choice, not an attack.
- **C2 — Scripture text (initiative C4):** Jonah's words to the sailors are paraphrased.
- **C3 — Art standards:** The ship, the storm, the sailors and the devil follow epic-art-standards.

## Done when

- From the end of the call, the player boards at Joppa, crosses the storm, beats the devil, asks the sailors to throw Jonah over, and ends with the great fish swallowing him.
- The devil is the only fight in the chapter.
- Chapter autosaves and checkpoint retries work through the storm.

## Boundaries

- Not the inside of the fish (epic-jonah-great-fish).
- Not generated levels; the storm deck is hand-built.
- Not Tarshish as a place (it stays a sea edge to the west).

## References

- parent — `_bmad-output/initiative-the-prophets/initiative-the-prophets.md`, Requirements R1 R3 R4, Constraint C2
- source — `_bmad-output/initiative-the-prophets/tickets/epic-jonah-tutorial/epic-jonah-tutorial.md` (beat design settled 2026-12-03; old R2 and the storm part of R8 moved here)
- after — epic-jonah-call (campaign progress, chapter autosaves, story-scene pattern)
- companion — `_bmad-output/initiative-the-prophets/tickets/epic-jonah-storm/ux-epic-jonah-storm/ux-epic-jonah-storm.md` (epic UX, final 2026-12-04: how the storm UX was decided)
- companion — `_bmad-output/initiative-the-prophets/tickets/epic-jonah-storm/ux-epic-jonah-storm/EXPERIENCE.md` (experience contract the stories build to; places S13–S16, flows F1–F3, lines, save states)
- design — `_bmad-output/initiative-the-prophets/tickets/epic-jonah-storm/ux-epic-jonah-storm/wireframes/staging.html` (approved rough staging: dock, deck, hatch, hold, rail, swallow K0–K3)
- design — `_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/DESIGN.md` (talk pieces inherited from the call; this epic has no DESIGN.md of its own)

## Notes

- Decision: 2026-12-03 — Split out of the Jonah tutorial epic as its own beat epic.
- Decision: 2026-12-03 — Storm ending follows Jonah 1:12–15: the beaten devil vows to return, and the sailors throw Jonah over at his request.
- Decision: 2026-12-04 — Ship/storm UX (`ux-epic`) with Sally before any storm stories are refined. Hold refining until that companion lands; the story split stays provisional until then.
- Decision: 2026-12-04 — The hold is lifted: the storm UX is final and adopted below, so the stories are sliced.
- Decision: 2026-12-04 — Adopted the final epic UX (`ux-epic-jonah-storm.md`) and its experience contract (`EXPERIENCE.md`) as companions. The talk pieces stay the call's; this epic adds no DESIGN.md.
- Decision: 2026-12-04 — Boarding is at the Joppa dock (experience contract S13). This replaces the earlier assumption that the ship boards at Joppa harbor.
- Decision: 2026-12-04 — The user settled both source conflicts by saying to follow the UX. Jonah tells the sailors the storm wants him, not them (EXPERIENCE.md#voice-and-tone). The chapter ends when the great fish swallows him, and the clear save happens there (EXPERIENCE.md#state-patterns). R1, the Description, and `Done when` now say this. The inside of the fish stays in epic-jonah-great-fish.
- Decision: 2026-12-04 — The story cut follows the experience contract's places S13–S16. It replaces the 2026-12-03 three-beat draft (cross the deck · beat the devil · overboard). The deck and the overboard scene are each split in two, because in earlier epics a story this size gave the dev agents plans that ran past their token limits. The cut is: board at Joppa · cross the deck with its safe footings · storm hazards and the sailors · beat the devil in the hold · the sailors throw Jonah over · the great fish swallows him.
- Decision: 2026-12-04 — The stories form one lane, built in table order. Each needs the place or scene the one before leaves behind. The hold waits on the hazards story because both change the deck scene. Boarding waits on the call's last story (6.4), which points the arrow at Joppa.
- Decision: 2026-12-04 — For now, after the swallow the game goes back to the title screen (user). This is temporary and changes once epic-jonah-great-fish builds the inside of the fish.
- Source conflict: The campaign's original `ship_and_storm` display name is "Ship and storm", but the adopted storm UX requires Continue to say "Jonah · The ship". Decision 2026-12-04: the adopted UX wins; story 1 corrects the display name as part of boarding.
