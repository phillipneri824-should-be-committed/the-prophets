# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow>=10"]
# ///
"""Build the Near East terrain atlas from the signed-off Brown Rock 32px production set.

Reads assets/golden/terrain/production/ (interiors, transitions, roads: signed off 2026-12-08)
and writes one atlas sheet plus a role manifest:

    assets/terrain/near_east/terrain_atlas.png
    assets/terrain/near_east/terrain_atlas.json

Missing transition directions are derived by mirroring the approved ones (hflip / vflip), and
missing road orientations by rotating the approved one. Every derived tile is marked
"derived": true in the manifest so art review can see exactly what was not hand-approved.

Run from the repo root:
    uv run tools/map/build_terrain_atlas.py
"""

from __future__ import annotations

import json
from pathlib import Path

from PIL import Image

REPO = Path(__file__).resolve().parents[2]
PROD = REPO / "assets/golden/terrain/production"
OUT_DIR = REPO / "assets/terrain/near_east"
TILE = 32
COLS = 16

DIRS = ["n", "ne", "e", "se", "s", "sw", "w", "nw"]
HFLIP = {"n": "n", "s": "s", "e": "w", "w": "e", "ne": "nw", "nw": "ne", "se": "sw", "sw": "se"}
VFLIP = {"e": "e", "w": "w", "n": "s", "s": "n", "ne": "se", "se": "ne", "nw": "sw", "sw": "nw"}
# Clockwise quarter turn of the compass.
CW = {"n": "e", "e": "s", "s": "w", "w": "n", "ne": "se", "se": "sw", "sw": "nw", "nw": "ne"}

INTERIOR_FAMILIES = ["grass", "sand", "dirt", "stone", "water", "hill", "mountain"]
TRANSITION_PAIRS = ["grass_sand", "grass_dirt", "grass_water", "grass_hill", "sand_water", "stone_hill"]
ROAD_FAMILIES = {"road_bend": DIRS[1::2], "road_tee": ["n", "e", "s", "w"], "road_cap": ["n", "e", "s", "w"]}


def _require(path: Path) -> Image.Image:
    if not path.exists():
        raise SystemExit(f"build_terrain_atlas: missing approved tile {path.relative_to(REPO)}")
    img = Image.open(path).convert("RGBA")
    if img.size != (TILE, TILE):
        raise SystemExit(f"build_terrain_atlas: {path.name} is {img.size}, expected {TILE}x{TILE}")
    return img


def _close_mirrors(seeds: dict[str, Image.Image], source: str) -> dict[str, tuple[Image.Image, str]]:
    """Grow a set of approved directions to all eight by mirroring (dihedral closure)."""
    out: dict[str, tuple[Image.Image, str]] = {d: (img, f"{source}") for d, img in seeds.items()}
    changed = True
    while changed:
        changed = False
        for d, (img, _) in list(out.items()):
            for flip, table, label in (
                (Image.Transpose.FLIP_LEFT_RIGHT, HFLIP, "hflip"),
                (Image.Transpose.FLIP_TOP_BOTTOM, VFLIP, "vflip"),
            ):
                nd = table[d]
                if nd not in out:
                    out[nd] = (img.transpose(flip), f"{source} {label}({d})")
                    changed = True
    missing = [d for d in DIRS if d not in out]
    if missing:
        raise SystemExit(f"build_terrain_atlas: {source} cannot reach {missing} by mirroring")
    return out


def _rotate_cw(img: Image.Image) -> Image.Image:
    return img.transpose(Image.Transpose.ROTATE_270)


def collect() -> list[tuple[str, Image.Image, bool, str]]:
    """Every atlas role as (role, image, derived, source)."""
    rows: list[tuple[str, Image.Image, bool, str]] = []

    for family in INTERIOR_FAMILIES:
        for n in (1, 2, 3):
            rel = f"interiors/{family}_{n:02d}.png"
            rows.append((f"{family}_{n}", _require(PROD / rel), False, rel))

    for pair in TRANSITION_PAIRS:
        seeds: dict[str, Image.Image] = {}
        for d in DIRS:
            path = PROD / f"transitions/{pair}_{d}.png"
            if path.exists():
                seeds[d] = _require(path)
        if not seeds:
            raise SystemExit(f"build_terrain_atlas: no approved transitions for {pair}")
        closed = _close_mirrors(seeds, f"transitions/{pair}_*")
        for d in DIRS:
            img, how = closed[d]
            derived = d not in seeds
            rel = f"transitions/{pair}_{d}.png" if not derived else how
            rows.append((f"{pair}_{d}", img, derived, rel))

    # Roads: road_h and road_v are approved; cross is approved; bend, tee and cap are approved for
    # one orientation each and turned clockwise for the rest.
    rows.append(("road_h", _require(PROD / "roads/road_h.png"), False, "roads/road_h.png"))
    rows.append(("road_v", _require(PROD / "roads/road_v.png"), False, "roads/road_v.png"))
    rows.append(("road_cross", _require(PROD / "roads/road_cross.png"), False, "roads/road_cross.png"))
    for base, first_dir in (("road_bend", "se"), ("road_tee", "n"), ("road_cap", "s")):
        approved = _require(PROD / f"roads/{base}_{first_dir}.png")
        rows.append((f"{base}_{first_dir}", approved, False, f"roads/{base}_{first_dir}.png"))
        img, d = approved, first_dir
        for _ in range(3):
            img = _rotate_cw(img)
            d = CW[d]
            rows.append((f"{base}_{d}", img, True, f"rotate_cw({base}_{first_dir})"))
    return rows


def main() -> int:
    rows = collect()
    # Keep one image per role even if two passes produced it.
    seen: dict[str, tuple[Image.Image, bool, str]] = {}
    for role, img, derived, source in rows:
        if role in seen:
            continue
        seen[role] = (img, derived, source)

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    count = len(seen)
    cols = min(COLS, count)
    rows_n = -(-count // COLS)
    sheet = Image.new("RGBA", (cols * TILE, rows_n * TILE), (0, 0, 0, 0))
    manifest: dict[str, dict] = {}
    for index, (role, (img, derived, source)) in enumerate(seen.items()):
        cx, cy = index % COLS, index // COLS
        sheet.paste(img, (cx * TILE, cy * TILE))
        manifest[role] = {"cell": [cx, cy], "derived": derived, "source": source}

    sheet.save(OUT_DIR / "terrain_atlas.png")
    doc = {
        "about": "Near East terrain atlas (story 2.3 overworld). Built by tools/map/build_terrain_atlas.py from the signed-off Brown Rock 32px production set. Entries with derived=true are mirrored or rotated from an approved tile and need art review.",
        "tile": TILE,
        "texture": "terrain_atlas.png",
        "roles": manifest,
        "derived_count": sum(1 for m in manifest.values() if m["derived"]),
    }
    (OUT_DIR / "terrain_atlas.json").write_text(json.dumps(doc, indent=2) + "\n", encoding="utf-8")
    print(f"terrain atlas: {count} roles ({doc['derived_count']} derived) -> {OUT_DIR.relative_to(REPO)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
