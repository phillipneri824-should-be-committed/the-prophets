---
title: 'Launch and traverse the Windows Godot shell'
type: feature
ticket: '1'
created: '2026-11-30'
status: built
baseline_revision: '413a6f690bf8f19dc5373558797faad8aca49791'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: ["quick"]
review_loop_iteration: 0
context: []
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** The repo has no Godot project yet, so there is nothing a playtester can launch or walk through on Windows.

**Approach:** Add a Godot 4 Windows-first project under `game/` with a sample 2D traversal space and a controllable player so a playtester can run a playable window and traverse start → end landmark; leave soft-fail, saves, and combat to later stories.

## Boundaries & Constraints

**Always:**
- Godot 4 project targeting Windows desktop first
- Portable habits (no Windows-only hardwiring that blocks later web/mobile)
- Sample space proves traversal only
- Keep later stories able to attach soft-fail, saves, and combat on the same playable space
- **Decision:** Project lives under `game/` (`game/project.godot`).
- **Decision:** Verify with Godot **4.7.2 stable mono** at `C:\Godot_v4.7.2-stable_mono_win64\` (`Godot_v4.7.2-stable_mono_win64.exe` / `_console.exe`). Game scripts stay GDScript unless a later decision requires C#.
- **Decision (approval):** Vertical scrolling is also allowable — sample space / camera may scroll horizontally and/or vertically; not locked to horizontal-only side-scroll.

**Never:**
- Soft-fail / checkpoints / save slots (story Soft-fail and continue from named slots, ref 1.2)
- Combat, demons, innocents (story Fight only clearly supernatural demons, ref 1.3)
- Hub town layout, Jonah chapter content, multi-platform shipping pass
- Combat RPG depth, puzzle content, chapter-cap bosses

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Launch playable | Windows Godot 4 project run or exported | Playable window opens at sample space start | Fail loudly if main scene missing |
| Traverse | Movement controls while running | Player moves start → end landmark | Solid ground/platforms; no fall-through voids required beyond a simple floor |
| Editor not only path | Export preset or documented non-editor launch | Playable without exclusive dependence on editor UI | Document required Godot/export templates if export unavailable |

</frozen-after-approval>

## Code Map

- _(greenfield)_ — No `project.godot`, `*.tscn`, or `*.gd` in the repo today
- `README.md` — Two-line stub; update with how to open/run the Godot project
- _(new)_ root `.gitignore` — Ignore Godot `.godot/`, import caches, and local export output
- _(new)_ `game/project.godot` — Godot 4 config: main scene, Compatibility renderer preference for later ports, Windows desktop focus
- _(new)_ `game/scenes/sample_space.tscn` — Sample 2D level: start spawn, platforms/floor, clear end landmark; camera may scroll H and/or V
- _(new)_ `game/scenes/player.tscn` + `game/scripts/player.gd` — Controllable 2D character (move + jump)
- _(new)_ `game/export_presets.cfg` — Windows desktop export preset so editor is not the only play path
- `_bmad-output/initiative-the-prophets/tickets/epic-godot-core-loop/tickets/story-launch-and-traverse-the-windows-godot-shell.md` — Acceptance criteria authority (do not edit ticket)
- Later stories 1.2 / 1.3 — Will extend this sample space; do not implement their features here

## Tasks & Acceptance

**Execution:**
- [x] `game/project.godot` -- Create Godot 4 project with main scene and portable renderer defaults -- Windows-first shell with later-port habits
- [x] `game/scenes/player.tscn` + `game/scripts/player.gd` -- Add 2D player with left/right move and jump -- Traversal verb
- [x] `game/scenes/sample_space.tscn` -- Build sample 2D space (H and/or V scroll OK) with start spawn and visible end landmark -- Walkable proving ground
- [x] `game/export_presets.cfg` -- Add Windows desktop export preset -- Non-editor play path
- [x] `.gitignore` -- Ignore `.godot/`, import caches, local exports -- Keep repo clean
- [x] `README.md` -- Document open-in-Godot and run/export steps for Windows -- Playtester can follow without hunting
- [x] `game/scripts/smoke_verify.gd` -- Headless smoke covering launch + H/V traverse setup -- Matrix coverage without templates

**Acceptance Criteria:**
- Given the project is opened or exported for Windows desktop, when a playtester launches it on the development Windows machine, then a playable window starts without requiring the editor as the only way to play, and the project is structured so later web/mobile export is not blocked by Windows-only hardwiring
- Given the playable window is running at the sample space start, when the playtester uses the movement controls, then the player character moves through the sample space from start toward a clear end landmark, and the space is traversable without combat or puzzle content

## Implementation Notes

- 2026-11-30: Implemented `game/` Godot 4.7 shell with sample space (START→END, platforms climb for vertical camera travel), player move/jump, Windows Desktop export preset, `.gitignore`, README.
- Headless `--quit-after 1` exit 0. `smoke_verify.gd` exit 0 (scene load, landmarks H/V, player movable, Camera2D present).
- Windows export not run end-to-end: mono 4.7.2 export templates missing on machine; README documents install path. CLI `--path game` is the non-editor play path until templates land.
- Local `game/.godot/` generated by Godot (gitignored).
- 2026-11-30 review patch: lowered platform steps for reachable jumps; END at y=340; backdrop extended upward; smoke drives `move_right` via InputMap and physics frames.

## Plan Change Log

## Review Triage Log

- 2026-11-30 quick: high=0 medium=2 low=3 false=2 maybe-false=0
- medium | patch | `sample_space` platforms vs jump physics — peak jump ~90px; PlatformA top ~108px above floor; climb to END unreachable; vertical-scroll proof blocked. Grouped with backdrop too short for climb heights.
- medium | patch | `smoke_verify.gd` does not drive input actions / physics move; weak `_physics_process` check; matrix “Traverse” only layout-proven.
- low | patch | README expects exact `smoke_verify: OK` but script prints longer string.
- low | rejected | Missing final newlines on several files — unlikely everyday harm; not worth churn beyond files we already touch.
- false | rejected | No AGENTS.md/CLAUDE.md — absence is not a defect in the change.
- false | rejected | `has_method("_physics_process")` alone as a “bug” — weak assertion, not a runtime player defect; folded into smoke patch instead.

## Design Notes

- Sample space is a short 2D strip with both horizontal travel and enough vertical extent that the camera scrolls vertically as well as horizontally (approval: vertical scrolling allowable); placeholders (ColorRect / simple sprites) are enough — no art pass.
- Prefer Godot **Compatibility** renderer in project settings as the portable default; avoid embedding OS-specific paths in scripts.
- Player: `CharacterBody2D` with move left/right + jump; input map names like `move_left` / `move_right` / `jump` (keyboard defaults). Camera follows player on both axes.
- End landmark: large labeled marker or distinct colored prop the player can reach by walking/jumping — not a gated puzzle.
- Soft-fail volumes, save UI, and combat targets must not appear in this story’s scenes.

## Verification

**Commands:**
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless --quit-after 1` -- expected: exits 0; project loads without parse errors
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify.gd` -- expected: exits 0; prints smoke_verify OK (launch + H/V landmarks + player move)
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game` -- expected: playable window (manual traverse)
- When export templates available: export Windows desktop from the preset -- expected: runnable `.exe` or document missing templates

**Manual checks (if no CLI):**
- Open `game/` in Godot 4.7.2 editor → Run main scene → window opens at start
- Move to the end landmark with keyboard controls
- Confirm Export → Windows Desktop preset exists and can produce a build (or document missing templates)
