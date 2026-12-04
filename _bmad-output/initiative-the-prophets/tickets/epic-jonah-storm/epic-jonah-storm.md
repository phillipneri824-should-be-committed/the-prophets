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
companions: []
after: ["epic-jonah-call"]
risk: high
refined: true
---

# Jonah: ship and storm

## Description

The second beat of Jonah's campaign and the game's first real side-scrolling chapter. Jonah boards a ship at Joppa, crosses a stormy deck, and beats a devil. The sailors then throw him overboard because he asks them to. It reuses the story-scene pattern and campaign saves from epic-jonah-call and hands the next epic Jonah in the sea.

## Outcome

A child gets through a storm that is fun to cross, beats the devil, and sees Jonah choose to go overboard to save the sailors, as in Jonah 1.

## Requirements

- **R1 (parent R1, R3) — Ship and storm:** At Joppa, Jonah boards a ship sailing west toward Tarshish. The storm chapter is a side-scrolling run across a heaving deck (wind, waves, cargo) with platforming and hazards, no ordinary enemies, and sailors who cannot be harmed. It ends with one devil mini-boss. When the devil is beaten, it vows to come back with more devils and sink the ship. Jonah tells the sailors the devils are after him, not them, and asks them to throw him overboard, and they do. Met when the chapter plays from boarding to Jonah in the sea, with the devil the only fight and the sailors throwing Jonah over at his own request.
- **R2 (parent R4) — Storm chapter saves:** The storm chapter autosaves when it starts and when it is cleared, and failing sends the player back to a checkpoint with nothing taken away. Met when quitting and resuming mid-storm keeps progress, and a fall or a loss to the devil retries nearby.

## Constraints

- **C1 — Innocents unharmable (initiative C2):** Sailors cannot be harmed. Only the devil can be fought. Throwing Jonah over is his own choice, not an attack.
- **C2 — Scripture text (initiative C4):** Jonah's words to the sailors are paraphrased.
- **C3 — Art standards:** The ship, the storm, the sailors and the devil follow epic-art-standards.

## Done when

- From the end of the call, the player boards at Joppa, crosses the storm, beats the devil, and ends in the sea after asking the sailors to throw Jonah over.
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

## Notes

- Decision: 2026-12-03 — Split out of the Jonah tutorial epic as its own beat epic.
- Decision: 2026-12-03 — Storm ending follows Jonah 1:12–15: the beaten devil vows to return, and the sailors throw Jonah over at his request.
- Decision: 2026-12-03 — Draft story cut, to be confirmed when this epic is sliced: cross the stormy deck · beat the storm devil · go overboard at Jonah's request.
- Decision: 2026-12-04 — Ship/storm UX (`ux-epic`) with Sally before any storm stories are refined. Hold refining until that companion lands; the story split stays provisional until then.
- Assumption: The ship boards at Joppa harbor.
