---
tracker_id: ""
id: 2
type: epic
title: "Hub town pattern"
parent: initiative-the-prophets
covers: ["R2", "R4"]
sources:
  - "_bmad-output/initiative-the-prophets/initiative-the-prophets.md"
companions: []
after: ["epic-godot-core-loop"]
risk: medium
refined: true
---

# Hub town pattern

## Description

Reusable hub between adventure chapters: explore, talk to NPCs, odd-jobs, upgrades, hints, and easter eggs—Lego-town / Diablo-encampment weight, not open world.

## Outcome

Between chapters, the player can enter a hub, poke around usefully, and leave into the next adventure beat without the hub becoming the whole game.

## Requirements

- **R1 (parent R2) — Hub between chapters:** Between adventure chapters, a hub town supports explore, NPCs, odd-jobs, upgrades, hints, and easter eggs—not open-world sandbox.
- **R2 (parent R4) — Hub-entry auto-save:** Entering the hub auto-saves progress (quit autosave and ≤5 named slots already exist from Godot core loop; chapter start/clear autosave remain for Jonah).

## Constraints

- **C1 — Hub is between chapters:** Hub must not become the primary loop or optionalize the story campaign.
- **C2 — No open world:** Hub stays Lego-town / encampment weight; no open-world travel requirement.
- **C3 — Core-loop systems stay:** Do not break traversal, soft-fail, named saves, or demon-only combat from epic-godot-core-loop.
- **C4 — Chapter exit is not “fixed platformer only”:** Path onward into adventure chapters must not hard-wire exclusive hand-placed platformer courses as the product identity (procedural side-scroller with platforming elements is the adventure direction).

## Done when

- A hub scene supports explore, at least one NPC interaction, one odd-job or upgrade touchpoint, and a clear path onward to the next chapter.
- Entering the hub auto-saves progress.
- Hub does not require open-world travel or optionalize the story campaign.

## Boundaries

- Not full Jonah narrative beats (sibling epic).
- Not combat/systems depth beyond what core loop already provides.
- Not chapter start/clear autosave (Jonah).
- Not procedural level generation inside the hub itself (hub is authored encampment; procedural side-scrolling belongs to adventure chapters).
- Must not change: hub is between chapters, not the primary loop.

## References

- parent — `_bmad-output/initiative-the-prophets/initiative-the-prophets.md`, Requirements R2 R4
- after — epic-godot-core-loop (id 1), closed 2026-12-01
- retro — `_bmad-output/initiative-the-prophets/tickets/epic-godot-core-loop/epic-godot-core-loop-retrospective.md` (procedural side-scroller direction)

## Notes

- Decision: 2026-11-30 — Thin epic created from initiative slice; refine before story planning.
- Decision: 2026-12-01 — Adventure levels elsewhere are a procedural side-scroller with platforming elements; hub remains between-chapters (not the primary loop) and must not hard-wire “exclusive fixed platformer course” as the exit into chapters.
- Decision: 2026-12-01 — Hobby stakes; no epic PRD (`prd-epic` skipped); parent initiative + core-loop retro settle refine.
- Decision: 2026-12-01 — Hub-entry autosave included here (partial parent R4); chapter start/clear stay with Jonah.
- Decision: 2026-12-01 — Story split approved: (1) enter/explore/leave + hub-entry autosave, (2) NPCs + conversation trees, (3) one odd-job/side-quest, (4) one upgrade touchpoint; ordered 1→2→3→4.
- Assumption: Placeholder hub art (ColorRect / simple props) is enough; no art pass required for Done when.
