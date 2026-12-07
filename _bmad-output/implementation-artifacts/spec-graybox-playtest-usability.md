---
title: 'Graybox Playtest Usability'
type: 'bugfix'
created: '2026-12-06'
status: 'done'
baseline_commit: 'd5d0359c47d5e784705a252d684e909616f66a07'
context:
  - '{project-root}/_bmad-output/implementation-artifacts/spec-graybox-systems-proving-loop.md'
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** The first manual playtest reported that the title menu accepts no keyboard input, arrow keys did not behave like WASD, the console executable stole focus during the side-scroll transition, and the arena lacked enough in-game direction to explain what to do.

**Approach:** Make the title flow keyboard-selectable, harden movement-input equivalence with runtime assertions, use Godot's GUI executable for play sessions, add explicit arena guidance without changing movement physics, and retest the existing proving loop.

## Boundaries & Constraints

**Always:**
- The title menu grants keyboard focus immediately and supports arrow selection plus Enter/Space activation.
- WASD and arrow keys activate the same movement actions in both gameplay planes.
- Manual launch instructions use the standard GUI executable, never the console build.
- Arena guidance tells the player the immediate objective and relevant controls without requiring README knowledge.
- Preserve the approved 640 x 360 viewport, 32-unit world, movement dials, save behavior, and scene geometry.

**Ask First:**
- Any change to movement speed, jump arc, attack timing, viewport, world-unit policy, or save semantics.

**Never:**
- Hide, suppress, or redirect runtime errors to make the console problem disappear.
- Reimplement prototype input behavior or import prototype assets.
- Expand into final Jonah content or visual polish.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Title keyboard start | Press arrows, Enter, or Space at title | Focus is visible, selection changes among enabled choices, and the focused action runs | If Continue is disabled, only New Game participates in navigation |
| Top-down movement | Press A, D, W, or S; then the corresponding arrow | The same action and normalized movement direction is produced | Test reports the exact missing binding |
| Side-scroll movement | Press A/D or left/right | Identical horizontal motion occurs in the arena | Jump, attack, and other actions remain independent |
| Arena arrival | Enter through the town gate | A clear objective and control hint is visible immediately | Guidance does not intercept input or pause gameplay |
| Manual launch | Follow documented launch instructions | Game window opens without a foreground console stealing focus | Headless tests still use the console executable |

</frozen-after-approval>

## Code Map

- `project.godot` -- keyboard action definitions and Godot-normalized project configuration.
- `scripts/ui/title_screen.gd` -- keyboard focus, menu selection, and activation.
- `scenes/graybox/side_scroll_arena.tscn` -- side-scroll arrival guidance.
- `tests/test_project_contract.gd` -- runtime input and project-contract regression checks.
- `README.md` -- manual GUI launch and headless test commands.

## Tasks & Acceptance

**Execution:**
- [x] `project.godot` -- Make every directional action explicitly and equivalently bind WASD plus arrows after Godot 4.7 normalization.
- [x] `scripts/ui/title_screen.gd` -- Give New Game initial focus and support arrow selection plus Enter/Space activation among enabled choices.
- [x] `scenes/graybox/side_scroll_arena.tscn` -- Add a persistent, readable objective/control hint at arrival.
- [x] `tests/test_project_contract.gd` -- Assert both key families and injected arrow-key events activate each movement action.
- [x] `README.md` -- Document GUI-executable launch for manual play and console executable only for headless verification.

**Acceptance Criteria:**
- Given the title screen, when no mouse is used, then arrow keys select an enabled action and Enter/Space activates it.
- Given either gameplay plane, when each arrow key is injected, then the matching movement action has the same strength as its WASD equivalent.
- Given the arena arrival, when the player regains control, then the visible instructions explain movement, attack, checkpoint, gap, and town exit.
- Given the documented Windows launch command, when Godot starts, then no console window competes with the game for focus.
- Given the full existing graybox suite, when run after the fix, then all prior and new regression tests pass.

## Spec Change Log

- 2026-12-06: Implemented and verified keyboard title navigation, normalized directional mappings, persistent arena guidance, input regression coverage, and GUI/console launch documentation. Godot 4.7.2 GUI smoke and headless project import passed; full headless suite passed 20/20.
- 2026-12-06: Review strengthened input tests to require nonzero full-strength activation and dispatch title keys through Godot's real GUI pipeline; suite remains 20/20.
- 2026-12-06: Manual retest exposed a late autosave signal reaching the detached outgoing HUD. HUD teardown now disconnects global signals and ignores tree-dependent messages while detached; lifecycle regression passes and suite is 21/21.
- 2026-12-06: User preferred F over J for attack. Replaced J with F in the binding, all player-facing guidance, control documentation, and regression checks.

## Verification

**Commands:**
- `Godot_v4.7.2-stable_win64.exe --headless --path . --editor --quit` -- expected: project imports without script or scene errors.
- `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/run_tests.gd` -- expected: all tests pass, including arrow-key equivalence.

**Manual checks:**
- Launch with the GUI executable, select New Game using only arrow/Enter/Space, move with WASD and arrows in town, enter the arena, verify both key families still move, and confirm the game remains focused.

## Suggested Review Order

**Title-screen keyboard flow**

- Start here to verify immediate focus and keyboard activation behavior.
  [`title_screen.gd:9`](../../scripts/ui/title_screen.gd#L9)

- Review menu focus cycling and enabled-choice handling.
  [`title_screen.gd:64`](../../scripts/ui/title_screen.gd#L64)

**Movement input contract**

- Confirm each directional action maps the WASD and arrow families.
  [`project.godot:38`](../../project.godot#L38)

**Arena guidance**

- Verify the in-game objective and controls are visible without capturing input.
  [`side_scroll_arena.tscn:175`](../../scenes/graybox/side_scroll_arena.tscn#L175)

**Regression evidence**

- Review runtime strength checks for both input families.
  [`test_project_contract.gd:70`](../../tests/test_project_contract.gd#L70)

- Verify title behavior travels through Godot's actual GUI input pipeline.
  [`test_project_contract.gd:101`](../../tests/test_project_contract.gd#L101)

**Launch boundary**

- Confirm manual play uses GUI while automation uses console.
  [`README.md:45`](../../README.md#L45)
