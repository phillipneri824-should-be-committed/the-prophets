---
title: 'Gath-hepher Village Layout'
type: 'feature'
created: '2026-12-10'
status: 'done'
baseline_commit: 'b40e1ec50e87c906687553a8b1d69f8f672141e8'
context: ['{project-root}/_bmad-output/planning-artifacts/ux-towns-and-overworld.md']
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** Gath-hepher is a graybox with two tents standing in for houses, no roaming life, and no shops. St. Jerome's "inconsiderable village" should read as a settled, rural Galilean home, and tents belong in the wild.

**Approach:** Rebuild the village footprint and dressing in `gath_hepher.tscn`: expand the bounds, replace the tents with 10 houses and 2 shop fronts, and add free-roaming sheep and ambient villagers. Keep every existing story anchor in place. Enterable interiors and the `[E] Enter` rule are a separate deferred spec.

## Boundaries & Constraints

**Always:**
- Keep these anchors unchanged: player spawn `(256, 272)`, `JoppaGate` `(48, 256)`, `CallMarker` `(400, 240)`, `Neighbor` `(320, 256)`, `Brambles`/`StuckSheep` `(168, 316)`, and the `Location` label.
- Keep the node names the existing tests depend on: `Neighbor`, `CallMarker`, `StorySceneRunner`, `StorySceneRunner/HeavenRoot`, and `JoppaGate/ExitTrigger`.
- Build art from `art/packs/kenney_tiny_town/Tiles` and the existing 16 px terrain. Do not invent new art. If a needed piece is missing, record it in the Spec Change Log and stop.
- Every building, prop, and sheep collider stays off the player's walking lane (row y 240–272) and off the anchors above.
- Free sheep and villagers are ambient only. They have no `[E] Talk` prompt and no `interact()` path.

**Ask First:**
- Changing the expanded bounds beyond `60 × 34` cells, or moving any anchor.
- Making any shop or house enterable in this slice. Interiors belong to the deferred spec.

**Never:**
- Tents or any wilderness camp prop inside Gath-hepher.
- Dialogue trees or story roles for the new villagers. Their dialogue is deferred.
- Changing shared behaviour for Joppa or the blank site. Footprint changes are scoped to Gath-hepher.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
| --- | --- | --- | --- |
| Enter Gath-hepher | New Jonah run, before the call | Village renders at new bounds; call auto-starts; sheep and villagers visible | N/A |
| Walk the full bounds | Player moves to each edge | Camera clamps to the new limits; no wall-clipping | Borders block the player at the new edges |
| Stuck sheep | Before and after call | Only the brambles sheep shows a `Status` label and aid prompt | N/A |
| Free sheep | Roaming in pasture | Wander within pasture only; never enter the lane or brambles | Clamp wander to pasture rect |

## Code Map

- `scenes/campaigns/jonah/gath_hepher.tscn` -- Hub scene: remove `BuildingNorth`/`BuildingEast` tents, add houses, shops, free sheep, villagers, extend borders and ground
- `scripts/presentation/town_ground.gd` -- Hardcoded `COLUMNS=40`/`ROWS=23`; expose as exports with the current values as defaults so Joppa and blank site are unchanged
- `scripts/campaigns/jonah/gath_hepher_hub.gd` -- Sets camera limits to match new bounds on `_ready`
- `scenes/graybox/top_down_player.tscn` -- Camera limits default to `640 × 360`; hub overrides them
- `scripts/actors/stuck_animal.gd` -- Reference for sheep behaviour; free sheep must not reuse its aid logic
- `scenes/campaigns/jonah/story_npc.tscn` / `scripts/actors/story_interactable.gd` -- Do NOT reuse for villagers: once `heard_call` is set they show `[E] Talk`
- `art/characters/innocents/sheep.tres` -- Sprite frames for free sheep
- `art/packs/kenney_tiny_town/Tiles/` -- House, roof, awning, and fence source tiles
- `tests/test_gath_hepher_call.gd` -- Existing hub tests that must keep passing
- `tests/test_gath_hepher_aid.gd` -- Existing aid tests that must keep passing

## Tasks & Acceptance

**Execution:**
- [ ] `scripts/presentation/town_ground.gd` -- Export `columns` and `rows` with defaults `40`/`23`; use them in `paint()` -- lets Gath-hepher grow without touching Joppa
- [ ] `scenes/campaigns/jonah/gath_hepher.tscn` -- Set Gath-hepher ground to `60 × 34` cells (`960 × 544` px); extend the street to the new east edge; move `EastBorder` and `SouthBorder` to the new edges -- expanded footprint with breathing room
- [ ] `scenes/campaigns/jonah/gath_hepher.tscn` -- Delete `BuildingNorth`, `BuildingEast`, and their `tent.png` references; leave `art/props/tent.png` in place for wilderness use -- no tents in town
- [ ] `scenes/campaigns/jonah/gath_hepher.tscn` -- Add 10 houses as `StaticBody2D` groups `village_house`, with flat-roofed Kenney Tiny Town pieces. Jonah's house is one of the 10 and carries a porch lantern and nameplate, with no entry -- 10 houses, none enterable
- [ ] `scenes/campaigns/jonah/gath_hepher.tscn` -- Add 2 shop fronts in group `village_shop`, each with an awning and sign or crate, with closed doors -- shops read as shops; no entry until interiors land
- [ ] `scripts/campaigns/jonah/` -- New `village_sheep.gd` with a `Node2D` wander within a pasture `Rect2`; 4–6 instances of `sheep.tres`; no `Status` label; no collision with the player -- rural life without touching the story sheep
- [ ] `scripts/campaigns/jonah/` -- New `village_villager.gd`: sprite only, with no nameplate, no `interact()`, and no `[E]` prompt; 4–5 instances placed around the lane and houses -- ambient village life
- [ ] `scripts/campaigns/jonah/gath_hepher_hub.gd` -- Set `$Player/Camera2D` `limit_right`/`limit_bottom` to the new bounds on `_ready` -- camera matches the map
- [ ] `tests/test_gath_hepher_village.gd` -- New test file; register it in `tests/run_tests.gd` -- covers the acceptance criteria below

**Acceptance Criteria:**
- Given the Gath-hepher scene is loaded, when it is inspected, then no node named `BuildingNorth` or `BuildingEast` exists and no `Sprite2D` uses `art/props/tent.png`.
- Given the Gath-hepher scene is loaded, when it is inspected, then there are exactly 10 nodes in group `village_house`, exactly 2 in group `village_shop`, and exactly one of the 10 houses is marked as Jonah's.
- Given Gath-hepher is loaded, when the camera limits are read, then they equal the expanded bounds `960 × 544`.
- Given Gath-hepher is loaded, when the existing anchors are read, then the spawn, `JoppaGate`, `CallMarker`, `Neighbor`, and `StuckSheep` positions match the values in Always.
- Given Gath-hepher is loaded, when the free sheep are inspected, then there are 4–6, none has a `Status` label, and none is inside the lane or brambles rectangles.
- Given Gath-hepher is loaded after `heard_call`, when a player stands next to a villager, then no `[E] Talk` prompt appears.
- Given the full headless suite runs, then all previous `test_gath_hepher_*` tests still pass.

## Design Notes

Anchors stay put and growth happens east and south. This keeps the west departure gate, the call sequence, and the save paths stable. Shop fronts are closed for now because the open doorway cue belongs with the interiors spec. That is a deliberate deferral, not an oversight.

## Verification

**Commands:**
- `& "C:\Users\johnh\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --script res://tests/run_tests.gd` -- expected: full suite passes, including the new village test file

**Manual checks (if no CLI):**
- Open `gath_hepher.tscn` at `1.5×` zoom. Walk the full bounds. Confirm no building or sheep blocks the spawn-to-gate lane, and that the stuck sheep is the only sheep with a `Status` label.
</frozen-after-approval>

## Spec Change Log

<!-- Append-only. -->
- Implementation: `tests/test_visual_foundation.gd::test_gath_hepher_ground_is_painted_16px_tiles` encoded the old 40 x 23 (920 cell) footprint. Updated to the approved 60 x 34 (2040 cell) footprint, and the street comment to x 48..912. This is the footprint change the spec asks for, not a regression.
- Implementation: `town_ground.gd` grid size and road end became exports (defaults 40 / 23 / 36, unchanged for Joppa and the blank site). Gath-hepher overrides them to 60 / 34 / 56 in its scene.
- Review loop 1 (blind hunter, edge-case hunter, acceptance auditor). Patched in place: use-after-free in the ten-houses test; `get_node` replaced by `get_node_or_null`; lane test now reads the real `CollisionShape2D`; free-sheep test now simulates wandering and checks the pasture; tests reset run state on cleanup; sheep ignore non-positive speed (exported as a range) and clamp into their pasture; `GrayboxConfig.world_bounds("gath_hepher")` now returns 960 x 544, so future saves in the expanded half validate. Ignored as noise: `load_steps` count, which Godot does not enforce.
- Review loop 1, human decisions: Jonah's house gets a "Jonah's house" nameplate as well as the lantern. Villagers have no nameplates, since roles are deferred, so the villager task above was amended to match. Shops get a red awning strip above the door (on a blue-roof house), as well as the sign.
- Implementation: house art is composed from contiguous 2 x 3 blocks of `kenney_tiny_town.png` (red-roof and blue-roof variants, flipped for variety). Shop signs use tile 83, Jonah's lantern uses tile 93. These are placeholder-quality picks for art review. The approved art direction is still pending.

## Suggested Review Order

**Entry point: the village itself**

- Tents out, 10 houses, 2 shops, Jonah's house as the one lantern-lit, nameplated house
  [`gath_hepher.tscn:41`](../../scenes/campaigns/jonah/gath_hepher.tscn#L41)

**Footprint and camera: one source of truth**

- Village bounds live in one constant that save validation also reads
  [`graybox_config.gd:27`](../../scripts/graybox_config.gd#L27)
- Save-position bounds now cover the expanded east and south half
  [`graybox_config.gd:106`](../../scripts/graybox_config.gd#L106)
- Hub widens the player's camera limits to match the ground
  [`gath_hepher_hub.gd:47`](../../scripts/campaigns/jonah/gath_hepher_hub.gd#L47)
- Ground grid is now configurable, so Joppa and the blank site keep their defaults
  [`town_ground.gd:21`](../../scripts/presentation/town_ground.gd#L21)

**Buildings: houses, shops, and Jonah's house**

- Shops: blue-roof house with a red awning strip and a hanging sign, closed doors
  [`gath_hepher.tscn:48`](../../scenes/campaigns/jonah/gath_hepher.tscn#L48)
- Jonah's house: porch lantern plus nameplate, with no entry
  [`gath_hepher.tscn:245`](../../scenes/campaigns/jonah/gath_hepher.tscn#L245)

**Ambient life: sheep and villagers**

- Free sheep wander inside their own pasture rectangle and never leave it
  [`village_sheep.gd:30`](../../scripts/campaigns/jonah/village_sheep.gd#L30)
- Sheep clamp into their pasture on load and ignore non-positive speed
  [`village_sheep.gd:24`](../../scripts/campaigns/jonah/village_sheep.gd#L24)
- Villagers are visual only: no nameplate, no `interact()`, no prompt
  [`village_villager.gd:10`](../../scripts/campaigns/jonah/village_villager.gd#L10)
- Sheep and villager placement in the scene
  [`gath_hepher.tscn:326`](../../scenes/campaigns/jonah/gath_hepher.tscn#L326)

**Peripherals: tests**

- Acceptance tests, one per criterion
  [`test_gath_hepher_village.gd:12`](../../tests/test_gath_hepher_village.gd#L12)
- Footprint expectation updated from 920 to 2040 cells
  [`test_visual_foundation.gd:214`](../../tests/test_visual_foundation.gd#L214)
