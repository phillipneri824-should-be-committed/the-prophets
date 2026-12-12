---
name: playtest-saves
description: >-
  Wipe Godot playtest save slots and seed a Continue-ready save near a beat for
  human playtesting. Use when the user asks to wipe saves, clear slots, seed a
  playtest save, jump Continue to a scene/checkpoint, or set up a try/test loop
  landing.
---

# Playtest saves

Wipe or seed real playtest slots under `user://graybox_saves` (Godot userdata for this project). Prefer the headless tools; do not hand-edit JSON unless a tool cannot express the beat.

## Godot command

Read the Godot exe path from `AGENTS.md`. Always use `--path .` from the repo root.

## Wipe all playtest slots

```powershell
& "<godot-exe>" --headless --path . --script res://tools/playtest/wipe_saves.gd
```

Expect `WIPED ok=true`. This clears `graybox_saves` slot artifacts and leftover root autosave files. It does not delete unrelated test residue directories under userdata.

## Seed a Continue save

```powershell
& "<godot-exe>" --headless --path . --script res://tools/playtest/seed_save.gd -- --list
& "<godot-exe>" --headless --path . --script res://tools/playtest/seed_save.gd -- --preset ship-storm
& "<godot-exe>" --headless --path . --script res://tools/playtest/seed_save.gd -- --preset ship-storm --slot 1 --name Playtest
```

Defaults: wipe all slots first, write slot 1 named `Playtest`. Use `--no-wipe` to replace only the target slot.

### Preset bias

Pick the closest registered safe checkpoint to the feedback target:

| Preset | Landing |
| --- | --- |
| `gath-start` | Gath-Hepher campaign start |
| `joppa` | Joppa before boarding |
| `ship-framing` | Storm deck CP0, framing still plays |
| `ship-storm` | Storm deck CP0, framing done (best for feel/climb/combat) |
| `ship-after-rescue` | Storm deck CP1 |
| `ship-late` | Storm deck CP2 |
| `ship-climax` | Storm deck CP3 / overboard ready |

If no preset fits, add one in `tools/playtest/seed_save.gd` using a registered `SAFE_CHECKPOINTS` id or `<scene>-arrival`, plus the story flags needed so Continue does not replay finished beats.

## After seeding

Tell the user: Title → Continue → select the seeded slot. Confirm the printed `scene` / `checkpoint` line matched the request.
