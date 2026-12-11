---
title: 'Village NPC Routines'
type: 'feature'
created: '2026-12-10'
status: 'in-review'
baseline_commit: 'c0212db'
context: ['{project-root}/_bmad-output/planning-artifacts/ux-village-npc-routines.md', '{project-root}/_bmad-output/implementation-artifacts/spec-gath-hepher-village-layout.md']
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** The Gath-hepher villagers stand still, so the village reads as staged. The approved UX (`ux-village-npc-routines.md`) calls for villagers who walk routes and go in and out of buildings.

**Approach:** Give each villager a home house and 2–3 waypoints on the path network. Routes use path cells only. Villagers pause at waypoints, visit a house or shop door (hidden inside for a few seconds), and yield to the player without pushing. Greetings (`[E] Talk`) are deferred to a follow-up spec.

**Supersedes:** The layout spec's 4–5 villager bound. The village has 10 villagers, as the human approved at checkpoint.

## Boundaries & Constraints

**Always:**
- Villagers walk only on path cells: street rows 15–16 and `side_paths`. Never on grass.
- Jonah's house is never a villager home or visit target.
- No villager has more than two other outdoor villagers within 80 px.
- Villagers never push the player or each other. A blocked villager waits, then re-routes.
- No waypoint, door, or pause cell in the street west of `x = 320`, so the gate approach stays clear.
- Routines freeze while `dialogue_active` is set.
- Routine and dwell state is transient and never saved. Each hub entry starts villagers at their authored positions.
- Villagers stay as the layout spec left them: no `interact()`, no `[E]` prompt, no nameplate. They are solid `CharacterBody2D` bodies so the player cannot walk through them.
- Use existing villager sprite frames only. Walking uses `idle_down` with `flip_h`. Invent no art.
- Sheep, the Neighbour, and the stuck sheep are unchanged.

**Ask First:**
- Villager count other than 10.
- Footpaths beyond the one-cell stub listed in Code Map.

**Never:**
- Greetings, dialogue, story roles, or quests for villagers.
- Interior scenes, fades, or `[E] Enter`. Visits are hidden, not shown.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
| --- | --- | --- | --- |
| Door taken | Second villager reaches a reserved door | Waits at the approach cell until released | Gives up the visit after 15 s and continues the route |
| Player in path | Player stands on a villager's route | Villager waits 1 s; after 3 s blocked, abandons the leg and picks a new waypoint | Player position is never changed by contact |
| Visit | Villager reaches a home or shop door | Hidden, no collider, dwells 4–12 s, exits at the door | N/A |
| Dialogue | `dialogue_active` is set | All villagers hold position | Resume on clear |

## Code Map

- `scripts/presentation/town_ground.gd` -- add `is_path_cell(cell)`: the single walkable source (street rows or `side_paths`)
- `scripts/campaigns/jonah/village_routes.gd` -- new `RefCounted`: `AStarGrid2D` over path cells at 16 px, `route(from, to)`, door reservations, and door cell `(building.x, building.y + 8)`
- `scripts/campaigns/jonah/village_villager.gd` -- routine state machine: walk, pause, visit, yield, freeze; currently visual-only
- `scripts/campaigns/jonah/gath_hepher_hub.gd` -- builds the routes object from `Ground` and hands it to villagers
- `scenes/campaigns/jonah/gath_hepher.tscn` -- villagers become solid `CharacterBody2D` (layer 1, mask 1); exports `home` and `waypoints`
- `tests/test_gath_hepher_routines.gd` -- new; register in `tests/run_tests.gd`
- `tests/test_gath_hepher_village.gd` -- `test_village_villagers_are_inert` still applies; its count bound becomes 10

## Tasks & Acceptance

**Execution:**
- [x] `scripts/presentation/town_ground.gd` -- add `is_path_cell(cell: Vector2i) -> bool` -- one walkable source for routing
- [x] `scripts/campaigns/jonah/village_routes.gd` -- new routing and door-reservation helper -- shared by all villagers
- [x] `scenes/campaigns/jonah/gath_hepher.tscn` -- footpath stub planned for House08 -- dropped; door search resolves it instead (see Change Log)
- [x] `scenes/campaigns/jonah/gath_hepher.tscn` -- convert the four villagers to solid `CharacterBody2D`; add six more reusing existing sprites; give each a `home` (a non-Jonah house, sharing allowed) and 2–3 `waypoints` (at least one shop door), all on path cells -- routine data
- [x] `scripts/campaigns/jonah/village_villager.gd` -- routine loop, visit, yield, and freeze during dialogue -- the ambient loop
- [x] `scripts/campaigns/jonah/gath_hepher_hub.gd` -- create the routes object from `Ground` and register it -- wiring
- [x] `tests/test_gath_hepher_routines.gd` -- new; register in `tests/run_tests.gd` -- covers the criteria below

**Acceptance Criteria:**
- Given the hub loads, when each villager's home and waypoints are read, then every door and waypoint is a path cell reachable from the street, and no home is Jonah's house.
- Given all ten villagers run their routines for 600 simulated steps, when outdoor positions are sampled, then no villager ever has more than two other outdoor villagers within 80 px.
- Given a villager runs its routine for 600 simulated steps, when its positions are sampled, then it never stands on a non-path cell or in the west street segment.
- Given two villagers want the same door, when the second arrives, then it waits outside until the first is released.
- Given a villager is inside a house or shop, then it is hidden and has no collider.
- Given the player stands in a villager's path, when the villager is blocked for 3 s, then it picks a new leg and the player's position is unchanged.
- Given `dialogue_active` is set, then no villager moves.
- Given the full suite runs, then every previous test passes, including the inert-villager test with count 10.

## Design Notes

Routes follow path cells because villagers crossing grass read as ghosts. Hiding inside matches classic RPG towns and needs no interior. Door cells sit at `(building.x, building.y + 8)`, or the nearest path cell within 2 cells. By hand, nine of ten houses and both shops touch a path at that cell. House08 resolves to its neighbour on row 21. The test checks all twelve buildings, so a miss is caught.

Count is 10, as the human approved. That supersedes the layout spec's 4–5 bound and the UX doc's table value of 6. I will correct the UX doc to 10 when this ships. Ten villagers share five sprite sheets, so some will look alike. More sheets are art and out of scope here.

Homes can be shared because nine non-Jonah houses serve ten villagers. The door reservation keeps one occupant inside at a time.

Walk animation is the existing two-frame `idle_down` bob. If it reads as standing still at playtest, log it in the Change Log and request art. Do not add art here.

## Verification

**Commands:**
- `& "C:\Users\johnh\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --script res://tests/run_tests.gd` -- expected: full suite passes, including the new routines file

**Manual checks (if no CLI):**
- Open `gath_hepher.tscn` at 1.5× zoom. Watch the ten villagers for two minutes: they should walk the street and footpaths, and go in and out of houses and shops. Walk into one and confirm it blocks you rather than letting you pass through.
</frozen-after-approval>

## Spec Change Log

<!-- Append-only. -->
- Implementation: The House08 footpath stub `Rect2i(36, 22, 1, 1)` was dropped. Its footprint covers path row 21, so the stub would be isolated. Door cells are now the nearest path cell within 2 cells of origin + 8 px (`village_routes.gd::_find_door`). House08 resolves to `(36, 21)`. No footpath was added, so the Ask First footpath rule was not triggered.
- Implementation: Villagers move by position, not `move_and_slide`. Building colliders sit inside the grid row under each door, so a physics-driven villager would stall at its own door. Villagers remain solid to the player (`CharacterBody2D`, layer 1). Yielding to the player uses a rectangle overlap test against the player's collision shape, with `CLEARANCE` added to the villager body.
- Implementation: The 80 px crowd cap is checked on every move, including the final snap onto a point. It covers the newcomer and each villager it would crowd. An earlier version checked only the start of each leg and missed entries by snap, and the test caught it.
- Implementation: Transit through the west street segment is allowed when a route needs it. House03 reaches the street only there. Stops, pauses, and doors there stay forbidden, as the Always rule intends.
- Implementation: A villager leaving a house waits inside while its door area is crowded.
- Superseded by spec-village-greetings (after the Call only): villagers may now take `interact()` and show a greeting prompt. The no-interact and no-prompt rules above still hold before the Call and for every other state.
- Human decision: 10 villagers, shops enterable hidden. This supersedes the layout spec's 4–5 bound, and `test_village_villagers_are_inert` now expects 10.
- Review loop (step-04): Three reviewers (blind hunter, edge-case hunter, acceptance auditor) ran against the diff. Patched: `_find_door` now picks the nearest walkable cell by Manhattan distance, so orthogonal cells beat diagonals. `routes` skips null buildings. Jonah's house is excluded from the routes object. `bind_routes` rejects non-village homes and empty waypoints. Rerouting skips the first point. Abandoning a leg does not pause. Leaving a house checks yield as well as crowding. `_exit_tree` releases any held door. Every villager now has at least one shop-door stop (Task 4). Tests were strengthened to cover reachability from the street, the door-wait integration path, the player-contact overlap test, and the shop-stop rule. Full suite: 173 passed, 0 failed. No findings were classed as defer or intent_gap.

## Suggested Review Order

**Routing and door etiquette**

- Path cells are the only walkable source; the routes helper builds on them
  [`town_ground.gd:1`](../../scripts/presentation/town_ground.gd#L1)

**Villager behaviour**

- Routine loop, yield, visit, and freeze in one state machine
  [`village_villager.gd:1`](../../scripts/campaigns/jonah/village_villager.gd#L1)

**Scene data**

- Villager homes and waypoints, set per villager in the scene
  [`gath_hepher.tscn:257`](../../scenes/campaigns/jonah/gath_hepher.tscn#L257)

**Tests**

- Acceptance tests, one per criterion
  [`test_gath_hepher_routines.gd:1`](../../tests/test_gath_hepher_routines.gd#L1)
