# Golden set — authority review

Curated from `E:\libraries\sprites` by `tools/curate_golden_from_library.py`.

## Authorities

- **Terrain look:** Brown Rock (OGA-BY 3.0) — `authority/brown_rock/`, `review/terrain_contact.png`
- **Actor look:** Lively NPCs (CC BY 4.0, credit chierit) — `authority/lively_npcs/`, `review/actor_contact.png`
- **Jonah seed:** `the-prophets` 16x16 player — `authority/jonah_seed/`
- **Tile generation spine:** Lucifer + magecity — `authority/tile32_spine/` (SpriteAI tile32)

## Later tweaks (SpriteAI)

```powershell
G:\SpriteAI\pipeline\run.bat restyle E:\libraries\sprites\the-prophets\characters\player\player.png --describe "jonah prophet robe hood sandals chibi" --name jonah_restyle
G:\SpriteAI\pipeline\run.bat gen "32x32 top-down grass path tile" --lora tile32 --lora-strength 0.8 --kind ground --name grass_probe
```

See `G:\SpriteAI\HANDOFF.md`.
