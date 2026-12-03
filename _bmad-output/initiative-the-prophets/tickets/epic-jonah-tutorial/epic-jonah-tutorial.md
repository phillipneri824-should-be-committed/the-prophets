---
tracker_id: ""
id: 3
type: epic
title: "Jonah tutorial campaign"
parent: initiative-the-prophets
covers: ["R1", "R3", "R4", "R5", "R7"]
sources:
  - "_bmad-output/initiative-the-prophets/initiative-the-prophets.md"
  - "_bmad-output/initiative-the-prophets/tickets/epic-godot-core-loop/epic-godot-core-loop-retrospective.md"
companions: []
after: ["epic-godot-core-loop", "epic-hub-town", "epic-art-standards", "epic-near-east-map"]
risk: high
refined: true
---

# Jonah tutorial campaign

## Description

Jonah's tutorial campaign proves the product on the Near East overworld. God calls Jonah in his home town of Gath-hepher, and Jonah runs the other way to Joppa. He sails into a storm and is swallowed by the great fish. After he is spat out, he walks the long road to Nineveh, warns the city and reaches the king. A short plant-and-worm ending closes the campaign. One mercy along the road is optional, and nothing keeps a karma score.

## Outcome

A child can finish Jonah's path for fun and roughly retell the beats afterward; teaching is enactment, not a quiz.

## Requirements

- **R1 (parent R1, R2) — The call in Gath-hepher:** A new Jonah game opens in Gath-hepher, now an enterable home town. Jonah receives God's call to go to Nineveh, then runs away, and the guidance arrow points him to Joppa. Met when Gath-hepher can be entered from the map, the call plays there, and the arrow then points to Joppa.
- **R2 (parent R1, R3) — Ship and storm:** At Joppa, Jonah boards a ship sailing west toward Tarshish. The storm chapter is a side-scrolling run across a heaving deck (wind, waves, cargo) with platforming and hazards, no ordinary enemies, and sailors who cannot be harmed. It ends with one devil mini-boss. When the devil is beaten, it vows to come back with more devils and sink the ship. Jonah tells the sailors the devils are after him, not them, and asks them to throw him overboard, and they do. Met when the chapter plays from boarding to Jonah in the sea, with the devil the only fight and the sailors throwing Jonah over at his own request.
- **R3 (parent R1, R3) — Great fish puzzle dungeon:** Inside the fish is the game's first procedurally generated side-scrolling level: a puzzle dungeon with platforming. Its layout changes from one run to the next, and every layout can be solved. The chapter ends when the puzzle is solved, with no boss. Jonah prays, and the fish spits him onto dry land. Met when two runs produce different layouts and both can be finished.
- **R4 (parent R7) — Road to Nineveh:** After Jonah lands, Nineveh unlocks and the guidance arrow points to it. The player walks the overworld to Nineveh; there is no cut or fast travel. Met when Nineveh unlocks and can be reached on foot with the arrow pointing to it the whole way.
- **R5 (parent R5) — Roadside mercy:** On the road to Nineveh, an optional traveler needs help. Helping costs the player something now (a detour or an item) and earns a powerup the player uses in Nineveh. Walking past is framed as a missed bonus. No guilt text, no karma meter. Met when both choices finish the campaign, and only the helping choice gives the Nineveh powerup.
- **R6 (parent R1, R5, R3) — Nineveh city beat:** In a short Nineveh chapter, the required good deed is warning a few townsfolk, which opens the way to the king. Reaching the king advances the main quest. The chapter includes a boss fight against a clearly supernatural demon. The king calls a fast, and the city repents. Met when the warnings open the way to the king, beating the boss and delivering the message ends with the city's repentance, and the deed cannot be skipped.
- **R7 (parent R1) — Plant-and-worm epilogue:** A short scene with no combat outside Nineveh: a plant grows to shade Jonah, a worm withers it, and God asks Jonah his question. The campaign then ends with a clear "you finished Jonah's story" moment. Met when the epilogue plays and the campaign shows as complete.
- **R8 (parent R4) — Stress-free campaign saves:** The game autosaves when a chapter starts and when it is cleared. Campaign progress (the beat reached, unlocked sites, whether the mercy was taken) is kept in named slots and loads with Continue. Failing in any chapter sends the player back to a checkpoint with nothing taken away. Saves from before this epic still load. Met when quitting and resuming in each chapter keeps progress.

## Constraints

- **C1 — Innocents unharmable (initiative C2):** Sailors, townsfolk, the king, the traveler and the great fish itself cannot be harmed. Only the demons in R2 and R6 can be fought.
- **C2 — Enactment, not quiz (initiative C1):** The beats are taught by playing them. No quizzes and no lectures.
- **C3 — Scripture text (initiative C4):** The call, the prayer, the warning and God's question are paraphrased. No copyrighted Bible text appears on screen.
- **C4 — Art standards:** All Jonah art follows epic-art-standards.
- **C5 — Hub and map intact:** Joppa and Jerusalem keep everything the hub epic built, and the map keeps everything the Near East map epic built: the registry, locked sites saying "not yet", the whole-map view and overworld autosave. Story progress changes site states through the site registry.

## Done when

- From a new game, a player can play the call, the storm, the fish, the road, Nineveh and the epilogue end to end without help.
- The Nineveh warnings and the visit to the king advance the main quest.
- The roadside mercy can be taken or skipped, only taking it pays off in Nineveh, and skipping it reads as a missed bonus.
- The fish dungeon produces different layouts on two runs, and both can be solved.
- Chapter start and clear autosaves, Continue and checkpoint retry work in every chapter, and older saves still load.
- A kids playtest can be run against the initiative's fun gate and familiarization checks (a child plays it to the end without being pushed and can retell the beats).

## Boundaries

- Not the full prophet roster or a second campaign.
- Not mercy economy number tuning beyond one working pattern.
- Not dual-audience writing or quiz modes.
- Not procedural generation for chapters other than the fish dungeon.
- Not Tarshish as a placed site (it stays a sea edge to the west).
- Must not change: C1 no quiz-ware; C5 defer roster until playfeel.

## References

- parent — `_bmad-output/initiative-the-prophets/initiative-the-prophets.md`, Requirements R1 R3 R4 R5 R7, Constraints C1 C2 C4
- retro — `_bmad-output/initiative-the-prophets/tickets/epic-godot-core-loop/epic-godot-core-loop-retrospective.md`, A1 and items 2–3 (puzzles, bosses, chapter autosave deferred here; first procedural slice)
- after — epic-godot-core-loop (id 1), epic-hub-town (id 2), epic-art-standards (id 4), epic-near-east-map (id 5: Gath-hepher, Joppa, Nineveh and the site registry)

## Notes

- Decision: 2026-11-30 — Thin epic created from initiative slice; refine before story planning.
- Open question: inherited — which prophet ships second (initiative Notes).
- Decision: 2026-12-01 — Jonah adventure beats should treat **procedural side-scrolling with platforming elements** as significant gameplay (not exclusive hand-placed platformer courses only); sample_space from core-loop is a demo shell, not the level-architecture contract.
- Decision: 2026-12-01 — Parent hub epic bent to overworld spine; Jonah waits on overworld + hub towns (map sites), not “hub between chapters” alone.
- Decision: 2026-12-03 — Refined without an epic PRD (hobby stakes). The user settled the beat design in chat: Gath-hepher call; a storm whose only fight is the devil mini-boss at the end; procedural fish dungeon ending on the solved puzzle; walking to Nineveh; roadside mercy; warn the townsfolk, then the king, plus a demon boss; short epilogue.
- Decision: 2026-12-03 — Storm ending: the beaten devil vows to return with more devils and sink the ship. Jonah tells the sailors the devils are after him, and at his request they throw him overboard. This follows Jonah 1:12–15 (the sailors throw Jonah over at his own request) and replaces the earlier call that the devil does it. The sailors stay unharmable; throwing Jonah over is his choice, not an attack.
- Decision: 2026-12-03 — The epic also covers parent R3 (puzzles, chapter-end bosses) and R4 (chapter start and clear autosave), which the core-loop retrospective deferred to Jonah.
- Assumption: A new Jonah game starts in Gath-hepher. The ship boards at Joppa harbor. Tarshish stays a sea edge. The fish lands Jonah on the coast near Joppa. Jerusalem stays an optional hub.
- Open question: What form the Nineveh demon boss takes. This does not block slicing; it gets settled when the Nineveh story is refined.
