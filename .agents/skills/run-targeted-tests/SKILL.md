---
name: run-targeted-tests
description: >-
  Run Godot headless tests with a bias toward targeted subsets during rapid
  iteration, and the full suite before PRs. Use when running tests, verifying a
  small experimental change, or preparing a pull request.
---

# Run targeted tests

## Bias (not a hard rule)

- **Rapid try/test iteration:** run a filtered subset that covers the files you touched.
- **Before opening or updating a PR / merge gate:** run the full suite.
- Full runs mid-iteration are fine when risk is broad (saves, transitions, autoloads); do not default to them for every tiny tweak.

## Godot command

Read the Godot exe path from `AGENTS.md`.

### Full suite

```powershell
& "<godot-exe>" --headless --path . --script res://tests/run_tests.gd
```

### Targeted subset

Args after `--` are user args:

```powershell
& "<godot-exe>" --headless --path . --script res://tests/run_tests.gd -- --filter storm
& "<godot-exe>" --headless --path . --script res://tests/run_tests.gd -- --filter storm --filter boarding
& "<godot-exe>" --headless --path . --script res://tests/run_tests.gd -- --list
```

`--filter <substr>` keeps registered scripts whose path contains the substring (case-insensitive). Repeat filters; a script matches if **any** filter hits. `--list` prints registered script paths.

## Choosing filters

- Prefer the feature token in the test path (`storm`, `ship`, `save`, `gath_hepher`, `attack`).
- If unsure, `--list` and pick the smallest set that covers the change.
- After a filtered green run, still run the full suite before PR.

## Pass criteria

Treat the run as green only when the log ends with `RESULT: N passed, 0 failed` and the process exit code is 0.
