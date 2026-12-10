# The Prophets

Fresh implementation of *The Prophets*, based on the approved
[next-iteration seed](docs/next-iteration-seed.md).

## Active baseline

The previous implementation is preserved by the `prototype` release/tag and
the `archive/prototype-main` and `archive/prototype-develop` branches. On
2026-12-10 the project returned to the **16px prototype visual and UI baseline**
(`640 × 360` viewport, `1.0×` overworld / `1.5×` town camera zoom, storybook
paper-card UI, speaker bubbles, and God's balloon) while keeping v6's clean
application architecture (five named save slots, campaign registry, transactional
save boundaries, and headless test suite). See
`_bmad-output/planning-artifacts/decision-2026-12-10-16px-baseline.md` and
`_bmad-output/planning-artifacts/ux-port-prototype-ui.md`.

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

The current application is a dependency-free Godot 4.7.2 GDScript project
on the 16px prototype baseline (see
`_bmad-output/planning-artifacts/decision-2026-12-10-16px-baseline.md`). It
starts at a title screen, enters a 640 × 360 top-down town, transitions into a
side-scroll arena, and returns in the other direction.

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
- **H:** request a penalty-free puzzle hint immediately
- **R:** reset only the current local puzzle
- **Escape:** pause/resume
- **M:** show/close the paused whole map from the safe top-down town (no
  fast travel; unavailable during arena play, pause, dialogue, modal, active
  interaction, or scene transition)

Walk east in the top-down town to enter the arena. The player starts with
**8 HP**; each accepted harmful hit removes exactly 1 HP, followed by exactly
**1.5 seconds** of post-hit protection. The HUD shows current HP and the
remaining protection time.

In the safe town, the whole-map view pauses play and labels the current
location, both synthetic route sites, the Active Gate, and a text/shape legend
that does not depend on color. Map requests in blocked states are rejected
without changing the save, selected slot, scene, dialogue, or interaction state.

The top-down town also proves durable shared state without making optional
content necessary. Two blue optional tokens fill a finite two-item bag and a
purple optional trophy is stored as a durable reward. The yellow required
gate key uses separate protected capacity, so a full optional bag cannot block
it. All three categories, plus story flags and Reply Memory, autosave only to
the selected named slot.

In the arena, stand near each of the three numbered relays and press **E** to
activate it. With no new puzzle progress, contextual, directional, and
explicit hints become available at 30, 60, and 90 seconds. Press **H** at any
time for the currently allowed hint without a moral, score, save, or progress
penalty. Press **R** to restart only the local relay arrangement; this never
changes the selected slot, checkpoint, HP, demon state, or durable run
progress.

Cross the green arena checkpoint after solving the relay circuit, attack the
purple demon, and jump the marked gap to reach the town return gate. The
innocent only reacts and cannot be damaged. The demon shows readable HP and
defeats safely at zero. Falling into the gap eventually reaches zero HP and
reloads the checkpoint's local player, demon, and puzzle snapshot immediately;
the selected slot, inventory, keys, rewards, flags, replies, and durable save
progress survive unchanged.

### Campaigns, named slots, and saving

Choose **New Game** to open the keyboard-only Campaign Selector before named
slot selection. Both the **Jonah Campaign** (starting in Gath-hepher on the
16px Near East overworld) and the data-defined **Synthetic Shared-State
Campaign** are playable; future-capacity Campaigns remain visible with a clear
unavailable reason and do not navigate when activated. Select a playable
Campaign, choose an empty slot, enter a name, and confirm with **Enter**.
Choose **Continue** to select any valid occupied slot directly. The slot panel
supports renaming and confirmed deletion with **Tab**, arrows,
**Enter/Space**, and **Escape** for cancel; it never requires a mouse.

When all five slots are occupied, New Game opens the same child-readable
decision prompt used for unsafe actions. It directs the player to continue or
delete an existing slot; cancelling or choosing a slot never creates a sixth
file. Corrupt, unsupported, unknown-Campaign, or unavailable-Campaign records
appear as unavailable and remain on disk; deleting one explicitly is the only
operation that removes it. Their neighbors remain independently continuable.

Committed records use stable internal filenames
`user://graybox_saves/slot_1.json` through `slot_5.json`; names are display
metadata, never filenames. Current records explicitly store save schema **3**
and world-layout **1**. The supported schema-2 migration fixture has no
trusted coordinate-conversion path: registered checkpoint identities such as
`town-arrival`, `town:start`, `arena-arrival`, `arena:entry`,
`arena-checkpoint`, and `campaign-complete` re-home the record to current safe
spawns. Prototype coordinates are never reused or arithmetically converted.
Unsupported versions and records without a registered identifier-safe anchor
remain untouched and unavailable.

Each slot has independent temporary and previous recovery files. Recovery,
migration, and committed writes use slot-local atomic replacement with rollback
of all three artifacts on failure. One failed or unavailable slot cannot
delete, rename, migrate, or overwrite a neighboring slot.

Safe scene arrivals, checkpoints, Story/Chapter boundaries, and confirmed
safe exit actions register a Safe Resume Point. A write uses that registered
snapshot rather than live player position or transient HP, inventory, modal,
dialogue, pause, map, or transition state. A close/quit request succeeds only
after its safe write commits; a failed write preserves the previous save and
blocks a false successful exit. Unsafe manual save, map, title-return, close,
and quit attempts instead show a reusable Back/Cancel prompt and perform no
write.

Continue validates or atomically migrates only the selected record and Campaign
against the shared registry before applying run state or changing scenes. It
restores the saved town or arena scene, checkpoint/spawn, and fresh control
state symmetrically without reopening a partial dialogue, menu, map, transition,
or transient-only state.

### Synthetic completion proof

After returning to town from the arena, interact with the required-key fixture
and then the marker labeled **COMPLETE (REQUIRES KEY)**. Pressing **E** is a
no-reward baseline path: optional tokens and the trophy may all remain
unearned. Completion writes a durable campaign-complete Safe Resume Point,
opens a stable completion summary, and stays idempotent if repeated. Completed
named slots are identified on the Continue list; choosing one always returns
to the stable summary rather than a partial dialogue, transition, or gameplay
midpoint.

### Headless verification

```powershell
& "$HOME\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --editor --quit
& "$HOME\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --script res://tests/run_tests.gd
```

Headless checks use the console executable; manual launch does not.

The focused test runner covers five-slot isolation, create/rename/select/delete,
sixth-slot prompt/cancel behavior, explicit schema/layout versions, supported
legacy identifier re-homing, failed migration and partial-commit preservation,
mixed-slot recovery, unsafe-action no-write decisions, safe close/quit
rollback, reusable prompt choices, and bidirectional scene/Continue restoration.
It also covers selected-slot autosave routing, Campaign registry and unavailable
selection, New Game selector ordering, campaign-aware safe Continue,
unknown-Campaign preservation, durable idempotent completion, keyboard title
actions, save validation, exact 8-HP/1.5-second combat protection boundaries,
local checkpoint overlays, innocent/demon rules, target cooldown and safe
defeat, 30/60/90-second hint escalation, immediate hint requests, local-only
puzzle reset, protected-key capacity, durable reward/flag/Reply Memory round
trips, failed-write rollback, no-reward completion, graybox scene loading,
display contracts, movement input parity, and arena guidance.

## First implementation gate

The 32px vertical-slice art pipeline is paused; active development uses the
16px prototype baseline recorded in
`_bmad-output/planning-artifacts/decision-2026-12-10-16px-baseline.md`. The
paused 32px contract is kept for reference in
[asset pipeline](docs/asset-pipeline.md).

## Current milestone boundary

The repository currently includes the **Jonah Campaign** opening (Gath-hepher
call, optional sheep aid, Near East overworld, Joppa harbor, and shared blank
sites), the **Synthetic Shared-State Campaign** proving loop, and the ported
16px prototype art and storybook UI. Later Jonah chapters (ship/storm, great
fish, Nineveh finale), gamepad input, cloud saves, and whole-map fast travel
are not yet implemented. Movement values are centralized in
`scripts/graybox_config.gd`. The documented legacy-save path is limited to the
approved identifier-safe E1-S04-B fixture and does not claim support for
unrelated historical coordinate or Campaign migrations.
