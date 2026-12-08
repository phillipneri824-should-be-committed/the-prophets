#!/usr/bin/env python3
"""Generate the disposable 32px visual-foundation fixtures."""

from __future__ import annotations

import argparse
import json
import struct
import zlib
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "assets" / "visual_foundation"
TILE_SIZE = 32

COLORS = {
    "outline": "#263238",
    "grass": "#719A52",
    "grass_light": "#8EB866",
    "grass_dark": "#54753F",
    "sand": "#D4B66B",
    "sand_light": "#E4C982",
    "sand_dark": "#A88449",
    "dirt": "#956642",
    "dirt_light": "#AF7B4E",
    "dirt_dark": "#6D4933",
    "player": "#4E9DB5",
    "player_light": "#BEE5E8",
    "friendly": "#D49B45",
    "friendly_light": "#F0D8A0",
    "demon": "#8C4BA5",
    "demon_light": "#CF8DDB",
    "skin": "#E8C79C",
    "boot": "#3B2D31",
}


def rgb(hex_color: str) -> tuple[int, int, int, int]:
    return tuple(bytes.fromhex(hex_color[1:])) + (255,)


def blank(material: str) -> list[list[tuple[int, int, int, int]]]:
    color = rgb(COLORS[material])
    return [[color for _ in range(TILE_SIZE)] for _ in range(TILE_SIZE)]


def tile(material: str, variant: int) -> list[list[tuple[int, int, int, int]]]:
    pixels = blank(material)
    light = rgb(COLORS[f"{material}_light"])
    dark = rgb(COLORS[f"{material}_dark"])
    marks = [((5 + variant * 3) % 23, 7), ((17 + variant * 5) % 25, 22), (11, 14)]
    for index, (x, y) in enumerate(marks):
        pixels[y][x] = light if index % 2 == 0 else dark
        if (index + variant) % 2 == 0:
            pixels[y][x + 1] = pixels[y][x]
    return pixels


def transition(material: str, grass_sides: str) -> list[list[tuple[int, int, int, int]]]:
    pixels = tile(material, 0)
    grass = rgb(COLORS["grass"])
    grass_dark = rgb(COLORS["grass_dark"])
    if "n" in grass_sides:
        for x in range(TILE_SIZE):
            pixels[0][x] = grass
            pixels[1][x] = grass
            pixels[2][x] = grass_dark
            pixels[3][x] = grass
    if "e" in grass_sides:
        for y in range(TILE_SIZE):
            pixels[y][31] = grass
            pixels[y][30] = grass
            pixels[y][29] = grass_dark
            pixels[y][28] = grass
    if "s" in grass_sides:
        for x in range(TILE_SIZE):
            pixels[31][x] = grass
            pixels[30][x] = grass
            pixels[29][x] = grass_dark
            pixels[28][x] = grass
    if "w" in grass_sides:
        for y in range(TILE_SIZE):
            pixels[y][0] = grass
            pixels[y][1] = grass
            pixels[y][2] = grass_dark
            pixels[y][3] = grass
    # The outside contact pixel must remain uniform even when two edge bands meet.
    if "n" in grass_sides:
        pixels[0] = [grass for _ in range(TILE_SIZE)]
    if "e" in grass_sides:
        for row in pixels:
            row[31] = grass
    if "s" in grass_sides:
        pixels[31] = [grass for _ in range(TILE_SIZE)]
    if "w" in grass_sides:
        for row in pixels:
            row[0] = grass
    return pixels


def actor(
    body: str, highlight: str
) -> list[list[tuple[int, int, int, int]]]:
    pixels = [[(0, 0, 0, 0) for _ in range(TILE_SIZE)] for _ in range(TILE_SIZE)]

    def set_rect(x0: int, y0: int, x1: int, y1: int, color: tuple[int, int, int, int]) -> None:
        for y in range(y0, y1):
            for x in range(x0, x1):
                pixels[y][x] = color

    outline = rgb(COLORS["outline"])
    body_color = rgb(COLORS[body])
    highlight_color = rgb(COLORS[highlight])
    skin = rgb(COLORS["skin"])
    boot = rgb(COLORS["boot"])
    set_rect(11, 5, 21, 13, outline)
    set_rect(12, 6, 20, 12, skin if body != "demon" else body_color)
    set_rect(9, 13, 23, 24, outline)
    set_rect(10, 14, 22, 23, body_color)
    set_rect(10, 16, 22, 18, highlight_color)
    set_rect(10, 23, 15, 32, outline)
    set_rect(17, 23, 22, 32, outline)
    set_rect(11, 24, 15, 31, body_color)
    set_rect(18, 24, 22, 31, body_color)
    set_rect(10, 30, 15, 32, boot)
    set_rect(17, 30, 22, 32, boot)
    if body == "player":
        set_rect(13, 3, 19, 5, outline)
        set_rect(12, 4, 20, 7, rgb(COLORS["player_light"]))
    elif body == "friendly":
        set_rect(12, 3, 20, 6, outline)
        set_rect(13, 4, 19, 8, body_color)
    else:
        set_rect(9, 2, 13, 7, outline)
        set_rect(19, 2, 23, 7, outline)
        set_rect(10, 3, 13, 6, highlight_color)
        set_rect(19, 3, 22, 6, highlight_color)
        set_rect(14, 9, 18, 12, rgb(COLORS["demon_light"]))
    return pixels


def png_bytes(pixels: list[list[tuple[int, int, int, int]]]) -> bytes:
    raw = bytearray()
    for row in pixels:
        raw.append(0)
        for pixel in row:
            raw.extend(pixel)

    def chunk(kind: bytes, data: bytes) -> bytes:
        return struct.pack(">I", len(data)) + kind + data + struct.pack(
            ">I", zlib.crc32(kind + data) & 0xFFFFFFFF
        )

    return (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", struct.pack(">IIBBBBB", TILE_SIZE, TILE_SIZE, 8, 6, 0, 0, 0))
        + chunk(b"IDAT", zlib.compress(bytes(raw), 9))
        + chunk(b"IEND", b"")
    )


def transition_name(material: str, sides: str) -> str:
    return f"{material}_{sides}" if sides else material


def build_contract() -> tuple[dict[str, bytes], dict]:
    files: dict[str, bytes] = {}
    assets: dict[str, str] = {}
    for material in ("grass", "sand", "dirt"):
        for variant in range(3):
            name = f"{material}_{variant + 1}"
            path = f"terrain/{name}.png"
            files[path] = png_bytes(tile(material, variant))
            assets[name] = path

    sides = ("n", "e", "s", "w", "ne", "se", "sw", "nw")
    for material in ("sand", "dirt"):
        for side in sides:
            name = transition_name(material, side)
            path = f"terrain/{name}.png"
            files[path] = png_bytes(transition(material, side))
            assets[name] = path

    actor_paths = {
        "player": ("actors/player.png", actor("player", "player_light")),
        "friendly": ("actors/friendly.png", actor("friendly", "friendly_light")),
        "demon": ("actors/demon.png", actor("demon", "demon_light")),
    }
    for name, (path, pixels) in actor_paths.items():
        files[path] = png_bytes(pixels)
        assets[name] = path

    grass_cycle = ("grass_1", "grass_2", "grass_3")
    town: list[str | None] = []
    for y in range(12):
        for x in range(20):
            town.append(grass_cycle[(x + y) % 3])
    for x in range(20):
        town[7 * 20 + x] = "dirt_n"
        town[8 * 20 + x] = "dirt_s"
    for y in range(2, 5):
        for x in range(4, 8):
            if y == 2:
                side = "nw" if x == 4 else "ne" if x == 7 else "n"
            elif y == 4:
                side = "sw" if x == 4 else "se" if x == 7 else "s"
            else:
                side = "w" if x == 4 else "e" if x == 7 else ""
            town[y * 20 + x] = transition_name("sand", side) if side else f"sand_{1 + (x % 3)}"

    arena: list[str | None] = [None] * (20 * 12)
    for y in range(9, 12):
        for x in list(range(0, 15)) + list(range(17, 20)):
            arena[y * 20 + x] = (
                "dirt_n" if y == 9 else f"dirt_{1 + ((x + y) % 3)}"
            )

    neighbor_tests = []
    for material in ("sand", "dirt"):
        cardinal = {
            "n": ("south", "north"),
            "e": ("west", "east"),
            "s": ("north", "south"),
            "w": ("east", "west"),
        }
        for side, (grass_side, material_side) in cardinal.items():
            neighbor_tests.append(
                {
                    "id": f"grass_{material}_cardinal_{side}",
                    "left": "grass_1",
                    "left_side": grass_side,
                    "right": f"{material}_{side}",
                    "right_side": material_side,
                    "kind": "edge",
                }
            )
        for corner, corner_sides in (
            ("ne", ("north", "east")),
            ("se", ("south", "east")),
            ("sw", ("south", "west")),
            ("nw", ("north", "west")),
        ):
            neighbor_tests.append(
                {
                    "id": f"grass_{material}_corner_{corner}",
                    "center": f"{material}_{corner}",
                    "neighbor": "grass_1",
                    "center_sides": corner_sides,
                    "kind": "corner",
                }
            )

    palette_hex = sorted(set(COLORS.values()))
    contract = {
        "schema_version": "1.0",
        "tile_size_px": TILE_SIZE,
        "generator": "tools/generate_visual_foundation.py",
        "anchor_px": [16, 32],
        "assets": assets,
        "palette_hex": palette_hex,
        "layouts": {
            "town": {"width": 20, "height": 12, "tiles": town},
            "arena": {"width": 20, "height": 12, "tiles": arena},
        },
        "neighbor_tests": neighbor_tests,
    }
    return files, contract


def desired_files() -> dict[Path, bytes]:
    generated, contract = build_contract()
    desired = {OUTPUT / path: data for path, data in generated.items()}
    desired[OUTPUT / "contract.json"] = (
        json.dumps(contract, indent=2, sort_keys=False) + "\n"
    ).encode()
    return desired


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    desired = desired_files()
    stale: list[str] = []
    existing = {
        path
        for path in OUTPUT.rglob("*")
        if path.is_file() and path.suffix.lower() in {".png", ".json"}
    }
    orphaned = sorted(existing - set(desired))
    stale.extend(f"orphan: {path.relative_to(ROOT).as_posix()}" for path in orphaned)
    for path, data in desired.items():
        if path.read_bytes() != data if path.exists() else True:
            stale.append(path.relative_to(ROOT).as_posix())
            if not args.check:
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes(data)
    if not args.check:
        for path in orphaned:
            path.unlink()
    if args.check and stale:
        print("Generated visual foundation is stale:")
        print("\n".join(stale))
        return 1
    print(f"Visual foundation: {len(desired)} files {'current' if args.check else 'generated'}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
