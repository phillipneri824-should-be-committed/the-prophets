---
title: '3-1 Boarding and Storm Staging'
type: 'feature'
created: '2026-12-10'
status: 'done'
baseline_commit: 'cc4bc2e'
context:
  - '_bmad-output/implementation-artifacts/epic-3-context.md'
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** Joppa currently has no dock, ship, sailors, or boarding handoff, and `ship_deck` is not yet registered or staged, blocking Epic 3 ("Jonah's Storm"). Additionally, existing side-scroll actors hardcode `"arena"` and innocent targets still react to player attacks.

**Approach:** Register `ship_deck` (864 × 360 bounds, CP0–CP3) and `great_fish` (stub) across config, campaign registry, and save schema; generalize side-scroll scene/checkpoint scripts and add `hit_inert` protection for sailors; extend `joppa.tscn` with a south dock, protected crew, Captain, and `dlg.ship.boarding` gangplank transition; and stage `ship_deck.tscn` with pixel-safe storm layering, protected sailors, and `dlg.ship.storm_escalation.1`.

## Boundaries & Constraints

**Always:**
- The Lord sends the storm; Demons are separate supernatural manifestations and must never be credited with causing the storm. Never depict the Lord with a body, face, hand, or avatar.
- Sailors and the Captain are protected Innocents (`hit_inert = true`); player attacks pass through them without registering hits or reactions.
- Keep `TargetState` unchanged so existing innocent-reaction tests (`tests/test_target_state.gd`) stay green, and keep `"demon_hp": 2` in `RunStateLogic.FRESH_TRANSIENT` with no save-schema version bump.
- Use `#E0C4A2` deck boards, 1 px `#3F2631` INK outlines on actors, 1 px vertical deck/sea bob (never rotate pixel art), no storm screen shake, no strobing, and keep rain/spray out of the 3-tile combat band at actors' feet.
- Boarding (`dlg.ship.boarding`) and storm framing (`dlg.ship.storm_escalation.1`) lock controls for the page only and never autosave mid-page.

**Ask First:**
- Any change to save schema version or migration rules.
- Any modification to Epic 1/2 scenes outside `joppa.tscn`.

**Never:**
- Do not implement Epic 3-2 (3-wave spawner, rescue interlude, restore grace), 3-3 (forced overboard climax, `great_fish` scene content), or 3-4 (`PlayerAttackState` 0.20/0.18/0.22 timing, `DemonAttackState` telegraph ring, HP pips) in this story.
- Do not use Monochrome Pirates character figures for sailors or Captain (props only).
- Do not add combat roles to the Captain or sailors.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Boarding happy path | Jonah steps onto Joppa gangplank | `dlg.ship.boarding` plays once (controls locked); on finish, sets `chapter="ship_storm"`, `site="ship_deck"`, commits atomic CP0 save (`ship_deck-cp0`), and transitions to `ship_deck` | If already mid-dialogue or transitioning, ignore re-entry |
| Storm framing on arrival | First entry to `ship_deck` (`ship.storm_framed` false) | `dlg.ship.storm_escalation.1` plays once (controls locked), frames storm as sent by the Lord, sets `ship.storm_framed = true` | On subsequent loads with flag true, skip framing page |
| Attack near sailor | Player swings `attack_area` overlapping a sailor (`hit_inert = true`) | Attack passes through; sailor takes no damage, plays no hit/hop reaction | N/A |
| `ship_deck` save validation | Save payload with `scene_id = "ship_deck"`, `x >= 640` (< 864), `checkpoint_id = "ship_deck-cp0"`..`"ship_deck-cp3"` | `SaveSchema` accepts position within 864 × 360 bounds and registered CP0–CP3 checkpoints | Reject positions outside 864 × 360 or unregistered checkpoint ids |
| Joppa overworld exit | Jonah uses existing west `ExitPortal` in `joppa.tscn` | Returns to `overworld` as before; boarding remains one-way only once boarded | N/A |

</frozen-after-approval>

## Code Map

- `scripts/graybox_config.gd` -- Add `SHIP_DECK_SCENE`, `GREAT_FISH_SCENE`, `SHIP_DECK_BOUNDS` (864 × 360), safe spawns/save positions, `ship_deck-cp0`..`cp3` in `SAFE_CHECKPOINTS`, and lookup branches.
- `scripts/data/campaign_registry.gd` -- Add `"ship_deck"` and `"great_fish"` to `jonah.scenes`.
- `scripts/autoload/save_schema.gd` -- Accept `GrayboxConfig.SAFE_CHECKPOINTS` entries in `_registered_checkpoint`.
- `scripts/autoload/run_state_logic.gd` -- Add `"storm": {"wave": 0, "demons": []}` to `FRESH_TRANSIENT`.
- `scripts/actors/transition_area.gd` -- Widen `target_scene` export beyond `"town", "arena"`.
- `scripts/actors/side_scroll_player.gd` -- Consume spawn using current scene id instead of hardcoded `"arena"`.
- `scripts/actors/checkpoint.gd` -- Support scene-aware `scene_id` instead of hardcoded `"arena"`.
- `scripts/actors/target_actor.gd` -- Add `@export var hit_inert: bool = false` so sailors ignore `receive_attack`.
- `scripts/data/dialogue/ship_storm.json` -- New dialogue catalog for `dlg.ship.boarding` and `dlg.ship.storm_escalation.1`.
- `scripts/dialogue/dialogue_catalog.gd` -- Register `ship_storm.json` in `CATALOG_PATHS`.
- `scenes/campaigns/jonah/joppa.tscn` & `scripts/campaigns/jonah/joppa.gd` -- Extend Joppa with south dock, gangplank boarding trigger, ship silhouette, Captain, and ≥3 protected sailors.
- `scenes/campaigns/jonah/ship_deck.tscn` & `scripts/campaigns/jonah/ship_deck.gd` -- New side-scroll storm deck scene with layered backdrop, 1 px bob, protected crew on near half, CP0 anchor, HUD (`map_allowed = false`, `H` hidden), and `dlg.ship.storm_escalation.1`.
- `tests/test_boarding_and_storm_staging.gd` & `tests/run_tests.gd` -- Headless unit and scene-smoke tests for all 3-1 requirements.

## Tasks & Acceptance

**Execution:**
- [x] `scripts/graybox_config.gd` -- Add `SHIP_DECK_SCENE`, `GREAT_FISH_SCENE`, `SHIP_DECK_BOUNDS := Vector2i(864, 360)`, `SAFE_SPAWNS`, `SAFE_SAVE_POSITIONS`, `SAFE_CHECKPOINTS` (`ship_deck-cp0`..`ship_deck-cp3`), and update `scene_path`, `scene_id_from_path`, `world_bounds` -- Enables `ship_deck` and `great_fish` routing and >640px position validation.
- [x] `scripts/data/campaign_registry.gd` -- Add `"ship_deck"` and `"great_fish"` to `jonah.scenes` -- Allows campaign scene validation for Epic 3 & 4 handoff.
- [x] `scripts/autoload/save_schema.gd` -- Update `_registered_checkpoint` to accept checkpoints declared in `GrayboxConfig.SAFE_CHECKPOINTS` matching `checkpoint_scene` and approved position -- Allows CP0–CP3 disk saves without schema bump.
- [x] `scripts/autoload/run_state_logic.gd` -- Add `"storm": {"wave": 0, "demons": []}` to `FRESH_TRANSIENT` (keep `"demon_hp": 2`) -- Prepares transient wave state without breaking Epic 1 tests.
- [x] `scripts/actors/transition_area.gd`, `scripts/actors/side_scroll_player.gd`, `scripts/actors/checkpoint.gd` -- Remove `"arena"` hardcoding (widen `target_scene`, consume spawn for current scene id, add `scene_id` support on `checkpoint.gd`) -- Enables side-scroll reuse on `ship_deck`.
- [x] `scripts/actors/target_actor.gd` -- Add `@export var hit_inert: bool = false` and early-return in `receive_attack` when true -- Satisfies D1 (sailors are never combat targets) while preserving `TargetState` tests.
- [x] `scripts/data/dialogue/ship_storm.json` & `scripts/dialogue/dialogue_catalog.gd` -- Author `dlg.ship.boarding` and `dlg.ship.storm_escalation.1` and register the JSON in `CATALOG_PATHS` -- Provides canonical boarding and Lord-sent storm framing copy.
- [x] `scenes/campaigns/jonah/joppa.tscn` & `scripts/campaigns/jonah/joppa.gd` -- Add south dock, gangplank boarding trigger, ship silhouette, Captain, and ≥3 protected sailors (`harbor_friend.tres` + INK outline, non-combat); wire gangplank to play `dlg.ship.boarding`, set `chapter="ship_storm"` / `site="ship_deck"`, commit CP0 save, and transition to `ship_deck` -- Delivers Joppa boarding beat.
- [x] `scenes/campaigns/jonah/ship_deck.tscn` & `scripts/campaigns/jonah/ship_deck.gd` -- Build 864 × 360 side-scroll deck (floor y=288, 1.5× camera zoom, `#E0C4A2` deck, storm sky/far sea, 1 px pixel-safe bob, sparse rain outside 3-tile combat band, Captain + ≥3 `hit_inert` sailors on near half, HUD with `map_allowed=false` and `H` hidden) and trigger `dlg.ship.storm_escalation.1` once on arrival -- Delivers storm staging beat.
- [x] `tests/test_boarding_and_storm_staging.gd` & `tests/run_tests.gd` -- Add headless tests covering config/registry/schema validation (864 × 360 bounds, CP0–CP3), `hit_inert` sailor behavior, dialogue catalog copy, and `joppa.tscn` / `ship_deck.tscn` smoke checks -- Verifies I/O matrix and prevents regressions.

**Acceptance Criteria:**
- Given Jonah is in Joppa, when Jonah walks to the south dock and steps onto the gangplank, then `dlg.ship.boarding` plays with controls locked, ≥3 protected sailors and the Captain are visible, and finishing the page commits `ship_deck-cp0` (`chapter="ship_storm"`, `site="ship_deck"`) and loads `ship_deck`.
- Given Jonah arrives on `ship_deck`, when `dlg.ship.storm_escalation.1` plays, then the text frames the storm as sent by the Lord and does not credit Demons with causing the storm, while sailors remain visibly protected on the near half of the deck.
- Given Jonah swings an attack overlapping a sailor on `ship_deck`, when `receive_attack` is invoked, then the attack passes through with zero damage and zero hit reaction.
- Given the full headless test suite runs, when `run_tests.gd` completes, then all existing 180 tests plus the new 3-1 tests pass with 0 failures.

## Spec Change Log

## Verification

**Commands:**
- `& "$HOME\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --script res://tests/run_tests.gd` -- expected: all tests pass (0 failed).

## Suggested Review Order

**Boarding & Storm Staging Flow**

- Gangplank boarding trigger, control lock, and atomic CP0 save with rollback
  [`joppa.gd:36`](../../scripts/campaigns/jonah/joppa.gd#L36)

- Storm deck setup, 1 px vertical bob, actor outlines, and one-time storm framing
  [`ship_deck.gd:20`](../../scripts/campaigns/jonah/ship_deck.gd#L20)

- Canonical boarding and Lord-sent storm framing dialogue copy
  [`ship_storm.json:1`](../../scripts/data/dialogue/ship_storm.json#L1)

**Scene, Bounds & Checkpoint Registration**

- `ship_deck` (864 × 360) and `great_fish` routes, safe spawns, and CP0–CP3 anchors
  [`graybox_config.gd:31`](../../scripts/graybox_config.gd#L31)

- Accept `SAFE_CHECKPOINTS` entries in save validation without schema version bump
  [`save_schema.gd:322`](../../scripts/autoload/save_schema.gd#L322)

- Register `ship_deck` and `great_fish` in Jonah campaign scenes
  [`campaign_registry.gd:73`](../../scripts/data/campaign_registry.gd#L73)

**Side-Scroll Generalization & Protected Sailors**

- Hit-inert sailor guard on `TargetActor` without altering `TargetState`
  [`target_actor.gd:40`](../../scripts/actors/target_actor.gd#L40)

- Scene-aware spawn, camera bounds, and dialogue control lock on `SideScrollPlayer`
  [`side_scroll_player.gd:18`](../../scripts/actors/side_scroll_player.gd#L18)

- Scene-aware checkpoint commits and widened transition target export
  [`checkpoint.gd:3`](../../scripts/actors/checkpoint.gd#L3)

**Verification**

- Headless unit and scene-smoke tests for boarding, bounds, CP0–CP3, and `hit_inert`
  [`test_boarding_and_storm_staging.gd:1`](../../tests/test_boarding_and_storm_staging.gd#L1)
