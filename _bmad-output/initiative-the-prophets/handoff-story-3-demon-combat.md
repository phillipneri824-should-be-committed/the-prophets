---
title: "Handoff — story 3 demon combat"
created: "2026-12-01"
status: active
active_initiative: initiative-the-prophets
next_step: "bmad-build story 3 (Fight only clearly supernatural demons)"
---

# Handoff — story 3 demon combat

## For the next agent (paste into a fresh chat)

Continue **The Prophets** from `_bmad-output/initiative-the-prophets/handoff-story-3-demon-combat.md`. Implement story **Fight only clearly supernatural demons** (`1.3` / epic entry id `3`) with `/bmad-build`. Hobby stakes. Stories 1–2 are playtested and done on `main`. Commit/push when the user approves.

Do **not** re-litigate vision or re-slice the epic unless playtest forces it.

## Repo

| Item | Value |
|------|--------|
| Local root | `C:\Users\johnh\github\the-prophets` |
| Remote | `git@github.com:phillipneri824-should-be-committed/the-prophets.git` |
| Branch | `main` (soft-fail work merged via PR #1; pull before starting) |
| Godot | `C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64.exe` (mono; game is GDScript) |
| Game project | `game/` (`game/project.godot`) |
| Git binary | `C:\Program Files\Git\cmd\git.exe` (not always on PATH) |

## Done already

| Story | Outcome |
|-------|---------|
| **1** Launch and traverse | Windows Godot 4.7 shell under `game/`; move/jump; START→END platforms; H/V camera |
| **2** Soft-fail + named slots | Esc pause (Continue + 5 slots); quit autosave; checkpoint + **ground gap** under platforms so fall → soft-fail |

Ticket plans: story 1 `status: done`; story 2 marked `done` at handoff write time.

## Story 3 ticket

- File: `_bmad-output/initiative-the-prophets/tickets/epic-godot-core-loop/tickets/story-fight-only-clearly-supernatural-demons.md`
- Epic: `_bmad-output/initiative-the-prophets/tickets/epic-godot-core-loop/epic-godot-core-loop.md`
- Covers epic **R1** (combat part); constraint **C1** innocents
- Refined ACs already written — build via `bmad-build`, do not rewrite the ticket

### Must prove

1. Light combat can hit a clearly supernatural demon (Lego/Mario weight; no RPG depth).
2. Same action on person/animal: **no lasting harm** (not defeated as enemy); short comedy reaction OK (bleat/bounce).
3. Demon reads as unmistakably non-human next to an innocent.
4. Do **not** break traversal, soft-fail, or saves from stories 1–2.
5. Progressive anger / stampede **not required**; must **not** be designed out.

## How to open Godot (user has no Start Menu “Godot”)

Double-click `C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64.exe` → Import/Open `C:\Users\johnh\github\the-prophets\game` → F5.

## Suggested first message in the fresh chat

> Continue The Prophets from `_bmad-output/initiative-the-prophets/handoff-story-3-demon-combat.md`. Run `/bmad-build` for story 3 (Fight only clearly supernatural demons). Hobby stakes. Pull `main` first. Commit/push when I approve.

## What NOT to do

- Do not re-run forge/brief/Sofia epic refine unless asked
- Do not start Unity/Unreal; stack is Godot 4 under `game/`
- Do not remove soft-fail gap, Esc saves, or traversal to “make room” for combat
- Do not put copyrighted Bible text on screen
