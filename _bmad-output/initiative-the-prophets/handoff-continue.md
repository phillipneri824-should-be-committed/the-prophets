---
title: "Handoff — continue The Prophets"
created: "2026-11-30"
status: active
active_initiative: initiative-the-prophets
next_step: "Refine epic-godot-core-loop (Sofia), then slice stories; first build via bmad-build"
---

# Handoff — continue The Prophets

## For the next agent (paste into a fresh chat)

You are continuing **The Prophets**, a family-friendly Godot 4 OT prophet adventure. BMad is set up; product intent is locked through forge → brief → initiative SPEC → three thin epics. **Do not re-litigate vision** unless playtest evidence forces a forge `vision_version` bump.

**Immediate next step:** Refine epic **Godot core loop** (`refined: false`) with Sofia (`bmad-agent-po`), then slice its stories. After stories are refined/ready, implement with `bmad-build` in a fresh chat per story.

Invoke: `/bmad-agent-po` (or ask for Sofia) and say: *Refine epic-godot-core-loop from the initiative SPEC; hobby stakes; then slice stories.*

## Repo

| Item | Value |
|------|--------|
| Local root | `C:\Users\johnh\github\the-prophets` |
| Remote | `git@github.com:phillipneri824-should-be-committed/the-prophets.git` |
| Branch | `main` (clean, up to date as of this handoff) |
| SSH | `~/.ssh/id_ed25519` via `~/.ssh/config` Host `github.com` |
| Git binary | `C:\Program Files\Git\cmd\git.exe` (not always on PATH) |

## Product in one paragraph

Kids (~6–12) play OT prophet stories as Lego-shaped 2D adventures: hub towns between chapters, side-scroll / dungeon / boss beats, fun-first, no quizzes. Combat only vs clearly supernatural demons; cannot harm people/animals. No karma meter; stress-free auto-save (5 slots) and soft checkpoint retry. First proving slice: **Jonah** four beats. Engine: **Godot 4**, Windows-first; multi-platform is goal state later. Paper yields to playfeel after kids playtest.

## Artifact chain (read in this order)

1. Forge (hardened v1): `_bmad-output/initiative-the-prophets/forge-the-prophets/forge-the-prophets.md`
2. Brief (approved): `_bmad-output/initiative-the-prophets/brief-the-prophets/brief-the-prophets.md`
3. Initiative SPEC: `_bmad-output/initiative-the-prophets/initiative-the-prophets.md`
4. Epic board: `_bmad-output/initiative-the-prophets/tickets/tickets.toml`

## Epic build order

| # | Folder | Covers | Gate |
|---|--------|--------|------|
| 1 | `tickets/epic-godot-core-loop/` | R3, R4, R6 | **Refine next** |
| 2 | `tickets/epic-hub-town/` | R2 | after core loop |
| 3 | `tickets/epic-jonah-tutorial/` | R1, R5 | after core + hub |

All three are thin (`refined: false`). No stories yet.

## Hard constraints (do not drop)

- Fun-first; no quiz/lecture teaching mode
- No harm to innocents; demons unmistakably non-human
- No karma meter; optional mercy = missed bonus, not sin
- Kids primary; no dual-audience writing track
- No copyrighted Bible text on screen until licensing settled
- Defer full prophet roster / mercy economy until Jonah playfeel

## Open questions (initiative Notes)

- Home vs church/classroom packaging later
- Scripture quote policy (PD vs licensed)
- Which prophet ships second after Jonah

## BMad config

- `core.active_initiative` = `initiative-the-prophets`
- Output: `_bmad-output/`
- Personal prefs: `_bmad/custom/config.user.toml` (gitignored)
- Status: `uv run "_bmad/method/scripts/tickets.py" --project-root "{project-root}" status`

## What NOT to do

- Do not re-run full forge or rewrite the brief unless user asks
- Do not invent school/enterprise procurement scope
- Do not start Unity/Unreal; stack is Godot 4
- Do not mark epics refined without settling Requirements / stories per Sofia workflow

## Suggested first message in the fresh chat

> Continue The Prophets from `_bmad-output/initiative-the-prophets/handoff-continue.md`. Act as Sofia. Refine `epic-godot-core-loop`, then slice its stories for a first playable Windows Godot shell (move, soft-fail, saves, demon-only combat). Hobby stakes. Commit/push when I approve.
