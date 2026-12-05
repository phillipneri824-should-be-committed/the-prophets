---
title: "Board the ship at Joppa"
type: feature
ticket: '1'
created: '2026-12-04'
status: built
baseline_revision: 'de0e252c24858113bd7001a0814867ff819aa8cd'
route: full
route_source: pinned
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
  - '{project-root}/_bmad-output/initiative-the-prophets/tickets/epic-jonah-storm/tickets/story-board-the-ship-at-joppa.md'
  - '{project-root}/_bmad-output/initiative-the-prophets/tickets/epic-jonah-storm/ux-epic-jonah-storm/EXPERIENCE.md'
  - '{project-root}/_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/DESIGN.md'
---

<frozen-after-approval reason="human-owned intent - do not modify unless human renegotiates">

## Intent

**Problem:** After the call, Joppa has no ship boarding scene, no transition into Jonah's ship chapter, and no Continue-safe dock-to-deck hand-off.

**Approach:** Add a cleared-call-gated sailor scene at Joppa using the existing story director, make every reply lead to the same boarding result, persist the ship chapter in a replayable Continue hand-off, then open a new bare side-scrolling deck.

## Boundaries & Constraints

**Always:**
- All seven story ACs hold: no pre-clear start; the sailor and three replies use existing in-world bubbles; Jonah is locked; Esc pauses without advancing.
- Boarding advances campaign chapter `ship_and_storm`, uses Continue label "Jonah · The ship", and survives an incomplete hand-off by replaying the dock talk from its start.
- A save failure emits the existing "Couldn't save" note and never prevents entry to the deck.
- Existing call, town, dialogue, save, story-scene, and side-scroller behavior remains green.

**Never:**
- Change the call scene, its stored reply, Joppa's shops/odd job/upgrade/overworld route, or clear-save behavior.
- Build story 7.2's safe footings/deck crossing, 7.3/7.5 hazards or combat, 7.4 overboard, or 7.6 fish.
- Add a second conversation UI or change the established dialogue visuals.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Arrive early | Joppa, call not cleared | Boarding scene does not start; existing town route remains usable | No warning |
| Board | Call cleared, reach ship | Locked sailor line, then three reply choices; Jonah's bubble shows chosen reply | None |
| Any reply | One of all three choices | Same ship chapter, dock-to-deck transition, no route/story-ending branch | No choice leaks from abandoned scene |
| Quit before deck safe footing | Continue save exists during hand-off | Chapter label is "Jonah · The ship"; Continue reloads Joppa and replays dock talk from step one | Partial reply is discarded |
| Pause | Esc during any dock step | Pause freezes the step; resume preserves position and state | No advance or abort |
| Save write fails | Boarding hand-off save returns false | "Couldn't save" appears and bare deck remains playable | Log save failure explicitly |

</frozen-after-approval>

## Code Map

- `game/scripts/story_scene.gd` -- reuse `play()`, `abort()`, `ask`/reply commit, pause-aware steps and lock semantics. Do not alter call data.
- `game/scripts/story_trigger.gd` -- follow its `should_play` and payload replay pattern; adapt or wrap it for a dock entry trigger rather than automatic town-entry play.
- `game/scripts/campaign.gd` -- change only the `ship_and_storm` display name to "The ship"; labels already flow through `SaveGame.campaign_label()`.
- `game/scenes/hub_town.tscn` / `game/scenes/town_joppa.tscn` -- shared generic portal sits at the town's adventure edge; add story-specific Joppa dock hosting without changing town economy or map exits.
- `game/scripts/save_game.gd` -- reuse nonfatal `autosave()`, `save_noted`, campaign setters and payload application; hand-off save must capture replayable Joppa state while naming the new chapter.
- `game/scripts/adventure_stub.gd` / `game/scenes/adventure_stub.tscn` -- reference side-scroller/player setup; create the bare ship deck separately rather than retask the generic stub.
- `game/scripts/smoke_verify_story_scene.gd` and README smoke scripts -- preserve generic story guarantees and borrow their test helpers.

## Tasks & Acceptance

**Execution:**
- [x] `game/data/scenes/jonah_boarding.json` (new) -- encode the sailor line and all three Jonah replies with one converging end.
- [x] `game/scripts/boarding_trigger.gd` (new), `game/scenes/town_joppa.tscn` -- start only after `the_call` is cleared, when Jonah reaches the ship; on payload/Continue abort and replay; after finish lock in ship chapter, save the replayable hand-off, report failure, and transition to the deck.
- [x] `game/scripts/campaign.gd` -- rename the ship chapter label to "The ship".
- [x] `game/scenes/ship_deck.tscn` (new) and a deck controller as needed -- bare playable side-scrolling deck with existing player/pause/save-note pieces.
- [x] `game/scripts/smoke_verify_boarding.gd` (new) -- cover the three replies, pre-clear gate, locks/replay/no partial choice, Continue label and dock replay, pause, failed save, and deck arrival.
- [x] `README.md` -- document the boarding smoke command.

**Acceptance Criteria:**
- Given a cleared call, when Jonah reaches the Joppa ship and finishes each reply separately, then Jonah boards, enters a bare deck, and all routes store `ship_and_storm`.
- Given boarding is unfinished or a save fails, when Continue/replay or play resumes, then the chapter label is "Jonah · The ship", the dock scene resets safely, or the failed save does not block the deck.
- Given existing regression suites, when run after this change, then each remains green.

## Implementation Notes

- Implemented the replay-safe hand-off as a ship-chapter autosave captured in Joppa before `boarding_committed` is set in memory; window-close autosaves remain suppressed until story 7.2.
- Review patch: each remembered dock reply now has a matching Jonah `say` step before transition, and the focused smoke verifies both the displayed reply and partial-replay rollback.

## Plan Change Log

## Review Triage Log

Pass 1 (quick; lens: quick). Verdicts: high 0, medium 1, low 0, false 1, maybe-false 0. Routes: patch 1, reject 1.

| # | Lens | Finding | Verdict | Route | Evidence |
|---|------|---------|---------|-------|----------|
| 1 | quick | The chosen dock reply closes its reply list without appearing in Jonah's speaker bubble | medium | patch | `StoryScene._ask()` closes the dialogue on `END_ID`, and the next action is the deck transition; no later `say` step renders the selected text. Add a remembered choice followed by a reply-dependent Jonah line and verify each line before transition |
| 2 | quick | Payload replay can leave an unfinished dock scene aborted when Jonah is away from the trigger | false | reject | Every ship-chapter save with `boarding_committed` unset is the hand-off autosave captured before transition, while Jonah is still inside the Joppa trigger. A completed in-memory handoff sets the flag, and deck/slot saves carry it; therefore the cited payload state cannot restore away from the dock and then expect replay |

## Design Notes

Keep continuation state as an explicit hand-off marker: the successful autosave is a ship-chapter save whose scene context still reopens Joppa and whose trigger has not committed boarding. This matches the contract's "before first safe footing" replay without teaching future deck checkpoints about the dock.

## Verification

**Commands:**
- Godot console `-s res://scripts/smoke_verify_boarding.gd` -- expected `smoke_verify_boarding: OK`, exit 0.
- Run every `README.md` smoke suite, especially `smoke_verify_story_scene.gd`, `smoke_verify_run_for_joppa.gd`, `smoke_verify_saves.gd`, `smoke_verify_title.gd`, `smoke_verify_hub.gd`, `smoke_verify_dialogue.gd`, and `smoke_verify_top_down.gd` -- each prints `OK`, exit 0.

