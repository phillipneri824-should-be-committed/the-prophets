---
tracker_id: ""
id: 3
type: epic
title: "Jonah tutorial campaign"
parent: initiative-the-prophets
covers: ["R1", "R3", "R4", "R5"]
sources:
  - "_bmad-output/initiative-the-prophets/initiative-the-prophets.md"
  - "_bmad-output/initiative-the-prophets/tickets/epic-godot-core-loop/epic-godot-core-loop-retrospective.md"
companions: []
after: ["epic-jonah-road-to-nineveh"]
risk: high
refined: true
---

# Jonah tutorial campaign

## Description

The finale of Jonah's campaign, and the epic that proves the whole of it. Jonah warns Nineveh, beats its demon, and reaches the king, and the city repents. If he helped the traveler on the road, that help pays off here. A short plant-and-worm ending closes the story. A full playthrough from a new game, across every Jonah beat epic, and a kids playtest show that the campaign works. The earlier beats live in epic-jonah-call, epic-jonah-storm, epic-jonah-great-fish and epic-jonah-road-to-nineveh.

## Outcome

A child can finish Jonah's path for fun and roughly retell the beats afterward; teaching is enactment, not a quiz.

## Requirements

- **R5 (parent R5) — Roadside mercy, the payoff:** If Jonah helped the traveler on the road (epic-jonah-road-to-nineveh), he has a powerup he uses in Nineveh. Without it, Nineveh can still be finished. Met when both choices finish the campaign and only the helping choice gives the Nineveh powerup.
- **R6 (parent R1, R5, R3) — Nineveh city beat:** In a short Nineveh chapter, the required good deed is warning a few townsfolk, which opens the way to the king. Reaching the king advances the main quest. The chapter includes a boss fight against a clearly supernatural demon. The king calls a fast, and the city repents. Met when the warnings open the way to the king, beating the boss and delivering the message ends with the city's repentance, and the deed cannot be skipped.
- **R7 (parent R1) — Plant-and-worm epilogue:** A short scene with no combat outside Nineveh: a plant grows to shade Jonah, a worm withers it, and God asks Jonah his question. The campaign then ends with a clear "you finished Jonah's story" moment. Met when the epilogue plays and the campaign shows as complete.
- **R8 (parent R4) — Stress-free campaign saves:** The Nineveh chapter autosaves when it starts and when it is cleared, and failing there sends the player back to a checkpoint with nothing taken away. Across the whole campaign, quitting and Continue keep progress in every chapter. Met when quitting and resuming in each Jonah chapter, from the call to the epilogue, keeps progress.

## Constraints

- **C1 — Innocents unharmable (initiative C2):** Townsfolk, the king and the traveler cannot be harmed. Only the Nineveh demon can be fought.
- **C2 — Enactment, not quiz (initiative C1):** The beats are taught by playing them. No quizzes and no lectures.
- **C3 — Scripture text (initiative C4):** The warning and God's question are paraphrased. No copyrighted Bible text appears on screen.
- **C4 — Art standards:** All Jonah art follows epic-art-standards.
- **C5 — Hub and map intact:** Joppa, Jerusalem and the Near East map keep everything their epics built. Story progress changes site states through the site registry.

## Done when

- From a new game, a player can play the call, the storm, the fish, the road, Nineveh and the epilogue end to end without help.
- The Nineveh warnings and the visit to the king advance the main quest.
- The roadside mercy can be taken or skipped, only taking it pays off in Nineveh, and skipping it reads as a missed bonus.
- Chapter start and clear autosaves, Continue and checkpoint retry work in every Jonah chapter, and older saves still load.
- A kids playtest can be run against the initiative's fun gate and familiarization checks (a child plays it to the end without being pushed and can retell the beats).

## Boundaries

- Not the call, the storm, the fish or the road; those beats belong to epic-jonah-call, epic-jonah-storm, epic-jonah-great-fish and epic-jonah-road-to-nineveh.
- Not overworld encounters (epic-overworld-encounters).
- Not the full prophet roster or a second campaign.
- Not mercy economy number tuning beyond one working pattern.
- Not dual-audience writing or quiz modes.
- Must not change: C1 no quiz-ware; C5 defer roster until playfeel.

## References

- parent — `_bmad-output/initiative-the-prophets/initiative-the-prophets.md`, Requirements R1 R3 R4 R5, Constraints C1 C2 C4
- retro — `_bmad-output/initiative-the-prophets/tickets/epic-godot-core-loop/epic-godot-core-loop-retrospective.md`, items 2–3 (bosses and chapter autosave deferred to Jonah)
- after — epic-jonah-road-to-nineveh (Jonah at Nineveh, and whether he helped the traveler)

## Notes

- Decision: 2026-11-30 — Thin epic created from initiative slice; refine before story planning.
- Open question: inherited — which prophet ships second (initiative Notes).
- Decision: 2026-12-01 — Jonah adventure beats should treat **procedural side-scrolling with platforming elements** as significant gameplay (not exclusive hand-placed platformer courses only); sample_space from core-loop is a demo shell, not the level-architecture contract.
- Decision: 2026-12-01 — Parent hub epic bent to overworld spine; Jonah waits on overworld + hub towns (map sites), not “hub between chapters” alone.
- Decision: 2026-12-03 — Refined without an epic PRD (hobby stakes). The user settled the beat design in chat: Gath-hepher call; a storm whose only fight is the devil mini-boss at the end; procedural fish dungeon ending on the solved puzzle; walking to Nineveh; roadside mercy; warn the townsfolk, then the king, plus a demon boss; short epilogue.
- Decision: 2026-12-03 — Storm ending: the beaten devil vows to return with more devils and sink the ship. Jonah tells the sailors the devils are after him, and at his request they throw him overboard. This follows Jonah 1:12–15 (the sailors throw Jonah over at his own request) and replaces the earlier call that the devil does it. The sailors stay unharmable; throwing Jonah over is his choice, not an attack.
- Decision: 2026-12-03 — Jonah is split into beat epics, because the user prefers small stories and expects requirements to change between beats. R1 and the save part of R8 moved to epic-jonah-call, R2 to epic-jonah-storm, R3 to epic-jonah-great-fish, and R4 and the choice half of R5 to epic-jonah-road-to-nineveh. Their ids are retired here, not reused. This epic keeps the Nineveh finale, the epilogue and the whole-campaign checks, and comes last.
- Decision: 2026-12-03 — Draft story cut, to be confirmed when this epic is sliced: warn the townsfolk · beat Nineveh's demon · reach the king (with the mercy payoff) · rest under the plant · full playthrough and kids playtest.
- Open question: What form the Nineveh demon boss takes. This does not block slicing; it gets settled when the Nineveh story is refined.
