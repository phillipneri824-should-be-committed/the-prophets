---
epic: epic-godot-core-loop
date: 2026-12-01
verdict: accepted
criteria: declared
headless: false
---

# Retrospective — Godot core loop

## Epic summary

- **Epic:** [Godot core loop](epic-godot-core-loop.md) (`epic-godot-core-loop`)
- **Tickets (all `done`):**
  - `1.1` Launch and traverse the Windows Godot shell
  - `1.2` Soft-fail and continue from named slots
  - `1.3` Fight only clearly supernatural demons
- **Pending / still-built:** none
- **Going-in focus (user):** Sample shell is enough as a game-loop demo; do not over-weight polish. Going forward, avoid locking identity to exclusive fixed platformer levels — explore a **procedural side-scroller with platforming elements** as significant gameplay.

### Diff ranges (from plan `baseline_revision`)

| Ticket | Range | Notes |
|--------|-------|--------|
| 1.1 | `413a6f69..c57a1c7b` | 4 commits; feat Godot shell + playtest mark |
| 1.2 | `c57a1c7b..4c88bd28` | 5 commits (1 merge PR #1); soft-fail/saves + handoff |
| 1.3 | `4c88bd28..HEAD` (`0fad89f`) | 2 commits; combat + UIDs |

`git_evidence.py` run with Git on `PATH` (script failed without it — WinError 2).

### Evidence inventory

| Artifact | Status |
|----------|--------|
| Epic file Requirements / Done when | Present (declared criteria) |
| Story files + plans (1.1–1.3) | Present; all `status: done` |
| Companions / run folders in epic | None |
| Previous epic retro | None (first epic in initiative) |
| Session logs | Absent → process-lesson analysis narrowed |
| Diff-scope `bmad-review` | **Narrowed:** inline ticket-boundary + architecture read only (hobby stakes; user asked for clean closeout) |

## Findings

### Spec-to-implementation reconciliation

1. **Done when met** — Windows Godot project under `game/`; soft-fail + named slots; demon-only lasting harm with innocent bounce. Sources: epic Done when; plans 1.1–1.3 Verification; user playtest 2026-12-01; smokes exit 0 (below). **Disposition:** accept as-is.
2. **R1 puzzles / chapter-cap bosses not in this epic** — Epic Assumption explicitly defers them to Jonah. Source: [epic-godot-core-loop.md](epic-godot-core-loop.md) Notes Assumption. **Disposition:** accept as-is (deferred by spec).
3. **Hub-entry / chapter start-clear autosave triggers deferred** — Same Assumption; SaveGame covers quit + named slots only. Source: epic Notes; `game/scripts/save_game.gd`. **Disposition:** accept as-is (lands with hub/Jonah).

### Architecture delta / pattern (procedural readiness)

4. **Hand-authored sample geometry is the level** — `game/scenes/sample_space.tscn` hard-codes `GroundStart`, `PlatformA`–`E`, landmarks, FailPit, CheckpointMid (~207 lines). No chunk/generator API. Source: scene nodes; `sample_space.gd` only initializes start checkpoint. **Disposition:** accept as-is for this epic’s proving shell; **process lesson** for later work — do not treat this scene’s fixed strip as the long-term level architecture.
5. **Systems stay mostly scene-agnostic** — Player move/jump/attack, SaveGame autoload, checkpoint/fail volumes, demon/innocent hit APIs do not encode the A→E platform ladder. Source: `player.gd`, `save_game.gd`, `checkpoint.gd`, `fail_volume.gd`, `demon.gd`, `innocent.gd`. **Disposition:** accept as-is — good substrate for later procedural or authored levels.
6. **Initiative wording leans “platform levels”** — Initiative vision: “hubs, platform levels, puzzle dungeons…” ([initiative-the-prophets.md](../../initiative-the-prophets.md) L18); brief similarly names side-scrolling levels. Neither forbids procedural generation; neither names it. **Disposition:** defer to hub/Jonah refine — capture “procedural side-scroller with platforming elements” as product direction so stories don’t overfit exclusive hand-placed platform courses.

### Duplication / god-class

7. **Three smoke scripts share SceneTree bootstrap patterns** — `smoke_verify.gd`, `smoke_verify_saves.gd`, `smoke_verify_combat.gd` (largest ~174 LOC). Source: `game/scripts/smoke_verify*.gd`. **Disposition:** accept as-is (hobby; not blocking).
8. **No god-class growth** — Largest gameplay scripts ~96–114 LOC (`player.gd`, `save_game.gd`, `pause_menu.gd`). Source: line counts 2026-12-01. **Disposition:** accept as-is.

### Diff-scope (narrowed inline)

9. **Ticket seams OK** — Soft-fail/combat layered onto same sample space without removing traversal; combat cancel-on-soft-fail patched in 1.3 review. Source: plans’ Review Triage Logs; `player.gd` `_cancel_attack` / `soft_fail_respawn`. **Disposition:** accept as-is.

## Behavior verification

- **Headless (2026-12-01):** `smoke_verify.gd`, `smoke_verify_saves.gd`, `smoke_verify_combat.gd` — all exit 0 (saves smoke still emits expected out-of-range slot error then OK).
- **Human playtest:** User reported story 3 playtest good (2026-12-01); traversal/soft-fail from prior stories already accepted.
- **Not re-exercised in this retro session:** Full manual Esc pause UI / quit autosave walkthrough (covered by prior story 2 playtest + smoke).

## Previous-retro follow-through

No previous epic retrospective file in this initiative — nothing to follow through on.

## Action items

| # | Item | Owner | Kind |
|---|------|-------|------|
| A1 | When refining **Hub town** / **Jonah**, treat adventure traversal as **procedural side-scroller with platforming elements** (significant gameplay), not “exclusive fixed platformer course only”; keep sample_space as demo shell, not the level-architecture contract | Sofia (refine) / John if product wording needs initiative touch | Process / product direction |
| A2 | Close epic `epic-godot-core-loop` after this retro is accepted (Sofia) | Sofia + user confirm | Closeout |
| A3 | Optional later: shared smoke SceneTree helper if more smokes accumulate | Dev when it hurts | Defer |

No fix-now code remediations proposed.

## Decision records

None proposed for ADR files: hobby-stakes decisions (project under `game/`, GDScript, hand sample shell, innocents rule) already live in epic/plan frozen blocks; no hard-to-reverse system-wide trade-off lacking a record beyond those.

## Acceptance verdict

**accepted** (declared criteria).

Evidence:
- All three tickets `done`; `pending_tickets` empty.
- Epic Done when items demonstrated by smokes + user playtest.
- Deferred R1 puzzle/boss and hub/chapter autosave triggers match epic Assumption (not gaps).
- Open forward direction (procedural side-scroller) tracked as A1, not a failed Done when.

## Open questions

1. ~~Should “procedural side-scroller…” go in initiative/brief vs hub/Jonah notes?~~ **Answered 2026-12-01: both.**
2. First procedural slice: Jonah chapter strip, hub approaches, or a throwaway prototype epic? (Still open for Jonah refine.)

## Going-in concerns (user)

- Core loop demo is sufficient; do not over-weight polish of the sample shell.
- Going forward: do not treat fixed “platformer-only” as exclusive identity — explore a **procedural side-scroller with platforming elements** as a significant part of gameplay.
