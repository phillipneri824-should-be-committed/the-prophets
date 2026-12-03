# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow>=10"]
# ///
"""Draw the in-house hub town art (story 4.4) in the Kenney Tiny style and palette.

Writes:
    game/art/props/tent.png                      2 variants, 48x32 each (canvas, striped)
    game/art/props/campfire.png                  4 frames, 16x16 (animated flame)
    game/art/props/gate.png                      2 variants, 48x48 each (TO MAP, TO ADVENTURE)
    game/art/characters/npcs/harbor_friend.png   16x16: idle_down x2, react x2

The campfire uses warm yellows and orange only. Saturated ember red is reserved for demons
(docs/art-standards.md §6).

Run from the repo root:
    uv run tools/art/draw_hub_art.py

After changing a sheet, rebuild the SpriteFrames (see game/tools/build_sprite_frames.gd).
"""

from __future__ import annotations

import math
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2] / "game/art"

PALETTE = {
    "o": "#3F2631",  # outline
    "k": "#F7C282",  # skin
    "K": "#E19A65",  # skin shade
    "e": "#262B44",  # eye
    "h": "#763B36",  # hair, dark wood
    "w": "#BD6C4A",  # wood, brown canvas
    "W": "#763B36",  # wood / canvas shade
    "s": "#EAA56C",  # light canvas stripe, rope
    "S": "#CF8254",  # rope shade
    "c": "#C0CBDC",  # light canvas
    "C": "#8B9BB4",  # light canvas shade, stone
    "n": "#5A6988",  # stone dark
    "b": "#0099DB",  # blue cloth
    "B": "#52607C",  # blue cloth shade
    "g": "#479F4A",  # green banner
    "G": "#65A556",  # green banner light
    "y": "#FEE761",  # flame core
    "Y": "#FDBE53",  # flame
    "f": "#FEAE34",  # flame outer
    "x": "#FFFFFF",  # glyph
    "H": "#763B36",  # sandals
}

Grid = list[list[str]]


def blank(w: int, h: int) -> Grid:
    return [["."] * w for _ in range(h)]


def from_rows(rows: list[str]) -> Grid:
    width = len(rows[0])
    for r in rows:
        if len(r) != width:
            raise SystemExit(f"ragged frame row: {r!r}")
    return [list(r) for r in rows]


def outline(g: Grid) -> None:
    """Transparent pixels 4-adjacent to colour become outline."""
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


# --- Tent: ridge tent seen from the front, 48x32 -------------------------------------------

def tent(light: str, shade: str, stripe: str) -> Grid:
    g = blank(48, 32)
    for y in range(1, 31):
        half = 5 + (y - 1) * 0.62  # widens toward the ground
        for x in range(1, 47):
            rel = (x + 0.5 - 24) / half
            if abs(rel) > 1:
                continue
            c = light if rel < 0.05 else shade
            if y % 6 == 3 and abs(rel) < 0.95:
                c = stripe
            g[y][x] = c
    # Door: dark triangle opening at the bottom centre.
    for y in range(14, 31):
        half = (y - 14) * 0.45
        for x in range(1, 47):
            if abs(x + 0.5 - 24) <= half:
                g[y][x] = "o" if abs(x + 0.5 - 24) > half - 1 else "e"
    # Ridge pole tip.
    g[0][23] = g[0][24] = "h"
    outline(g)
    return g


# --- Campfire: stones, logs and a 4-frame flame, 16x16 -------------------------------------

FLAMES = [
    # (core height, outer height, sway) per frame
    (4, 8, 0),
    (5, 9, 1),
    (4, 7, 0),
    (5, 9, -1),
]


def campfire(frame: int) -> Grid:
    g = blank(16, 16)
    # Logs: an X of dark wood.
    for i in range(8):
        g[13 - i // 3][4 + i] = "w"
        g[13 - i // 3][11 - i] = "W"
    # Flame: teardrop above the logs.
    core, outer, sway = FLAMES[frame]
    for y in range(2, 12):
        t = (11 - y) / outer
        if t < 0 or t > 1:
            continue
        half = 3.2 * math.sin(math.pi * (1 - t) * 0.5 + 0.35) * (1 - t * 0.55)
        cx = 7.5 + sway * t
        for x in range(16):
            d = abs(x + 0.5 - (cx + 0.5))
            if d <= half:
                ct = (11 - y) / core
                g[y][x] = "y" if ct <= 1 and d <= half * 0.45 else ("Y" if d <= half * 0.75 else "f")
    # Stone ring along the bottom.
    for x, c in zip(range(2, 14), "CnCCnCCnCCnC"):
        g[14][x] = c
    g[13][2] = g[13][13] = "C"
    outline(g)
    return g


# --- Gate: two posts, crossbeam and a hanging banner, 48x48 ---------------------------------

def gate(banner: str, banner_light: str, glyph: list[str]) -> Grid:
    g = blank(48, 48)
    for y in range(3, 47):
        for x in (3, 4, 5, 42, 43, 44):
            g[y][x] = "w" if x in (3, 4, 42, 43) else "W"
    for y in (4, 5, 6):
        for x in range(1, 47):
            g[y][x] = "w" if y < 6 else "W"
    # Banner on ropes.
    for y in range(7, 10):
        g[y][17] = g[y][30] = "s"
    for y in range(10, 27):
        for x in range(16, 32):
            g[y][x] = banner_light if x < 24 else banner
    for i, x in enumerate(range(16, 32)):  # notched hem
        if i % 4 in (1, 2):
            g[26][x] = "."
    for gy, row in enumerate(glyph):
        for gx, ch in enumerate(row):
            if ch == "#":
                g[12 + gy][19 + gx] = "x"
    outline(g)
    return g


ROAD_GLYPH = [  # a forward (east) arrow: on to the adventure
    "....##....",
    ".....##...",
    "......##..",
    "##########",
    "##########",
    "......##..",
    ".....##...",
    "....##....",
]
MAP_GLYPH = [row[::-1] for row in ROAD_GLYPH]  # west arrow: back to the map

# --- Harbor Friend: a friendly fisherman, 16x16 front view ----------------------------------

FRIEND = [
    "................",
    "....oooooooo....",
    "...ohhhhhhhho...",
    "..ohhhhhhhhhho..",
    "..ohkkkkkkkkho..",
    "..ohkkkkkkkkho..",
    "..okkekkkkekko..",
    "..okkkkkkkkkko..",
    "..oKkkkKKkkkKo..",
    "...okkkkkkkko...",
    "..oobbbbbbbboo..",
    ".okbbbbbbbbbbko.",
    ".okBbbbbbbbbBko.",
    ".oosSsSsSsSsSoo.",
    "..obbBbbbbBbbo..",
    "..oooHHooHHooo..",
]


def friend_dip(rows: list[str]) -> list[str]:
    return ["." * 16] + rows[0:14] + [rows[15]]


def friend_react(rows: list[str]) -> list[str]:
    """Arms up in surprise (harmless react, initiative C2)."""
    r = list(rows)
    r[8] = "okoKkkkKKkkkKoko"
    r[9] = "okookkkkkkkkooko"
    r[10] = ".oobbbbbbbbbboo."
    r[11] = "..obbbbbbbbbbo.."
    r[12] = "..oBbbbbbbbbBo.."
    r[13] = "..osSsSsSsSsSo.."
    return r


# --- Output -------------------------------------------------------------------------------

def hex_rgba(value: str) -> tuple[int, int, int, int]:
    return (int(value[1:3], 16), int(value[3:5], 16), int(value[5:7], 16), 255)


COLORS = {k: hex_rgba(v) for k, v in PALETTE.items()}


def save_strip(frames: list[Grid], path: Path) -> None:
    w, h = len(frames[0][0]), len(frames[0])
    img = Image.new("RGBA", (w * len(frames), h), (0, 0, 0, 0))
    px = img.load()
    for i, g in enumerate(frames):
        if len(g) != h or any(len(r) != w for r in g):
            raise SystemExit(f"{path.name}: frame {i} is not {w}x{h}")
        for y, row in enumerate(g):
            for x, ch in enumerate(row):
                if ch == ".":
                    continue
                if ch not in COLORS:
                    raise SystemExit(f"{path.name}: unknown colour key {ch!r}")
                px[i * w + x, y] = COLORS[ch]
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path)
    print(f"wrote {path}")


def main() -> int:
    save_strip([tent("w", "W", "s"), tent("c", "C", "b")], ROOT / "props/tent.png")
    save_strip([campfire(i) for i in range(len(FLAMES))], ROOT / "props/campfire.png")
    save_strip([gate("g", "G", MAP_GLYPH), gate("f", "Y", ROAD_GLYPH)], ROOT / "props/gate.png")
    save_strip(
        [from_rows(FRIEND), from_rows(friend_dip(FRIEND)), from_rows(friend_react(FRIEND)),
         from_rows(friend_dip(friend_react(FRIEND)))],
        ROOT / "characters/npcs/harbor_friend.png",
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
