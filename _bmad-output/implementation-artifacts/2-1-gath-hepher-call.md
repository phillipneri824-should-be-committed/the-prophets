---
baseline_commit: 5f009b4060aad6a586908ba6c95aa695f7c7b030
---

# Story 2.1: Gath-hepher call

Status: done

## Story

As a child starting the Jonah Campaign,
I want the prototype call scene to auto-play—neighbour greeting, heaven call, a short reply, and fleeing west—
so that Narrative Charge, Reply Memory, and the Joppa gate match the first-iteration beat without a false Nineveh-going choice or a physical God figure.

## Acceptance Criteria

1. **E2-S01-AC01:** Given a new Jonah Campaign, when Gath-hepher loads, then the prototype call Story Scene auto-starts after a short delay and reaches Joppa-gate guidance on the direct path.
2. **E2-S01-AC02:** Given the call scene, when heaven lines appear and dialogue is paused or advanced, then no physical God figure is shown, held keys advance at most one irreversible step, and Pause freezes without committing unfinished replies.

### Prototype-aligned criteria

3. New Jonah run opens at `site=gath_hepher`, `chapter=the_call`.
4. Call scene includes neighbour greeting inside the auto-started `jonah_call` script (not a separate required interact).
5. Heaven light/balloon presents the call; no avatar of God.
6. Ask step stores exactly one of `enemies` | `silent` into `call_reply` via `remember_reply`, committed only when the scene finishes.
7. After finish: Active Gate → Joppa; `narrative_charge=nineveh_warning`; `heard_call`; both replies flee west; neighbour reaction uses `text_by_reply`.
8. Unknown story scene IDs fail explicitly in development builds.
9. Abort / Continue mid-scene never commits a half-finished reply.

## Tasks / Subtasks

- [x] Register Jonah campaign
- [x] Durable story fields (`site`, `narrative_charge`, `visited_sites`, runtime `active_gate`)
- [x] Prototype `jonah_call` scene data (`enemies` / `silent`)
- [x] Step-based Story Scene runner (say/ask/face/emote/light/heaven/walk; commit on finish)
- [x] Gath-hepher auto-start + heaven balloon + walk/emote helpers + Joppa gate
- [x] Tests retargeted to prototype replies / abort safety / both-paths→Joppa

## Dev Notes

Authority: prototype `game/data/scenes/jonah_call.json` @ `5bbaa74`, not BMAD `reply.guard-duty` / `reply.run-away`.

Sprint change: `_bmad-output/planning-artifacts/sprint-change-proposal-2026-12-08-prototype-call.md`

## Dev Agent Record

### Agent Model Used

Composer (Grok Build agent router)

### Debug Log References

### Completion Notes List

- Restoring prototype call flow: auto-start, heaven balloon, `call_reply` enemies/silent, walk west, neighbour reaction, Joppa gate.

### File List

- `scripts/data/scenes/jonah_call.json`
- `scripts/dialogue/scene_catalog.gd`
- `scripts/dialogue/story_scene_runner.gd`
- `scripts/presentation/heaven_balloon.gd`
- `scripts/presentation/emote_chip.gd`
- `scenes/ui/story_scene_runner.tscn`
- `scenes/ui/emote_chip.tscn`
- `scripts/campaigns/jonah/gath_hepher_hub.gd`
- `scripts/actors/top_down_player.gd`
- `scripts/actors/story_interactable.gd`
- `scripts/actors/call_marker.gd`
- `scripts/data/campaign_registry.gd`
- `scripts/graybox_config.gd`
- `scenes/campaigns/jonah/gath_hepher.tscn`
- `tests/test_gath_hepher_call.gd`
- narrative package + sprint-change proposal

### Change Log

- 2026-12-08: Course-correct Story 2.1 to prototype Gath-hepher call.
