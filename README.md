# The Prophets

A game for children.

## Godot project (Windows)

The playable game lives under [`game/`](game/). It targets **Godot 4.7** with the **GL Compatibility** renderer so later web/mobile exports are not blocked by Windows-only choices.

### Requirements

- [Godot 4.7.2 stable (mono)](https://godotengine.org/) — this repo was verified against:
  `C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64.exe`
- Game logic is **GDScript** (mono build is fine; C# is not used yet).
- **Export templates** for 4.7.2 are optional for day-to-day play in the editor or via the CLI; they are required to produce a standalone `.exe` from **Project → Export**.

### Open in the editor

1. Launch Godot 4.7.2.
2. **Import** or **Open** the folder `game/` (select `game/project.godot`).
3. Press **F5** (Run Project). The sample space opens at the green **START** landmark.
4. Controls: **A** / **D** or **←** / **→** to move, **Space** or **↑** to jump, **Z** or **J** to light-attack. Reach the orange **END** landmark across platforms.
5. Light combat only affects clearly supernatural **demons** (hit → brief defeat/banish). The same attack on a person/animal (**sheep**) only triggers a short non-harmful reaction; they are never defeated as enemies.
6. **Esc** opens the pause menu: **Resume**, **Continue (auto-save)** after quit, up to **5 named save slots** (save/load per row), then resume play.
7. After the short **START** floor there is a **gap** under the platforms (dark red). Miss a jump and fall into that pit to soft-fail — you respawn at the last **checkpoint** (blue marker, or **START**) with no game-over screen and no loss of move/jump ability.

### Run from the command line (no editor UI)

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game
```

### Headless smoke check (loads project, then quits)

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless --quit-after 1
```

Expect exit code **0** and no parse errors.

Scene + traverse setup smoke:

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify.gd
```

Expect exit code **0** and `smoke_verify: OK`.

Soft-fail and save round-trip smoke:

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_saves.gd
```

Expect exit code **0** and `smoke_verify_saves: OK`.

Combat targeting smoke (demon defeat + innocent non-harm):

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_combat.gd
```

Expect exit code **0** and `smoke_verify_combat: OK`.

Progress is stored under Godot’s `user://` data folder (JSON for auto-save and up to five named slots). Closing the game writes an auto-save so **Esc → Continue** can restore your last session.

### Export Windows desktop build

1. Install matching **Windows Desktop** export templates for Godot 4.7.2 (**Editor → Manage Export Templates**).
2. In the editor, **Project → Export**, select preset **Windows Desktop**.
3. Export to `game/build/Windows/the-prophets.exe` (path is preset default). Run that executable to play without the editor.

If templates are missing, Export will fail in the editor; use **Run Project** or the CLI commands above until templates are installed.