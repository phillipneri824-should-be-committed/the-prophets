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
companions: []
after: ["epic-godot-core-loop", "epic-hub-town", "epic-art-standards", "epic-near-east-map"]
risk: high
refined: false
---

# Jonah: the call

## Description

The opening beat of Jonah's campaign. A new Jonah game opens in his home town of Gath-hepher. God calls him to go to Nineveh, and he runs the other way, toward Joppa. Because this is the first time the game tells a story, this epic also settles what every later beat reuses: how story scenes look and play, conversations whose choices lead somewhere, and campaign progress that survives quitting.

## Outcome

A child starts Jonah's story, hears God's call, and chooses to run, and the game makes clear both what was asked and that Jonah is going the wrong way.

## Requirements

- **R1 (parent R1, R2) — The call in Gath-hepher:** A new Jonah game opens in Gath-hepher, now an enterable home town. Jonah receives God's call to go to Nineveh, then runs away, and the guidance arrow points him to Joppa. Met when Gath-hepher can be entered from the map, the call plays there, and the arrow then points to Joppa.
- **R2 (parent R4) — Campaign progress and chapter saves:** The game keeps campaign progress (the beat reached, sites the story has unlocked, story choices) in named slots and Continue restores it. It autosaves when a chapter starts and when it is cleared. Story progress changes site states through the site registry. Saves from before this epic still load. Met when quitting and resuming after the call keeps Jonah's progress and the arrow toward Joppa.

## Constraints

- **C1 — Enactment, not quiz (initiative C1):** The call is played, not lectured. No quizzes.
- **C2 — Scripture text (initiative C4):** God's call is paraphrased. No copyrighted Bible text appears on screen.
- **C3 — Art standards:** Gath-hepher and the call scene follow epic-art-standards.
- **C4 — Hub and map intact:** Joppa, Jerusalem and the Near East map keep everything their epics built.

## Done when

- From a new game, the player enters Gath-hepher, hears the call, and leaves with the arrow pointing to Joppa.
- The story-scene pattern and conversation choices from this epic are used by the call and ready for the later Jonah beats.
- Quitting and Continue after the call keep campaign progress, and older saves still load.

## Boundaries

- Not the ship, the storm or anything after Joppa (epic-jonah-storm onward).
- Not overworld encounters (epic-overworld-encounters).
- Not voice acting or a full cinematic system; story scenes stay Lego-game weight.

## References

- parent — `_bmad-output/initiative-the-prophets/initiative-the-prophets.md`, Requirements R1 R2 R4, Constraints C1 C4
- source — `_bmad-output/initiative-the-prophets/tickets/epic-jonah-tutorial/epic-jonah-tutorial.md` (beat design settled 2026-12-03; R1 and the save part of R8 moved here)
- art — `docs/art-standards.md`; map — `docs/world-map.md`

## Notes

- Decision: 2026-12-03 — Jonah is split into beat epics: the call → ship and storm → inside the great fish → road to Nineveh → the Jonah tutorial campaign epic (Nineveh, epilogue, full playthrough). The user prefers small stories and expects requirements to change between beats.
- Decision: 2026-12-03 — This is the opening Jonah epic. It owns the decisions every later beat adopts: how story scenes look and play, conversations with choices, and campaign progress with chapter autosaves.
- Decision: 2026-12-03 — Draft story cut, to be confirmed when this epic is sliced: start a new game in Gath-hepher (home town, campaign progress, saves) · how story scenes look and play · talk with choices that lead somewhere · hear the call and run for Joppa.
- Assumption: A new Jonah game starts in Gath-hepher. Jerusalem stays an optional hub.
- Open question: How story scenes are framed and played (camera, letterboxing or not, skipping, who speaks and how).
- Open question: What conversation choices can change: flavor only, or story state (and if so, how far).
- Open question: What changes to the look and feel of story moments, if any, come with this epic.
