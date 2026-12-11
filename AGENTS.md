# Agent Notes

## Godot executable

The Godot 4.7.2 editor/runtime for this project is at:

```
C:\Users\johnh\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe
```

Use the full path when running Godot from the shell (`godot` is not on `PATH`). For example, to run the headless test suite:

```
& "C:\Users\johnh\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe" --headless --path . --script res://tests/run_tests.gd
```
