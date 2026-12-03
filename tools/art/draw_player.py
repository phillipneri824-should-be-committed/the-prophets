# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow>=10"]
# ///
"""Draw game/art/characters/player/player.png, the prophet's 16x16 animation sheet (story 4.3).

Drawn in the Kenney Tiny style and palette (docs/art-standards.md): 1 px dark outline, flat colours,
big head. Side views face RIGHT; the game mirrors them for left (flip_h).

Run from the repo root:
    uv run tools/art/draw_player.py

Sheet layout (16x16 cells, packed). Row: frames
    0  idle_down x2,  walk_down x4
    1  idle_up x2,    walk_up x4
    2  idle_right x2, walk_right x4   (side-scroll idle / run reuse this row)
    3  jump, fall, attack x3

After changing frames, rebuild the SpriteFrames (see game/tools/build_player_frames.gd).
"""

from __future__ import annotations

import sys
from pathlib import Path

from PIL import Image

CELL = 16
OUT = Path(__file__).resolve().parents[2] / "game/art/characters/player/player.png"

PALETTE = {
    "o": "#3F2631",  # outline
    "t": "#C0CBDC",  # head cloth / shawl
    "T": "#8B9BB4",  # head cloth shade
    "b": "#0099DB",  # blue band and sash
    "k": "#F7C282",  # skin
    "K": "#E19A65",  # skin shade
    "e": "#262B44",  # eye
    "h": "#763B36",  # hair and beard
    "w": "#BD6C4A",  # robe
    "W": "#763B36",  # robe shade
    "m": "#C0CBDC",  # shawl over the shoulders
    "H": "#763B36",  # sandals
    "s": "#BD6C4A",  # staff (wood)
}

DOWN = [
    "....oooooooo....",
    "...otttttttto...",
    "..otttttttttto..",
    "..oTbbbbbbbbTo..",
    "..oTkkkkkkkkTo..",
    "..oTkekkkkekTo..",
    "..oTkkkkkkkkTo..",
    "..oThKkkkkKhTo..",
    "..oThhhhhhhhTo..",
    "..oTThhhhhhTTo..",
    ".ooTmhhhhhhmToo.",
    ".okmwwhhhhwwmko.",
    ".okmwwwwwwwwmko.",
    ".oomWwwbbwwWmoo.",
    "..omWwwwwwwWmo..",
    "..oooHHooHHooo..",
]

UP = [
    "....oooooooo....",
    "...otttttttto...",
    "..otttttttttto..",
    "..oTbbbbbbbbTo..",
    "..oTttttttttTo..",
    "..oTttttttttTo..",
    "..oTTttttttTTo..",
    "..oTTttttttTTo..",
    "..oTTTttttTTTo..",
    "..oTTTTTTTTTTo..",
    ".ooTmmmmmmmmToo.",
    ".okmwwwwwwwwmko.",
    ".okwwwwwwwwwwko.",
    ".oowWwbbbbwWwoo.",
    "..omWwwwwwwWmo..",
    "..oooHHooHHooo..",
]

RIGHT = [
    "....oooooooo....",
    "...otttttttto...",
    "..oTttttttttto..",
    "..oTTbbbbbbbbo..",
    "..oTTTkkkkkkko..",
    "..oTTTkkkkekko..",
    "..oTTTkkkkkkkko.",
    "..oTTThkkkKkko..",
    "..oTTThhhhhhho..",
    "...oTThhhhhho...",
    "...omwwhhhhwo...",
    "...omwwwwwwkko..",
    "...omwwwwwwwo...",
    "...oWwwbbbwwo...",
    "...oWWwwwwwwo...",
    "....oHHooHHo....",
]

# Feet rows for the walk cycle's stride frames.
FRONT_STRIDE_A = "..oHHHo..oooo..."
FRONT_STRIDE_B = FRONT_STRIDE_A[::-1]
SIDE_STRIDE_A = "..oHHo...oHHo..."
SIDE_STRIDE_B = "...oHHo.oHHo...."

Frame = list[str]


def check(frame: Frame, name: str) -> Frame:
    if len(frame) != CELL or any(len(r) != CELL for r in frame):
        raise SystemExit(f"{name}: every frame must be {CELL}x{CELL}")
    bad = {c for r in frame for c in r} - set(PALETTE) - {"."}
    if bad:
        raise SystemExit(f"{name}: unknown colour keys {sorted(bad)}")
    return frame


def dip(frame: Frame) -> Frame:
    """Body one pixel lower (contact / breathe frame); the feet row stays put."""
    return ["." * CELL] + frame[0:14] + [frame[15]]


def feet(frame: Frame, row: str) -> Frame:
    return frame[:15] + [row]


def put(frame: Frame, y: int, row: str) -> Frame:
    return frame[:y] + [row] + frame[y + 1:]


def walk(base: Frame, stride_a: str, stride_b: str) -> list[Frame]:
    return [dip(base), feet(base, stride_a), dip(base), feet(base, stride_b)]


def side_scroll_extras() -> list[Frame]:
    jump = feet(put(RIGHT, 14, "...oWWwwwwwwo..."), "....oooooooo....")
    jump = put(jump, 11, "...omwwwwwwwo...")
    jump = put(jump, 9, "...oTThhhhhhokko")
    jump = put(jump, 10, "...omwwhhhhwoko.")
    fall = feet(RIGHT, SIDE_STRIDE_A)
    fall = put(fall, 11, "..okmwwwwwwwo...")
    fall = put(fall, 12, "..oomwwwwwwwo...")
    windup = put(RIGHT, 11, "...omwwwwwkko...")
    windup = put(windup, 10, "...omwwhhhhwos..")
    windup = put(windup, 9, "...oTThhhhhhos..")
    windup = put(windup, 8, "..oTTThhhhhhho..")
    thrust = put(RIGHT, 10, "...omwwhhhhwoooo")
    thrust = put(thrust, 11, "...omwwwwwwkksss")
    thrust = put(thrust, 12, "...omwwwwwwwoooo")
    return [jump, fall, windup, thrust, thrust]


def build_rows() -> list[list[Frame]]:
    return [
        [DOWN, dip(DOWN)] + walk(DOWN, FRONT_STRIDE_A, FRONT_STRIDE_B),
        [UP, dip(UP)] + walk(UP, FRONT_STRIDE_A, FRONT_STRIDE_B),
        [RIGHT, dip(RIGHT)] + walk(RIGHT, SIDE_STRIDE_A, SIDE_STRIDE_B),
        side_scroll_extras(),
    ]


def hex_rgba(value: str) -> tuple[int, int, int, int]:
    return (int(value[1:3], 16), int(value[3:5], 16), int(value[5:7], 16), 255)


def main() -> int:
    colors = {k: hex_rgba(v) for k, v in PALETTE.items()}
    rows = build_rows()
    cols = max(len(r) for r in rows)
    img = Image.new("RGBA", (cols * CELL, len(rows) * CELL), (0, 0, 0, 0))
    px = img.load()
    for ry, row in enumerate(rows):
        for rx, frame in enumerate(row):
            check(frame, f"row {ry} frame {rx}")
            for y, line in enumerate(frame):
                for x, ch in enumerate(line):
                    if ch in colors:
                        px[rx * CELL + x, ry * CELL + y] = colors[ch]
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else OUT
    out.parent.mkdir(parents=True, exist_ok=True)
    img.save(out)
    print(f"wrote {out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
