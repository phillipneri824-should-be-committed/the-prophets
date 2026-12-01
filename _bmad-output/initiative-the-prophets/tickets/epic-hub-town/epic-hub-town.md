---
tracker_id: ""
id: 2
type: epic
title: "Hub town pattern"
parent: initiative-the-prophets
# R4 is partial: hub-entry autosave only; chapter start/clear stay with Jonah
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

Reusable hub between adventure chapters: explore, talk to NPCs, odd-jobs, and upgrades—Lego-town / Diablo-encampment weight, not open world.

## Outcome

Between chapters, the player can enter a hub, take a short optional poke (talk, odd-job, upgrade), and leave into the next adventure beat—or, when no further chapter exists, the campaign’s normal end/continue surface. The campaign path onward is the default exit—not something earned by clearing the hub—and the hub must not become the whole game.

## Requirements

- **R1 (parent R2) — Hub between chapters:** Between adventure chapters, a hub town supports explore, NPCs, odd-jobs, and upgrades—not open-world sandbox.
- **R2 (parent R4, partial) — Hub-entry auto-save:** Entering the hub writes the existing quit/autosave progress path (not a new named slot), so a full set of ≤5 named slots never blocks hub-entry save. Chapter start/clear autosave remain for Jonah.

## Constraints

- **C1 — Hub is between chapters:** Hub must not become the primary loop. Observable rule: hub activities (NPC talk, odd-job, upgrade, light flavor) are optional relative to campaign progress; completing or abandoning them must never be required to take the path onward.
- **C2 — No open world:** Hub stays Lego-town / encampment weight; no open-world travel requirement.
- **C3 — Core-loop systems stay:** Do not break traversal, soft-fail, named saves, or demon-only combat from epic-godot-core-loop. Hub NPC conversation and the odd-job must support cancel/leave back to free explore; failing or abandoning the odd-job inherits soft-fail / stress-free progress (no permanent stuck state, no leave gate). Taking the path onward while an odd-job is active counts as abandon under that same soft-fail / no-gate rule. Quit-and-resume lands in free explore; any mid-tree or mid-odd-job state is treated as canceled/abandoned (not restored as a stuck interaction).
- **C4 — Chapter exit is not “fixed platformer only”:** Path onward into adventure chapters must not hard-wire exclusive hand-placed platformer courses as the product identity (procedural side-scroller with platforming elements is the adventure direction).
- **C5 — Leave always available:** After hub entry, a clear path onward remains always available and is never gated on finishing NPC, odd-job, upgrade, or discoverable content. That path must load a playable next adventure beat or approved chapter harness—empty, quit, or crash stubs do not count. When no further adventure chapter exists, the same leave control resolves to the campaign’s normal end/continue surface (not a missing exit).
- **C6 — Short-session poke:** The intended full optional poke (talk + odd-job + upgrade + leave) fits a short session measured in minutes, not a multi-hour town loop.

## Done when

- A reusable authored hub pattern (parameterized/instanced; not Jonah-narrative-hardcoded) supports explore, at least one NPC conversation tree, one odd-job that can be started, soft-failed/canceled/abandoned, and completed at least once, one upgrade interaction that changes durable player/hub state at least once (labeled props alone do not count; when empty or maxed the touchpoint still supports cancel/leave back to explore), and a clear always-available leave into a playable next adventure beat or approved chapter harness (or the campaign end/continue surface when no further chapter exists).
- Entering the hub auto-saves via the quit/autosave path (not a new named slot); quit-and-resume returns free explore in a playable hub with no parent file repair, treating mid-conversation or mid-odd-job as canceled under soft-fail; hub-entry autosave is not chapter start/clear (Jonah).
- Hub does not require open-world travel; hub activities never gate or optionalize the story campaign path onward.
- The intended full optional poke (talk + odd-job + upgrade + leave) fits a short session in minutes.

## Boundaries

- Not full Jonah narrative beats (sibling epic).
- Not combat/systems depth beyond what core loop already provides.
- Not chapter start/clear autosave (Jonah).
- Not procedural level generation inside the hub itself (hub is authored encampment; procedural side-scrolling belongs to adventure chapters).
- Hints and easter eggs are light flavor only—not goals for this epic’s Done when.
- Hub poke-around stays short-session (see C6 / Done when); no multi-hour town loop.
- Must not change: hub is between chapters, not the primary loop.

## References

- parent — `_bmad-output/initiative-the-prophets/initiative-the-prophets.md`, Requirements R2 R4
- after — epic-godot-core-loop (id 1), closed 2026-12-01
- retro — `_bmad-output/initiative-the-prophets/tickets/epic-godot-core-loop/epic-godot-core-loop-retrospective.md` (procedural side-scroller direction)
- elicitation — `_bmad-output/initiative-the-prophets/elicitation-hub-town-spec/elicitation-hub-town-spec.md` (rounds 1–3 applied)

## Notes

- Decision: 2026-11-30 — Thin epic created from initiative slice; refine before story planning.
- Decision: 2026-12-01 — Adventure levels elsewhere are a procedural side-scroller with platforming elements; hub remains between-chapters (not the primary loop) and must not hard-wire “exclusive fixed platformer course” as the exit into chapters.
- Decision: 2026-12-01 — Hobby stakes; no epic PRD (`prd-epic` skipped); parent initiative + core-loop retro settle refine.
- Decision: 2026-12-01 — Hub-entry autosave included here (partial parent R4); chapter start/clear stay with Jonah.
- Decision: 2026-12-01 — Story split approved: (1) enter/explore/leave + hub-entry autosave, (2) NPCs + conversation trees, (3) one odd-job/side-quest, (4) one upgrade touchpoint; ordered 1→2→3→4.
- Decision: 2026-12-01 — Advanced elicitation round 1 applied: Done when aligned to story split (conversation tree + odd-job and upgrade); leave always available / side content never gates exit; hints/easter eggs demoted to light flavor; quit-resume playable hub; cancelable NPC/odd-job with soft-fail; short-session poke.
- Decision: 2026-12-01 — Advanced elicitation round 3 (Red Team) applied 1–3 and 5: real completable odd-job + durable upgrade (no props-only); reusable pattern not Jonah-hardcoded; short-session elevated to C6/Done when; leave must hit playable next beat/harness. Resume mid-interaction = cancel-into-explore; round 3 restore-progress rejected.
- Decision: 2026-12-01 — Advanced elicitation round 2 (Edge Case Sweep) applied all 5: hub-entry uses quit/autosave path; resume = free explore with mid-interaction canceled; leave-with-active-job = abandon; empty/maxed upgrade still cancel/leave-able; terminal hub leave → campaign end/continue.
- Assumption: Placeholder hub art (ColorRect / simple props) is enough; no art pass required for Done when.
