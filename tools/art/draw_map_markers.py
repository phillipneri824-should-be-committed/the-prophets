# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow>=10"]
# ///
"""Draw the overworld site markers (story 5.1) in the Kenney Tiny style and palette.

Writes:
    game/art/props/site_markers.png   3 variants, 16x16 each:
        0 town        a small flat-roofed house
        1 great city  a walled city with two towers and a gate
        2 port        a house on a quay with a mast and pennant

The overworld painter (game/scripts/near_east_map.gd) picks a frame per site from
game/data/near_east/map.json ("marker").

Run from the repo root:
    uv run tools/art/draw_map_markers.py
"""

from __future__ import annotations

from pathlib import Path

from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "game/art/props/site_markers.png"

PALETTE = {
    "o": "#3F2631",  # outline
    "w": "#E4EDF9",  # whitewashed wall
    "W": "#C0CBDC",  # wall shade
    "r": "#BD6C4A",  # roof / timber
    "R": "#763B36",  # roof shade, door
    "s": "#EAA56C",  # sandstone
    "S": "#CF8254",  # sandstone shade
    "d": "#262B44",  # windows, gate
    "b": "#0099DB",  # pennant
    "q": "#8B9BB4",  # quay stone
}

TOWN = [
    "................",
    "................",
    "................",
    "................",
    "................",
    "......rrrr......",
    "....rrrrrrrr....",
    "....RRRRRRRR....",
    "....wwwwwwww....",
    "....wdwwwwdW....",
    "....wwwwwwwW....",
    "....wwwRRwwW....",
    "....wwwRRwwW....",
    "................",
    "................",
    "................",
]

CITY = [
    "................",
    "................",
    "..s.s......s.s..",
    "..ssss.....ssss.",
    "..sdss.....sdsS.",
    "..ssss.....sssS.",
    "..sssssssssssS..",
    "..ssdsssssdssS..",
    "..ssssssssssssS.",
    "..sssssddsssssS.",
    "..sssssddsssssS.",
    "..SSSSSddSSSSSS.",
    "................",
    "................",
    "................",
    "................",
]

PORT = [
    "................",
    "..........R.....",
    "..........Rbb...",
    "..........Rb....",
    "..........R.....",
    "..rrrrr...R.....",
    ".rrrrrrr..R.....",
    ".RRRRRRR..R.....",
    ".wwwwwww.rrrrr..",
    ".wdwwwdW..RRR...",
    ".wwwRRwW........",
    ".wwwRRwW........",
    "qqqqqqqqqqqqqqq.",
    "................",
    "................",
    "................",
]


def outline(g: list[list[str]]) -> None:
    h, w = len(g), len(g[0])
    edge = []
    for y in range(h):
        for x in range(w):
            if g[y][x] != ".":
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and g[ny][nx] not in (".", "o"):
                    edge.append((x, y))
                    break
    for x, y in edge:
        g[y][x] = "o"


def grid(rows: list[str]) -> list[list[str]]:
    for r in rows:
        if len(r) != 16:
            raise SystemExit(f"marker row is not 16 wide: {r!r}")
    if len(rows) != 16:
        raise SystemExit("marker is not 16 rows")
    g = [list(r) for r in rows]
    outline(g)
    return g


def main() -> int:
    frames = [grid(TOWN), grid(CITY), grid(PORT)]
    img = Image.new("RGBA", (16 * len(frames), 16), (0, 0, 0, 0))
    px = img.load()
    for i, g in enumerate(frames):
        for y, row in enumerate(g):
            for x, ch in enumerate(row):
                if ch != ".":
                    v = PALETTE[ch]
                    px[i * 16 + x, y] = (int(v[1:3], 16), int(v[3:5], 16), int(v[5:7], 16), 255)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    img.save(OUT)
    print(f"wrote {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
