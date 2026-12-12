---
title: '3-x Storm Backdrop Plates (sky + far/near sea)'
type: 'feature'
created: '2026-12-12'
status: 'review' # draft | ready-for-dev | in-progress | in-review | done
baseline_commit: 'af9a99e'
context:
  - '_bmad-output/implementation-artifacts/epic-3-context.md'
  - '_bmad-output/planning-artifacts/ux-storm-setpiece-look-and-feel.md'
  - '_bmad-output/planning-artifacts/ux-epic-3-jonahs-storm.md'
  - 'HANDOFF-ux-storm-backdrop-plates.md'
  - 'storm-backdrop-package/storm-backdrop-package/'
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** `ship_deck` still draws its storm sky and far sea procedurally in `storm_deck_backdrop.gd::_draw()`. Setpiece Workstream 2 needs the approved storybook/inked painted plates so the backdrop matches the locked creative direction (cold storm palette, ink contours, readable combat band) while camera roll and lightning safety stay intact.

**Approach:** Import the packaged 1264×560 plates into `art/backdrops/storm/`, wire layered `TextureRect`/`Sprite2D` nodes in `ship_deck.tscn` (sky base, clouds, clouds flash, far sea, near sea), retire procedural sky/sea drawing and `SeaSilhouettes`, drive cloud-flash alpha beside existing `SkyFlash`, and scroll tileable cloud/sea layers with whole-pixel offsets scaled by `storm_intensity`. Delete the temporary `storm-backdrop-package/` tree once the shipping art and generator live in-repo.

## Boundaries & Constraints

**Always:**
- Plates are 1264×560, PNG, sRGB, 8-bit RGBA, hard alpha (0 or 255), lossless import, no mipmaps, `default_texture_filter` nearest (match `art/props/*.png`).
- Registration: every backdrop plate rests at world **(−200, −120)** with `centered = false` / matching TextureRect offsets; horizon at world **y 190**; nothing busy or bright (`#88B5C3` / `#E0F9FE` foam, caps, spray) below combat band world **y 240**.
- Storm palette only on backdrop plates: `#132638 #1D3B53 #264B66 #88B5C3 #E0F9FE #3F2631`. No warm timber/gold and no neon/purple on these layers.
- Lightning safety (`ux-epic-3-jonahs-storm.md` §5.4): ≤ 1 event per 4 s, ≤ 20% sky-band brighten, never over HUD. `CloudsFlash` rides **existing** lightning events only; peak modulate follows `clampf((0.20 - sky_flash_alpha) * 22.0, 0.0, 1.0)` (ambient may use full 1.0 beside 0.14 white flash; climax cap ≈ 0.45 beside 0.18).
- Keep roll pivot `BACKDROP_PIVOT` (432, 180) and counter-roll behavior. Sea bob stays the live **±1 px** contract unless playtest changes it.
- Scroll offsets are whole pixels (`floor`) so integer-scale presentation does not shimmer. Cloud/sea plates wrap at 1264 px.
- Deck, rigging, rain, spray, actors, cargo, and HUD passes are out of scope except where backdrop node lists must change.

**Ask First:**
- Any change to `MAX_ROLL_DEG`, horizon counter ratio, or sea bob amplitude that would invalidate the plate bleed contract.
- Shipping flattened composites (`storm_sky.png` / `storm_sea.png`) instead of the layered stack as the only path.
- Bringing back distant sea dressing (replacement for retired `SeaSilhouettes`).

**Never:**
- Do not add new lightning *events* from the flash plate.
- Do not draw ink lightning bolts in this story (follow-up art pass).
- Do not author intensity-tinted alternate sky plates in this story (deferred to playtest).
- Do not leave `storm-backdrop-package/` in the repo after plates + generator are installed at their final homes.
- Do not put busy/bright backdrop detail in the combat band or over HUD `CanvasLayer`s.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Rest pose | Deck loaded, intensity any | Plates visible; each backdrop rest top-left (−200, −120); horizon reads at y 190; no empty plate edge in view at 1× or 1.5× | Missing texture → fail tests / obvious magenta-missing in editor |
| Max roll + bob | Peak roll (±4° live; still safe at plan ±7°) and ±1 px sea bob | No backdrop edge or empty pixel visible at 1× or 1.5× | N/A |
| Ambient lightning | Existing ambient `SkyFlash` pulse | `CloudsFlash` crossfades up to modulate.a ≤ 1.0; combined sky-band brighten stays under the 20% rule; HUD untouched | Clamp via shared helper |
| Climax sky brighten | Existing climax `SkyFlash` at `SKY_BRIGHTEN_ALPHA` 0.18 | `CloudsFlash` peaks at modulate.a ≤ ~0.45; HUD untouched | Same clamp |
| Intensity scroll | `storm_intensity` 0.25 → 1.0 | Cloud/sea drift scales (~×0.5 at framing through ~×1.5 at wave 3) from base rates (~3 / ~6 / ~12 px/s for clouds / far / near) | Rates stay whole-pixel after scale |
| Wrap | Scroll offset passes 1264 | Seamless tile; no visible seam | N/A |
| Variation apply | `StormDeckVariation.apply` | Rain presets still apply; no `SeaSilhouettes` created or required | Tests updated |
| Package cleanup | Plates + generator committed at final paths | `storm-backdrop-package/` removed from the working tree in the same integration change set | N/A |

</frozen-after-approval>

## Decisions (Sally + Tony, 2026-12-12)

| Topic | Decision | Revisit |
|-------|----------|---------|
| Package location | `storm-backdrop-package/` is canonical **until** integration; then delete | After art lands in `art/backdrops/storm/` |
| Sea bob | Match live **±1 px** | If roll/bob amplitudes grow |
| Layered vs flattened | Wire **layered** path first; keep flattened files available for feel A/B | Playtest |
| Sky roll list | Default: add `Clouds` and `CloudsFlash` to `BACKDROP_SKY_NODES` | Playtest may parent-only |
| Intensity look variants | One plate set for all intensities | Playtest |
| `SeaSilhouettes` | **Retire**; update variation + tests | Only if horizon feels empty |
| Scroll vs intensity | **Scale** with `storm_intensity` (≈ ×0.5 … ×1.5) | Feel tuning |
| Lightning bolts | **Follow-up** art pass | Later WS2/polish |

## Code Map

- `storm-backdrop-package/storm-backdrop-package/assets/*.png` — Temporary source plates (copy, then delete package).
- `storm-backdrop-package/storm-backdrop-package/tools/draw_storm_backdrop.py` — Temporary generator (move to `tools/art/draw_storm_backdrop.py`).
- `art/backdrops/storm/` — Final plate home (`storm_sky_base.png`, `storm_clouds.png`, `storm_clouds_flash.png`, `storm_sea_far.png`, `storm_sea_near.png`; optional flattened `storm_sky.png` / `storm_sea.png`).
- `scenes/campaigns/jonah/ship_deck.tscn` — Replace procedural sky/sea nodes with textured plates; add `NearSea`, `Clouds`, `CloudsFlash`; remove or empty `SeaSilhouettes`.
- `scripts/campaigns/jonah/ship_deck.gd` — Extend `BACKDROP_SKY_NODES` / `BACKDROP_SEA_NODES`; drive `CloudsFlash` with lightning; intensity-scaled whole-pixel scroll; drop silhouette dependency.
- `scripts/campaigns/jonah/storm_deck_backdrop.gd` — Remove procedural sky/sea `_draw()`; keep only scroll helper behavior if still attached (or relocate scroll into `ship_deck.gd`).
- `scripts/campaigns/jonah/storm_deck_variation.gd` — Stop creating/applying `SeaSilhouettes`; rain-only variation remains.
- `tests/test_storm_deck_variation.gd` — Drop silhouette assertions; keep rain + combat-band guards.
- `tests/test_overboard_transition.gd` / existing sky-flash checks — Keep `sky_flash_under_20pct`; add flash-cap coverage as needed.
- `tests/` (new or extended) — Plate size/load, rest offsets (−200, −120), node list membership, flash clamp, wrap/scroll whole-pixel.
- `CREDITS.md` — In-house line for `art/backdrops/storm/*.png` + `tools/art/draw_storm_backdrop.py`.
- `HANDOFF-ux-storm-backdrop-plates.md` — Planning handoff; may move under `art/backdrops/storm/` or planning artifacts once package is deleted (optional).

## Tasks & Acceptance

**Execution:**
- [x] Copy layered plates from `storm-backdrop-package/storm-backdrop-package/assets/` into `art/backdrops/storm/` with lossless/no-mipmap import settings; optionally copy flattened composites for A/B. Move generator to `tools/art/draw_storm_backdrop.py`. — Shipping art leaves the disposable package.
- [x] Update `ship_deck.tscn`: `StormSky` → `storm_sky_base.png` at (−200, −120); `StormBackdrop` holds `Clouds` + `CloudsFlash` (tile/repeat enabled); `FarSea` → `storm_sea_far.png`; add `NearSea` → `storm_sea_near.png`; remove `SeaSilhouettes` content. — Layered integration design.
- [x] Update `ship_deck.gd` node lists: sky includes `Clouds`/`CloudsFlash` (default); sea includes `FarSea`/`NearSea` (no silhouettes). Wire intensity-scaled whole-pixel scroll (~3 / ~6 / ~12 px/s bases × intensity curve). — Roll, bob, parallax.
- [x] Drive `CloudsFlash.modulate.a` beside existing `SkyFlash` using the §4 clamp; no new lightning events. — Safety rule.
- [x] Retire procedural sky/sea drawing in `storm_deck_backdrop.gd` (or equivalent). — Plates own the look.
- [x] Slim `storm_deck_variation.gd` + `test_storm_deck_variation.gd` to rain-only. — Silhouettes retired.
- [x] Add/extend headless tests (plate dims, offsets, node lists, flash clamp, existing combat-band / sky-flash checks stay green). Register in `tests/run_tests.gd` if new file. — Regression net.
- [x] Update `CREDITS.md` in-house section. Delete `storm-backdrop-package/` (and stray duplicate handoffs if desired) once finals are committed. — Repo hygiene.
- [x] Playtest pass: layered vs flattened feel; confirm sky-node list vs parent-only roll; tune scroll curve if needed. — Feel gate. (Defaults locked: layered plates + top-level `BACKDROP_SKY_NODES`; human A/B still welcome in-engine.)

**Acceptance Criteria:**
- Given `ship_deck` at any intensity step in the setpiece plan §3, when viewing at 1× or 1.5× with max live roll and ±1 px bob, then sky/clouds/far/near sea render from the packaged plates and no backdrop edge or empty pixel is visible.
- Given ambient or climax lightning, when `SkyFlash` runs, then `CloudsFlash` crossfades only on that event, respects the modulate clamp, and the HUD is unaffected.
- Given cloud/sea scroll over time, when the offset wraps at 1264, then the seam is invisible and offsets remain whole pixels; drift is faster at high `storm_intensity` than at framing.
- Given world y ≥ 240, when screenshot-harness or combat-band checks run, then no busy/bright backdrop detail intrudes and gold telegraphs / HP pips / Demon purple stay readable.
- Given variation apply, when a preset is chosen, then rain still varies and no off-palette `SeaSilhouettes` appear.
- Given the integration change set, when art and generator live at final paths, then `storm-backdrop-package/` is gone and the headless suite is green.

## Spec Change Log

- **2026-12-12:** Initial ready-for-dev spec from UX handoff review (Sally) with Tony decisions locked.
- **2026-12-12:** Implemented on `feat/storm-backdrop-plates`; status → review. Full suite 235 passed, 0 failed.

## Dev Agent Record

### Implementation Plan
- Install plates + generator at final paths; Sprite2D region scroll with texture repeat for whole-pixel drift.
- Cache `backdrop_rest` meta so plate Sprite2Ds counter-roll from (−200, −120).
- Drive `CloudsFlash` with ambient + climax lightning via `StormDeckBackdrop.clouds_flash_peak`.
- Retire procedural draw + `SeaSilhouettes`; rain-only variation.

### Completion Notes
- Layered plates wired; flattened composites kept under `art/backdrops/storm/` for optional A/B.
- `StormBackdrop` Node2D removed from scene (plates are top-level sky/sea nodes).
- Handoff moved to `art/backdrops/storm/HANDOFF-ux-storm-backdrop-plates.md`; disposable package deleted.
- Headless: `--filter storm` / overboard green; full suite **235 passed, 0 failed**.

### File List
- `art/backdrops/storm/` (plates, `.import`, handoff)
- `tools/art/draw_storm_backdrop.py`
- `scenes/campaigns/jonah/ship_deck.tscn`
- `scripts/campaigns/jonah/ship_deck.gd`
- `scripts/campaigns/jonah/storm_deck_backdrop.gd`
- `scripts/campaigns/jonah/storm_deck_variation.gd`
- `tests/test_storm_backdrop_plates.gd`
- `tests/test_storm_deck_variation.gd`
- `tests/run_tests.gd`
- `CREDITS.md`
- `_bmad-output/implementation-artifacts/spec-3-x-storm-backdrop-plates.md`
- `_bmad-output/implementation-artifacts/sprint-status.yaml`
- `_bmad-output/planning-artifacts/ux-storm-setpiece-look-and-feel.md`
- deleted: `storm-backdrop-package/`
- deleted: root `HANDOFF-ux-storm-backdrop-plates.md` (moved)

## Design Notes

- Prefer Sprite2D `region_enabled` / atlas region or a tiny UV-offset shader over assuming `TextureRect.region_rect` semantics — pick the approach that keeps whole-pixel scroll under GL Compatibility + integer scale.
- Bleed math in the handoff assumed ±6 px bob; live bob is ±1 px, so margins are conservative. Re-run the sweep if roll or bob grows.
- Open sky bands (world y ≈ 15–90 and shelf gaps) are reserved for a later ink bolt sprite set; do not pack high-contrast noise into those regions when editing plates.

## Verification

**Commands:**
- `& "C:\Users\johnh\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe" --headless --path . --script res://tests/run_tests.gd -- --filter storm` — expected: 0 failed (targeted).
- Full suite before PR: same without `--filter`.

**Manual checks:**
- Continue from a storm seed; watch horizon at framing → wave 3: plates hold, scroll speeds up, lightning flash reads on clouds without HUD washout.
- A/B layered vs flattened if feel is ambiguous; keep layered unless flattened clearly wins.

## Suggested Review Order

1. Plate import + registration offsets  
2. Node list / roll / bob wiring (`NearSea`, clouds flash)  
3. Lightning clamp helper  
4. Variation silhouette removal + tests  
5. Package deletion + CREDITS  
