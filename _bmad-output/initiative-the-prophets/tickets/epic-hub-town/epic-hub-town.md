---
tracker_id: ""
id: 2
type: epic
title: "Overworld and hub towns"
parent: initiative-the-prophets
# R4 is partial: overworld/hub-entry autosave; chapter start/clear stay with Jonah
covers: ["R2", "R4", "R7"]
sources:
  - "_bmad-output/initiative-the-prophets/initiative-the-prophets.md"
companions: []
after: ["epic-godot-core-loop"]
risk: medium
refined: true
status: done
---

# Overworld and hub towns

## Description

A guided Biblical pilgrimage overworld ties the game together: the player walks a **true top-down 2D map** that *reads* as a map (Final Fantasy / Shining Force weight; cute / scale-compressed OK), enters hub towns as top-down sites, and leaves towns back to the land. Towns remain Lego / Diablo-encampment hubs for optional poke (NPCs, odd-jobs, upgrades). Adventures still launch from towns/sites as side-scrolling chapters; the overworld is the spine, not an open-world sandbox.

## Outcome

The player boots onto (or quickly reaches) the overworld, travels between at least two named towns with clear guidance, enters and leaves each town, and can take a short optional town poke—without the map or the hub becoming a farm treadmill or the whole game.

## Requirements

- **R1 (parent R2) — Hub towns as map sites:** Enterable hub towns support explore, NPCs, odd-jobs, and upgrades—Lego-town / encampment weight, not open-world sandbox.
- **R2 (parent R4, partial) — Overworld / hub-entry auto-save:** Arriving on the overworld and entering a hub write the existing quit/autosave progress path (not a new named slot), so ≤5 named slots never block those saves. Chapter start/clear autosave remain for Jonah.
- **R3 (parent R7) — Guided pilgrimage overworld:** Player navigates a guided Biblical overworld between named towns/sites; story/progress uses an active gate (may differ from the divine charge text); optional map encounters are out of this epic’s Done when unless a later story pulls them in. Day-one towns: **Joppa** and **Jerusalem**. Map must read as an atlas (labels, relative geography). Scale is a calibration dial—not a pass/fail pixel count.
- **R4 — Top-down map plane:** Overworld and hub towns are true top-down 2D maps (Final Fantasy / Shining Force weight): the player walks the plane in **eight directions** with standard **WASD**, not a left/right platform strip. Adventure chapters elsewhere remain side-scrolling.

## Constraints

- **C1 — Town poke is optional:** Hub activities (NPC talk, odd-job, upgrade, light flavor) never gate return to the overworld or the campaign path onward.
- **C2 — Pilgrimage map, not sandbox:** Overworld is guided travel between sites; not free-roam open-world content dump. Exact map size tuned by playtest (big-not-enormous; travel not a slog).
- **C3 — Core-loop systems stay:** Do not break traversal, soft-fail, named saves, or demon-only combat from epic-godot-core-loop. Hub NPC conversation and the odd-job must support cancel/leave back to free explore; failing or abandoning the odd-job inherits soft-fail / stress-free progress. Quit-and-resume lands in free explore on the saved scene (overworld or town); mid-tree or mid-odd-job state is canceled/abandoned.
- **C4 — Adventure identity:** Path from a town into adventure chapters must not hard-wire exclusive hand-placed platformer courses as the product identity (procedural side-scroller with platforming elements remains the adventure direction).
- **C5 — Leave town / leave toward story:** From a town, return to the overworld is always available. When a town offers a path onward into an adventure beat, that exit stays ungated by poke content and must load a playable beat or approved harness (or campaign end/continue when none remains).
- **C6 — Short-session poke:** The intended full optional town poke (talk + odd-job + upgrade + leave) fits a short session measured in minutes.
- **C7 — Guidance (day-one presenter):** Missions are always guided using tried-and-true patterns. For this epic’s first overworld story: a fixed **upper-left** HUD arrow points at the active gate on the overworld and **hides inside towns**. Guidance tracks the active gate, not an unresolved divine charge when they differ. Additional presenters (glow path, minimap star) may stack later—not required for Done when.
- **C8 — Call beat hooks:** Prophet runs open with a brief divine call (heaven voice-bubble, NPC-balloon style, unseen speaker) that may stage in town or on the overworld. Engine must not hardcode hub-only call. Full narrative calls (e.g. Jonah flee) may stub in this epic; charge vs active-gate separation must not be painted into a single field.
- **C9 — Plane vs adventure motion:** Overworld and towns use top-down plane walk (R4). Do not turn adventure chapters into top-down RPGs in this epic; side-scroller adventure identity stays with sibling/core-loop direction.

## Done when

- Playable overworld boots as the front door (or immediate post-stub-call landing): **top-down** map reads as a map; **Joppa** and **Jerusalem** are distinctly named and relatively placed; player can walk the plane between them in eight directions (WASD), enter each **top-down** town, and return to the overworld; upper-left gate arrow shows on overworld and hides in town.
- A reusable authored hub/town pattern (parameterized by town id; not Jonah-narrative-hardcoded) supports top-down explore, at least one NPC conversation tree, one odd-job (start / soft-fail-cancel-abandon / complete once), one upgrade touchpoint that changes durable state once (empty/maxed still cancel/leave-able), and clear leave back to overworld (and onward adventure exit or end/continue when applicable).
- Overworld arrival and hub entry auto-save via quit/autosave path; quit-and-resume returns free explore in the saved scene with mid-interaction canceled.
- Town poke never gates overworld return or story onward; full optional poke fits minutes; map scale remains explicitly calibration (playtest), not frozen as “final geography.”

## Boundaries

- Not full Jonah narrative beats (sibling epic)—stub call lines OK.
- Not map-demon spice loop / farm encounters as a Done when goal (deferred; may reuse core-loop combat later).
- Not prophet select screen, multi-prophet roster, cross-prophet meta-memory, or unlock ladders (vision recorded on initiative; out of this epic’s Done when).
- Not anti-tarry forcing functions (deferred).
- Not chapter start/clear autosave (Jonah).
- Not procedural generation inside towns (authored encampments; procedural side-scrolling belongs to adventure chapters).
- Not inventing novel guidance UX before shipping the upper-left arrow presenter.
- Hints and easter eggs are light flavor—not goals beyond what’s needed for town feel.
- Must not change: fun-first / stress-free gates; innocents unharmable; no karma meter.

## References

- parent — `_bmad-output/initiative-the-prophets/initiative-the-prophets.md`, Requirements R2 R4 R7
- after — epic-godot-core-loop (id 1), closed 2026-12-01
- retro — `_bmad-output/initiative-the-prophets/tickets/epic-godot-core-loop/epic-godot-core-loop-retrospective.md` (procedural side-scroller direction)
- elicitation — `_bmad-output/initiative-the-prophets/elicitation-hub-town-spec/elicitation-hub-town-spec.md` (rounds 1–3; town poke rules still apply inside towns)
- party — `_bmad-output/party-mode/memories/installed/memory.md` (2026-12-01 overworld decisions)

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
- Decision: 2026-12-01 — **REPLAN:** Epic bent to overworld spine (title → Overworld and hub towns). Story 1 promoted to walk overworld + enter/exit Joppa and Jerusalem; town poke stories 2–4 follow. Prior story 1 build (hub as `main_scene`) renegotiated—hub scene reused as town destination; boot/front door becomes overworld. Covers parent R7. Map demons, multi-prophet select, forcing functions deferred.
- Assumption: Existing hub scene + adventure stub remain reusable assets under town ids `joppa` / `jerusalem`.
- Decision: 2026-12-02 — **REPLAN:** Overworld and hub towns must be true top-down 2D maps (FF / Shining Force weight), not side-strip left/right+jump. Stories 2.1–2.4 stay as travel/poke scaffolding in review; new story owns the map-plane conversion before epic Done when. Adventure chapters remain side-scroller (C4/C9).
- Decision: 2026-12-02 — Map/town walk is **eight-direction** with standard **WASD**.
- Open question: Jumping on overworld (and towns)—keep, remove, or adventure-only; undecided (builder may stub either way behind a clear toggle until settled).
- Source conflict: Current overworld/town builds and story-1 plan used side-scroller L/R+jump — superseded for Done when by R4 / 2026-12-02 replan; fix via story 5, do not rewrite frozen 2.1–2.4 plans.
- Decision: 2026-12-02 — The user playtested stories 2.1–2.5 ("so far, so good"). Placeholder art and the two-town calibration map stay as this epic's Done when. The real geography moves to epic-near-east-map, and the art pass to epic-art-standards.
