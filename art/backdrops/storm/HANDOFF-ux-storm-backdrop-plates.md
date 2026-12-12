---
title: "Asset Handoff: Storm Sky & Far-Sea Backdrop Plates (Jonah's Storm)"
status: 'ux-reviewed'
version: '1.1'
owner: 'UX (Sally)'
approver: 'Tony'
date: '2026-12-12'
parent: 'ux-storm-setpiece-look-and-feel.md (v0.13)'
workstream: 'Setpiece WS2: storybook / inked visual prototype (sky + churning sea)'
---

# Asset Handoff: Storm Sky & Far-Sea Backdrop Plates

## 0. For Sally: what this is and what to do with it

This package holds the **painted sky and far-sea backdrop** for `ship_deck`. It is the first finished
art for setpiece **Workstream 2** ("establish the inked/painterly look … sky, churning sea") in
`_bmad-output/planning-artifacts/ux-storm-setpiece-look-and-feel.md`. It replaces the procedural `_draw()` sky and
sea in `scripts/campaigns/jonah/storm_deck_backdrop.gd`. The deck, rigging, rain, spray and HUD
passes are untouched.

**UX review status (2026-12-12):** Look approved by Tony. Plan folded as **v0.13**. Dev story:
`_bmad-output/implementation-artifacts/spec-3-x-storm-backdrop-plates.md` (`ready-for-dev`).

Canonical temporary tree: `storm-backdrop-package/` (nested package folder holds `assets/`,
`preview/`, `tools/`). **Delete that tree** once plates live under `art/backdrops/storm/` and the
generator under `tools/art/draw_storm_backdrop.py`.

Settled before spec (Tony + Sally):

1. Retire `SeaSilhouettes` for this pass (rain-only variation remains).
2. Scroll speeds scale with `storm_intensity` (≈ ×0.5 framing → ×1.5 wave 3).
3. Ink lightning bolts are a follow-up art pass.
4. Sea bob matches live **±1 px**; layered plates first (flattened optional A/B);
   default `Clouds`/`CloudsFlash` on `BACKDROP_SKY_NODES`; intensity sky variants deferred.

---

## 1. Inventory

All plates are **1264 × 560 art px**, PNG, sRGB, 8-bit RGBA, hard alpha (0 or 255 only), with **identical
registration** (§2). Full sizes and hashes are in `manifest.json`.

| File (`assets/`) | Alpha | Tiles in X | Role | Rolls with |
|---|---|---|---|---|
| `storm_sky_base.png` | opaque | yes | Stepped, ordered-dither sky (`#132638` → `#1D3B53` → `#264B66`) with a pale `#88B5C3` horizon glow strip | sky |
| `storm_clouds.png` | cut-out | yes | Upper cloud deck (scalloped bellies), three-mass storm shelf at the horizon, torn scud, slanted rain curtains | sky |
| `storm_clouds_flash.png` | cut-out | yes | **Same silhouettes, lightning-lit.** Crossfade over `storm_clouds.png` on a strike | sky |
| `storm_sea_far.png` | opaque below horizon | yes | Ink horizon line, glints, distant whitecap chop, opaque sea to the bottom edge | sea |
| `storm_sea_near.png` | cut-out | yes | Nearer swell rows from world y ≈ 212 down. Foam and caps above the combat band, quiet swell lines below it | sea |
| `storm_sky.png` | opaque | yes | Flattened sky + clouds (use if you want one sky node) | sky |
| `storm_sea.png` | cut-out above horizon | yes | Flattened far + near sea (use if you want one sea node) | sea |

`preview/` (review only, do not import): `storm_backdrop_composite.png`, `storm_backdrop_composite_flash.png`,
and `storm_backdrop_guides_2x.png`. The guides image draws the white 864 × 360 ship world, the yellow 1.5× camera
slice with its thirds, the white horizon line and the orange combat-band line.

`tools/draw_storm_backdrop.py` rebuilds every plate byte-for-byte (Pillow + NumPy, fixed seed 1792). It
also runs a palette and hard-alpha audit and fails if anything is off-palette.

---

## 2. Registration contract

| Fact | Value |
|---|---|
| Plate top-left in world | **(-200, -120)**, `centered = false` (Sprite2D) or `offset_left/top` (TextureRect) |
| World coverage | x −200 … 1064 (200 px bleed each side of the 864 px deck), y −120 … 440 |
| Horizon | world y **190** (plate y 310): 1 px ink `#3F2631` line under a `#88B5C3` glow strip |
| Combat band top | world y **240** (plate y 360). No foam, caps, spray or `#88B5C3`/`#E0F9FE` below it |
| Storm shelf | world y ≈ 90 … 175, three masses with gaps at world x ≈ 70–160 and 500–690 |
| Open sky for lightning | world y ≈ 15 … 90 between the upper deck and the shelf, plus the shelf gaps |
| Horizontal period | 1264 px: cloud and sea plates wrap seamlessly for scrolling |
| Roll pivot (unchanged) | `BACKDROP_PIVOT` (432, 180) |

---

## 3. Brief → evidence (spec compliance)

| Brief requirement | How it is met | Checked by |
|---|---|---|
| 640×360 viewport; 864×360 world; bleed for camera roll | 1264×560 plate = 864 + 2×200 bleed. With the current `MAX_ROLL_DEG` 4.0 and `HORIZON_COUNTER_RATIO` 0.3, and with the sea bob at ±6 px, the view never leaves the plate. Smallest margin: **50 px** (1.5× zoom) and 57 px (1×). At the plan's original ±7° peak it is still 32 px | Script sweep over every camera position inside the 864×360 limits, roll −max…+max, bob ±6 |
| Important sky/horizon readable in the centre third at 1.5× | The 1.5× slice frames the central shelf mass over a clean horizon. Scud and rain curtains are kept away from the deck centre (world x 432 ± 120) | `preview/storm_backdrop_guides_2x.png` |
| PNG, sRGB, 8-bit RGBA, alpha only where layered | Opaque base layers; cut-out alpha only on overlay layers | Generator audit |
| Separate layers: sky/clouds and far sea/horizon; deck separate | Sky = base + clouds (+ flash); sea = far + near. No deck or rigging content | Inventory §1 |
| Storybook/inked, authored in art-pixel space, not photographic | 1× art-pixel authoring. Flat fills, ordered dither only in narrow transitions, ink `#3F2631` contours on cloud bellies, shelf edges and wave lee faces. No blur, no anti-aliasing | Visual review |
| Storm palette family only; no warm timber/gold; no neon/purple | Exactly 6 colours: `#132638 #1D3B53 #264B66 #88B5C3 #E0F9FE #3F2631` | Generator audit (asserts per file) |
| Busy detail above ~y 240 | Whitecaps, foam, spray and bright crests stop at the combat band. Below it there are only `#132638`/`#1D3B53` swell lines | Generator rule (`busy = row.y < COMBAT`) |
| Horizon ~y 180–200 | y 190 | §2 |
| Room for lightning and rain; sky not packed with high-contrast noise | Upper sky is low-contrast (`#1D3B53` on `#132638`). Bright values are spent only on shelf rims and the horizon strip. The open bands are listed in §2 | Visual review |

---

## 4. Safety-rule fit (setpiece plan §2 / UX §5.4)

The rule: **lightning ≤ 1 event per 4 s, ≤ 20 % sky-band brighten, never over the HUD.**

Measured as mean added relative luminance over the sky band (plate y 0–310):

| Source | Adds |
|---|---|
| White `SkyFlash` at 20 % (the rule's ceiling) | 0.154 |
| Ambient `SkyFlash` at `AMBIENT_LIGHTNING_ALPHA` 0.14 | 0.108 |
| Climax `SkyFlash` at `SKY_BRIGHTEN_ALPHA` 0.18 | 0.139 |
| `storm_clouds_flash.png` at full opacity | 0.035 |

So:

- **Ambient lightning:** `CloudsFlash` can peak at **modulate.a = 1.0** alongside the existing 0.14 white flash
  (total 0.143 < 0.154).
- **Climax sky brighten:** cap `CloudsFlash` at **modulate.a ≤ 0.45** (0.139 + 0.45 × 0.035 ≈ 0.154).
- General rule for dev: `clouds_flash_peak = clampf((0.20 - sky_flash_alpha) * 22.0, 0.0, 1.0)`.
- The flash layer must **ride the existing lightning event**, never add events of its own. It sits in
  world space under the HUD `CanvasLayer`s, so it never covers the HUD.

---

## 5. Integration design (for the dev story)

Engine facts this relies on, all already in the project: Godot 4.7, GL Compatibility, 640×360,
`canvas_items` stretch with integer scale, `default_texture_filter = 0` (nearest). Import plates like
`art/props/*.png`: lossless, no mipmaps.

**Suggested repo homes** (these follow existing conventions):
- Plates → `art/backdrops/storm/` (`res://art/backdrops/storm/*.png`)
- Generator → `tools/art/draw_storm_backdrop.py` (the in-house generator convention in `CREDITS.md`)

**Scene changes in `scenes/campaigns/jonah/ship_deck.tscn`.** Keep these node names so
`ship_deck.gd::_apply_backdrop_roll` (`BACKDROP_SKY_NODES` / `BACKDROP_SEA_NODES`) keeps working
unchanged:

| Node | Today | Becomes |
|---|---|---|
| `StormSky` | `ColorRect` −200,−200 → 1064,560 | `TextureRect` with `storm_sky_base.png` at offset (−200, −120), size 1264×560. Keep a solid `#132638` fill above it (or extend `StormSky` upward) only if the camera can ever see world y < −120 (it cannot today) |
| `StormBackdrop` | `Node2D` running the procedural `_draw()` sky + sea | Holder for `Clouds` + `CloudsFlash` `TextureRect`s at (−200, −120), `texture_repeat = ENABLED`. The script drops `_draw()` and only scrolls `region`/UV offset (suggested ~3 px/s, wraps at 1264) |
| `SkyFlash` | white `ColorRect`, alpha-driven | Unchanged. Add a `CloudsFlash` alpha drive alongside it per §4 |
| `FarSea` | `ColorRect` (alpha 0) from y 188 | `TextureRect` with `storm_sea_far.png` at (−200, −120). Optional slow scroll ~6 px/s |
| *(new)* `NearSea` | — | `TextureRect` with `storm_sea_near.png` at (−200, −120), scroll ~12 px/s. **Add it to `BACKDROP_SEA_NODES`** so it gets the roll and the bob |
| `SeaSilhouettes` | preset-driven `ColorRect`s (`SILHOUETTE_COLOR` ≈ `#4F788F`, off-palette) | Open question §7.1 |

**Scrolling note:** when you scroll via `region_rect` or a shader UV offset, keep offsets whole numbers
(`floor`) so integer-scale pixels don't shimmer.

**Tests worth adding** (headless, alongside `tests/test_storm_deck_variation.gd` and
`tests/test_overboard_transition.gd`):
- Each plate loads and is 1264×560. Each backdrop node's rest top-left is (−200, −120).
- `NearSea` is in `BACKDROP_SEA_NODES`. Clouds and flash are in the sky group.
- `CloudsFlash.modulate.a` never exceeds `clampf((0.20 - SkyFlash.color.a) * 22.0, 0, 1)` during ambient
  and climax lightning.
- The existing `sky_flash_under_20pct` and combat-band-clear checks stay green.

---

## 6. Draft acceptance criteria (copy into the dev spec)

1. The sky, clouds, far sea and near sea render from the packaged plates. The procedural `_draw()` sky and sea are retired.
2. At every intensity step in plan §3 and at max roll, no backdrop edge or empty pixel is visible at 1.5× zoom or 1× zoom.
3. The horizon reads at world y 190 and counter-rolls exactly as it does today.
4. The cloud flash crossfades only on existing lightning events and respects the §4 cap. HUD unaffected.
5. Clouds and sea scroll seamlessly (no seam at the 1264 px wrap) and with whole-pixel offsets.
6. Nothing busy or bright from the backdrop shows below world y 240. Combat telegraphs (gold ring, HP pips,
   Demon purple) stay readable in screenshot-harness frames for every beat.
7. Plates are imported lossless with no mipmaps. `CREDITS.md` gains the in-house line (§8). The headless suite is green.

---

## 7. Open questions — settled (2026-12-12)

1. **`SeaSilhouettes`:** Retire for this pass; update variation tests. Revisit only if horizon feels empty.
2. **Scroll speeds:** Scale with `storm_intensity` (≈ ×0.5 … ×1.5).
3. **Lightning bolts:** Follow-up art pass (plates leave open sky).

---

## 8. Doc updates

**Applied:** look-and-feel **v0.13** change-log + WS2 sky/sea approved note;
`spec-3-x-storm-backdrop-plates.md` ready-for-dev; sprint-status `3-x-storm-backdrop-plates: ready-for-dev`.

**Still for the implementation story (`CREDITS.md` → In-house):**

> - `art/backdrops/storm/*.png`: storm sky, clouds and far/near sea plates for the Jonah ship-deck setpiece,
>   generated by `tools/art/draw_storm_backdrop.py`.

**Optional, after art lands.** Add to `_bmad/custom/bmad-agent-ux-designer.toml`:

```toml
[agent]
persistent_facts = [
  "file:{project-root}/art/backdrops/storm/HANDOFF-ux-storm-backdrop-plates.md",
]
```
(Point it at wherever this handoff file ends up once the disposable package is deleted.)
