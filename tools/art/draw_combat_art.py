# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow>=10"]
# ///
"""Draw the core-loop demon and innocent (story 4.5) in the Kenney Tiny style and palette.

Writes:
    game/art/characters/demons/imp.png       24x32 frames: idle x4, hit x2, defeat x4
    game/art/characters/innocents/sheep.png  16x16 frames: idle x2, react x2

The imp is unmistakably non-human: a floating horned blob with one big glowing eye, a goofy grin
and an ember-tipped tail. It uses the reserved demon accents (docs/art-standards.md §6): magenta
#D176D0, acid green #43E1B3 / #69FFD4, ember #E84537 / #FF706D. The sheep never uses them.
Defeat is a puff of smoke, never gore. Side views face right; the game mirrors with flip_h.

Run from the repo root:
    uv run tools/art/draw_combat_art.py
"""

from __future__ import annotations

import math
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2] / "game/art/characters"

PALETTE = {
    "o": "#3F2631",  # outline
    "p": "#9B4CA3",  # imp body
    "P": "#D176D0",  # imp highlight (reserved magenta)
    "c": "#E4EDF9",  # horn / smoke light
    "C": "#C0CBDC",  # horn / smoke shade, wool shade
    "x": "#FFFFFF",  # eye white, fangs, wool, flash
    "g": "#43E1B3",  # glowing iris (reserved acid green)
    "G": "#69FFD4",  # glow highlight (reserved acid green)
    "d": "#262B44",  # pupil, mouth, sheep eye
    "r": "#E84537",  # tail ember (reserved)
    "R": "#FF706D",  # tail ember light (reserved)
    "n": "#5A6988",  # sheep face and legs
    "N": "#8B9BB4",  # sheep face light
}

Grid = list[list[str]]


def blank(w: int, h: int) -> Grid:
    return [["."] * w for _ in range(h)]


def outline(g: Grid) -> None:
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


def setp(g: Grid, x: int, y: int, c: str) -> None:
    if 0 <= y < len(g) and 0 <= x < len(g[0]):
        g[y][x] = c


def disc(g: Grid, cx: float, cy: float, r: float, c: str) -> None:
    for y in range(len(g)):
        for x in range(len(g[0])):
            if (x + 0.5 - cx) ** 2 + (y + 0.5 - cy) ** 2 <= r * r:
                g[y][x] = c


# --- Imp: 24x32 ---------------------------------------------------------------------------

IMP_W, IMP_H = 24, 32


def imp(bob: int = 0, sway: float = 0.0, flash: bool = False, blink: bool = False) -> Grid:
    g = blank(IMP_W, IMP_H)
    cx, top = 12.0, 6 + bob
    # Horns: curved bone spikes leaning outward.
    for i in range(6):
        for side in (-1, 1):
            hx = cx + side * (5.5 + i * 0.45)
            hy = top + 2 - i
            setp(g, int(hx), hy, "c" if side < 0 else "C")
            if i < 5:  # thick at the base, tapering to a point
                setp(g, int(hx - side), hy, "C")
            if i < 2:
                setp(g, int(hx - 2 * side), hy, "C")
    # Head + body: a rounded top tapering into a wavy tail.
    for y in range(IMP_H):
        rel = y - top
        if rel < 0:
            continue
        if rel <= 9:
            half = math.sqrt(max(0.0, 81 - (rel - 9) ** 2)) * 0.95
        else:
            half = 8.5 - (rel - 9) * 0.55
        if half < 0.6:
            if rel <= 9:
                continue  # the very top of the head is a point
            break  # the tail has tapered out
        center = cx + sway * math.sin(max(0, rel - 8) / 10 * math.pi)
        for x in range(IMP_W):
            d = x + 0.5 - center
            if abs(d) <= half:
                g[y][x] = "P" if d < -half * 0.45 and rel < 14 else "p"
        last = (y, center)
    # Ember tail tip.
    ty, tc = last
    setp(g, int(tc), ty, "r")
    setp(g, int(tc), ty + 1, "R")
    setp(g, int(tc) + (1 if sway >= 0 else -1), ty + 1, "r")
    # Stubby arms.
    for side in (-1, 1):
        setp(g, int(cx + side * 9), top + 13, "p")
        setp(g, int(cx + side * 9.5), top + 12, "P" if side < 0 else "p")
    # One big eye.
    ey = top + 8
    if blink:
        for x in range(8, 16):
            setp(g, x, ey, "d")
    else:
        disc(g, cx, ey + 0.5, 3.6, "x")
        disc(g, cx + 0.5, ey + 0.5, 2.2, "g")
        setp(g, int(cx), ey, "d")
        setp(g, int(cx) + 1, ey, "d")
        setp(g, int(cx) - 1, ey - 1, "G")
    # Goofy grin with two fangs.
    my = top + 13
    for x in range(8, 16):
        setp(g, x, my, "d")
    for x in range(9, 15):
        setp(g, x, my + 1, "d")
    setp(g, 9, my, "x")
    setp(g, 14, my, "x")
    if flash:
        for y in range(IMP_H):
            for x in range(IMP_W):
                if g[y][x] != ".":
                    g[y][x] = "x"
    outline(g)
    return g


def squash(g: Grid, sy: float, sx: float) -> Grid:
    """Nearest-neighbour squash toward the bottom centre (for hit / defeat)."""
    h, w = len(g), len(g[0])
    out = blank(w, h)
    for y in range(h):
        for x in range(w):
            src_y = h - 1 - (h - 1 - y) / sy
            src_x = (w / 2) + (x + 0.5 - w / 2) / sx - 0.5
            iy, ix = int(round(src_y)), int(round(src_x))
            if 0 <= iy < h and 0 <= ix < w:
                out[y][x] = g[iy][ix]
    return out


def puff(step: int) -> Grid:
    """Smoke puff for defeat: the imp vanishes in a soft cloud (no gore)."""
    g = blank(IMP_W, IMP_H)
    blobs = [(12, 22, 5.0), (7, 20, 3.5), (17, 20, 3.5), (12, 16, 4.0)]
    grow = [0.7, 1.0, 0.85, 0.45][step]
    lift = [0, 2, 4, 7][step]
    for bx, by, br in blobs:
        disc(g, bx, by - lift, br * grow, "C")
        disc(g, bx - 0.8, by - lift - 0.8, br * grow * 0.6, "c")
    if step == 0:  # last glimpse of the eye
        disc(g, 12, 21, 1.6, "g")
    if step == 3:  # thin out into wisps
        for y in range(IMP_H):
            for x in range(IMP_W):
                if g[y][x] != "." and (x + y) % 3 == 0:
                    g[y][x] = "."
    outline(g)
    return g


def imp_frames() -> list[Grid]:
    idle = [imp(0, -1.5), imp(-1, 0.0), imp(-1, 1.5), imp(0, 0.0, blink=True)]
    hit = [imp(0, 0.0, flash=True), squash(imp(0, 0.0, blink=True), 0.8, 1.2)]
    defeat = [puff(i) for i in range(4)]
    return idle + hit + defeat


# --- Sheep: 16x16, facing right -------------------------------------------------------------

def sheep(lift: int = 0, chew: bool = False, startled: bool = False) -> Grid:
    g = blank(16, 16)
    base = 9 - lift
    # Legs (splayed when startled).
    legs = [(4, 3), (6, 7), (9, 10), (11, 12)] if not startled else [(3, 3), (5, 5), (10, 10), (12, 12)]
    for x0, x1 in legs[:4:2] + legs[1:4:2]:
        for x in (x0,):
            for y in range(base + 3, min(16, base + 6)):
                setp(g, x, y, "n")
    # Fluffy wool body: overlapping puffs.
    for bx, by, r in [(5, base, 3.6), (8, base - 1, 3.8), (10.5, base, 3.4), (7, base + 1.5, 3.4)]:
        disc(g, bx, by, r, "x")
    for y in range(16):
        for x in range(16):
            if g[y][x] == "x" and y >= base + 2:
                g[y][x] = "C"
    # Head on the right, ear and eye.
    hy = base - 2 + (1 if chew else 0)
    for y in range(hy, hy + 4):
        for x in range(12, 15):
            setp(g, x, y, "n")
    setp(g, 12, hy - 1, "N")  # ear
    setp(g, 11, hy, "N")
    setp(g, 13, hy + 1, "x" if startled else "d")
    setp(g, 14, hy + 3, "N")  # nose
    outline(g)
    return g


def sheep_frames() -> list[Grid]:
    return [sheep(), sheep(chew=True), sheep(lift=2, startled=True), sheep(lift=1, startled=True)]


# --- Output -------------------------------------------------------------------------------

def hex_rgba(value: str) -> tuple[int, int, int, int]:
    return (int(value[1:3], 16), int(value[3:5], 16), int(value[5:7], 16), 255)


COLORS = {k: hex_rgba(v) for k, v in PALETTE.items()}


def save_strip(frames: list[Grid], path: Path) -> None:
    w, h = len(frames[0][0]), len(frames[0])
    img = Image.new("RGBA", (w * len(frames), h), (0, 0, 0, 0))
    px = img.load()
    for i, g in enumerate(frames):
        for y, row in enumerate(g):
            for x, ch in enumerate(row):
                if ch != ".":
                    px[i * w + x, y] = COLORS[ch]
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path)
    print(f"wrote {path}")


def main() -> int:
    save_strip(imp_frames(), ROOT / "demons/imp.png")
    save_strip(sheep_frames(), ROOT / "innocents/sheep.png")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
