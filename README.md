# The Prophets

A game for children.

## Godot project (Windows)

The playable game lives under [`game/`](game/). It targets **Godot 4.7** with the **GL Compatibility** renderer so later web/mobile exports are not blocked by Windows-only choices.

The game renders as chunky pixel art at a **640×360** internal resolution, scaled by a whole number (2× in the default 1280×720 window, 3× at 1920×1080). World positions and sizes are in art pixels. Every sprite, tile and prop follows [`docs/art-standards.md`](docs/art-standards.md).

### Requirements

- [Godot 4.7.2 stable (mono)](https://godotengine.org/) — this repo was verified against:
  `C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64.exe`
- Game logic is **GDScript** (mono build is fine; C# is not used yet).
- **Export templates** for 4.7.2 are optional for day-to-day play in the editor or via the CLI; they are required to produce a standalone `.exe` from **Project → Export**.

### Open in the editor

1. Launch Godot 4.7.2.
2. **Import** or **Open** the folder `game/` (select `game/project.godot`).
3. Press **F5** (Run Project). The game boots to the **title screen** over Jonah's home town, Gath-hepher, dimmed. **Up** / **Down** move the ▶ cursor and **Enter** or **Space** picks. **New game** opens prophet selection (only Jonah for now); picking Jonah fades into **Gath-hepher**, a quiet home town, and writes the chapter-start auto-save ("Saved" shows at the bottom right). **Continue** (shown only when an auto-save exists) names the saved prophet and chapter, "Jonah · The call", and returns to where you were. Starting a new game over a save asks first; your named slots are always kept. **Esc** goes back on the title screens. Leave Gath-hepher by its west gate (**TO MAP**) for the **pilgrimage overworld**. Walking the map, entering towns, and returning to the map can write auto-save on arrival.
4. Controls:
   - **Overworld and towns (top-down):** **W A S D** or the arrow keys walk in eight directions, diagonals included. Jumping on the map and in towns is off for now (an open design question; `allow_plane_jump` on the Player toggles a cosmetic hop).
   - **Adventures (side-scroller):** **A** / **D** or **←** / **→** to move, **Space** or **↑** to jump.
   - Everywhere: **Z** or **J** to light-attack, **E** (or gamepad **A**) to **talk** / interact.
   - **Overworld only:** **M** (or gamepad **Back**) opens the whole map: you are here, every site's name, and the next stop ringed in gold. **M** or **Esc** closes it.
5. Enter **Joppa** or **Jerusalem** from the map. Approach **Harbor Friend** (southwest of the fire), press **E** to talk. His line types out in a speaker bubble over his head: **Enter** or **Space** finishes the line, the next press shows Jonah's replies in his own bubble (**Up** / **Down** move the ▶ cursor, **Enter** or **Space** picks). Jonah stays put while you talk; **Shalom and farewell**, the last reply of every step, ends the chat. **Esc** opens the pause menu with the chat frozen. Harbor Friend may offer a quick **odd-job** each visit (e.g. check the supply crate northeast of the fire); accept, press **E** at the crate while the job is active, then watch for the short **Odd-job done!** toast—leaving town abandons an unfinished job and it is not saved. After that odd-job is done, Harbor Friend offers a one-time **Traveler's Blessing** ("Could you bless me for the road?")—take it for a light lasting move-speed bump that saves with you, or say "Not right now."; once taken it is no longer offered. Light-attacking an NPC only gets a brief reaction—they are not defeated. Use **TO ADVENTURE** in a town for the **Next adventure** stand-in (not the combat sample course). An upper-left arrow on the overworld points toward the active gate (Gath-hepher for now). Other towns on the map are locked: walk up to one for a friendly “not yet”.
6. **Esc** opens the pause menu: **Resume**, **Continue (auto-save)** after quit (restores scene when the save has it), up to **5 named save slots** (save/load per row), then resume play.
7. The older **sample space** (`scenes/sample_space.tscn`) remains for core-loop demos: green **START** → platforms → orange **END**, soft-fail pit, and demon/innocent combat. Open it from the editor or via smoke scripts; it is no longer the project main scene.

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

Overworld, town round-trips, gate arrow, autosave/Continue, and adventure stub exit:

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_hub.gd
```

Expect exit code **0** and `smoke_verify_hub: OK`.

Combat targeting smoke (demon hit + defeat puff, innocent harmless react, both read without labels: reserved demon accents only on the demon sprite):

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_combat.gd
```

Expect exit code **0** and `smoke_verify_combat: OK`.

Town NPC chats in speaker bubbles (bubble over the speaker, no dimmer or Leave button, Jonah locked, pace and reply-list input guard, cursor wrap, farewell, edge placement, Esc freezes the type-out, Continue closes the chat, unharmable):

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_dialogue.gd
```

Expect exit code **0** and `smoke_verify_dialogue: OK`.

Remembered replies (a reply marked `remember` is stored in campaign progress only while a story is started, survives auto-save and Continue, a line with `text_by_reply` shows the matching text; a step with more than 3 own replies shows the first 3 plus the farewell):

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_bubble_replies.gd
```

Expect exit code **0** and `smoke_verify_bubble_replies: OK`.

Story scenes and God's call in Gath-hepher (Jonah locked, one step per press, no skip, Esc freezes the scene, nothing saved mid-scene, Continue or Load mid-scene replays it, the reply stored at the end, a played call never replays, then the walk west and the neighbour's reaction):

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_story_scene.gd
```

Expect exit code **0** and `smoke_verify_story_scene: OK`. It borrows save slot 5 and puts it back.

Overworld music (the looping theme plays on the Music bus on the overworld, fades out in a town, plays again on return):

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_music.gd
```

Expect exit code **0** and `smoke_verify_music: OK`.

Hub odd-job (accept, complete, abandon, no re-accept):

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_odd_job.gd
```

Expect exit code **0** and `smoke_verify_odd_job: OK`.

Traveler's Blessing in the Harbor Friend's chat (locked until odd-job done, decline, take once, soft-fail keep, save round-trip, no offer once taken):

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_upgrade.gd
```

Expect exit code **0** and `smoke_verify_upgrade: OK`.

Top-down map plane (8-direction walk on overworld and both towns, no plane gravity/jump, town poke reachable on foot, adventure stub still side-scroller):

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_top_down.gd
```

Expect exit code **0** and `smoke_verify_top_down: OK`.

Art pipeline (shared 16 px terrain TileSet loads with its four sources, deep water / mountains / walls block a top-down walker while grass passes, every pack has its CC0 license and a `CREDITS.md` line):

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_art.gd
```

Expect exit code **0** and `smoke_verify_art: OK`. To rebuild the terrain sheet and TileSet, see [docs/art-standards.md](docs/art-standards.md) §8. Art credits are in [CREDITS.md](CREDITS.md).

Player animation (SpriteFrames meet the standards, eight directions show the right one of four facings and agree with the attack facing, side-scroll idle/run/jump/fall/attack mirror for left, collision and reach unchanged):

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_player_anim.gd
```

Expect exit code **0** and `smoke_verify_player_anim: OK`.

Town art (Joppa and Jerusalem painted with the shared TileSet and palisade, in-house props, animated campfire, Harbor Friend idle and harmless react, light per-town differences, every town collider intact):

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_town_art.gd
```

Expect exit code **0** and `smoke_verify_town_art: OK`.

World map (the squashed Near East overworld painted from `game/data/near_east`, every required site placed in the right relative position, sea, open desert and mountains blocking, spawns on open ground, Joppa → Jerusalem and Joppa → Nineveh walking times within R4; see `docs/world-map.md`):

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_world_map.gd
```

Expect exit code **0** and `smoke_verify_world_map: OK`.

Overworld sites (every site built from the registry `game/data/sites.json`, locked sites show their name and a friendly "not yet" with no travel, the gate arrow follows the active gate, charge and active gate kept apart, visited state through autosave, a named slot and Continue, older saves load with defaults):

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_sites.gd
```

Expect exit code **0** and `smoke_verify_sites: OK`. It borrows save slot 5 and puts it back.

Whole-map view (the map key opens it on the overworld with you-are-here, every registry site named without overlaps, and the active gate ringed; the map key or Esc closes it back to walking; it does nothing in towns, the adventure, dialogue or the pause menu, follows guidance, and never writes a save):

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_map_view.gd
```

Expect exit code **0** and `smoke_verify_map_view: OK`.

Title screen and Jonah's new game (boots to the title over dimmed Gath-hepher, New game only with no save, one open Jonah card with sprite, name and "5 chapters", Esc back, New game fades into Gath-hepher with campaign Jonah / The call and exactly one chapter-start autosave plus the "Saved" note, the west gate and the map marker round trip, campaign progress through a named slot and Continue with "Jonah · The call" labels, the confirm prompt over an existing save keeping the slots, a baseline-build save landing where it was saved with the arrow on Gath-hepher, an unreadable save showing "That save couldn't be loaded.", and "Couldn't save" when the write fails). It backs up and restores your own autosave and slot files:

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_title.gd
```

Expect exit code **0** and `smoke_verify_title: OK`.

Run for Joppa: the call's tail and the chapter clear (each reply: Jonah walks west short of the gate and the neighbour reacts to that reply; leaving by the west gate writes the one chapter-clear autosave with "Saved" and the arrow on Joppa; a later arrival shows no chip; a window close before the gate still clears on leaving; Continue keeps "Jonah · The call" and the arrow; the neighbour's later line matches the reply and ends with the farewell; no talk before or during the call; Continue mid-walk replays). It backs up and restores your own autosave:

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_run_for_joppa.gd
```

Expect exit code **0** and `smoke_verify_run_for_joppa: OK`.

Board the ship at Joppa (pre-clear gate, all replies, replay-safe hand-off, Continue label, pause, save failure, and bare deck):

```powershell
& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_boarding.gd
```

Expect exit code **0** and `smoke_verify_boarding: OK`.

Progress is stored under Godot’s `user://` data folder (JSON for auto-save and up to five named slots). Closing the game writes an auto-save so **Continue** on the title screen (or **Esc → Continue** in play) can restore your last session. Saves also carry campaign progress under `campaign` (prophet, chapter, story flags, stored replies); saves without it load with no story started.

### Export Windows desktop build

1. Install matching **Windows Desktop** export templates for Godot 4.7.2 (**Editor → Manage Export Templates**).
2. In the editor, **Project → Export**, select preset **Windows Desktop**.
3. Export to `game/build/Windows/the-prophets.exe` (path is preset default). Run that executable to play without the editor.

If templates are missing, Export will fail in the editor; use **Run Project** or the CLI commands above until templates are installed.
