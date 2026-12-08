---
title: 'Epic 1 32px Visual and Readability Foundation'
type: 'feature'
created: '2026-12-07'
status: 'done'
baseline_commit: '31b858e'
context:
  - '{project-root}/docs/asset-pipeline.md'
  - '{project-root}/docs/next-iteration-seed.md'
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** The disposable graybox proves systems with isolated `ColorRect` placeholders, but it does not prove 32px-scale readability, coherent terrain neighbors, stable visual-to-collision contact, or scene-boundary behavior at the source-asset level.

**Approach:** Add a deliberately limited, reproducible test-space presentation using three 32px terrain families and anonymous 32px actor silhouettes; replace the principal graybox visuals; and add source and runtime validators for dimensions, palette, anchors, neighbors, collision contact, and boundaries. Keep every asset draft/disposable and leave final Jonah art and broad production generation untouched.

## Boundaries & Constraints

**Always:** Use a 32px source grid, bottom-center feet anchors for actors, unchanged movement/combat/save behavior, nearest-neighbor-safe integer pixels, portable asset paths, and deterministic provenance. Cardinal and corner neighbors must be checked as a connected set, not by isolated screenshots. Existing verified renderer work remains authoritative.

**Ask First:** Change gameplay tuning, lock a final palette, approve production assets, add Jonah-specific identity, or expand into a broad terrain/library generation pass.

**Never:** Scale or port prototype art; reinterpret `ColorRect` proof as final visual language; alter Epic 1 campaign semantics; commit final Jonah content; replace planning manifests with engine-only metadata; or push/open a PR.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Valid connected terrain | Three variants with declared cardinal/corner test pairs | Every checked contacting edge/corner uses identical pixels and declared palette | Validator fails with the asset and neighbor pair |
| Actor contact | 32px player, innocent, or demon at feet position | Visual bottom and collision bottom remain on the same root contact point across scenes | Contract test identifies offset mismatch |
| Scene boundary | Player is driven against a top-down or side-scroll world boundary | Player remains finite, supported, and outside forbidden space without jitter beyond tolerance | Test restores a safe point or reports the unstable axis |
| Malformed foundation source | Wrong dimensions, palette color, anchor, file, or schema-shaped metadata | Validator exits non-zero without approving the asset | No gameplay code consumes an invalid draft silently |

</frozen-after-approval>

## Code Map

- `tools/generate_visual_foundation.py` -- deterministic disposable 32px terrain and actor source generation.
- `assets/visual_foundation/` -- generated PNGs plus the layout/neighbor contract consumed by runtime and validator.
- `scripts/presentation/terrain_patch.gd` -- draws a declared 32px tile layout without coupling gameplay collision to art.
- `scenes/graybox/` and `scripts/actors/` -- principal player, target, and terrain presentation replacement.
- `assets/manifest.json` -- draft provenance, dimensions, palette, anchors, and validation state.
- `tests/validate_visual_foundation.py` and `tests/test_visual_foundation.gd` -- file-level and runtime contracts.

## Tasks & Acceptance

**Execution:**
- [x] `tools/generate_visual_foundation.py` -- generate minimal coherent terrain/actor sources and machine-readable neighbor layouts.
- [x] `scripts/presentation/terrain_patch.gd` -- render declared 32px test-space layouts while preserving independent collisions.
- [x] `scenes/graybox/` and `scripts/actors/` -- replace principal placeholder actors/ground with foundation sources and retain stable feet contact.
- [x] `assets/manifest.json` -- register only draft disposable records with reproducible provenance and passing validator evidence.
- [x] `tests/validate_visual_foundation.py` -- reject dimension, palette, anchor, source-path, and neighbor defects.
- [x] `tests/test_visual_foundation.gd` -- prove actor visual/collision anchors and scene-boundary contact stability.
- [x] `tests/run_tests.gd` -- include the new runtime suite in the complete Godot test run.

**Acceptance Criteria:**
- Given the top-down test town, when rendered at 2x integer scale, then grass, sand, and dirt/road read as three distinct coherent materials with no isolated proof rectangle as the primary ground.
- Given every declared terrain pair, when checked by the validator, then all required cardinal and corner contacts match exactly and every PNG is 32x32 with only its declared palette.
- Given each player/target instance in each playable plane, when inspected, then the feet/bottom-center visual anchor and collision contact are at scene-root y=0; interaction/attack bounds remain independent.
- Given a player at each relevant scene boundary, when simulated for repeated physics ticks, then position and support remain stable inside the playable world.
- Given the generated assets and updated scenes, when Godot 4.7.2 imports and runs the full suite, then import and tests pass with no new errors.

## Design Notes

The presentation is a compatibility fixture, not a style proposal: one dark outline, large material masses, and low-detail interior marks make contact defects obvious at 32px. Terrain visuals are rendered independently from collisions. Assets stay `draft`; passing technical validation is evidence for the foundation only, never production approval.

## Verification

**Commands:**
- `python tools/generate_visual_foundation.py --check` -- expected: generated files are current and deterministic.
- `python tests/validate_visual_foundation.py` -- expected: all dimension, palette, anchor, provenance, and neighbor checks pass.
- `godot --headless --editor --import --path . --quit` -- expected: clean Godot 4.7.2 import.
- `godot --headless --path . --script res://tests/run_tests.gd` -- expected: all tests pass.

## Suggested Review Order

**Source and layout contract**

- Deterministic 32px sources and connected layouts originate here.
  [`generate_visual_foundation.py:167`](../../tools/generate_visual_foundation.py#L167)

- Runtime rendering rejects malformed or unresolved layouts before drawing.
  [`terrain_patch.gd:16`](../../scripts/presentation/terrain_patch.gd#L16)

**Graybox integration**

- The town now uses the connected grass/sand/dirt presentation instead of proof rectangles.
  [`top_down_town.tscn:27`](../../scenes/graybox/top_down_town.tscn#L27)

- Anonymous player art preserves a bottom-center feet anchor.
  [`top_down_player.tscn:17`](../../scenes/graybox/top_down_player.tscn#L17)

- Disposable metadata and passing technical evidence remain explicitly draft.
  [`manifest.json:237`](../../assets/manifest.json#L237)

**Machine and runtime verification**

- Source metadata, palettes, orphan detection, and rendered seams are checked here.
  [`validate_visual_foundation.py:124`](../../tests/validate_visual_foundation.py#L124)

- Visual-to-collision contact is asserted independently of gameplay bounds.
  [`test_visual_foundation.gd:36`](../../tests/test_visual_foundation.gd#L36)

- Normal input drives all wall and floor contacts through the actual controllers.
  [`test_visual_foundation.gd:83`](../../tests/test_visual_foundation.gd#L83)
