# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow>=10"]
# ///
"""Build the squashed-scale Near East overworld (story 2.3, whole map).

Ported from the prototype (git 5bbaa74, tools/map/build_near_east_map.py) and retargeted to the
repo's 32 px world: the geography, warp and site snapping are unchanged, the tile art comes from
the Brown Rock atlas (assets/terrain/near_east/terrain_atlas.json) and sites come from
scripts/data/sites.json.

Geography is written in real longitude / latitude, then warped onto a tile grid: the land of
Israel gets a fine scale, and Egypt, the desert and Mesopotamia are squashed (docs/world-map.md).
Each tile is classified (sea, lake, river, grass, sand, open desert, hills, mountains, road),
coasts are auto-tiled, and the result is written as two tile layers for the Godot painter.

Writes (assets/terrain/near_east/):
    ground.png   one pixel per tile: R = 1 (+128 if the cell blocks walking);
                 G = atlas column, B = atlas row (terrain_atlas.png, 32 px cells)
    relief.png   same encoding, no flag: hills and mountains drawn over the ground
    overview.png one pixel per tile in flat colours, for the whole-map view (story 5.3)
    map.json     size, tile size, where each site landed (tile, return spawn), region labels,
                 measured travel times

Sites are read from the registry, scripts/data/sites.json (story 5.2): add a row there and rerun.

Run from the repo root:
    uv run tools/map/build_near_east_map.py [--preview PATH]

Then repaint in Godot (scripts/ui/near_east_map.gd).
"""

from __future__ import annotations

import argparse
import heapq
import json
import math
import re
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
OUT_DIR = ROOT / "assets/terrain/near_east"
ATLAS_MANIFEST = OUT_DIR / "terrain_atlas.json"
REGISTRY = ROOT / "scripts/data/sites.json"
GRAYBOX_CONFIG = ROOT / "scripts/graybox_config.gd"

TILE_PX = 32
MAP_VERSION = 1


def _walk_speed() -> float:
    """The walk speed travel times are measured at: GrayboxConfig.TOP_DOWN_SPEED (px/s)."""
    text = GRAYBOX_CONFIG.read_text(encoding="utf-8")
    m = re.search(r"const\s+TOP_DOWN_SPEED\s*:?=?\s*([0-9.]+)", text)
    if not m:
        raise SystemExit("scripts/graybox_config.gd: TOP_DOWN_SPEED not found")
    return float(m.group(1))


WALK_SPEED = _walk_speed()

# --- Warp: piecewise-linear lon/lat -> tile, fine over Israel, squashed elsewhere ----------

# (lon, tile x) breakpoints; slope = tiles per degree.
X_KNOTS = [(29.5, 0.0), (34.2, 66.0), (36.8, 232.0), (48.5, 384.0)]
# (lat, tile y) breakpoints; north is up (y grows southward).
Y_KNOTS = [(38.5, 0.0), (34.8, 52.0), (30.8, 308.0), (28.5, 340.0)]
W, H = 384, 340


def _interp(v: float, knots: list[tuple[float, float]]) -> float:
    for (a0, b0), (a1, b1) in zip(knots, knots[1:]):
        lo, hi = min(a0, a1), max(a0, a1)
        if lo <= v <= hi:
            return b0 + (v - a0) * (b1 - b0) / (a1 - a0)
    # Clamp outside the range.
    return knots[0][1] if (v - knots[0][0]) * (knots[1][0] - knots[0][0]) < 0 else knots[-1][1]


def _inv(t: float, knots: list[tuple[float, float]]) -> float:
    return _interp(t, [(b, a) for a, b in knots])


def to_tile(lon: float, lat: float) -> tuple[float, float]:
    return _interp(lon, X_KNOTS), _interp(lat, Y_KNOTS)


def to_lonlat(tx: float, ty: float) -> tuple[float, float]:
    return _inv(tx, X_KNOTS), _inv(ty, Y_KNOTS)


# --- Geography (lon, lat) -------------------------------------------------------------------

MEDITERRANEAN = [
    (29.0, 36.3), (29.6, 36.2), (30.4, 36.4), (30.7, 36.88), (31.5, 36.7), (32.0, 36.55),
    (32.8, 36.03), (33.6, 36.15), (34.0, 36.3), (34.6, 36.8), (35.2, 36.6), (35.9, 36.8),
    (36.17, 36.6), (35.95, 36.1), (35.78, 35.52), (35.9, 35.0), (35.85, 34.45), (35.64, 34.12),
    (35.5, 33.9), (35.37, 33.56), (35.2, 33.27), (35.07, 32.93), (34.95, 32.82), (34.89, 32.5),
    (34.74, 32.05), (34.55, 31.67), (34.42, 31.5), (34.2, 31.3), (33.8, 31.13), (33.2, 31.15),
    (32.55, 31.05), (32.3, 31.27), (31.85, 31.52), (31.0, 31.6), (30.35, 31.45), (29.9, 31.2),
    (29.4, 30.95), (29.0, 30.9),
]
CYPRUS = [(32.3, 34.75), (32.9, 34.65), (33.6, 34.85), (34.1, 35.05), (34.6, 35.7), (33.9, 35.35),
          (33.0, 35.4), (32.4, 35.1)]
GULF_OF_SUEZ = [(32.45, 29.97), (32.62, 29.95), (33.65, 28.5), (33.05, 28.5)]
GULF_OF_AQABA = [(34.9, 29.55), (35.02, 29.52), (34.65, 28.5), (34.4, 28.5)]
PERSIAN_GULF = [(47.75, 30.0), (48.6, 30.05), (48.6, 28.4), (47.45, 28.4), (47.7, 29.4)]

GALILEE = ((35.59, 32.82), 0.06, 0.1)  # centre, lon radius, lat radius
DEAD_SEA = ((35.5, 31.43), 0.075, 0.33)

RIVERS = {
    "jordan": ([(35.62, 33.25), (35.6, 33.0), (35.6, 32.9), (35.57, 32.72), (35.55, 32.4),
                (35.52, 32.1), (35.55, 31.8), (35.53, 31.74)], 1),
    "nile": ([(31.1, 28.4), (30.9, 28.9), (31.1, 29.4), (31.22, 29.85), (31.2, 30.2)], 2),
    "nile_rosetta": ([(31.2, 30.2), (30.8, 30.6), (30.5, 31.1), (30.37, 31.48)], 1),
    "nile_damietta": ([(31.2, 30.2), (31.3, 30.7), (31.6, 31.1), (31.82, 31.55)], 1),
    "euphrates": ([(39.0, 38.6), (38.4, 37.6), (38.0, 37.0), (38.0, 36.8), (38.2, 36.3),
                   (38.6, 35.95), (39.0, 35.95), (40.1, 35.3), (40.9, 34.5), (41.4, 34.4),
                   (42.0, 34.1), (42.8, 33.5), (43.6, 33.1), (44.3, 32.7), (44.5, 32.45),
                   (45.0, 32.0), (45.6, 31.3), (46.4, 31.0), (47.0, 30.95), (47.43, 31.0),
                   (48.0, 30.5), (48.3, 30.1)], 2),
    "tigris": ([(39.8, 38.6), (40.2, 37.9), (41.2, 37.6), (42.2, 37.3), (42.7, 36.9),
                (43.05, 36.4), (43.3, 35.9), (43.35, 35.46), (43.6, 34.8), (44.2, 34.1),
                (44.4, 33.3), (45.2, 32.6), (46.0, 32.0), (46.8, 31.5), (47.43, 31.0)], 2),
}

MOUNTAINS = {
    "lebanon": [(35.65, 33.7), (35.95, 34.0), (36.2, 34.4), (36.35, 34.6), (36.15, 34.68),
                (35.9, 34.38), (35.7, 34.08), (35.55, 33.78)],
    "anti_lebanon": [(35.8, 33.3), (35.95, 33.45), (36.3, 33.8), (36.6, 34.2), (36.45, 34.3),
                     (36.15, 33.95), (35.85, 33.62), (35.72, 33.36)],
    "taurus": [(28.9, 38.7), (28.9, 37.2), (30.7, 37.15), (32.0, 37.0), (33.0, 36.85),
               (34.0, 36.95), (34.8, 37.15), (35.6, 37.3), (36.4, 37.2), (36.7, 37.5),
               (37.5, 37.7), (38.5, 37.95), (39.5, 38.0), (40.5, 37.95), (41.5, 37.75),
               (42.5, 37.55), (43.5, 37.4), (44.6, 37.2), (45.0, 38.7)],
    "zagros": [(44.6, 37.2), (45.0, 38.7), (48.7, 38.7), (48.7, 31.8), (48.0, 31.6),
               (47.4, 32.3), (46.6, 33.0), (46.0, 33.6), (45.5, 34.3), (45.1, 35.0),
               (44.8, 35.8), (44.5, 36.4)],
    "sinai": [(33.5, 28.45), (33.7, 28.95), (34.05, 29.05), (34.3, 28.75), (34.2, 28.45)],
}
SNOW = [  # high cores drawn as snowy peaks (no snow tile in the Brown Rock set: see map.json note)
    [(35.65, 33.2), (36.15, 33.2), (36.15, 33.62), (35.65, 33.62)],  # Hermon, south end of the range
    [(28.9, 38.7), (28.9, 37.6), (45.0, 37.9), (45.0, 38.7)],  # high Taurus
    [(45.8, 38.7), (45.6, 35.5), (46.6, 34.2), (48.7, 33.0), (48.7, 38.7)],  # high Zagros
]

HILLS = [
    [(34.95, 31.35), (35.3, 31.35), (35.3, 32.0), (34.98, 32.0)],  # Judean hills
    [(35.05, 32.0), (35.38, 32.0), (35.4, 32.5), (35.08, 32.55)],  # Samaria
    [(35.18, 32.65), (35.5, 32.65), (35.55, 33.1), (35.22, 33.1)],  # Galilee
    [(35.65, 31.15), (35.95, 31.15), (35.95, 32.55), (35.68, 32.55)],  # Gilead and Moab
    [(36.4, 36.3), (37.4, 36.3), (38.6, 36.9), (37.0, 37.0)],  # northern foothills
]

GRASS = [
    # Land of Israel, Lebanon coast and western Syria.
    [(34.15, 31.3), (34.6, 31.32), (35.0, 31.2), (35.4, 31.2), (35.95, 31.1), (36.3, 32.4),
     (36.6, 33.0), (36.95, 33.6), (37.15, 34.5), (37.3, 35.4), (37.6, 36.2), (36.9, 36.6),
     (36.2, 36.7), (35.6, 35.6), (35.3, 34.0), (34.6, 32.6), (34.1, 31.6)],
    # Fertile Crescent arc, Harran to Nineveh.
    [(36.6, 35.6), (38.0, 35.9), (40.0, 35.9), (41.5, 35.7), (42.8, 35.2), (43.8, 35.0),
     (44.6, 36.4), (44.6, 37.2), (43.5, 37.4), (42.5, 37.55), (41.5, 37.75), (40.5, 37.95),
     (39.0, 38.0), (37.5, 37.7), (36.6, 37.3)],
    # Mesopotamian alluvium between the rivers.
    [(43.6, 34.2), (44.6, 34.0), (45.8, 33.0), (46.9, 31.8), (47.7, 30.9), (47.0, 30.6),
     (46.0, 30.9), (45.0, 31.6), (44.0, 32.4), (43.3, 33.2)],
    # Cilician and Anatolian coast below the Taurus.
    [(28.9, 36.3), (36.5, 36.3), (36.5, 37.3), (28.9, 37.3)],
    # Nile delta.
    [(31.2, 30.1), (29.85, 31.3), (31.0, 31.65), (32.3, 31.35), (31.95, 30.9)],
    CYPRUS,
]
RIVER_GRASS = {"nile": 3, "euphrates": 4, "tigris": 4, "jordan": 2}

DUNES = [
    # Syrian and Arabian desert.
    [(36.9, 34.6), (38.2, 35.2), (39.6, 34.9), (40.4, 34.3), (41.4, 33.9), (42.4, 33.3),
     (43.2, 32.7), (44.0, 32.0), (44.8, 31.3), (45.4, 30.6), (46.6, 30.3), (47.3, 29.6),
     (47.4, 28.3), (36.3, 28.3), (36.6, 29.3), (36.5, 30.6), (36.6, 31.6), (36.9, 32.4),
     (37.2, 33.2), (37.0, 34.0)],
    # Sinai and the southern Negev.
    [(32.65, 30.9), (33.6, 30.95), (34.3, 30.9), (34.5, 30.3), (34.6, 29.6), (34.4, 28.3),
     (32.6, 28.3), (32.65, 29.9)],
    [(34.3, 30.85), (35.1, 30.9), (35.35, 30.6), (35.2, 29.6), (34.9, 29.55), (34.5, 30.0)],
    # Western desert and the eastern desert of Egypt.
    [(28.9, 28.3), (28.9, 30.75), (29.9, 30.8), (30.55, 30.2), (30.7, 29.6), (30.6, 28.3)],
    [(31.6, 30.0), (32.3, 30.1), (32.45, 29.9), (33.0, 28.3), (31.6, 28.3)],
]

ROADS = [
    # Way of the Sea: Memphis to Gaza.
    [(31.25, 29.85), (31.6, 30.4), (32.0, 30.85), (32.55, 31.0), (33.2, 31.08), (33.8, 31.08),
     (34.46, 31.48)],
    # Coast road: Gaza, Joppa, Megiddo, Galilee, Hazor, Damascus.
    [(34.46, 31.48), (34.57, 31.67), (34.78, 32.05), (34.93, 32.5), (35.18, 32.58),
     (35.4, 32.7), (35.48, 32.88), (35.57, 33.02), (35.75, 33.22), (36.0, 33.32), (36.29, 33.51)],
    # North road: Damascus, Homs, Hamath, Aleppo, Carchemish, Harran, Nineveh.
    [(36.29, 33.51), (36.75, 33.8), (36.85, 34.3), (36.72, 34.73), (36.75, 35.13),
     (37.16, 36.2), (38.0, 36.75), (39.03, 36.87), (40.5, 36.9), (41.2, 37.02),
     (42.2, 36.8), (43.15, 36.36)],
    # Joppa up to Jerusalem.
    [(34.78, 32.05), (34.95, 31.95), (35.1, 31.85), (35.23, 31.78)],
    # Ridge road: Jerusalem, Bethel, Samaria, Megiddo.
    [(35.23, 31.78), (35.22, 31.93), (35.19, 32.28), (35.22, 32.45), (35.18, 32.58)],
    # Jerusalem down to Hebron, Beersheba and across to Gaza.
    [(35.23, 31.78), (35.1, 31.53), (34.79, 31.25), (34.6, 31.35), (34.46, 31.48)],
    # Jerusalem to Jericho.
    [(35.23, 31.78), (35.35, 31.84), (35.44, 31.87)],
    # Spur to Gath-hepher.
    [(35.4, 32.7), (35.32, 32.74)],
    # Coast north: Megiddo to Tyre and Sidon.
    [(35.18, 32.58), (35.05, 32.85), (35.13, 33.05), (35.22, 33.27), (35.39, 33.56)],
    # Down the Tigris: Nineveh, Assur, Babylon.
    [(43.15, 36.36), (43.2, 35.9), (43.28, 35.46), (43.8, 34.5), (44.25, 33.5), (44.42, 32.54)],
]


def load_sites() -> list[dict]:
    rows = json.loads(REGISTRY.read_text(encoding="utf-8"))["sites"]
    ids = [r["id"] for r in rows]
    if len(ids) != len(set(ids)):
        raise SystemExit("scripts/data/sites.json: duplicate site id")
    return rows


REGION_LABELS = [
    ("the Great Sea", 32.3, 33.6, 14),
    ("<- toward Tarshish", 29.9, 32.6, 9),
    ("Cyprus", 33.3, 35.05, 8),
    ("Nile", 30.85, 29.3, 9),
    ("Sinai", 33.4, 29.7, 10),
    ("Negev", 34.9, 30.7, 9),
    ("Sea of Galilee", 35.59, 32.97, 8),
    ("Jordan", 35.63, 32.3, 8),
    ("Dead Sea", 35.5, 31.43, 8),
    ("Lebanon", 36.05, 34.25, 9),
    ("Hermon", 35.85, 33.22, 8),
    ("Judean hills", 34.98, 31.68, 8),
    ("Syrian Desert", 39.3, 33.9, 12),
    ("Arabian Desert", 40.8, 30.4, 12),
    ("Euphrates", 40.3, 35.55, 10),
    ("Tigris", 44.0, 34.9, 10),
    ("Taurus", 34.0, 37.75, 10),
    ("Zagros", 46.9, 34.6, 10),
    ("Persian Gulf", 48.0, 29.2, 9),
]

# Terrain kinds per cell.
SEA, LAKE, RIVER, GRASS_K, SAND_K, DUNE, ROAD = "sea", "lake", "river", "grass", "sand", "dune", "road"


# --- Atlas: roles -> cells in terrain_atlas.png (Brown Rock, 32 px) --------------------------

def load_atlas() -> dict[str, tuple[int, int]]:
    manifest = json.loads(ATLAS_MANIFEST.read_text(encoding="utf-8"))
    if manifest.get("tile") != TILE_PX:
        raise SystemExit(f"terrain_atlas.json tile {manifest.get('tile')} != {TILE_PX}")
    return {name: (role["cell"][0], role["cell"][1]) for name, role in manifest["roles"].items()}


ATLAS: dict[str, tuple[int, int]] = {}


def cell(role: str) -> tuple[int, int]:
    if role not in ATLAS:
        raise SystemExit(f"atlas has no role {role!r}")
    return ATLAS[role]


# Coast: water cell with land on these sides -> the water-side transition (sand_water_<dir>).
# Keys are (north land, south land, west land, east land) after the collapse in tiles().
COAST_ROLE = {
    (True, False, True, False): "sand_water_se", (True, False, False, False): "sand_water_s",
    (True, False, False, True): "sand_water_sw", (False, False, True, False): "sand_water_e",
    (False, False, False, True): "sand_water_w", (False, True, True, False): "sand_water_ne",
    (False, True, False, False): "sand_water_n", (False, True, False, True): "sand_water_nw",
}
# Land only on a diagonal: the opposite water corner (the sand corner is the land side).
DIAGONAL_ROLE = {"nw": "sand_water_se", "ne": "sand_water_sw", "sw": "sand_water_ne", "se": "sand_water_nw"}


def inside(pt: tuple[float, float], poly: list[tuple[float, float]]) -> bool:
    x, y = pt
    hit = False
    j = len(poly) - 1
    for i in range(len(poly)):
        xi, yi = poly[i]
        xj, yj = poly[j]
        if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi) + xi:
            hit = not hit
        j = i
    return hit


def h32(x: int, y: int, salt: int = 0) -> int:
    v = (x * 374761393 + y * 668265263 + salt * 2246822519) & 0xFFFFFFFF
    v = ((v ^ (v >> 13)) * 1274126177) & 0xFFFFFFFF
    return v ^ (v >> 16)


def line_cells(a: tuple[float, float], b: tuple[float, float]) -> list[tuple[int, int]]:
    """4-connected cells from tile point a to b."""
    x0, y0 = int(a[0]), int(a[1])
    x1, y1 = int(b[0]), int(b[1])
    cells = [(x0, y0)]
    dx, dy = abs(x1 - x0), abs(y1 - y0)
    sx, sy = (1 if x1 > x0 else -1), (1 if y1 > y0 else -1)
    err = dx - dy
    x, y = x0, y0
    while (x, y) != (x1, y1):
        e2 = 2 * err
        if e2 > -dy and (e2 < dx and abs(e2 + dy) < abs(e2 - dx)) or (e2 > -dy and not e2 < dx):
            err -= dy
            x += sx
        else:
            err += dx
            y += sy
        cells.append((x, y))
    return cells


def polyline_cells(points: list[tuple[float, float]], width: int) -> set[tuple[int, int]]:
    out: set[tuple[int, int]] = set()
    tiles = [to_tile(lon, lat) for lon, lat in points]
    for a, b in zip(tiles, tiles[1:]):
        for x, y in line_cells(a, b):
            for ox in range(width):
                for oy in range(width):
                    if 0 <= x + ox < W and 0 <= y + oy < H:
                        out.add((x + ox, y + oy))
    return out


def classify() -> tuple[list[list[str]], list[list[str | None]]]:
    kind = [[SAND_K] * W for _ in range(H)]
    relief: list[list[str | None]] = [[None] * W for _ in range(H)]
    centres = [[to_lonlat(x + 0.5, y + 0.5) for x in range(W)] for y in range(H)]

    def fill(polys, value, grid=kind, only=None):
        for y in range(H):
            for x in range(W):
                p = centres[y][x]
                if (only is None or grid[y][x] in only) and any(inside(p, poly) for poly in polys):
                    grid[y][x] = value

    fill(DUNES, DUNE)
    fill(GRASS, GRASS_K)
    # Sea last among area fills, then Cyprus back to land.
    for y in range(H):
        for x in range(W):
            lon, lat = centres[y][x]
            if inside((lon, lat), MEDITERRANEAN + [(28.0, 30.9), (28.0, 36.3)]) and not inside((lon, lat), CYPRUS):
                kind[y][x] = SEA
            for poly in (GULF_OF_SUEZ, GULF_OF_AQABA, PERSIAN_GULF):
                if inside((lon, lat), poly):
                    kind[y][x] = SEA
            for (cx, cy), rx, ry in (GALILEE, DEAD_SEA):
                if ((lon - cx) / rx) ** 2 + ((lat - cy) / ry) ** 2 <= 1.0:
                    kind[y][x] = LAKE
    # Rivers, with fertile banks.
    river_cells: dict[str, set[tuple[int, int]]] = {}
    for name, (pts, width) in RIVERS.items():
        cells = {c for c in polyline_cells(pts, width) if kind[c[1]][c[0]] not in (SEA, LAKE)}
        river_cells[name] = cells
    for name, radius in RIVER_GRASS.items():
        cells = set().union(*(v for k, v in river_cells.items() if k.startswith(name)))
        for x, y in cells:
            for oy in range(-radius, radius + 1):
                for ox in range(-radius, radius + 1):
                    nx, ny = x + ox, y + oy
                    if 0 <= nx < W and 0 <= ny < H and kind[ny][nx] in (SAND_K, DUNE):
                        kind[ny][nx] = GRASS_K
    for cells in river_cells.values():
        for x, y in cells:
            kind[y][x] = RIVER
    # Relief: mountains block, hills are scattered and walkable.
    for y in range(H):
        for x in range(W):
            p = centres[y][x]
            if kind[y][x] in (SEA, LAKE, RIVER):
                continue
            if any(inside(p, poly) for poly in MOUNTAINS.values()):
                relief[y][x] = "snow" if any(inside(p, s) for s in SNOW) else "mountain"
            elif any(inside(p, poly) for poly in HILLS) and h32(x, y, 5) % 3 == 0:
                relief[y][x] = "hill"
    # Roads last: they cross rivers as fords and cut through hills, never mountains or sea.
    for pts in ROADS:
        for x, y in polyline_cells(pts, 2):
            if kind[y][x] in (SEA, LAKE) or relief[y][x] in ("mountain", "snow"):
                continue
            kind[y][x] = ROAD
            relief[y][x] = None
    return kind, relief


def is_water(k: str) -> bool:
    return k in (SEA, LAKE)


def blocked(kind, relief, x: int, y: int) -> bool:
    if not (0 <= x < W and 0 <= y < H):
        return True
    return kind[y][x] in (SEA, LAKE, DUNE) or relief[y][x] in ("mountain", "snow")


def land_dist(kind) -> list[list[int]]:
    """Chebyshev distance from each water cell to the nearest non-water cell (capped)."""
    big = 99
    d = [[0 if not is_water(kind[y][x]) else big for x in range(W)] for y in range(H)]
    for _ in range(3):
        for y in range(H):
            for x in range(W):
                if d[y][x] == 0:
                    continue
                best = d[y][x]
                for oy in (-1, 0, 1):
                    for ox in (-1, 0, 1):
                        nx, ny = x + ox, y + oy
                        if 0 <= nx < W and 0 <= ny < H:
                            best = min(best, d[ny][nx] + 1)
                d[y][x] = best
    return d


OPPOSITE = {"n": "s", "s": "n", "e": "w", "w": "e"}
ROAD_BEND = {
    frozenset("se"): "road_bend_se", frozenset("sw"): "road_bend_sw",
    frozenset("nw"): "road_bend_nw", frozenset("ne"): "road_bend_ne",
}


def road_role(n: bool, e: bool, s: bool, w: bool) -> str:
    """Pick the road piece from which neighbours are road. Names follow the approved art:
    bend_<pair> opens its two sides, tee_<x> adds the arm x to a straight run, dead ends
    become straight pieces along their arm (the cap art does not touch the cell edge)."""
    arms = {d for d, on in (("n", n), ("e", e), ("s", s), ("w", w)) if on}
    if len(arms) == 4:
        return "road_cross"
    if len(arms) == 3:
        missing = ({"n", "e", "s", "w"} - arms).pop()
        return f"road_tee_{OPPOSITE[missing]}"
    if len(arms) == 2:
        if arms == {"n", "s"}:
            return "road_v"
        if arms == {"e", "w"}:
            return "road_h"
        return ROAD_BEND[frozenset(arms)]
    if arms == {"n"} or arms == {"s"}:
        return "road_v"
    return "road_h"


def tiles(kind, relief) -> tuple[list[list[str]], list[list[str | None]]]:
    """Per cell: atlas role for the ground layer; atlas role for the relief layer (or None)."""
    ground: list[list[str]] = [["sand_1"] * W for _ in range(H)]
    rel: list[list[str | None]] = [[None] * W for _ in range(H)]
    dist = land_dist(kind)

    def land(x, y):
        return 0 <= x < W and 0 <= y < H and not is_water(kind[y][x])

    def road(x, y):
        return 0 <= x < W and 0 <= y < H and kind[y][x] == ROAD

    for y in range(H):
        for x in range(W):
            k = kind[y][x]
            v = h32(x, y, 1)
            if is_water(k):
                n, s, w_, e = land(x, y - 1), land(x, y + 1), land(x - 1, y), land(x + 1, y)
                if n and s:
                    s = False
                if w_ and e:
                    e = False
                if (n, s, w_, e) in COAST_ROLE:
                    ground[y][x] = COAST_ROLE[(n, s, w_, e)]
                    continue
                for key, (ox, oy) in (("nw", (-1, -1)), ("ne", (1, -1)), ("sw", (-1, 1)), ("se", (1, 1))):
                    if land(x + ox, y + oy):
                        ground[y][x] = DIAGONAL_ROLE[key]
                        break
                else:
                    ground[y][x] = f"water_{2 if dist[y][x] <= 2 else 1}"
                continue
            if k == RIVER:
                ground[y][x] = "water_3"
            elif k == ROAD:
                ground[y][x] = road_role(road(x, y - 1), road(x + 1, y), road(x, y + 1), road(x - 1, y))
            elif k == GRASS_K:
                ground[y][x] = ["grass_2", "grass_3"][v % 2] if v % 30 < 2 else "grass_1"
            elif k == DUNE:
                ground[y][x] = f"dirt_{1 + v % 3}"
            else:
                ground[y][x] = f"sand_{1 + v % 3}"
            r = relief[y][x]
            if r == "hill":
                rel[y][x] = f"hill_{1 + v % 3}"
            elif r in ("mountain", "snow"):
                rel[y][x] = f"mountain_{1 + v % 3}"
    return ground, rel


# --- Walking: one tile clearance (the player's 14x22 body fits a 32 px tile) ----------------

def clear(kind, relief, x: int, y: int) -> bool:
    return not blocked(kind, relief, x, y)


def path_tiles(kind, relief, start: tuple[int, int], goal: tuple[int, int]) -> float | None:
    dist = {start: 0.0}
    heap = [(0.0, start)]
    while heap:
        d, (x, y) = heapq.heappop(heap)
        if (x, y) == goal:
            return d
        if d > dist.get((x, y), math.inf):
            continue
        for ox, oy in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (1, -1), (-1, 1), (-1, -1)):
            nx, ny = x + ox, y + oy
            if not clear(kind, relief, nx, ny):
                continue
            if ox and oy and not (clear(kind, relief, x + ox, y) and clear(kind, relief, x, y + oy)):
                continue
            nd = d + (math.sqrt(2) if ox and oy else 1.0)
            if nd < dist.get((nx, ny), math.inf):
                dist[(nx, ny)] = nd
                heapq.heappush(heap, (nd, (nx, ny)))
    return None


def nearest_clear(kind, relief, x: int, y: int, min_r: int = 0, prefer_road: bool = False):
    best = None
    for r in range(min_r, 12):
        for oy in range(-r, r + 1):
            for ox in range(-r, r + 1):
                if max(abs(ox), abs(oy)) != r:
                    continue
                nx, ny = x + ox, y + oy
                if 0 <= nx < W and 0 <= ny < H and clear(kind, relief, nx, ny):
                    score = (0 if (prefer_road and kind[ny][nx] == ROAD) else 1, abs(ox) + abs(oy))
                    if best is None or score < best[0]:
                        best = (score, (nx, ny))
        if best is not None:
            return best[1]
    raise SystemExit(f"no clear cell near {x},{y}")


# --- Output ----------------------------------------------------------------------------------

def encode(layer, path: Path, block=None) -> None:
    """R = 1 (+128 when the cell blocks walking), G = atlas column, B = atlas row."""
    img = Image.new("RGB", (W, H), (0, 0, 0))
    px = img.load()
    for y in range(H):
        for x in range(W):
            role = layer[y][x]
            if role is None:
                continue
            ax, ay = cell(role)
            flag = 128 if block is not None and block(x, y) else 0
            px[x, y] = (1 + flag, ax, ay)
    img.save(path)


PREVIEW = {SEA: (18, 80, 138), LAKE: (0, 153, 219), RIVER: (117, 227, 255), GRASS_K: (132, 198, 105),
           SAND_K: (234, 165, 108), DUNE: (207, 130, 84), ROAD: (118, 59, 54)}


def overview(kind, relief) -> Image.Image:
    """One pixel per tile in flat terrain colours: the whole-map view's picture (story 5.3)."""
    img = Image.new("RGB", (W, H))
    px = img.load()
    for y in range(H):
        for x in range(W):
            c = PREVIEW[kind[y][x]]
            if relief[y][x] == "hill":
                c = (101, 165, 86)
            elif relief[y][x] == "mountain":
                c = (139, 155, 180)
            elif relief[y][x] == "snow":
                c = (255, 255, 255)
            px[x, y] = c
    return img


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--preview", type=Path, help="also write a colour preview PNG here")
    args = ap.parse_args()

    ATLAS.update(load_atlas())
    kind, relief = classify()
    ground, rel = tiles(kind, relief)

    # map.json keeps only where each registry site landed; names and states stay in the registry.
    rows = load_sites()
    group = {r["id"]: r.get("group", "") for r in rows}
    sites = {}
    for r in rows:
        tx, ty = to_tile(float(r["lon"]), float(r["lat"]))
        cx, cy = nearest_clear(kind, relief, int(tx), int(ty))
        sx, sy = nearest_clear(kind, relief, cx, cy, min_r=3, prefer_road=True)
        sites[r["id"]] = {"tile": [cx, cy], "spawn_tile": [sx, sy]}

    def secs(a: str, b: str) -> float:
        d = path_tiles(kind, relief, tuple(sites[a]["tile"]), tuple(sites[b]["tile"]))
        if d is None:
            raise SystemExit(f"no walkable route {a} -> {b}")
        return round(d * TILE_PX / WALK_SPEED, 1)

    travel = {
        "joppa_jerusalem_s": secs("joppa", "jerusalem"),
        "joppa_nineveh_s": secs("joppa", "nineveh"),
        "joppa_memphis_s": secs("joppa", "memphis"),
        "nineveh_babylon_s": secs("nineveh", "babylon"),
    }
    labels = []
    for text, lon, lat, size in REGION_LABELS:
        tx, ty = to_tile(lon, lat)
        cell_kind = kind[min(int(ty), H - 1)][min(int(tx), W - 1)]
        labels.append({"text": text, "tile": [round(tx, 1), round(ty, 1)], "size": size,
                       "water": cell_kind in (SEA, LAKE, RIVER)})

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    encode(ground, OUT_DIR / "ground.png", lambda x, y: blocked(kind, relief, x, y))
    encode(rel, OUT_DIR / "relief.png")
    overview(kind, relief).save(OUT_DIR / "overview.png")
    data = {
        "version": MAP_VERSION,
        "size": [W, H],
        "tile_px": TILE_PX,
        "warp": {"x_knots_lon_tile": X_KNOTS, "y_knots_lat_tile": Y_KNOTS},
        "walk_speed_px_s": WALK_SPEED,
        "sites": sites,
        "labels": labels,
        "travel_seconds_at_walk_speed": travel,
    }
    (OUT_DIR / "map.json").write_text(json.dumps(data, indent=1) + "\n", encoding="utf-8")
    print(f"wrote {OUT_DIR} ({W}x{H} tiles, {TILE_PX}px)")
    print("travel:", travel)

    if args.preview:
        img = overview(kind, relief)
        px = img.load()
        for sid, s in sites.items():
            x, y = s["tile"]
            for oy in (-1, 0, 1):
                for ox in (-1, 0, 1):
                    px[x + ox, y + oy] = (232, 69, 55) if group[sid] == "jonah" else (38, 43, 68)
        img.resize((W * 3, H * 3), Image.NEAREST).save(args.preview)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
