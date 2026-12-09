"""Stage mountain/hill + full coast/road follow-on tiles into golden terrain production."""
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
        resized = tile.resize((cell, cell), Image.NEAREST)
        sheet.paste(resized, (x, 0), resized)
        if labels:
            draw.text((x + 2, cell + 2), labels[i], fill=(220, 220, 220, 255), font=font)
    return sheet


def neighbor_grid(center: Image.Image, neighbors: dict[str, Image.Image], scale: int = 4) -> Image.Image:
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


def install_interior(fam: str, gen_name: str, report: dict, interiors_dir: Path) -> list[Image.Image]:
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
    contact_row(imgs, 8, [f"{fam}{i} s{rows[i - 1]['seam_max']}" for i in range(1, len(imgs) + 1)]).save(
        interiors_dir / f"{fam}_contact_x8.png"
    )
    return imgs


def install_map(mapping: dict[str, str], report_key: str, report: dict, out_dir: Path) -> dict[str, Image.Image]:
    out_dir.mkdir(parents=True, exist_ok=True)
    imgs: dict[str, Image.Image] = {}
    report.setdefault(report_key, {})
    for key, gen_name in mapping.items():
        rows = best_candidates(gen_name, 2)
        chosen = rows[0]
        src = Path(chosen["path"])
        dst = out_dir / f"{key}.png"
        shutil.copy2(src, dst)
        preview = GEN / gen_name / "preview" / (src.stem + "_x8.png")
        if preview.exists():
            shutil.copy2(preview, out_dir / f"{key}_x8.png")
        chosen["installed"] = str(dst.relative_to(REPO)).replace("\\", "/")
        report[report_key][key] = chosen
        imgs[key] = load(dst)
    return imgs


def flip_h(im: Image.Image) -> Image.Image:
    return im.transpose(Image.FLIP_LEFT_RIGHT)


def flip_v(im: Image.Image) -> Image.Image:
    return im.transpose(Image.FLIP_TOP_BOTTOM)


def overview_strip(paths: list[Path], out: Path, labels: list[str] | None = None) -> None:
    labels = labels or [p.stem.replace("neighbor_proof_", "") for p in paths]
    thumbs = [load(p).resize((96, 96), Image.NEAREST) for p in paths]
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
        draw.text((x + 2, cell + 4), labels[i][:16], fill=(220, 220, 220, 255), font=font)
    sheet.save(out)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    REVIEW.mkdir(parents=True, exist_ok=True)
    interiors_dir = OUT / "interiors"
    edges_dir = OUT / "transitions"
    roads_dir = OUT / "roads"
    interiors_dir.mkdir(exist_ok=True)
    edges_dir.mkdir(exist_ok=True)

    report_path = OUT / "report.json"
    report = json.loads(report_path.read_text(encoding="utf-8")) if report_path.exists() else {
        "params": {"lora": "tile32_v1", "strength": 0.8, "tone": "bright colours"},
        "interiors": {},
        "transitions": {},
    }
    report["followon"] = {
        "status": "candidates-ready",
        "date": "2026-12-08",
        "params": {"lora": "tile32_v1", "strength": 0.8, "tone": "bright colours"},
    }

    hill = install_interior("hill", "terrain_hill", report, interiors_dir)
    mountain = install_interior("mountain", "terrain_mountain", report, interiors_dir)

    foothill_map = {
        "grass_hill_s": "terrain_grass_hill_s",
        "grass_hill_e": "terrain_grass_hill_e",
        "grass_hill_se": "terrain_grass_hill_se",
        "stone_hill_s": "terrain_stone_hill_s",
        "stone_hill_e": "terrain_stone_hill_e",
        "stone_hill_se": "terrain_stone_hill_se",
    }
    coast_map = {
        "sand_water_n": "terrain_sand_water_n",
        "sand_water_w": "terrain_sand_water_w",
        "sand_water_sw": "terrain_sand_water_sw",
        "sand_water_ne": "terrain_sand_water_ne",
        "sand_water_nw": "terrain_sand_water_nw",
        "grass_water_s": "terrain_grass_water_s",
        "grass_water_e": "terrain_grass_water_e",
        "grass_water_se": "terrain_grass_water_se",
    }
    # Do not reinstall sand_water_s/e/se — those belong to the signed-off slice on disk.

    road_map = {
        "road_h": "terrain_road_h",
        "road_v": "terrain_road_v",
        "road_bend_se": "terrain_road_bend_se",
        "road_cross": "terrain_road_cross",
        "road_tee_n": "terrain_road_tee_n",
        "road_cap_s": "terrain_road_cap_s",
    }

    foothill = install_map(foothill_map, "transitions", report, edges_dir)
    coast = install_map(coast_map, "transitions", report, edges_dir)
    roads = install_map(road_map, "roads", report, roads_dir)

    # Contact sheets
    contact_row([hill[0], mountain[0]], 8, ["hill", "mountain"]).save(REVIEW / "terrain_followon_interiors.png")
    fh_keys = list(foothill_map.keys())
    contact_row([foothill[k] for k in fh_keys], 4, fh_keys).save(REVIEW / "terrain_followon_foothill.png")
    coast_keys = sorted(coast.keys())
    contact_row([coast[k] for k in coast_keys], 4, coast_keys).save(REVIEW / "terrain_followon_coast.png")
    road_keys = list(road_map.keys())
    contact_row([roads[k] for k in road_keys], 4, road_keys).save(REVIEW / "terrain_followon_roads.png")

    # Neighbor proofs
    grass = load(interiors_dir / "grass_01.png")
    sand = load(interiors_dir / "sand_01.png")
    stone = load(interiors_dir / "stone_01.png")
    water = load(interiors_dir / "water_01.png")

    neighbor_grid(hill[0], {}).save(REVIEW / "neighbor_proof_hill.png")
    neighbor_grid(mountain[0], {}).save(REVIEW / "neighbor_proof_mountain.png")

    gh = {
        "S": foothill["grass_hill_s"],
        "E": foothill["grass_hill_e"],
        "SE": foothill["grass_hill_se"],
        "N": flip_v(foothill["grass_hill_s"]),
        "W": flip_h(foothill["grass_hill_e"]),
        "SW": flip_h(foothill["grass_hill_se"]),
        "NE": flip_v(foothill["grass_hill_se"]),
        "NW": flip_h(flip_v(foothill["grass_hill_se"])),
    }
    neighbor_grid(grass, gh, 4).save(REVIEW / "neighbor_proof_grass_hill.png")

    sh = {
        "S": foothill["stone_hill_s"],
        "E": foothill["stone_hill_e"],
        "SE": foothill["stone_hill_se"],
        "N": flip_v(foothill["stone_hill_s"]),
        "W": flip_h(foothill["stone_hill_e"]),
        "SW": flip_h(foothill["stone_hill_se"]),
        "NE": flip_v(foothill["stone_hill_se"]),
        "NW": flip_h(flip_v(foothill["stone_hill_se"])),
    }
    neighbor_grid(stone, sh, 4).save(REVIEW / "neighbor_proof_stone_hill.png")

    # Full sand-water coast using authored cardinals/corners where available
    sw = {
        "N": coast.get("sand_water_n") or flip_v(load(edges_dir / "sand_water_s.png")),
        "S": load(edges_dir / "sand_water_s.png") if (edges_dir / "sand_water_s.png").exists() else coast.get("sand_water_s"),
        "E": load(edges_dir / "sand_water_e.png") if (edges_dir / "sand_water_e.png").exists() else coast.get("sand_water_e"),
        "W": coast["sand_water_w"],
        "SE": load(edges_dir / "sand_water_se.png") if (edges_dir / "sand_water_se.png").exists() else coast.get("sand_water_se"),
        "SW": coast["sand_water_sw"],
        "NE": coast["sand_water_ne"],
        "NW": coast["sand_water_nw"],
    }
    neighbor_grid(sand, sw, 4).save(REVIEW / "neighbor_proof_sand_water_full.png")

    gw = {
        "S": coast["grass_water_s"],
        "E": coast["grass_water_e"],
        "SE": coast["grass_water_se"],
        "N": flip_v(coast["grass_water_s"]),
        "W": flip_h(coast["grass_water_e"]),
        "SW": flip_h(coast["grass_water_se"]),
        "NE": flip_v(coast["grass_water_se"]),
        "NW": flip_h(flip_v(coast["grass_water_se"])),
    }
    neighbor_grid(grass, gw, 4).save(REVIEW / "neighbor_proof_grass_water.png")

    # Road path proof: cross in center with H/V arms and bend/cap/tee accents
    road_neighbors = {
        "N": roads["road_v"],
        "S": roads["road_cap_s"],
        "E": roads["road_h"],
        "W": roads["road_h"],
        "NE": roads["road_bend_se"],
        "NW": flip_h(roads["road_bend_se"]),
        "SE": roads["road_bend_se"],
        "SW": flip_h(roads["road_bend_se"]),
    }
    neighbor_grid(roads["road_cross"], road_neighbors, 4).save(REVIEW / "neighbor_proof_roads.png")
    # Also a straight H strip continuity check
    neighbor_grid(
        roads["road_h"],
        {"E": roads["road_h"], "W": roads["road_h"], "N": grass, "S": grass, "NE": grass, "NW": grass, "SE": grass, "SW": grass},
        4,
    ).save(REVIEW / "neighbor_proof_road_h.png")

    proofs = [
        REVIEW / "neighbor_proof_hill.png",
        REVIEW / "neighbor_proof_mountain.png",
        REVIEW / "neighbor_proof_grass_hill.png",
        REVIEW / "neighbor_proof_stone_hill.png",
        REVIEW / "neighbor_proof_sand_water_full.png",
        REVIEW / "neighbor_proof_grass_water.png",
        REVIEW / "neighbor_proof_roads.png",
        REVIEW / "neighbor_proof_road_h.png",
    ]
    overview_strip(proofs, REVIEW / "neighbor_proof_followon.png")

    report_path.write_text(json.dumps(report, indent=2), encoding="utf-8")
    summary = {
        "interiors": {
            "hill": [(r["file"], r["seam_max"], r["colours"]) for r in report["interiors"]["hill"]],
            "mountain": [(r["file"], r["seam_max"], r["colours"]) for r in report["interiors"]["mountain"]],
        },
        "foothill": {k: (report["transitions"][k]["file"], report["transitions"][k]["seam_max"]) for k in foothill_map},
        "coast_new": {k: (report["transitions"][k]["file"], report["transitions"][k]["seam_max"]) for k in coast_map},
        "roads": {k: (report["roads"][k]["file"], report["roads"][k]["seam_max"]) for k in road_map},
        "reviews": [
            "assets/golden/review/terrain_followon_interiors.png",
            "assets/golden/review/terrain_followon_foothill.png",
            "assets/golden/review/terrain_followon_coast.png",
            "assets/golden/review/terrain_followon_roads.png",
            "assets/golden/review/neighbor_proof_followon.png",
        ],
    }
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
