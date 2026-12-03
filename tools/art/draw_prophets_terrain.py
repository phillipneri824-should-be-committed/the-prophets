# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow>=10"]
# ///
"""Draw game/art/tiles/terrain/prophets_terrain.png.

In-house 16x16 terrain tiles that the Kenney Tiny packs lack: water, coast, rivers, dunes, hills
and mountains. Uses the Kenney Tiny palette plus one documented deep-water blue
(docs/art-standards.md, section 6).

Run from the repo root:
    uv run tools/art/draw_prophets_terrain.py

Sheet layout (8 x 4 tiles, packed, no spacing). Tile coords are col,row:
    0,0 water_shallow   1,0 water_deep   2,0 sand   3,0 sand_dunes   4,0 hill
    5,0 mountain        6,0 mountain_snow
    0..2,1..3  coast 9-slice: sea inside, sand outside (1,2 = open sea)
    3,1 / 4,1 / 3,2 / 4,2  coast inner corners: sand in the top-left / top-right /
                           bottom-left / bottom-right corner
    5,1 river running north-south (banks west/east)
    5,2 river running east-west (banks north/south)
    6,1 cobbled street (story 4.4): grey cobbles with sand joints

After changing a tile, rebuild the TileSet (see game/tools/build_terrain_tileset.gd).
"""

from __future__ import annotations

import math
import sys
from pathlib import Path

from PIL import Image

TILE = 16
SHEET_COLS, SHEET_ROWS = 8, 4
OUT = Path(__file__).resolve().parents[2] / "game/art/tiles/terrain/prophets_terrain.png"

PALETTE = {
    "o": "#3F2631",  # outline (Kenney)
    "w": "#0099DB",  # shallow water (Kenney)
    "W": "#75E3FF",  # wave highlight (Kenney)
    "d": "#12508A",  # deep water (in-house addition)
    "f": "#C0CBDC",  # foam (Kenney light stone)
    "s": "#EAA56C",  # sand (Kenney dirt)
    "S": "#F7C282",  # sand light (Kenney)
    "c": "#CF8254",  # sand dark (Kenney)
    "g": "#84C669",  # grass (Kenney)
    "G": "#65A556",  # grass mid (Kenney)
    "h": "#479F4A",  # grass shade (Kenney)
    "M": "#C0CBDC",  # rock light (Kenney)
    "m": "#8B9BB4",  # rock mid (Kenney)
    "n": "#5A6988",  # rock dark (Kenney)
    "x": "#FFFFFF",  # snow (Kenney)
}

Tile = list[list[str]]  # [y][x], "." = transparent

WAVES = [(2, 2), (3, 2), (4, 3), (11, 5), (12, 5), (13, 6), (5, 10), (6, 10), (7, 11),
         (1, 13), (2, 14), (14, 13), (15, 13), (9, 7)]
NEIGHBOURS = [(-1, 0), (1, 0), (0, -1), (0, 1)]
# Edge wobble for coasts and river banks; the same value at 0 and 15 so tiles join.
COAST_WOBBLE = [0, 0, 1, 1, 1, 0, 0, 0, 1, 1, 0, 0, 0, 1, 0, 0]
RIVER_WOBBLE = [0, 0, 1, 1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 1, 0]


def new_tile(fill: str = ".") -> Tile:
    return [[fill] * TILE for _ in range(TILE)]


def pixel_hash(x: int, y: int, salt: int) -> int:
    """Deterministic per-pixel hash so tiles are stable between runs."""
    return ((x * 73856093) ^ (y * 19349663) ^ (salt * 83492791)) & 0x7FFFFFFF


def inside(x: int, y: int) -> bool:
    return 0 <= x < TILE and 0 <= y < TILE


def add_water(t: Tile, base: str, wave: str) -> None:
    for y in range(TILE):
        for x in range(TILE):
            if t[y][x] == ".":
                t[y][x] = base
    for x, y in WAVES:
        if t[y][x] == base:
            t[y][x] = wave


def add_sand_speckle(t: Tile, salt: int) -> None:
    for y in range(TILE):
        for x in range(TILE):
            if t[y][x] != "s":
                continue
            h = pixel_hash(x, y, salt) % 23
            if h == 0:
                t[y][x] = "c"
            elif h == 1:
                t[y][x] = "S"


def finish_coast(t: Tile) -> None:
    """Water pixels touching sand become foam; then speckle sand and fill the water."""
    foam = [
        (x, y)
        for y in range(TILE)
        for x in range(TILE)
        if t[y][x] == "." and any(inside(x + dx, y + dy) and t[y + dy][x + dx] == "s" for dx, dy in NEIGHBOURS)
    ]
    for x, y in foam:
        t[y][x] = "f"
    add_sand_speckle(t, 7)
    add_water(t, "w", "W")


def add_outline(t: Tile) -> None:
    """Transparent pixels next to the shape become outline colour."""
    edge = [
        (x, y)
        for y in range(TILE)
        for x in range(TILE)
        if t[y][x] == "."
        and any(inside(x + dx, y + dy) and t[y + dy][x + dx] not in (".", "o") for dx, dy in NEIGHBOURS)
    ]
    for x, y in edge:
        t[y][x] = "o"


def depth(i: int) -> int:
    return 4 + COAST_WOBBLE[i]


def coast(top: bool, bottom: bool, left: bool, right: bool) -> Tile:
    """Coast 9-slice piece: each flag marks a side that is land (sand)."""
    t = new_tile()
    r = 3
    lim = r * r + 1
    for y in range(TILE):
        for x in range(TILE):
            sand = ((top and y < depth(x)) or (bottom and y >= TILE - depth(x))
                    or (left and x < depth(y)) or (right and x >= TILE - depth(y)))
            # Round the water's corner where two land sides meet.
            if top and left and x < 4 + r and y < 4 + r and (x - (4 + r)) ** 2 + (y - (4 + r)) ** 2 > lim:
                sand = True
            if top and right and x > 11 - r and y < 4 + r and (x - (11 - r)) ** 2 + (y - (4 + r)) ** 2 > lim:
                sand = True
            if bottom and left and x < 4 + r and y > 11 - r and (x - (4 + r)) ** 2 + (y - (11 - r)) ** 2 > lim:
                sand = True
            if bottom and right and x > 11 - r and y > 11 - r and (x - (11 - r)) ** 2 + (y - (11 - r)) ** 2 > lim:
                sand = True
            if sand:
                t[y][x] = "s"
    finish_coast(t)
    return t


def inner_corner(cx: int, cy: int) -> Tile:
    """Water tile with a quarter-circle of sand around corner pixel (cx, cy)."""
    t = new_tile()
    for y in range(TILE):
        for x in range(TILE):
            if (x - cx) ** 2 + (y - cy) ** 2 <= 22:
                t[y][x] = "s"
    finish_coast(t)
    return t


def river(north_south: bool) -> Tile:
    """Water channel 6-7 px wide (plus foam), wobbling by a pixel; matches at tile borders."""
    t = new_tile()
    for y in range(TILE):
        for x in range(TILE):
            a, b = (x, y) if north_south else (y, x)
            bank = 4 + RIVER_WOBBLE[b]
            if a < bank or a >= bank + 8:
                t[y][x] = "s"
    finish_coast(t)
    return t


def dunes() -> Tile:
    t = new_tile("s")
    for x in range(TILE):
        y1 = 5 + round(1.6 * math.sin(x / 16.0 * 2 * math.pi))
        y2 = 12 + round(1.6 * math.sin((x + 6) / 16.0 * 2 * math.pi))
        for yy in (y1, y2):
            t[yy][x] = "c"
            if yy > 0:
                t[yy - 1][x] = "S"
    add_sand_speckle(t, 3)
    return t


def hill() -> Tile:
    t = new_tile()
    cx, cy, rx, ry = 7.5, 11.0, 6.8, 5.2
    for y in range(TILE):
        for x in range(TILE):
            dx, dy = (x - cx) / rx, (y - cy) / ry
            if y <= 14 and dx * dx + dy * dy <= 1.0:
                c = "g"
                if dx > 0.25 or dy > 0.55:
                    c = "G"
                if dx > 0.55 and dy > 0.1:
                    c = "h"
                t[y][x] = c
    add_outline(t)
    return t


def mountain(snow: bool) -> Tile:
    t = new_tile()
    for y in range(1, 15):
        hw = (y - 1) * 0.52 + 0.6
        for x in range(TILE):
            rel = (x + 0.5 - 8) / hw
            if abs(rel) > 1:
                continue
            c = "M" if rel < -0.15 else ("n" if rel > 0.3 else "m")
            if snow and y <= 5:
                c = "M" if rel > 0.3 else "x"
            t[y][x] = c
    add_outline(t)
    return t


# Cobble rows: (top y, bottom y, [(x0, x1), ...]) in tile pixels; x ranges may wrap past 15.
COBBLE_ROWS = [
    (1, 4, [(1, 6), (8, 14)]),
    (6, 9, [(12, 18), (4, 10)]),
    (11, 14, [(1, 6), (8, 14)]),
]


def cobbles() -> Tile:
    """Seamless street: rounded grey stones on dark-sand joints."""
    t = new_tile("c")
    for y0, y1, spans in COBBLE_ROWS:
        for x0, x1 in spans:
            for y in range(y0, y1 + 1):
                for xx in range(x0, x1 + 1):
                    corner = (xx in (x0, x1)) and (y in (y0, y1))
                    if corner:
                        continue
                    shade = xx == x1 or y == y1
                    t[y][xx % TILE] = "m" if shade else "M"
    return t


def build_tiles() -> dict[tuple[int, int], Tile]:
    shallow = new_tile()
    add_water(shallow, "w", "W")
    deep = new_tile()
    add_water(deep, "d", "w")
    sand = new_tile("s")
    add_sand_speckle(sand, 11)
    return {
        (0, 0): shallow, (1, 0): deep, (2, 0): sand, (3, 0): dunes(), (4, 0): hill(),
        (5, 0): mountain(False), (6, 0): mountain(True),
        (0, 1): coast(True, False, True, False), (1, 1): coast(True, False, False, False),
        (2, 1): coast(True, False, False, True),
        (0, 2): coast(False, False, True, False), (1, 2): coast(False, False, False, False),
        (2, 2): coast(False, False, False, True),
        (0, 3): coast(False, True, True, False), (1, 3): coast(False, True, False, False),
        (2, 3): coast(False, True, False, True),
        (3, 1): inner_corner(0, 0), (4, 1): inner_corner(15, 0),
        (3, 2): inner_corner(0, 15), (4, 2): inner_corner(15, 15),
        (5, 1): river(True), (5, 2): river(False),
        (6, 1): cobbles(),
    }


def hex_rgba(value: str) -> tuple[int, int, int, int]:
    return (int(value[1:3], 16), int(value[3:5], 16), int(value[5:7], 16), 255)


def main() -> int:
    colors = {k: hex_rgba(v) for k, v in PALETTE.items()}
    img = Image.new("RGBA", (SHEET_COLS * TILE, SHEET_ROWS * TILE), (0, 0, 0, 0))
    px = img.load()
    for (col, row), t in build_tiles().items():
        for y in range(TILE):
            for x in range(TILE):
                ch = t[y][x]
                if ch in colors:
                    px[col * TILE + x, row * TILE + y] = colors[ch]
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else OUT
    out.parent.mkdir(parents=True, exist_ok=True)
    img.save(out)
    print(f"wrote {out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
