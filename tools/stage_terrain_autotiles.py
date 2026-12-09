"""Stage SpriteAI tile32 production candidates into assets/golden/terrain/production/."""
from __future__ import annotations

import json
import shutil
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, r"G:\SpriteAI\pipeline")
from spriteai.palette import srgb_to_oklab  # noqa: E402

REPO = Path(__file__).resolve().parents[1]
GEN = Path(r"G:\SpriteAI\library\generated")
OUT = REPO / "assets" / "golden" / "terrain" / "production"
REVIEW = REPO / "assets" / "golden" / "review"


def seam_scores(tile: Image.Image) -> tuple[float, float]:
    lab = srgb_to_oklab(np.asarray(tile.convert("RGB")))

    def ratio(l):
        inner = np.sqrt(((l[:, 1:] - l[:, :-1]) ** 2).sum(-1)).mean()
        wrap = np.sqrt(((l[:, 0] - l[:, -1]) ** 2).sum(-1)).mean()
        return float(wrap / inner) if inner > 0 else 1.0

    return ratio(lab), ratio(lab.transpose(1, 0, 2))


def colours(im: Image.Image) -> int:
    a = np.asarray(im.convert("RGBA"))
    return len({tuple(p) for p in a.reshape(-1, 4) if p[3] > 0})


def score_tile(path: Path) -> dict:
    im = Image.open(path).convert("RGBA")
    h, v = seam_scores(im)
    return {
        "file": path.name,
        "path": str(path),
        "seam_h": round(float(h), 2),
        "seam_v": round(float(v), 2),
        "seam_max": round(float(max(h, v)), 2),
        "colours": colours(im),
        "opaque": bool(np.asarray(im)[..., 3].all()),
    }


def best_candidates(name: str, n: int = 3) -> list[dict]:
    cand = GEN / name / "candidates"
    rows = [score_tile(p) for p in sorted(cand.glob("*.png"))]
    rows.sort(key=lambda r: (r["seam_max"], r["colours"]))
    return rows[:n]


def load(path: Path) -> Image.Image:
    return Image.open(path).convert("RGBA")


def contact_row(tiles: list[Image.Image], scale: int = 8, labels: list[str] | None = None) -> Image.Image:
    pad = 4 * scale // 8
    cell = 32 * scale
    w = len(tiles) * (cell + pad) - pad
    h = cell + (20 if labels else 0)
    sheet = Image.new("RGBA", (w, h), (24, 24, 28, 255))
    draw = ImageDraw.Draw(sheet)
    try:
        font = ImageFont.truetype("consola.ttf", max(10, 12 * scale // 8))
    except OSError:
        font = ImageFont.load_default()
    for i, tile in enumerate(tiles):
        x = i * (cell + pad)
        sheet.paste(tile.resize((cell, cell), Image.NEAREST), (x, 0), tile.resize((cell, cell), Image.NEAREST))
        if labels:
            draw.text((x + 2, cell + 2), labels[i], fill=(220, 220, 220, 255), font=font)
    return sheet


def neighbor_grid(center: Image.Image, neighbors: dict[str, Image.Image], scale: int = 4) -> Image.Image:
    """3x3 with center interior and optional N/E/S/W/corners; missing slots use center."""
    grid = {
        "NW": neighbors.get("NW", center),
        "N": neighbors.get("N", center),
        "NE": neighbors.get("NE", center),
        "W": neighbors.get("W", center),
        "C": center,
        "E": neighbors.get("E", center),
        "SW": neighbors.get("SW", center),
        "S": neighbors.get("S", center),
        "SE": neighbors.get("SE", center),
    }
    order = ["NW", "N", "NE", "W", "C", "E", "SW", "S", "SE"]
    cell = 32 * scale
    sheet = Image.new("RGBA", (cell * 3, cell * 3), (0, 0, 0, 255))
    for i, key in enumerate(order):
        r, c = divmod(i, 3)
        t = grid[key].resize((cell, cell), Image.NEAREST)
        sheet.paste(t, (c * cell, r * cell), t)
    return sheet


def pick_first(name: str) -> Path:
    rows = best_candidates(name, 1)
    if not rows:
        raise FileNotFoundError(name)
    return Path(rows[0]["path"])


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    REVIEW.mkdir(parents=True, exist_ok=True)
    interiors_dir = OUT / "interiors"
    edges_dir = OUT / "transitions"
    interiors_dir.mkdir(exist_ok=True)
    edges_dir.mkdir(exist_ok=True)

    families = {
        "grass": "terrain_grass",
        "sand": "terrain_sand",
        "dirt": "terrain_dirt",
        "stone": "terrain_stone",
        "water": "terrain_water",
    }
    report: dict = {"params": {"lora": "tile32_v1", "strength": 0.8, "tone": "bright colours"}, "interiors": {}, "transitions": {}}

    interior_tiles: dict[str, list[Image.Image]] = {}
    for fam, gen_name in families.items():
        rows = best_candidates(gen_name, 3)
        report["interiors"][fam] = rows
        imgs = []
        for i, row in enumerate(rows, start=1):
            src = Path(row["path"])
            dst = interiors_dir / f"{fam}_{i:02d}.png"
            shutil.copy2(src, dst)
            preview = GEN / gen_name / "preview" / (src.stem + "_x8.png")
            if preview.exists():
                shutil.copy2(preview, interiors_dir / f"{fam}_{i:02d}_x8.png")
            imgs.append(load(dst))
            row["installed"] = str(dst.relative_to(REPO)).replace("\\", "/")
        interior_tiles[fam] = imgs
        contact_row(imgs, 8, [f"{fam}{i} s{rows[i-1]['seam_max']}" for i in range(1, len(imgs) + 1)]).save(
            interiors_dir / f"{fam}_contact_x8.png"
        )

    # Transition picks: first candidate (index 0) for each gen folder — often cleaner than #1 in our runs
    transition_map = {
        "grass_sand_s": "terrain_grass_sand_s",
        "grass_sand_n": "terrain_grass_sand_n",
        "grass_sand_e": "terrain_grass_sand_e",
        "grass_sand_w": "terrain_grass_sand_w",
        "grass_sand_se": "terrain_grass_sand_se",
        "grass_sand_sw": "terrain_grass_sand_sw",
        "grass_dirt_s": "terrain_grass_dirt_s",
        "grass_dirt_e": "terrain_grass_dirt_e",
        "grass_dirt_se": "terrain_grass_dirt_se",
        "sand_water_s": "terrain_sand_water_s",
        "sand_water_e": "terrain_sand_water_e",
        "sand_water_se": "terrain_sand_water_se",
    }
    trans_imgs: dict[str, Image.Image] = {}
    for key, gen_name in transition_map.items():
        # Prefer lowest seam_max among opaque tiles; transitions often have high seam by design
        rows = best_candidates(gen_name, 2)
        # Prefer candidate 0 from seed batch visually more often — still record both; install best by seam
        chosen = rows[0]
        src = Path(chosen["path"])
        dst = edges_dir / f"{key}.png"
        shutil.copy2(src, dst)
        preview = GEN / gen_name / "preview" / (src.stem + "_x8.png")
        if preview.exists():
            shutil.copy2(preview, edges_dir / f"{key}_x8.png")
        chosen["installed"] = str(dst.relative_to(REPO)).replace("\\", "/")
        report["transitions"][key] = chosen
        trans_imgs[key] = load(dst)

    # Family contact strip
    fam_order = ["grass", "sand", "dirt", "stone", "water"]
    best_each = [interior_tiles[f][0] for f in fam_order]
    contact_row(best_each, 8, fam_order).save(REVIEW / "terrain_autotile_interiors.png")

    # Transition contact
    t_keys = list(transition_map.keys())
    contact_row([trans_imgs[k] for k in t_keys], 4, t_keys).save(REVIEW / "terrain_autotile_transitions.png")

    # Neighbor proofs
    grass = interior_tiles["grass"][0]
    sand = interior_tiles["sand"][0]
    dirt = interior_tiles["dirt"][0]
    water = interior_tiles["water"][0]

    # Grass interior 3x3 (self-tile seam proof)
    neighbor_grid(grass, {}).save(REVIEW / "neighbor_proof_grass.png")
    neighbor_grid(sand, {}).save(REVIEW / "neighbor_proof_sand.png")
    neighbor_grid(dirt, {}).save(REVIEW / "neighbor_proof_dirt.png")
    neighbor_grid(water, {}).save(REVIEW / "neighbor_proof_water.png")
    neighbor_grid(interior_tiles["stone"][0], {}).save(REVIEW / "neighbor_proof_stone.png")

    # Grass island in sand (uses transitions where available; flips for missing mirrors)
    def flip_h(im: Image.Image) -> Image.Image:
        return im.transpose(Image.FLIP_LEFT_RIGHT)

    def flip_v(im: Image.Image) -> Image.Image:
        return im.transpose(Image.FLIP_TOP_BOTTOM)

    gs = {
        "N": trans_imgs["grass_sand_n"],
        "S": trans_imgs["grass_sand_s"],
        "E": trans_imgs["grass_sand_e"],
        "W": trans_imgs["grass_sand_w"],
        "SE": trans_imgs["grass_sand_se"],
        "SW": trans_imgs["grass_sand_sw"],
        "NE": flip_v(trans_imgs["grass_sand_se"]),
        "NW": flip_v(trans_imgs["grass_sand_sw"]),
    }
    # Center grass, surround with sand transitions — for a sand field with grass center,
    # cardinal transitions should put sand on the outside. Our gens are "grass with sand along X",
    # so center=grass and edges show sand outward.
    neighbor_grid(grass, gs, scale=4).save(REVIEW / "neighbor_proof_grass_sand.png")

    gd = {
        "S": trans_imgs["grass_dirt_s"],
        "E": trans_imgs["grass_dirt_e"],
        "SE": trans_imgs["grass_dirt_se"],
        "N": flip_v(trans_imgs["grass_dirt_s"]),
        "W": flip_h(trans_imgs["grass_dirt_e"]),
        "SW": flip_h(trans_imgs["grass_dirt_se"]),
        "NE": flip_v(trans_imgs["grass_dirt_se"]),
        "NW": flip_h(flip_v(trans_imgs["grass_dirt_se"])),
    }
    neighbor_grid(grass, gd, scale=4).save(REVIEW / "neighbor_proof_grass_dirt.png")

    sw = {
        "S": trans_imgs["sand_water_s"],
        "E": trans_imgs["sand_water_e"],
        "SE": trans_imgs["sand_water_se"],
        "N": flip_v(trans_imgs["sand_water_s"]),
        "W": flip_h(trans_imgs["sand_water_e"]),
        "SW": flip_h(trans_imgs["sand_water_se"]),
        "NE": flip_v(trans_imgs["sand_water_se"]),
        "NW": flip_h(flip_v(trans_imgs["sand_water_se"])),
    }
    neighbor_grid(sand, sw, scale=4).save(REVIEW / "neighbor_proof_sand_water.png")

    # Combined overview
    proofs = [
        REVIEW / "neighbor_proof_grass.png",
        REVIEW / "neighbor_proof_sand.png",
        REVIEW / "neighbor_proof_dirt.png",
        REVIEW / "neighbor_proof_stone.png",
        REVIEW / "neighbor_proof_water.png",
        REVIEW / "neighbor_proof_grass_sand.png",
        REVIEW / "neighbor_proof_grass_dirt.png",
        REVIEW / "neighbor_proof_sand_water.png",
    ]
    thumbs = [load(p).resize((96, 96), Image.NEAREST) for p in proofs]
    overview = contact_row(thumbs, 1, [p.stem.replace("neighbor_proof_", "") for p in proofs])
    # contact_row with scale 1 expects 32px tiles; rebuild manually
    labels = [p.stem.replace("neighbor_proof_", "") for p in proofs]
    cell, pad = 96, 8
    sheet = Image.new("RGBA", (len(thumbs) * (cell + pad) - pad, cell + 28), (24, 24, 28, 255))
    draw = ImageDraw.Draw(sheet)
    try:
        font = ImageFont.truetype("consola.ttf", 11)
    except OSError:
        font = ImageFont.load_default()
    for i, th in enumerate(thumbs):
        x = i * (cell + pad)
        sheet.paste(th, (x, 0))
        draw.text((x + 2, cell + 4), labels[i][:14], fill=(220, 220, 220, 255), font=font)
    sheet.save(REVIEW / "neighbor_proof.png")

    (OUT / "report.json").write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(json.dumps({
        "out": str(OUT),
        "interiors": {k: [(r["file"], r["seam_max"], r["colours"]) for r in v] for k, v in report["interiors"].items()},
        "transitions": {k: (v["file"], v["seam_max"]) for k, v in report["transitions"].items()},
        "reviews": [str(p.relative_to(REPO)).replace("\\", "/") for p in sorted(REVIEW.glob("*terrain_autotile*"))]
        + [str(p.relative_to(REPO)).replace("\\", "/") for p in sorted(REVIEW.glob("neighbor_proof*.png"))],
    }, indent=2))


if __name__ == "__main__":
    main()
