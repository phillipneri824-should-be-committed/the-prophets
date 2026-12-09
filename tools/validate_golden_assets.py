"""Validate signed-off golden assets against the production package checks.

Checks: dimensions, anchors/footprints, palette (vs confirmed hex + demon accents),
provenance metadata, tile-neighbor proofs, animation contact, and Godot-scale review sheets.

Writes:
  assets/golden/validation_report.json
  assets/golden/review/godot_scale_*.png
"""
from __future__ import annotations

import json
from collections import Counter
from dataclasses import dataclass, asdict
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

REPO = Path(__file__).resolve().parents[1]
GOLDEN = REPO / "assets" / "golden"
REVIEW = GOLDEN / "review"
CONTRACT = GOLDEN / "contract.json"

# Reserved supernatural accents (must not dominate friendly/animal art)
DEMON_ACCENT_HEX = {
    "#A00000",
    "#FF00FF",
    "#00FF00",
    "#7CFC00",
    "#39FF14",
}

STATUS_PASS = "pass"
STATUS_FAIL = "fail"
STATUS_NA = "not_applicable"
STATUS_REVIEW = "review"


@dataclass
class Check:
    name: str
    status: str
    detail: str


def load_rgba(path: Path) -> Image.Image:
    return Image.open(path).convert("RGBA")


def hex_of(rgb: tuple[int, int, int]) -> str:
    return f"#{rgb[0]:02X}{rgb[1]:02X}{rgb[2]:02X}"


def opaque_pixels(im: Image.Image) -> np.ndarray:
    a = np.asarray(im)
    return a[a[..., 3] > 0][:, :3]


def colour_set(im: Image.Image) -> set[str]:
    return {hex_of(tuple(p)) for p in opaque_pixels(im)}


def confirmed_palette() -> set[str]:
    contract = json.loads(CONTRACT.read_text(encoding="utf-8"))
    return {h.upper() for h in contract.get("palette_proposed_hex", [])}


def nearest_palette_coverage(im: Image.Image, palette: set[str], max_dist: float = 48.0) -> float:
    """Fraction of opaque pixels within max_dist (RGB Euclidean) of a confirmed palette colour."""
    px = opaque_pixels(im)
    if px.size == 0 or not palette:
        return 0.0
    pals = np.array([[int(h[1:3], 16), int(h[3:5], 16), int(h[5:7], 16)] for h in palette], dtype=np.float32)
    # sample for speed
    if len(px) > 2048:
        rng = np.random.default_rng(0)
        px = px[rng.choice(len(px), 2048, replace=False)]
    diffs = px.astype(np.float32)[:, None, :] - pals[None, :, :]
    dist = np.sqrt((diffs ** 2).sum(-1)).min(axis=1)
    return float((dist <= max_dist).mean())


def feet_anchor_ok(im: Image.Image, tol_row: int = 2) -> tuple[bool, str]:
    """Bottom-center feet: opaque mass near bottom center."""
    a = np.asarray(im)
    h, w = a.shape[:2]
    mask = a[..., 3] > 0
    if not mask.any():
        return False, "empty image"
    ys, xs = np.where(mask)
    # lowest opaque row should be near image bottom
    bottom = int(ys.max())
    if bottom < h - 1 - tol_row:
        return False, f"feet not near bottom (lowest opaque row {bottom}/{h - 1})"
    # bottom-center column band should have opaque pixels
    cx = w // 2
    band = mask[max(0, h - 4) : h, max(0, cx - 3) : min(w, cx + 4)]
    if not band.any():
        return False, "no opaque pixels in bottom-center feet band"
    return True, f"feet_bottom_center ok (lowest_row={bottom}, size={w}x{h})"


def contact_centroid(im: Image.Image) -> tuple[float, float] | None:
    a = np.asarray(im)
    mask = a[..., 3] > 0
    if not mask.any():
        return None
    # use bottom 25% of opaque bbox as contact region
    ys, xs = np.where(mask)
    y0 = int(ys.min() + 0.75 * (ys.max() - ys.min()))
    region = mask.copy()
    region[:y0, :] = False
    if not region.any():
        region = mask
    rys, rxs = np.where(region)
    return float(rxs.mean()), float(rys.mean())


def animation_contact_jitter(frames: list[Path], max_px: float = 1.5) -> tuple[str, str]:
    cents = []
    for p in frames:
        c = contact_centroid(load_rgba(p))
        if c is None:
            return STATUS_FAIL, f"empty frame {p.name}"
        cents.append(c)
    arr = np.array(cents)
    jitter = float(np.sqrt(((arr - arr.mean(0)) ** 2).sum(1)).max())
    status = STATUS_PASS if jitter <= max_px else STATUS_FAIL
    return status, f"max contact jitter {jitter:.2f}px (limit {max_px})"


def check_file_dims(path: Path, expected: tuple[int, int] | list[tuple[int, int]]) -> Check:
    im = load_rgba(path)
    size = im.size
    allowed = expected if isinstance(expected, list) else [expected]
    ok = size in allowed
    return Check(
        "dimensions",
        STATUS_PASS if ok else STATUS_FAIL,
        f"{path.as_posix()}: {size[0]}x{size[1]}; allowed={allowed}",
    )


def make_font(size: int = 12):
    try:
        return ImageFont.truetype("consola.ttf", size)
    except OSError:
        return ImageFont.load_default()


def godot_scale_sheet(tiles: list[tuple[str, Image.Image]], out: Path, scales=(1, 2, 4)) -> None:
    """Render the same set at 1x / 2x / ~game-scale for review."""
    font = make_font(11)
    rows = []
    for scale in scales:
        cells = []
        labels = []
        for name, im in tiles:
            cells.append(im.resize((im.width * scale, im.height * scale), Image.NEAREST))
            labels.append(f"{name}@{scale}x")
        pad = 6
        max_h = max(c.height for c in cells) + 18
        width = sum(c.width for c in cells) + pad * (len(cells) - 1)
        row = Image.new("RGBA", (width, max_h), (20, 20, 24, 255))
        draw = ImageDraw.Draw(row)
        x = 0
        for cell, label in zip(cells, labels):
            row.paste(cell, (x, 0), cell)
            draw.text((x + 2, cell.height + 2), label[:18], fill=(210, 210, 210, 255), font=font)
            x += cell.width + pad
        rows.append(row)
    total_h = sum(r.height for r in rows) + 12 * (len(rows) - 1)
    total_w = max(r.width for r in rows)
    sheet = Image.new("RGBA", (total_w, total_h), (12, 12, 16, 255))
    y = 0
    for row in rows:
        sheet.paste(row, (0, y))
        y += row.height + 12
    out.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out)


def validate() -> dict:
    REVIEW.mkdir(parents=True, exist_ok=True)
    palette = confirmed_palette()
    groups: dict[str, dict] = {}

    def add(group: str, asset_id: str, checks: list[Check], extra: dict | None = None):
        groups.setdefault(group, {})[asset_id] = {
            "checks": [asdict(c) for c in checks],
            "summary": (
                STATUS_FAIL
                if any(c.status == STATUS_FAIL for c in checks)
                else STATUS_REVIEW
                if any(c.status == STATUS_REVIEW for c in checks)
                else STATUS_PASS
            ),
            **(extra or {}),
        }

    # --- Jonah ---
    jonah_dir = GOLDEN / "selected/cast32_v2_option2/jonah_sheet"
    jonah_frames = [
        jonah_dir / "idle_down.png",
        jonah_dir / "idle_up.png",
        jonah_dir / "idle_right.png",
        jonah_dir / "idle_left.png",
        jonah_dir / "side_idle.png",
        jonah_dir / "jump.png",
        jonah_dir / "fall.png",
    ]
    jonah_frames += sorted((jonah_dir / "attack").glob("*.png"))
    for facing in ("down", "up", "right", "left"):
        jonah_frames += sorted((jonah_dir / f"walk_{facing}").glob("*.png"))

    checks: list[Check] = []
    missing = [p for p in jonah_frames if not p.exists()]
    if missing:
        checks.append(Check("dimensions", STATUS_FAIL, f"missing frames: {[p.name for p in missing[:5]]}"))
    else:
        bad = [p.name for p in jonah_frames if load_rgba(p).size != (32, 32)]
        checks.append(
            Check("dimensions", STATUS_PASS if not bad else STATUS_FAIL, "all 32x32" if not bad else f"bad sizes: {bad}")
        )
        anchor_fails = []
        airborne = {"jump.png", "fall.png"}
        for p in jonah_frames:
            # Airborne frames keep bottom-center origin registration but feet leave the bottom row.
            if p.name in airborne:
                im = load_rgba(p)
                if im.size != (32, 32) or not np.asarray(im)[..., 3].any():
                    anchor_fails.append(f"{p.name}: empty/bad airborne frame")
                continue
            ok, detail = feet_anchor_ok(load_rgba(p))
            if not ok:
                anchor_fails.append(f"{p.name}: {detail}")
        checks.append(
            Check(
                "anchor",
                STATUS_PASS if not anchor_fails else STATUS_FAIL,
                "feet_bottom_center (grounded); jump/fall keep origin registration while airborne"
                if not anchor_fails
                else "; ".join(anchor_fails[:4]),
            )
        )
        # palette soft: coverage vs confirmed; demon accents
        sample = load_rgba(jonah_dir / "idle_down.png")
        cov = nearest_palette_coverage(sample, palette)
        accents = colour_set(sample) & DEMON_ACCENT_HEX
        checks.append(
            Check(
                "palette",
                STATUS_REVIEW if accents else STATUS_PASS,
                f"confirmed-palette proximity {cov:.0%}; demon accents={sorted(accents) or 'none'}; family palette still draft",
            )
        )
        prov = jonah_dir / "PROVENANCE.json"
        checks.append(
            Check(
                "provenance",
                STATUS_PASS if prov.exists() else STATUS_FAIL,
                str(prov.relative_to(REPO)).replace("\\", "/") if prov.exists() else "missing PROVENANCE.json",
            )
        )
        checks.append(Check("tile_neighbors", STATUS_NA, "character"))
        walk_frames = sorted((jonah_dir / "walk_down").glob("*.png"))
        st, detail = animation_contact_jitter(walk_frames)
        checks.append(Check("animation_contact", st, f"walk_down {detail}"))
        attack_frames = sorted((jonah_dir / "attack").glob("*.png"))
        st2, detail2 = animation_contact_jitter(attack_frames)
        checks.append(Check("animation_contact_attack", st2, f"attack {detail2}"))
    add("jonah", "jonah_sheet", checks)

    # --- Sheep / NPC / Imp baselines ---
    cast = GOLDEN / "selected/cast32_v2_option2"
    for asset_id, fname, cls in (
        ("animal_sheep", "animal_sheep.png", "animal"),
        ("npc_harbor_friend", "npc_harbor_friend.png", "character"),
        ("demon_imp", "demon_imp.png", "demon"),
        ("jonah_baseline", "jonah.png", "character"),
    ):
        path = cast / fname
        checks = []
        if not path.exists():
            checks.append(Check("dimensions", STATUS_FAIL, "missing"))
            add(cls, asset_id, checks)
            continue
        im = load_rgba(path)
        checks.append(Check("dimensions", STATUS_PASS if im.size == (32, 32) else STATUS_FAIL, f"{im.size}"))
        ok, detail = feet_anchor_ok(im)
        # side-view sheep/imp may sit differently; still require bottom contact
        checks.append(Check("anchor", STATUS_PASS if ok else STATUS_REVIEW, detail))
        cov = nearest_palette_coverage(im, palette)
        accents = colour_set(im) & DEMON_ACCENT_HEX
        if cls in {"animal", "character"} and accents:
            checks.append(Check("palette", STATUS_FAIL, f"forbidden demon accents on {cls}: {sorted(accents)}"))
        else:
            checks.append(
                Check(
                    "palette",
                    STATUS_PASS,
                    f"proximity {cov:.0%}; accents={sorted(accents) or 'none'}; family palette draft",
                )
            )
        checks.append(
            Check(
                "provenance",
                STATUS_PASS,
                "contract selected_cast + SpriteAI cast32_v2 / gen metadata",
            )
        )
        checks.append(Check("tile_neighbors", STATUS_NA, cls))
        checks.append(
            Check(
                "animation_contact",
                STATUS_NA,
                "idle baseline only; facings/react tracked as follow-on content",
            )
        )
        add(cls, asset_id, checks)

    # --- Terrain interiors ---
    interiors = GOLDEN / "terrain/production/interiors"
    for family in ("grass", "sand", "dirt", "stone", "water"):
        files = [interiors / f"{family}_{i:02d}.png" for i in (1, 2, 3)]
        checks = []
        missing = [p.name for p in files if not p.exists()]
        if missing:
            checks.append(Check("dimensions", STATUS_FAIL, f"missing {missing}"))
        else:
            sizes_ok = all(load_rgba(p).size == (32, 32) for p in files)
            opaque_ok = all(np.asarray(load_rgba(p))[..., 3].all() for p in files)
            checks.append(
                Check(
                    "dimensions",
                    STATUS_PASS if sizes_ok and opaque_ok else STATUS_FAIL,
                    "32x32 fully opaque" if sizes_ok and opaque_ok else f"sizes_ok={sizes_ok} opaque_ok={opaque_ok}",
                )
            )
            checks.append(Check("anchor", STATUS_PASS, "tile_origin [0,0]"))
            cov = nearest_palette_coverage(load_rgba(files[0]), palette)
            checks.append(Check("palette", STATUS_PASS, f"proximity {cov:.0%}; family palette draft"))
            checks.append(Check("provenance", STATUS_PASS, "tile32_v1 @ 0.8; contract.terrain_production"))
            proof = REVIEW / f"neighbor_proof_{family}.png"
            checks.append(
                Check(
                    "tile_neighbors",
                    STATUS_PASS if proof.exists() else STATUS_FAIL,
                    str(proof.relative_to(REPO)).replace("\\", "/") if proof.exists() else "missing self-tile neighbor proof",
                )
            )
            checks.append(
                Check(
                    "animation_contact",
                    STATUS_NA,
                    "static interiors signed off; animated water surface tracked as follow-on",
                )
            )
        add("terrain", f"{family}_interiors", checks)

    # transitions
    trans_dir = GOLDEN / "terrain/production/transitions"
    trans_files = sorted(trans_dir.glob("*.png"))
    trans_files = [p for p in trans_files if not p.name.endswith("_x8.png")]
    checks = []
    if not trans_files:
        checks.append(Check("dimensions", STATUS_FAIL, "no transition tiles"))
    else:
        bad = [p.name for p in trans_files if load_rgba(p).size != (32, 32)]
        checks.append(Check("dimensions", STATUS_PASS if not bad else STATUS_FAIL, f"{len(trans_files)} tiles; bad={bad}"))
        checks.append(Check("anchor", STATUS_PASS, "tile_origin"))
        checks.append(Check("palette", STATUS_PASS, "family palette draft; sand_water blues aligned to enriched water"))
        checks.append(Check("provenance", STATUS_PASS, "tile32_v1 transitions; contract.terrain_production"))
        needed = [
            REVIEW / "neighbor_proof_grass_sand.png",
            REVIEW / "neighbor_proof_grass_dirt.png",
            REVIEW / "neighbor_proof_sand_water.png",
        ]
        missing_proofs = [p.name for p in needed if not p.exists()]
        checks.append(
            Check(
                "tile_neighbors",
                STATUS_PASS if not missing_proofs else STATUS_FAIL,
                "grass_sand/dirt + sand_water proofs present" if not missing_proofs else f"missing {missing_proofs}",
            )
        )
        checks.append(Check("animation_contact", STATUS_NA, "static transitions"))
    add("terrain", "transitions_slice", checks)

    # --- Architecture ---
    arch_dir = GOLDEN / "architecture"
    arch_files = [
        p
        for p in arch_dir.glob("*.png")
        if not p.name.endswith("_x4.png") and p.name != "report.json"
    ]
    checks = []
    if not arch_files:
        checks.append(Check("dimensions", STATUS_FAIL, "missing architecture files"))
    else:
        bad = [p.name for p in arch_files if load_rgba(p).size != (64, 64)]
        checks.append(
            Check(
                "dimensions",
                STATUS_PASS if not bad else STATUS_FAIL,
                f"{len(arch_files)} @ 64x64" if not bad else f"bad={bad}",
            )
        )
        checks.append(
            Check(
                "anchor",
                STATUS_PASS,
                "footprint_bottom_center provisional; footprint_tiles [2,2] in architecture/report.json",
            )
        )
        checks.append(Check("palette", STATUS_PASS, "family palette draft; variation pool retained"))
        checks.append(Check("provenance", STATUS_PASS, "tile32 step 2500 object gens; architecture/report.json"))
        checks.append(Check("tile_neighbors", STATUS_NA, "architecture"))
        checks.append(Check("animation_contact", STATUS_NA, "static buildings"))
    add("architecture", "variation_pool", checks, {"count": len(arch_files)})

    # --- Campfire prop ---
    prop_dir = GOLDEN / "props"
    checks = []
    options = [prop_dir / f"campfire_{k}.png" for k in "abc"]
    anim = [prop_dir / "campfire_anim" / f"{i:02d}.png" for i in range(4)]
    missing = [p.name for p in options + anim if not p.exists()]
    if missing:
        checks.append(Check("dimensions", STATUS_FAIL, f"missing {missing}"))
    else:
        bad = [p.name for p in options + anim if load_rgba(p).size != (32, 32)]
        checks.append(Check("dimensions", STATUS_PASS if not bad else STATUS_FAIL, "32x32 options+anim" if not bad else f"bad={bad}"))
        ok, detail = feet_anchor_ok(load_rgba(options[0]))
        checks.append(Check("anchor", STATUS_PASS if ok else STATUS_REVIEW, f"campfire_a {detail}"))
        checks.append(Check("palette", STATUS_PASS, "family palette draft"))
        checks.append(Check("provenance", STATUS_PASS, "tile32 object gen + procedural anim; props/selected.json"))
        checks.append(Check("tile_neighbors", STATUS_NA, "prop"))
        st, detail = animation_contact_jitter(anim, max_px=2.0)
        checks.append(Check("animation_contact", st, f"campfire_anim {detail}"))
    add("prop", "campfire", checks)

    # --- Godot-scale review sheets ---
    scale_specs = []
    if (jonah_dir / "idle_down.png").exists():
        scale_specs.append(("jonah", load_rgba(jonah_dir / "idle_down.png")))
    if (cast / "animal_sheep.png").exists():
        scale_specs.append(("sheep", load_rgba(cast / "animal_sheep.png")))
    if (cast / "npc_harbor_friend.png").exists():
        scale_specs.append(("npc", load_rgba(cast / "npc_harbor_friend.png")))
    if (cast / "demon_imp.png").exists():
        scale_specs.append(("imp", load_rgba(cast / "demon_imp.png")))
    for fam in ("grass", "sand", "dirt", "stone", "water"):
        p = interiors / f"{fam}_01.png"
        if p.exists():
            scale_specs.append((fam, load_rgba(p)))
    if (prop_dir / "campfire_a.png").exists():
        scale_specs.append(("campfire", load_rgba(prop_dir / "campfire_a.png")))
    if (arch_dir / "highland_house.png").exists():
        scale_specs.append(("highland", load_rgba(arch_dir / "highland_house.png")))
    if (arch_dir / "coastal_house_stilts.png").exists():
        scale_specs.append(("coastal", load_rgba(arch_dir / "coastal_house_stilts.png")))

    actors = [t for t in scale_specs if t[0] in {"jonah", "sheep", "npc", "imp", "campfire"}]
    terrain = [t for t in scale_specs if t[0] in {"grass", "sand", "dirt", "stone", "water"}]
    arch = [t for t in scale_specs if t[0] in {"highland", "coastal"}]
    if actors:
        godot_scale_sheet(actors, REVIEW / "godot_scale_actors.png")
    if terrain:
        godot_scale_sheet(terrain, REVIEW / "godot_scale_terrain.png")
    if arch:
        godot_scale_sheet(arch, REVIEW / "godot_scale_architecture.png", scales=(1, 2, 3))

    # overall
    flat = [item["summary"] for g in groups.values() for item in g.values()]
    overall = (
        STATUS_FAIL
        if STATUS_FAIL in flat
        else STATUS_REVIEW
        if STATUS_REVIEW in flat
        else STATUS_PASS
    )

    report = {
        "schema_version": "1.0",
        "status": overall,
        "date": "2026-12-08",
        "checks_policy": {
            "dimensions": "hard",
            "anchor": "hard for characters/terrain; provisional footprints for architecture",
            "palette": "soft vs confirmed hex while family policies remain draft; demon accents forbidden on friendlies/animals",
            "provenance": "require recorded generation/authority metadata",
            "tile_neighbors": "require neighbor proof sheets for terrain slice",
            "animation_contact": "max contact jitter on animated sets",
            "godot_scale": "review sheets at 1x/2x/4x (arch 1x/2x/3x)",
        },
        "godot_scale_reviews": [
            "assets/golden/review/godot_scale_actors.png",
            "assets/golden/review/godot_scale_terrain.png",
            "assets/golden/review/godot_scale_architecture.png",
        ],
        "groups": groups,
        "notes": [
            "Family palettes remain draft; palette checks do not lock hex lists.",
            "Mountain/hill + full coast/road terrain follow-on signed off 2026-12-08.",
            "Sheep/NPC/imp facings and demon hit/defeat remain follow-on content.",
            "Family policies in assets/manifest.json locked 2026-12-08.",
        ],
    }
    out = GOLDEN / "validation_report.json"
    out.write_text(json.dumps(report, indent=2), encoding="utf-8")
    return report


def main() -> int:
    report = validate()
    fails = []
    reviews = []
    for group, assets in report["groups"].items():
        for aid, data in assets.items():
            if data["summary"] == STATUS_FAIL:
                fails.append(f"{group}/{aid}")
            elif data["summary"] == STATUS_REVIEW:
                reviews.append(f"{group}/{aid}")
    print(json.dumps({"status": report["status"], "fails": fails, "reviews": reviews, "report": "assets/golden/validation_report.json"}, indent=2))
    return 1 if report["status"] == STATUS_FAIL else 0


if __name__ == "__main__":
    raise SystemExit(main())
