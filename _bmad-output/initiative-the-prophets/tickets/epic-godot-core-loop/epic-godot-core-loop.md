---
tracker_id: ""
id: 1
type: epic
title: "Godot core loop"
parent: initiative-the-prophets
covers: ["R3", "R4", "R6"]
sources:
  - "_bmad-output/initiative-the-prophets/initiative-the-prophets.md"
companions: []
after: []
risk: medium
refined: true
status: done
---

# Godot core loop

## Description

First playable foundation: Godot 4 on Windows with traversal, light demon combat, soft checkpoint retry, and auto-save slots—so later hubs and Jonah chapters have a real game to sit on.

## Outcome

A player (or playtester) can launch a Windows build, move through a sample space, soft-fail without game-over boot, save/continue across named slots, and only target clearly supernatural foes.

## Requirements

- **R1 (parent R3) — Adventure verbs:** Levels support traversal, puzzles, light combat against clearly supernatural demons, and chapter-cap bosses at Lego/Mario weight.
- **R2 (parent R4) — Stress-free progress:** Auto-save at hub entry, chapter start/clear, and quit; up to 5 named slots; generous checkpoint retry with no energy/ability degradation and no game-over boot to title.
- **R3 (parent R6) — Windows-first Godot 4:** First shippable/playable builds target Godot 4 on Windows desktop, with project habits that keep later web/mobile ports reasonably easy.

## Constraints

- **C1 (parent C2) — Innocents unharmable:** Player cannot deal lasting harm to people or animals (no defeating or treating them as enemies); short non-harmful reactions are allowed; enemies are unmistakably non-human/supernatural; environmental comedy OK when the payoff targets demons.
- **C2 — Soft-fail stays stress-free:** Checkpoint retry never drains energy or abilities and never boots to a title-screen game-over.

## Done when

- A Windows Godot 4 build runs on the development machine.
- Soft-fail respawns at a checkpoint with no ability degradation and no title-screen game-over.
- Auto-save and up to 5 named slots work for continue.
- Combat cannot deal lasting harm to people or animals; demons read as non-human.

## Boundaries

- Not Jonah story content or hub town layout (siblings).
- Not multi-platform shipping (portable habits only).
- Not a combat RPG depth pass.
- Must not change: C2 innocents unharmable; fun-first soft-fail.

## References

- parent — `_bmad-output/initiative-the-prophets/initiative-the-prophets.md`, Requirements R3 R4 R6; Constraints C2

## Notes

- Decision: 2026-11-30 — Thin epic created from initiative slice; refine before story planning.
- Assumption: Sample shell proves traversal, soft-fail/saves, and demon-only combat; puzzle patterns and chapter-cap bosses land in the Jonah tutorial epic on this foundation; hub-entry and chapter start/clear auto-save triggers land with the hub and Jonah epics.
- Decision: 2026-11-30 — No epic PRD; hobby stakes; parent initiative lines settle scope for refine.
- Decision: 2026-11-30 — Story split approved: (1) launch+traverse Windows shell, (2) soft-fail+named slots, (3) demon-only combat; one ordered lane; no plan_checkpoint.
- Decision: 2026-11-30 — “No harm to innocents” = no lasting harm / not enemy targets; bleat/bounce-style reactions OK; progressive comedy chains (e.g. stampede) not required in this epic and must not be designed out.
- Decision: 2026-12-01 — Epic closed after retrospective `accepted` and user playtest of stories 1–3; see `epic-godot-core-loop-retrospective.md`.
