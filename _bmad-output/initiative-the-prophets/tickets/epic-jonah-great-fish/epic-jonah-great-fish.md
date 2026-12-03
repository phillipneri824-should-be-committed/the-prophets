---
tracker_id: ""
id: 8
type: epic
title: "Jonah: inside the great fish"
parent: initiative-the-prophets
covers: ["R1", "R3", "R4"]
sources:
  - "_bmad-output/initiative-the-prophets/initiative-the-prophets.md"
  - "_bmad-output/initiative-the-prophets/tickets/epic-jonah-tutorial/epic-jonah-tutorial.md"
  - "_bmad-output/initiative-the-prophets/tickets/epic-godot-core-loop/epic-godot-core-loop-retrospective.md"
companions: []
after: ["epic-jonah-storm"]
risk: high
refined: true
---

# Jonah: inside the great fish

## Description

The third beat of Jonah's campaign and the game's first generated level. Swallowed by the great fish, Jonah works through a side-scrolling puzzle dungeon that is different each run. When he solves it, he prays, and the fish spits him onto dry land. It starts from the storm's hand-off (Jonah in the sea) and hands the next epic Jonah on the coast.

## Outcome

A child solves a fresh puzzle inside the fish each time they play, and remembers that Jonah prayed there and was let out.

## Requirements

- **R1 (parent R1, R3) — Great fish puzzle dungeon:** Inside the fish is the game's first procedurally generated side-scrolling level: a puzzle dungeon with platforming. Its layout changes from one run to the next, and every layout can be solved. The chapter ends when the puzzle is solved, with no boss. Jonah prays, and the fish spits him onto dry land. Met when two runs produce different layouts and both can be finished.
- **R2 (parent R4) — Fish chapter saves:** The fish chapter autosaves when it starts and when it is cleared, and failing sends the player back to a checkpoint with nothing taken away. Met when quitting and resuming inside the fish keeps progress and a fall retries nearby.

## Constraints

- **C1 — Innocents unharmable (initiative C2):** The great fish is an animal and cannot be harmed. Nothing in this chapter is fought.
- **C2 — Scripture text (initiative C4):** Jonah's prayer is paraphrased.
- **C3 — Art standards:** The inside of the fish follows epic-art-standards.

## Done when

- From the end of the storm, the player solves a generated fish dungeon, sees Jonah pray, and lands on dry land.
- Two runs produce different layouts, and both can be solved.
- Chapter autosaves and checkpoint retries work inside the fish.

## Boundaries

- Not a boss fight.
- Not generating levels for other chapters; the generator only has to serve this dungeon.
- Not the road to Nineveh (epic-jonah-road-to-nineveh).

## References

- parent — `_bmad-output/initiative-the-prophets/initiative-the-prophets.md`, Requirements R1 R3 R4, Constraint C2
- source — `_bmad-output/initiative-the-prophets/tickets/epic-jonah-tutorial/epic-jonah-tutorial.md` (beat design settled 2026-12-03; old R3 and the fish part of R8 moved here)
- retro — `_bmad-output/initiative-the-prophets/tickets/epic-godot-core-loop/epic-godot-core-loop-retrospective.md`, A1 (procedural side-scroller direction)
- after — epic-jonah-storm (Jonah in the sea)

## Notes

- Decision: 2026-12-03 — Split out of the Jonah tutorial epic as its own beat epic.
- Decision: 2026-12-03 — The fish dungeon is the game's first generated level and ends on the solved puzzle, with no boss.
- Decision: 2026-12-03 — Draft story cut, to be confirmed when this epic is sliced: generate a solvable fish dungeon · solve the fish's puzzle · pray and land on dry ground.
- Assumption: The fish lands Jonah on the coast near Joppa.
