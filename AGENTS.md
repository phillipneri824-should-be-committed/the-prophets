# The Prophets — agent instructions

Godot 4.7 / GDScript game. Playable project under `game/`. Initiative tickets and plans live under `_bmad-output/initiative-the-prophets/`.

## Git workflow (stories)

- Do all story / feature work on a **feature branch** created from `develop` (e.g. `feature/2.3-…`). Do not implement story work on `main` or directly on `develop`.
- Open pull requests from those feature branches **to `develop` only**. Never target `main` for story PRs.

## Branch cleanup

- "Delete all merged" or "cleanup all merged" means: delete every branch that is fully **merged into `develop`**, both locally and on `origin`. Being merged into `main` does not count.
- **Never delete `main` or `develop`** unless the user names that branch and explicitly asks for it to be deleted.
- Before deleting, check out `develop` (you can't delete the branch you're on) and fetch with `--prune`, so the merged check runs against the current `origin/develop`.

## Utility scripts

- Write repo utility scripts (asset generators, converters, one-off tooling under `tools/`) in **Python**, not PowerShell.
- Run them with `uv run <script>.py`. Python is not on PATH on the dev machine, so declare dependencies inline with a PEP 723 `# /// script` block (e.g. `dependencies = ["pillow>=10"]`). Example: `tools/art/draw_prophets_terrain.py`.
- Godot-side tooling stays GDScript (`game/tools/*.gd`, run headless with `-s`).
- Quick one-off shell commands are fine in any shell. This rule is about scripts that get committed.
