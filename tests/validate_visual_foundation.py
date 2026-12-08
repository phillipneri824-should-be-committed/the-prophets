#!/usr/bin/env python3
"""Validate the disposable 32px sources against their manifest contract."""

from __future__ import annotations

import json
import struct
import sys
import zlib
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "assets"
CONTRACT_PATH = ASSETS / "visual_foundation" / "contract.json"
MANIFEST_PATH = ASSETS / "manifest.json"


class ValidationFailure(Exception):
    pass


def fail(message: str) -> None:
    raise ValidationFailure(message)


def paeth(a: int, b: int, c: int) -> int:
    estimate = a + b - c
    a_distance, b_distance, c_distance = (
        abs(estimate - a),
        abs(estimate - b),
        abs(estimate - c),
    )
    if a_distance <= b_distance and a_distance <= c_distance:
        return a
    return b if b_distance <= c_distance else c


def decode_png(path: Path) -> list[list[tuple[int, int, int, int]]]:
    data = path.read_bytes()
    if not data.startswith(b"\x89PNG\r\n\x1a\n"):
        fail(f"{path}: invalid PNG signature")
    offset = 8
    compressed = bytearray()
    width = height = 0
    while offset < len(data):
        length = struct.unpack(">I", data[offset : offset + 4])[0]
        kind = data[offset + 4 : offset + 8]
        payload = data[offset + 8 : offset + 8 + length]
        crc = struct.unpack(">I", data[offset + 8 + length : offset + 12 + length])[0]
        if zlib.crc32(kind + payload) & 0xFFFFFFFF != crc:
            fail(f"{path}: corrupt PNG chunk {kind!r}")
        if kind == b"IHDR":
            width, height, depth, color, compression, filtering, interlace = struct.unpack(
                ">IIBBBBB", payload
            )
            if (depth, color, compression, filtering, interlace) != (8, 6, 0, 0, 0):
                fail(f"{path}: expected 8-bit noninterlaced RGBA PNG")
        elif kind == b"IDAT":
            compressed.extend(payload)
        offset += 12 + length
        if kind == b"IEND":
            break
    if width != 32 or height != 32:
        fail(f"{path}: expected 32x32, found {width}x{height}")
    raw = zlib.decompress(bytes(compressed))
    stride = width * 4
    rows: list[bytearray] = []
    cursor = 0
    for y in range(height):
        filter_type = raw[cursor]
        filtered = bytearray(raw[cursor + 1 : cursor + 1 + stride])
        cursor += stride + 1
        prior = rows[-1] if rows else bytearray(stride)
        row = bytearray(stride)
        for index, value in enumerate(filtered):
            left = row[index - 4] if index >= 4 else 0
            up = prior[index]
            upper_left = prior[index - 4] if index >= 4 else 0
            if filter_type == 0:
                decoded = value
            elif filter_type == 1:
                decoded = value + left
            elif filter_type == 2:
                decoded = value + up
            elif filter_type == 3:
                decoded = value + ((left + up) // 2)
            elif filter_type == 4:
                decoded = value + paeth(left, up, upper_left)
            else:
                fail(f"{path}: unsupported PNG filter {filter_type}")
            row[index] = decoded & 0xFF
        rows.append(row)
    return [
        [tuple(row[index : index + 4]) for index in range(0, stride, 4)]
        for row in rows
    ]


def edge(pixels: list[list[tuple[int, int, int, int]]], side: str) -> list[tuple[int, int, int, int]]:
    if side == "north":
        return pixels[0]
    if side == "south":
        return pixels[31]
    if side == "east":
        return [row[31] for row in pixels]
    if side == "west":
        return [row[0] for row in pixels]
    fail(f"Unknown side {side}")
    raise AssertionError


def normalize_hex(pixel: tuple[int, int, int, int]) -> str | None:
    if pixel[3] == 0:
        return None
    return "#{:02X}{:02X}{:02X}".format(*pixel[:3])


def require(condition: bool, message: str) -> None:
    if not condition:
        fail(message)


def main() -> int:
    contract = json.loads(CONTRACT_PATH.read_text())
    manifest = json.loads(MANIFEST_PATH.read_text())
    if contract.get("tile_size_px") != 32:
        fail("contract tile_size_px must be 32")
    if contract.get("anchor_px") != [16, 32]:
        fail("contract actor anchor must be feet bottom-center [16, 32]")

    family_ids = [family["id"] for family in manifest["families"]]
    if len(family_ids) != len(set(family_ids)):
        fail("manifest family IDs are not unique")
    asset_ids = [asset["id"] for asset in manifest["assets"]]
    if len(asset_ids) != len(set(asset_ids)):
        fail("manifest asset IDs are not unique")
    asset_records = {asset["id"]: asset for asset in manifest["assets"]}
    foundation_records = {
        record_id: record
        for record_id, record in asset_records.items()
        if record_id.startswith("visual_foundation_")
    }
    if len(foundation_records) != 4:
        fail("expected four disposable visual-foundation asset records")
    for record in foundation_records.values():
        if record["status"] != "draft":
            fail(f"{record['id']}: visual foundation must remain draft")
        if record["family_id"] not in family_ids:
            fail(f"{record['id']}: unresolved family")

    pixels: dict[str, list[list[tuple[int, int, int, int]]]] = {}
    allowed_contract_palette = set(contract["palette_hex"])
    manifest_paths: set[str] = set()
    for record in foundation_records.values():
        family = next(family for family in manifest["families"] if family["id"] == record["family_id"])
        required_provenance = {"origin", "creator", "source", "license", "intended_use", "mutations"}
        require(
            required_provenance <= record.get("provenance", {}).keys(),
            f"{record['id']}: incomplete provenance",
        )
        require(
            record["provenance"]["source"] == "tools/generate_visual_foundation.py"
            and (ROOT / record["provenance"]["source"]).is_file(),
            f"{record['id']}: invalid generator provenance",
        )
        if family["anchor_policy"] == "feet_bottom_center":
            require(record["anchor_px"] == [16, 32], f"{record['id']}: invalid feet anchor")
        else:
            require(record["anchor_px"] == [0, 0], f"{record['id']}: invalid tile anchor")
        for file_record in record["files"]:
            relative = file_record["path"]
            path = ASSETS / relative
            if not path.is_file():
                fail(f"{record['id']}: missing source {relative}")
            manifest_paths.add(relative.removeprefix("visual_foundation/"))
            decoded = decode_png(path)
            dimensions = [len(decoded[0]), len(decoded)]
            require(
                file_record["size_px"] == dimensions,
                f"{record['id']}: manifest dimensions do not match {relative}",
            )
            require(
                file_record["frame_size_px"] in family["frame_sizes_px"],
                f"{record['id']}: frame dimensions violate family policy for {relative}",
            )
            require(
                file_record["frame_count"] == 1
                and dimensions[0] == file_record["frame_size_px"][0]
                and dimensions[1] == file_record["frame_size_px"][1],
                f"{record['id']}: invalid frame geometry for {relative}",
            )
            name = path.stem
            pixels[name] = decoded
            used = {
                color
                for row in decoded
                for pixel in row
                if (color := normalize_hex(pixel)) is not None
            }
            if not used <= set(record["palette_hex"]):
                fail(f"{record['id']}: undeclared colors {sorted(used - set(record['palette_hex']))}")
            if not used <= allowed_contract_palette:
                fail(f"{record['id']}: colors missing from contract palette")
            if not used <= set(family["palette"]["allowed_hex"]):
                fail(f"{record['id']}: colors violate family palette")
            if family["asset_class"] == "terrain":
                require(
                    record["validation"]["tile_neighbors"] == "pass",
                    f"{record['id']}: terrain neighbor validation is not pass",
                )
            if family["anchor_policy"] == "feet_bottom_center":
                require(
                    any(pixel[3] != 0 for pixel in decoded[31]),
                    f"{path}: bottom-center anchor has no feet contact",
                )
        require(
            all(record["validation"][key] == "pass" for key in (
                "dimensions",
                "anchor",
                "palette",
                "provenance",
            )),
            f"{record['id']}: source validation state is inconsistent",
        )
        require(
            record["validation"]["animation_contact"] == "not_applicable"
            and record["animations"] == [],
            f"{record['id']}: unexpected animation metadata",
        )
        if record["anchor_px"] == [16, 32]:
            for source in (ASSETS / file_record["path"] for file_record in record["files"]):
                feet_columns = [
                    x
                    for x, pixel in enumerate(pixels[source.stem][31])
                    if pixel[3] != 0
                ]
                require(
                    feet_columns
                    and abs((min(feet_columns) + max(feet_columns)) / 2.0 - 16.0) <= 0.5,
                    f"{source}: feet contact is not centered on the required anchor",
                )

    contract_paths = set(contract["assets"].values())
    all_contract_files = {
        path.relative_to(CONTRACT_PATH.parent).as_posix()
        for path in CONTRACT_PATH.parent.rglob("*.png")
    }
    require(
        all_contract_files == contract_paths,
        "orphaned or missing visual-foundation PNG source",
    )
    if manifest_paths != contract_paths:
        fail(
            "manifest/contract source mismatch: "
            f"manifest-only={sorted(manifest_paths - contract_paths)}, "
            f"contract-only={sorted(contract_paths - manifest_paths)}"
        )

    for name, layout in contract["layouts"].items():
        width, height, tiles = layout["width"], layout["height"], layout["tiles"]
        if len(tiles) != width * height:
            fail(f"layout {name}: tile count does not match dimensions")
        unknown = sorted({tile for tile in tiles if tile is not None and tile not in pixels})
        if unknown:
            fail(f"layout {name}: unknown assets {unknown}")
        for y in range(height):
            for x in range(width):
                current = tiles[y * width + x]
                if current is None:
                    continue
                if x + 1 < width and tiles[y * width + x + 1] is not None:
                    right = tiles[y * width + x + 1]
                    if edge(pixels[current], "east") != edge(pixels[right], "west"):
                        fail(f"layout {name}: horizontal seam at ({x}, {y}) {current}/{right}")
                if y + 1 < height and tiles[(y + 1) * width + x] is not None:
                    below = tiles[(y + 1) * width + x]
                    if edge(pixels[current], "south") != edge(pixels[below], "north"):
                        fail(f"layout {name}: vertical seam at ({x}, {y}) {current}/{below}")

    edge_checks = corner_checks = 0
    for test in contract["neighbor_tests"]:
        if test["kind"] == "edge":
            if edge(pixels[test["left"]], test["left_side"]) != edge(
                pixels[test["right"]], test["right_side"]
            ):
                fail(f"{test['id']}: contacting cardinal edges differ")
            edge_checks += 1
        elif test["kind"] == "corner":
            for side in test["center_sides"]:
                if edge(pixels[test["center"]], side) != edge(
                    pixels[test["neighbor"]], {"north": "south", "south": "north", "east": "west", "west": "east"}[side]
                ):
                    fail(f"{test['id']}: corner contact on {side} differs")
            corner_checks += 1
        else:
            fail(f"{test['id']}: unknown neighbor test kind {test['kind']}")
    if edge_checks != 8 or corner_checks != 8:
        fail(f"expected 8 cardinal and 8 corner checks, found {edge_checks}/{corner_checks}")

    print(
        f"PASS visual foundation: {len(pixels)} 32px sources, "
        f"{edge_checks} cardinal checks, {corner_checks} corner checks"
    )
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (KeyError, OSError, ValueError, json.JSONDecodeError, ValidationFailure) as error:
        print(f"FAIL visual foundation: {error}", file=sys.stderr)
        raise SystemExit(1)
