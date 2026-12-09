---
title: '32px Candidate Ledger'
status: 'authorities-selected'
owner: 'Tony DaWundaful'
approver: 'Tony DaWundaful'
actor_authority: 'Lively_NPCs_v3.1'
terrain_authority: 'brown_rock_tileset_v1_1'
library_root: 'E:/libraries/sprites'
authorities_selected_date: '2026-12-08'
---

# Candidate Ledger

Master source library: `E:\libraries\sprites` (read-only for tooling). Licence records for `additional-sources-32` live in that folder's `SOURCES.txt`.

## Locked Authorities (provisional, evolvable)

| Role | Authority | Path | License |
| --- | --- | --- | --- |
| Actor look | Lively NPCs v3.1 (chierit) | `additional-sources-32/Lively_NPCs_v3.1` | CC BY 4.0 — credit **chierit** |
| Terrain look | Brown Rock Tileset (Mushra Games) | `additional-sources-32/brown_rock_tileset_v1_1` | OGA-BY 3.0 — credit **Mushra Games** |
| Jonah identity seed | the-prophets player (16×16) | `the-prophets/characters/player/player.png` | project original — restyle via SpriteAI |
| Terrain generation spine | Lucifer Exterior + Mage City (+ LA GALIGO in SpriteAI) | `additional-sources-32/` | CC0 / public domain / CC BY as recorded in SOURCES.txt |

## SpriteAI tweak path

Install: `G:\SpriteAI` (see `G:\SpriteAI\HANDOFF.md`).

- Characters: LoRA `pxl32_v2` (chibi style decided 2026-12-08)
- Tiles: LoRA `tile32` @ strength 0.8
- Pipeline: `G:\SpriteAI\pipeline\run.bat gen|restyle|cast|walk|...`

Brown Rock is a **look** authority (free-form painted, not a strict 32 autotile grid). Generative tile work should prefer the tile32 spine packs.

## Also available (not currently authority)

| Area | Packs |
| --- | --- |
| `assortment/` | 67 researched packs (needs SOURCES.txt before training use) |
| `kenney-tiny/` | CC0 16×16 Tiny Town / Tiny Dungeon |
| `additional-sources-32/` | Foozle Lucifer, LA GALIGO, Kenney Urban (16×16), Pipoya/CharaMEL, vacaroxa, bat, chests, etc. |

## Do Not Approve Without Additional Work

- **Pipoya:** commercial OK but **no redistribution**; training exception already recorded for animal/enemy sheets only.
- **Kenney RPG Urban Kit:** actually 16×16 despite sitting in additional-sources-32.
- **zelda-like:** licence not recorded → excluded.
- **assortment packs:** no SOURCES.txt yet → not for training until licences are recorded.
- **Anokolisa / non-commercial / unclear itch terms:** verify before use.
