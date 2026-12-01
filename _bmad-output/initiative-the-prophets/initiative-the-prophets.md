---
tracker_id: ""
type: initiative
title: "The Prophets — fun-first OT prophet adventure"
parent: none
sources:
  - "_bmad-output/initiative-the-prophets/brief-the-prophets/brief-the-prophets.md"
  - "_bmad-output/initiative-the-prophets/forge-the-prophets/forge-the-prophets.md"
companions: []
after: []
risk: medium
---

# The Prophets — fun-first OT prophet adventure

## Description

Kids play Old Testament prophet stories as Lego-shaped 2D adventures (hubs, procedural side-scrolling adventure levels with platforming elements, puzzle dungeons, light bosses)—fun first, familiarization through enactment, not quizzes. First proving slice is Jonah on Godot 4 / Windows. Derived from the approved product brief and hardened forge vision v1.

## Outcome

Children (~6–12) and sitting-with parents get a stress-free adventure they want to continue, and kids can roughly retell Jonah’s beats because they played them—not because they passed a quiz.

## Requirements

- **R1 — Jonah tutorial campaign:** Player can complete the Jonah four-beat tutorial end-to-end as enactment (call/home hub → ship & storm → great fish dungeon/puzzle → Nineveh short city beat with one story-mandated deed). (brief Scope; forge Locked)
- **R2 — Hub between chapters:** Between adventure chapters, a hub town supports explore, NPCs, odd-jobs, upgrades, hints, and easter eggs—not open-world sandbox. (brief Solution; forge Locked)
- **R3 — Adventure verbs:** Levels support traversal (including procedural side-scrolling with platforming elements as a significant part of gameplay—not exclusive fixed platform courses only), puzzles, light combat against clearly supernatural demons, and chapter-cap bosses at Lego/Mario weight. (brief Solution; forge Locked; decision 2026-12-01)
- **R4 — Stress-free progress:** Auto-save at hub entry, chapter start/clear, and quit; up to 5 named slots; generous checkpoint retry with no energy/ability degradation and no game-over boot to title. (brief Solution; forge Locked)
- **R5 — Deeds without karma:** Story-mandated good deeds advance the prophet’s main quest when they are the call; optional mercies cost now and return a later powerup; no karma meter; skipping a mercy reads as missed bonus, not sin. (brief Solution; forge Locked)
- **R6 — Windows-first Godot 4:** First shippable/playable builds target Godot 4 on Windows desktop, with project habits that keep later web/mobile ports reasonably easy. (brief Solution; forge Locked)

## Constraints

- **C1 — No quiz-ware:** Teaching mode is play/enactment, not quizzes, lectures, or theological debate. (brief Problem/Solution; forge Locked)
- **C2 — Innocents unharmable:** Player cannot harm people or animals; enemies are unmistakably non-human/supernatural; environmental comedy OK when the payoff targets demons. (forge Locked)
- **C3 — Kids-primary tone:** No dual-audience writing track; ≤1–2 optional cosmetic/easter wins per level that never discourage or block younger players. (brief Who it serves; forge Locked)
- **C4 — Scripture text:** No on-screen copyrighted Bible translation until licensing is settled (public-domain or paraphrase until then). (brief Scope; forge Weak points)
- **C5 — Defer until Jonah playfeel:** Full prophet roster, later campaign lengths, and exact mercy economy numbers wait on a playable demo and real kids playtest. (brief Scope; forge Weak points)

## Done when

- A child can finish the Jonah four-beat path without being pushed (fun gate: Passable).
- After play, the child can name Jonah’s main beats in their own words (familiarization: Passable).
- Fails and saves do not require a parent to “fix” progress (stress-free: Passable).
- Parents see no ambiguity about harming innocents; demons read as non-human (trust: Passable).
- Stop-the-line honored: if kids treat it as quiz-ware or abandon after the first hub, vision is revised before expanding the roster.

## Boundaries

- Not shipping multi-platform on day one (portable habits only).
- Not an open-world sandbox or atmosphere-only Bible skin.
- Not a combat RPG; not dual adult narrative / hard-mode story track.
- Not school/church procurement packaging in this initiative’s first proving version.
- Touch point: engine/project shell — Godot 4 Windows; owner: epic-godot-core-loop
- Must not change: fun-first gate; no harm to innocents; no karma meter.

## References

- brief — `_bmad-output/initiative-the-prophets/brief-the-prophets/brief-the-prophets.md`
- forge — `_bmad-output/initiative-the-prophets/forge-the-prophets/forge-the-prophets.md` (vision_version 1)

## Notes

- Assumption: Buyer/chooser is parent/caregiver; player is child in the same household (not school procurement yet).
- Open question: Exact age packaging later (home vs church/classroom).
- Open question: Scripture text policy detail for any on-screen quotes (PD vs licensed).
- Open question: Which prophet ships second after Jonah proves the model.
- Decision: 2026-11-30 — Adopt user-approved brief (frontmatter still `draft`) and hardened forge v1 as SPEC sources.
- Decision: 2026-11-30 — Slice into three thin epics in build order: godot-core-loop (R3/R4/R6) → hub-town (R2) → jonah-tutorial (R1/R5).
- Decision: 2026-12-01 — Adventure traversal is a procedural side-scroller with platforming elements as significant gameplay; do not treat exclusive hand-placed platformer courses as the product identity. Recorded in brief + initiative + hub/Jonah epic notes after Godot core-loop retro.
