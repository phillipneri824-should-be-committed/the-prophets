"""Stage road geometry: keep best tile32 road_h, derive V by rotate, mask complex shapes."""
from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "tools"))
from stage_terrain_followon import (  # noqa: E402
    REVIEW,
    OUT,
    contact_row,
    flip_h,
    load,
    neighbor_grid,
    overview_strip,
    score_tile,
)

GEN = Path(r"G:\SpriteAI\library\generated")


def compose(grass: np.ndarray, dirt: np.ndarray, mask: np.ndarray) -> Image.Image:
    out = grass.copy()
    out[mask] = dirt[mask]
    return Image.fromarray(out, "RGBA")


def band_h(y0: int = 12, y1: int = 20) -> np.ndarray:
    m = np.zeros((32, 32), dtype=bool)
    m[y0:y1, :] = True
    return m


def band_v(x0: int = 12, x1: int = 20) -> np.ndarray:
    m = np.zeros((32, 32), dtype=bool)
    m[:, x0:x1] = True
    return m


def bend_se() -> np.ndarray:
    m = np.zeros((32, 32), dtype=bool)
    m[12:20, 12:] = True
    m[12:, 12:20] = True
    return m


def cross() -> np.ndarray:
    return band_h() | band_v()


def tee_n() -> np.ndarray:
    m = band_h()
    m[:20, 12:20] = True
    return m


def cap_s() -> np.ndarray:
    m = np.zeros((32, 32), dtype=bool)
    m[4:20, 12:20] = True
    m[18:22, 13:19] = True
    m[20:23, 14:18] = True
    return m


def main() -> None:
    roads_dir = OUT / "roads"
    roads_dir.mkdir(parents=True, exist_ok=True)
    REVIEW.mkdir(parents=True, exist_ok=True)

    grass = load(OUT / "interiors/grass_01.png")
    dirt = load(OUT / "interiors/dirt_01.png")
    ga = np.asarray(grass)
    da = np.asarray(dirt)

    road_h_src = GEN / "terrain_road_h/candidates/gen_541_1.png"
    road_h = Image.open(road_h_src).convert("RGBA")
    road_v = road_h.transpose(Image.ROTATE_90)

    tiles = {
        "road_h": road_h,
        "road_v": road_v,
        "road_bend_se": compose(ga, da, bend_se()),
        "road_cross": compose(ga, da, cross()),
        "road_tee_n": compose(ga, da, tee_n()),
        "road_cap_s": compose(ga, da, cap_s()),
    }

    report_path = OUT / "report.json"
    report = json.loads(report_path.read_text(encoding="utf-8"))
    report["roads"] = {}

    for key, im in tiles.items():
        dst = roads_dir / f"{key}.png"
        im.save(dst)
        im.resize((256, 256), Image.NEAREST).save(roads_dir / f"{key}_x8.png")
        meta = score_tile(dst)
        meta["installed"] = str(dst.relative_to(REPO)).replace("\\", "/")
        if key == "road_h":
            meta["source"] = "gen_541_1"
            meta["method"] = "spriteai"
        elif key == "road_v":
            meta["source"] = "rotate90(gen_541_1)"
            meta["method"] = "derived-rotate"
        else:
            meta["source"] = "compose(grass_01, dirt_01) geometric mask"
            meta["method"] = "procedural-mask"
        report["roads"][key] = meta
        print(key, meta["method"], "seam", meta["seam_max"], "colours", meta["colours"])

    keys = list(tiles.keys())
    contact_row([tiles[k] for k in keys], 4, keys).save(REVIEW / "terrain_followon_roads.png")

    road_neighbors = {
        "N": tiles["road_v"],
        "S": tiles["road_cap_s"],
        "E": tiles["road_h"],
        "W": tiles["road_h"],
        "NE": tiles["road_bend_se"],
        "NW": flip_h(tiles["road_bend_se"]),
        "SE": tiles["road_bend_se"],
        "SW": flip_h(tiles["road_bend_se"]),
    }
    neighbor_grid(tiles["road_cross"], road_neighbors, 4).save(REVIEW / "neighbor_proof_roads.png")
    neighbor_grid(
        tiles["road_h"],
        {
            "E": tiles["road_h"],
            "W": tiles["road_h"],
            "N": grass,
            "S": grass,
            "NE": grass,
            "NW": grass,
            "SE": grass,
            "SW": grass,
        },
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

    report.setdefault("followon", {})
    report["followon"]["roads_note"] = (
        "road_h from tile32 gen_541_1; road_v = 90deg rotate; bend/cross/tee/cap composed "
        "from grass_01+dirt_01 masks (tile32 failed reliable complex road geometry)."
    )
    report_path.write_text(json.dumps(report, indent=2), encoding="utf-8")
    print("updated", report_path)


if __name__ == "__main__":
    main()
