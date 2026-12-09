---
baseline_commit: ea46a51
---

# Story 2.2: Optional aid and remembered reply

Status: review

## Story

As a child in Gath-hepher after the call,
I want to be able to help a stuck sheep for a short moment, or ignore it,
so that the optional aid rewards me with a keepsake without costing me any route, story, or objective, and the neighbour still remembers how I answered the call.

## Acceptance Criteria

1. **E2-S02-AC01:** Given the animal interaction, when it is completed or ignored, then the child loses no route, story, or objective access (the west gate, Joppa departure, and Chapter clear all still work).
2. **E2-S02-AC02:** Given either initial reply, when the player later meets the neighbour again, then the line reflects Reply Memory without changing the route or outcome.

### Story-specific criteria

3. The aid is one sub-minute interaction: a scripted Story Scene, no waits, a short walk to the sheep.
4. The aid commits only when its Story Scene finishes. Abort or Continue mid-aid commits no reward and no flag.
5. Completing the aid grants exactly one finite trophy (`jonah-sheep-aid-trophy`), within the two-per-chapter reward ceiling. Replaying the aid never grants it twice and never replays the scene.
6. The sheep is inert before the call. The call auto-starts on town entry (story 2.1), so the aid is offered only after `heard_call`, the same gate as the neighbour.

## Tasks / Subtasks

- [x] Add the `gath_hepher_sheep_aid` Story Scene (`scripts/data/scenes/gath_hepher_sheep_aid.json`) and register it in `SceneCatalog`
- [x] Add the Jonah trophy `jonah-sheep-aid-trophy` to `ItemRegistry`
- [x] Let the Story Scene runner grant a finish reward (`on_finish.reward`), committed with the other finish state
- [x] Add `StuckSheep` actor (`scripts/actors/stuck_animal.gd`) and place it in `scenes/campaigns/jonah/gath_hepher.tscn`
- [x] Wire `gath_hepher_hub.gd` to play the aid only after `heard_call` and only once
- [x] Add `tests/test_gath_hepher_aid.gd` and register it in `tests/run_tests.gd`
- [x] Run the full suite

## Dev Notes

### Authority and the gap

The prototype (`5bbaa74`) has **no animal aid in Gath-hepher**. Its `jonah_call.json` and neighbour dialogue contain no animal interaction; the sheep appears only in the UX mockup (`ux-epic-jonah-call/mockups/call-scene.html`) and in the combat-era `innocent.tscn`.

The aid is therefore built from the repo's narrative design (`_bmad-output/narrative-design.md`, "Local Animal" and optional aid rules): a harmless, skippable, one-sub-minute aid with a finite reward. It is flagged here as a **non-prototype beat**. The reward choice (one trophy on the existing HUD counter) was approved by the user.

### Timing decision

The narrative design places the aid "before or while the player explores", but the prototype auto-starts the call on town entry (`START_DELAY` 0.8 s). The aid is therefore offered only after `heard_call`, the same gate as the neighbour. This keeps the call undisturbed and the route unchanged.

### Reply memory (AC02)

Story 2.1 already stores `call_reply` (`enemies` | `silent`) and makes the neighbour's `text_by_reply` read it. This story does not change that. It adds a regression test that the neighbour line still reflects the reply after the aid, and that the aid does not alter `reply_memory`.

### Reuse

- `StorySceneRunner` step kinds: `say`, `face`, `walk`, `emote`. No new kinds.
- Commit path: `_commit_finish_state` in the runner, with `on_finish.reward` added alongside `narrative_charge`, `active_gate`, and `clear_chapter`.
- Trophy save validation: `SaveSchema` accepts any `ItemRegistry` item of kind `trophy`, so no schema change.
- Sheep art: `assets/golden/selected/cast32_v2_option2/animal_sheep.png` (32×32, already in the repo).

### Constraints

- The sheep never blocks the west-gate route; it stands south of the path.
- The aid does not change `heard_call`, `active_gate`, `narrative_charge`, or `chapter`.

## Dev Agent Record

### Agent Model Used

Composer (Grok Build agent router)

### Completion Notes List

- Sheep aid added as a non-prototype beat, flagged above.
- Reward granted only on scene finish; abort commits nothing.

### File List

- `scripts/data/scenes/gath_hepher_sheep_aid.json` (new)
- `scripts/dialogue/scene_catalog.gd`
- `scripts/dialogue/story_scene_runner.gd`
- `scripts/data/item_registry.gd`
- `scripts/actors/stuck_animal.gd` (new)
- `scenes/campaigns/jonah/gath_hepher.tscn`
- `scripts/campaigns/jonah/gath_hepher_hub.gd`
- `tests/test_gath_hepher_aid.gd` (new)
- `tests/run_tests.gd`

### Change Log

- 2026-12-09: Story 2.2 implemented: optional sheep aid (non-prototype beat) and reply-memory regression.
