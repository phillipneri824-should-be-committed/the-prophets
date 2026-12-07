# The Prophets

Fresh implementation of *The Prophets*, based on the approved
[next-iteration seed](docs/next-iteration-seed.md).

## Reset baseline

The previous implementation is preserved by the `prototype` release/tag and
the `archive/prototype-main` and `archive/prototype-develop` branches. This
history starts from a clean application baseline and does not carry forward
the prototype's 16px scene geometry, collision data, or generated resources.

## BMad

This repository uses project-local BMad **6.12.4** with:

- BMad Core
- BMad Method
- Creative Innovation Suite
- Test Architect
- BMad Game Dev Studio

The initial target is GitHub Copilot. BMad configuration and generated planning
artifacts remain repository-local under `_bmad/` and `_bmad-output/`.

## Graybox systems proving loop

The current application is a dependency-free Godot 4.7.2 GDScript graybox
that proves the clean 32px systems baseline. It starts at a title screen,
enters a 640 × 360 top-down town, transitions into a side-scroll arena, and
returns in the other direction. Every visual is temporary `ColorRect`
geometry.

### Prerequisite and launch

- Install Godot **4.7.2** (the standard or .NET-capable desktop editor is
  sufficient; the project itself uses GDScript only).
- Add `godot` to `PATH`, or substitute the Godot 4.7.2 executable in the
  commands below.

```powershell
godot --editor --path .
```

For manual play, launch with the standard **GUI executable**. On Windows, if the
4.7.2 distribution was extracted to the default download location, run:

```powershell
& "$HOME\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe" --path .
```

Use the non-console `Godot_v4.7.2-stable_win64.exe`, not
`Godot_v4.7.2-stable_win64_console.exe`, so a foreground console cannot steal
focus from the game window. You can also press **Run Project** in the editor.

The project runs through the GL Compatibility renderer with a 640 × 360
logical viewport, integer window scaling, nearest-neighbor filtering, and
pixel-snapped 2D transforms.

### Proving-loop controls

- **WASD / arrows:** move
- **E:** interact
- **Z / F:** attack (the innocent only reacts; only the demon takes damage)
- **Space:** jump in the side-scroll arena
- **Escape:** pause/resume
- **M:** show/close the town map (no fast travel)

Walk east in the top-down town to enter the arena. Cross the arena checkpoint,
attack the purple demon, and jump the marked gap to reach the town return
gate. Falling into the gap eventually reaches zero HP and reloads the last
checkpoint with full HP and fresh transient challenge state.

### Named slots and saving

The title screen provides five stable keyboard-selectable named save slots.
Choose **New Game**, select an empty slot, enter a name, and confirm with
**Enter**. Choose **Continue** to select any valid occupied slot. The slot
panel also supports renaming and confirmed deletion with **Tab**, arrows,
**Enter/Space**, and **Escape** for cancel; it never requires a mouse.

When all five slots are occupied, New Game refuses to create a sixth slot and
directs the player to continue or delete an existing slot. Corrupt, unsupported,
or unreadable records appear as unavailable and remain on disk; deleting one
explicitly is the only operation that removes it. Their neighbors remain
independently continuable.

Committed records use stable internal filenames
`user://graybox_saves/slot_1.json` through `slot_5.json`; names are display
metadata, never filenames. Each slot has its own temporary and previous
recovery files. Safe scene arrivals and other approved boundaries autosave
only to the currently selected slot. Continue validates the full selected
record before applying run state or changing scenes, then returns to its
validated Safe Resume Point.

### Headless verification

```powershell
& "$HOME\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --editor --quit
& "$HOME\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --script res://tests/run_tests.gd
```

Headless checks use the console executable; manual launch does not.

The focused test runner covers five-slot isolation, create/rename/select/delete,
sixth-slot refusal, corrupt and interrupted-write preservation, selected-slot
autosave routing, safe Continue, keyboard title actions, save schema validation,
checkpoint durability, innocent/demon rules, target cooldown, graybox scene
loading, display contracts, movement input parity, and arena guidance.

## First implementation gate

Build the 32px Godot vertical slice described in the seed document before
expanding the asset library or reimplementing the full Jonah campaign.

Asset families, the 32px tile-unit contract, and approval checks are tracked in
the [asset pipeline](docs/asset-pipeline.md) and
[asset manifest](assets/manifest.json). The manifest currently lists planned
golden assets only; none are approved yet.

## Graybox milestone boundary

This milestone intentionally does **not** include final art, external
assets/dependencies, Jonah production scenes or story content, prototype
resources or geometry, Campaign Selector content, legacy save migration or
re-homing, completed-campaign replay, gamepad input, cloud saves, or broad
campaign systems. The movement values are temporary playtest dials centralized
in `scripts/graybox_config.gd`.
