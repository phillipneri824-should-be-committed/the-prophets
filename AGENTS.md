# Agent Notes

## Git branches (policy)

- **All development work** branches from and targets **`develop`**. Never open PRs against `main`, and never cut feature branches from `main`.
- `gh pr create` must use `--base develop` (the GitHub default branch may still be `main`).
- Integration / playable slices merge to `develop` first. `main` is not the day-to-day landing branch.

## Godot executable

The Godot 4.7.2 editor/runtime for this project is at:

```
C:\Users\johnh\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe
```

Use the full path when running Godot from the shell (`godot` is not on `PATH`). For example, to run the headless test suite:

```
& "C:\Users\johnh\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe" --headless --path . --script res://tests/run_tests.gd
```

## Try / test loop

This project often iterates with short human playtest cycles. Prefer these project skills:

- **playtest-saves** — wipe playtest slots; seed a Continue-ready save near a beat (`tools/playtest/wipe_saves.gd`, `tools/playtest/seed_save.gd`)
- **run-targeted-tests** — bias toward `-- --filter <substr>` during rapid iteration; full suite before PRs

### Quick commands

```powershell
$godot = "C:\Users\johnh\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe"
& $godot --headless --path . --script res://tools/playtest/wipe_saves.gd
& $godot --headless --path . --script res://tools/playtest/seed_save.gd -- --preset ship-storm
& $godot --headless --path . --script res://tests/run_tests.gd -- --filter storm
```
