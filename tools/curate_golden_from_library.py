#!/usr/bin/env python3
"""Curate golden-set authority review assets from E:\\libraries\\sprites.

Current authorities (2026-12-08):
  - terrain look: Mushra Games Brown Rock (OGA-BY 3.0) under additional-sources-32
  - actor look:   chierit Lively NPCs v3.1 (CC-BY 4.0) under additional-sources-32

Also stages:
  - the-prophets 16x16 player as Jonah identity seed (for SpriteAI restyle)
  - Lucifer / magecity previews as the tile32 generation spine (SpriteAI)

SpriteAI (G:\\SpriteAI) is the later tweak path:
  G:\\SpriteAI\\pipeline\\run.bat gen|restyle|cast|walk --lora pxl32|tile32
"""

from __future__ import annotations

import argparse
import json
import os
import shutil
from pathlib import Path

from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "assets" / "golden"
DEFAULT_LIBRARY = Path(os.environ.get("PROPHETS_SPRITE_LIBRARY", r"E:\libraries\sprites"))

ADDITIONAL = "additional-sources-32"
BROWN_ROCK = "brown_rock_tileset_v1_1"
LIVELY = Path("Lively_NPCs_v3.1") / "Lively_NPCs_v3.1"
FOOZLE = "Foozle_2DT0002_Lucifer_Exterior_Tileset_Pixel_Art"
SPRITEAI_GENERATED = Path(r"G:\SpriteAI\library\generated")


def clear_dir(path: Path) -> None:
    if path.exists():
        shutil.rmtree(path)
    path.mkdir(parents=True, exist_ok=True)


def contact_sheet(images: list[Image.Image], columns: int, pad: int = 2, bg=(40, 36, 42, 255)) -> Image.Image:
    if not images:
        return Image.new("RGBA", (32, 32), bg)
    cell_w = max(im.size[0] for im in images) + pad
    cell_h = max(im.size[1] for im in images) + pad
    rows = (len(images) + columns - 1) // columns
    sheet = Image.new("RGBA", (columns * cell_w, rows * cell_h), bg)
    for i, im in enumerate(images):
        x = (i % columns) * cell_w + pad // 2
        y = (i // columns) * cell_h + pad // 2
        sheet.alpha_composite(im.convert("RGBA"), (x, y))
    return sheet


def slice_strip(sheet: Image.Image, frame_h: int | None = None) -> list[Image.Image]:
    sheet = sheet.convert("RGBA")
    h = frame_h or sheet.size[1]
    w = sheet.size[0]
    # infer square-ish frames
    fw = h if w % h == 0 else (32 if w % 32 == 0 else w // max(1, w // h))
    if fw <= 0:
        fw = w
    frames = []
    for x in range(0, w, fw):
        frames.append(sheet.crop((x, 0, min(x + fw, w), h)))
    return frames


def sample_grid(img: Image.Image, size: int, count: int) -> list[Image.Image]:
    """Take evenly spaced square crops for free-form sheets (Brown Rock)."""
    img = img.convert("RGBA")
    w, h = img.size
    if w < size or h < size:
        return [img]
    crops = []
    cols = max(1, int(count**0.5))
    rows = (count + cols - 1) // cols
    for r in range(rows):
        for c in range(cols):
            if len(crops) >= count:
                break
            x = int((w - size) * (c / max(1, cols - 1))) if cols > 1 else (w - size) // 2
            y = int((h - size) * (r / max(1, rows - 1))) if rows > 1 else (h - size) // 2
            crops.append(img.crop((x, y, x + size, y + size)))
    return crops


def extract_palette(images: list[Image.Image], limit: int = 24) -> list[str]:
    from collections import Counter

    counts: Counter[tuple[int, int, int]] = Counter()
    for im in images:
        px = im.convert("RGBA").load()
        w, h = im.size
        step = max(1, (w * h) // 8000)
        i = 0
        for y in range(h):
            for x in range(w):
                i += 1
                if i % step:
                    continue
                r, g, b, a = px[x, y]
                if a < 200 or r + g + b < 30:
                    continue
                counts[(r // 8 * 8, g // 8 * 8, b // 8 * 8)] += 1
    return ["#{:02X}{:02X}{:02X}".format(*rgb) for rgb, _ in counts.most_common(limit)]


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--library", type=Path, default=DEFAULT_LIBRARY)
    args = parser.parse_args()
    library: Path = args.library
    add = library / ADDITIONAL

    brown_dir = add / BROWN_ROCK
    lively_dir = add / LIVELY
    if not brown_dir.exists():
        raise SystemExit(f"Missing Brown Rock pack: {brown_dir}")
    if not lively_dir.exists():
        raise SystemExit(f"Missing Lively NPCs pack: {lively_dir}")

    clear_dir(OUTPUT)
    terrain_dir = OUTPUT / "terrain"
    actors_dir = OUTPUT / "actors"
    review_dir = OUTPUT / "review"
    auth_dir = OUTPUT / "authority"
    ref_dir = OUTPUT / "reference"
    for d in (terrain_dir, actors_dir, review_dir, auth_dir, ref_dir):
        d.mkdir(parents=True, exist_ok=True)

    # --- Brown Rock terrain authority (look reference; free-form, not strict 32 grid) ---
    brown_auth = auth_dir / "brown_rock"
    brown_auth.mkdir(parents=True, exist_ok=True)
    brown_files = {
        "full": brown_dir / "BROWNROCK_Full_Tileset_V1.png",
        "grass": brown_dir / "BROWNROCK_Tileset_Grass_V1.png",
        "rock": brown_dir / "BROWNROCK_Tileset_Rock_V1.png",
        "buildings": brown_dir / "BROWNROCK_Tileset_Buildings_V1.png",
    }
    brown_images = {}
    for key, path in brown_files.items():
        im = Image.open(path).convert("RGBA")
        brown_images[key] = im
        # preview shrink for review without huge blobs
        preview = im.copy()
        preview.thumbnail((512, 512), Image.Resampling.NEAREST)
        preview.save(brown_auth / f"{key}_preview.png")
        shutil.copy2(path, brown_auth / path.name)

    grass_crops = sample_grid(brown_images["grass"], 64, 6)
    rock_crops = sample_grid(brown_images["rock"], 64, 6)
    building_crops = sample_grid(brown_images["buildings"], 64, 4)
    for i, crop in enumerate(grass_crops, 1):
        out = crop.resize((32, 32), Image.Resampling.NEAREST) if crop.size != (32, 32) else crop
        # Keep native crop too
        crop.save(terrain_dir / f"grass_look_{i:02d}.png")
        out.save(terrain_dir / f"grass_32_sample_{i:02d}.png")
    for i, crop in enumerate(rock_crops, 1):
        crop.save(terrain_dir / f"rock_look_{i:02d}.png")
        crop.resize((32, 32), Image.Resampling.NEAREST).save(terrain_dir / f"rock_32_sample_{i:02d}.png")
    for i, crop in enumerate(building_crops, 1):
        crop.save(terrain_dir / f"building_look_{i:02d}.png")

    contact_sheet(grass_crops + rock_crops, 6).save(review_dir / "terrain_contact.png")
    contact_sheet(building_crops, 4).save(review_dir / "architecture_contact.png")
    (ref_dir / "brown_rock_ATTRIBUTION.md").write_text(
        "# Brown Rock terrain authority\n\n"
        "Creator: Mushra Games / kodzegura\n"
        "License: OGA-BY 3.0\n"
        "Source: https://opengameart.org/content/brown-rock-tileset-top-down-rpg-pixel-art\n\n"
        "Note: free-form painted sheets (not a strict 32px autotile grid). "
        "Use as look/silhouette authority. SpriteAI tile32 generation spine is Lucifer + LA GALIGO + magecity.\n",
        encoding="utf-8",
    )

    # --- Lucifer + magecity as generation spine previews (tile32) ---
    gen_spine = auth_dir / "tile32_spine"
    gen_spine.mkdir(parents=True, exist_ok=True)
    foozle = add / FOOZLE
    for png in foozle.rglob("*.png"):
        if png.stat().st_size < 5_000_000:
            dest = gen_spine / f"lucifer_{png.name}"
            shutil.copy2(png, dest)
            break
    mage = add / "magecity.png"
    if mage.exists():
        im = Image.open(mage).convert("RGBA")
        prev = im.copy()
        prev.thumbnail((512, 512), Image.Resampling.NEAREST)
        prev.save(gen_spine / "magecity_preview.png")
        # keep original nearby for local review only if reasonable size
        if mage.stat().st_size < 2_000_000:
            shutil.copy2(mage, gen_spine / "magecity.png")

    # --- Lively NPCs actor authority ---
    lively_auth = auth_dir / "lively_npcs"
    lively_auth.mkdir(parents=True, exist_ok=True)
    sheet_dir = lively_dir / "sprite sheets" / "medieval"
    picks = {
        "jonah_adjacent_farmer": "farmer_01.png",
        "jonah_adjacent_adventurer": "adventurer_03.png",
        "npc_elder": "elder.png",
        "npc_merchant": "merchant.png",
        "animal_dog": "dog.png",
        "npc_villager": "villager_01.png",
    }
    actor_frames: dict[str, list[Image.Image]] = {}
    for key, filename in picks.items():
        src = sheet_dir / filename
        im = Image.open(src).convert("RGBA")
        shutil.copy2(src, lively_auth / filename)
        frames = slice_strip(im)
        actor_frames[key] = frames
        frames[0].save(actors_dir / f"{key}_idle.png")
        contact_sheet(frames, len(frames)).save(lively_auth / f"{key}_walk.png")

    # Elemental as supernatural-adjacent reference (not final demon)
    elemental = lively_dir / "sprite sheets" / "elementals" / "fire_knight.png"
    if elemental.exists():
        im = Image.open(elemental).convert("RGBA")
        shutil.copy2(elemental, lively_auth / "fire_knight.png")
        frames = slice_strip(im)
        actor_frames["demon_adjacent_fire_knight"] = frames
        frames[0].save(actors_dir / "demon_adjacent_idle.png")

    contact_sheet(
        [frames[0] for frames in actor_frames.values()],
        4,
    ).save(review_dir / "actor_contact.png")
    contact_sheet(actor_frames["jonah_adjacent_farmer"], 5).save(review_dir / "actor_authority_walk.png")
    (ref_dir / "lively_npcs_ATTRIBUTION.md").write_text(
        "# Lively NPCs actor authority\n\n"
        "Creator: chierit\n"
        "License: CC BY 4.0\n"
        "Attribution: chierit\n"
        "Source: https://chierit.itch.io/lively-npcs\n\n"
        "Used as readable 32px character authority. SpriteAI pxl32 / pxl32_v2 were trained on this pack.\n"
        "Chosen game style is CHIBI (pxl32_v2); Lively remains the readable NPC/proportion reference.\n",
        encoding="utf-8",
    )

    # --- Jonah identity seed from the-prophets 16x16 player ---
    seed_dir = auth_dir / "jonah_seed"
    seed_dir.mkdir(parents=True, exist_ok=True)
    player = library / "the-prophets" / "characters" / "player" / "player.png"
    sheep = library / "the-prophets" / "characters" / "innocents" / "sheep.png"
    imp = library / "the-prophets" / "characters" / "demons" / "imp.png"
    for src in (player, sheep, imp):
        if src.exists():
            shutil.copy2(src, seed_dir / src.name)
    if player.exists():
        im = Image.open(player).convert("RGBA")
        # Scale2x preview toward 32 conversation without claiming final art
        im.resize((im.size[0] * 2, im.size[1] * 2), Image.Resampling.NEAREST).save(
            seed_dir / "player_scale2x.png"
        )
        shutil.copy2(player, actors_dir / "jonah_seed_16.png")

    # Optional: copy preferred SpriteAI cast pick if present
    cast_dir = SPRITEAI_GENERATED / "cast32_v2_s2500"
    if cast_dir.exists():
        cast_out = auth_dir / "spriteai_cast32_v2_s2500"
        cast_out.mkdir(parents=True, exist_ok=True)
        for f in cast_dir.iterdir():
            if f.suffix.lower() in {".png", ".csv", ".md", ".txt"}:
                shutil.copy2(f, cast_out / f.name)

    palette = extract_palette(
        grass_crops + rock_crops + [frames[0] for frames in list(actor_frames.values())[:4]]
    )

    contract = {
        "schema_version": "1.2",
        "status": "authority-review-candidates",
        "generator": "tools/curate_golden_from_library.py",
        "library_root": str(library),
        "authorities": {
            "terrain_look": {
                "name": "Brown Rock Tileset",
                "slug": BROWN_ROCK,
                "path": str(brown_dir),
                "license": "OGA-BY-3.0",
                "attribution": "Mushra Games / kodzegura",
                "notes": "Free-form painted look authority. Not the SpriteAI tile32 training spine.",
            },
            "terrain_generation_spine": {
                "name": "Lucifer Exterior + Mage City (+ LA GALIGO in SpriteAI tile32)",
                "paths": [
                    str(add / FOOZLE),
                    str(add / "magecity.png"),
                    str(add / "pack_ale_lino"),
                ],
                "notes": "Matches G:\\SpriteAI tile32 LoRA sources for later generative tweaks.",
            },
            "actor_look": {
                "name": "Lively NPCs v3.1",
                "slug": "Lively_NPCs_v3.1",
                "path": str(lively_dir),
                "license": "CC-BY-4.0",
                "attribution": "chierit",
                "notes": "Readable NPC/character authority. SpriteAI pxl32 trained on this; game style target is chibi via pxl32_v2.",
            },
            "jonah_identity_seed": {
                "path": str(player),
                "notes": "16x16 the-prophets player costume/identity seed for SpriteAI restyle/cast.",
            },
        },
        "spriteai": {
            "root": r"G:\SpriteAI",
            "handoff": r"G:\SpriteAI\HANDOFF.md",
            "run": r"G:\SpriteAI\pipeline\run.bat",
            "loras": {
                "characters": "pxl32_v2 (chibi, default)",
                "tiles": "tile32_v1 strength 0.8",
            },
            "useful_commands": [
                r'G:\SpriteAI\pipeline\run.bat restyle E:\libraries\sprites\the-prophets\characters\player\player.png --describe "jonah prophet robe hood sandals chibi" --name jonah_restyle',
                r'G:\SpriteAI\pipeline\run.bat gen "32x32 top-down grass dirt road tile" --lora tile32 --lora-strength 0.8 --kind ground --name grass_probe',
                r"G:\SpriteAI\pipeline\run.bat cast --only player --version 2",
            ],
        },
        "palette_proposed_hex": palette,
        "review_sheets": [
            "review/terrain_contact.png",
            "review/architecture_contact.png",
            "review/actor_contact.png",
            "review/actor_authority_walk.png",
        ],
        "notes": [
            "Brown Rock + Lively NPCs are the starting review authorities.",
            "Custom Jonah production art should restyle the the-prophets player seed via SpriteAI.",
            "Do not treat nearest-neighbor downscales of Brown Rock crops as final autotiles.",
        ],
    }
    (OUTPUT / "contract.json").write_text(json.dumps(contract, indent=2) + "\n", encoding="utf-8")
    (OUTPUT / "README.md").write_text(
        "# Golden set — authority review\n\n"
        "Curated from `E:\\libraries\\sprites` by `tools/curate_golden_from_library.py`.\n\n"
        "## Authorities\n\n"
        "- **Terrain look:** Brown Rock (OGA-BY 3.0) — `authority/brown_rock/`, `review/terrain_contact.png`\n"
        "- **Actor look:** Lively NPCs (CC BY 4.0, credit chierit) — `authority/lively_npcs/`, `review/actor_contact.png`\n"
        "- **Jonah seed:** `the-prophets` 16x16 player — `authority/jonah_seed/`\n"
        "- **Tile generation spine:** Lucifer + magecity — `authority/tile32_spine/` (SpriteAI tile32)\n\n"
        "## Later tweaks (SpriteAI)\n\n"
        "```powershell\n"
        "G:\\SpriteAI\\pipeline\\run.bat restyle E:\\libraries\\sprites\\the-prophets\\characters\\player\\player.png --describe \"jonah prophet robe hood sandals chibi\" --name jonah_restyle\n"
        "G:\\SpriteAI\\pipeline\\run.bat gen \"32x32 top-down grass path tile\" --lora tile32 --lora-strength 0.8 --kind ground --name grass_probe\n"
        "```\n\n"
        "See `G:\\SpriteAI\\HANDOFF.md`.\n",
        encoding="utf-8",
    )

    # Label overlays on review sheets for clarity
    for review_name in ("terrain_contact.png", "actor_contact.png"):
        path = review_dir / review_name
        if path.exists():
            im = Image.open(path).convert("RGBA")
            draw = ImageDraw.Draw(im)
            draw.rectangle((0, 0, im.size[0] - 1, im.size[1] - 1), outline=(255, 255, 255, 60))
            im.save(path)

    print(f"Curated golden review into {OUTPUT}")
    print("Terrain authority: Brown Rock")
    print("Actor authority: Lively NPCs")
    print(f"Proposed palette colors: {len(palette)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
