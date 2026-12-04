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

Kids play Old Testament prophet stories as Lego-shaped 2D adventures on a guided Biblical pilgrimage overworld (hub towns as map sites, procedural side-scrolling adventure levels with platforming elements, puzzle dungeons, light bosses)—fun first, familiarization through enactment, not quizzes. First proving slice is Jonah on Godot 4 / Windows. Derived from the approved product brief, hardened forge vision v1, and 2026-12-01 overworld party decisions.

## Outcome

Children (~6–12) and sitting-with parents get a stress-free adventure they want to continue, and kids can roughly retell Jonah’s beats because they played them—not because they passed a quiz.

## Requirements

- **R1 — Jonah tutorial campaign:** Player can complete the Jonah four-beat tutorial end-to-end as enactment (call/home hub → ship & storm → great fish dungeon/puzzle → Nineveh short city beat with one story-mandated deed). (brief Scope; forge Locked)
- **R2 — Hub towns as map sites:** Enterable hub towns on the pilgrimage overworld support explore, NPCs, odd-jobs, upgrades, hints, and easter eggs—Lego-town / encampment weight, not open-world sandbox. (brief Solution; forge Locked; superseded 2026-12-01 party — hubs are overworld sites, not only “between chapters of one linear campaign”)
- **R3 — Adventure verbs:** Levels support traversal (including procedural side-scrolling with platforming elements as a significant part of gameplay—not exclusive fixed platform courses only), puzzles, light combat against clearly supernatural demons, and chapter-cap bosses at Lego/Mario weight. (brief Solution; forge Locked; decision 2026-12-01)
- **R4 — Stress-free progress:** Auto-save at hub entry, overworld/map arrival as needed for quit-resume, chapter start/clear, and quit; up to 5 named slots; generous checkpoint retry with no energy/ability degradation and no game-over boot to title. (brief Solution; forge Locked; overworld autosave note 2026-12-01)
- **R5 — Deeds without karma:** Story-mandated good deeds advance the prophet’s main quest when they are the call; optional mercies cost now and return a later powerup; no karma meter; skipping a mercy reads as missed bonus, not sin. (brief Solution; forge Locked)
- **R6 — Windows-first Godot 4:** First shippable/playable builds target Godot 4 on Windows desktop, with project habits that keep later web/mobile ports reasonably easy. (brief Solution; forge Locked)
- **R7 — Guided Biblical overworld:** Player navigates a guided pilgrimage map between named towns/sites (geography roughly true; scale compressed and tuned by playtest); story advances at the active destination/gate; optional avoidable map encounters are spice, not a farm/loot loop; map reading teaches lay of the land through play. (party 2026-12-01)

## Constraints

- **C1 — No quiz-ware:** Teaching mode is play/enactment, not quizzes, lectures, or theological debate. (brief Problem/Solution; forge Locked)
- **C2 — Innocents unharmable:** Player cannot harm people or animals; enemies are unmistakably non-human/supernatural; environmental comedy OK when the payoff targets demons. (forge Locked)
- **C3 — Kids-primary tone:** No dual-audience writing track; ≤1–2 optional cosmetic/easter wins per level that never discourage or block younger players. (brief Who it serves; forge Locked)
- **C4 — Scripture text:** No on-screen copyrighted Bible translation until licensing is settled (public-domain or paraphrase until then). (brief Scope; forge Weak points)
- **C5 — Defer until Jonah playfeel:** Full prophet roster, later campaign lengths, and exact mercy economy numbers wait on a playable demo and real kids playtest. (brief Scope; forge Weak points)
- **C6 — Pilgrimage map in; sandbox RPG out:** Guided Biblical overworld is in-scope. Free-roam open-world sandbox, skill trees, theorycrafting, and turn-based RPG combat remain out. (party 2026-12-01)
- **C7 — Every map site always open:** No overworld site is ever locked; any player can enter any site at any time. What happens there may depend on a prophet's progress, and a site with no content yet opens a blank default place. (user 2026-12-03)

## Done when

- A child can finish the Jonah four-beat path without being pushed (fun gate: Passable).
- After play, the child can name Jonah’s main beats in their own words (familiarization: Passable).
- Fails and saves do not require a parent to “fix” progress (stress-free: Passable).
- Parents see no ambiguity about harming innocents; demons read as non-human (trust: Passable).
- Stop-the-line honored: if kids treat it as quiz-ware or abandon after the first hub, vision is revised before expanding the roster.

## Boundaries

- Not shipping multi-platform on day one (portable habits only).
- Not an open-world sandbox or atmosphere-only Bible skin (guided pilgrimage overworld is the intended map, not sandbox roam).
- Not a combat RPG; not dual adult narrative / hard-mode story track.
- Vision (not first-ship scope): free prophet select on a shared timeless map, clean per-prophet runs, off-route hint towns — engine hooks welcome; full roster still waits on C5.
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
- Decision: 2026-12-01 — Party mode: bend hub epic to overworld spine (R7); hubs are map sites (R2 supersede); pilgrimage map ≠ open-world sandbox (C6). Day-one calibration: Joppa + Jerusalem, map that reads, upper-left gate arrow on overworld only. Brief still draft/stale on “hub between chapters only” — adopt memlog over brief where they conflict until John refreshes the brief.
- Source conflict: brief Solution still says hub-between-chapters / not open world without pilgrimage overworld; superseded for requirements by party memlog 2026-12-01 (R2/R7/C6).
- Decision: 2026-12-02 — Hub epic replan: overworld and hub towns are true top-down 2D maps (8-dir WASD; FF/Shining Force weight); adventure chapters remain side-scroller. Jumping on map/town undecided.
- Decision: 2026-12-02 — After the hub playtest ("so far, so good"), two epics are added ahead of Jonah, in build order: **epic-art-standards** (chunky pixel-art standards, pixel-perfect render, licensed-pack pipeline, first art pass; first pass uses free CC0/CC-BY packs with licenses in the repo) and **epic-near-east-map** (squashed-scale overworld covering the whole Near East from Egypt to Mesopotamia, true relative geography; Jonah sites active, other prophets' cities labeled and locked). Jonah now waits on both.
- Decision: 2026-12-03 — Jonah is split into beat epics, in build order: **epic-jonah-call** (opening; owns how story scenes look and play, conversation choices, campaign progress and chapter autosaves) → **epic-jonah-storm** → **epic-jonah-great-fish** → **epic-jonah-road-to-nineveh** → **epic-jonah-tutorial** (Nineveh finale, epilogue, full playthrough and kids playtest). Reason: the user prefers small stories and expects requirements to change between beats.
- Decision: 2026-12-03 — No overworld site is ever locked (C7). This supersedes "other prophets' cities labeled and locked" (2026-12-02) and Nineveh "unlocking". epic-near-east-map gets a follow-up story that opens every site; epic-jonah-call and epic-jonah-road-to-nineveh are reworded.
- Decision: 2026-12-03 — Optional overworld encounters (R7 "spice") get their own thin epic, **epic-overworld-encounters**, placed after the Jonah epics. Jonah ships without them.
