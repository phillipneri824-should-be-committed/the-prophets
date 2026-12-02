---
title: 'Walk top-down overworld and towns'
type: feature
ticket: '5'
created: '2026-12-02'
status: built
baseline_revision: '0f60d56e1b0639f36b11f21f7adcfaa67900c656'
route: full
risk: medium
review: quick
---

## Intent

**Problem:** The overworld and hub towns still play as left/right platform strips with gravity and jump. The 2026-12-02 replan (epic R4 / C9) asks for real top-down 2D maps with 8-direction WASD.

**Approach:** Give the shared Player a `top_down` mode (floating motion, no gravity, `Input.get_vector` 8-dir, normalized diagonals, 8-way facing for the attack hitbox). Enable it on the overworld and hub town Player instances only. Re-lay out both scenes as top-down planes. The adventure stub and sample space keep side-scroller physics.

## Decisions

- **Jump on the plane:** stubbed **off** (`allow_plane_jump = false`). When turned on, it plays only a cosmetic hop. This stays open until the jump question is settled.
- **Input:** new `move_up` (W / ↑) and `move_down` (S / ↓) actions. ↑ is still bound to `jump` for side-scroll chapters; on the plane jump is ignored.
- **Overworld layout:** the Great Sea (blocking) is on the west edge. Joppa (480,1000) sits on the coast. The road climbs east to Jerusalem (2400,700) in the highlands. Hills and the ridge are walk-around obstacles, and the map is walled.
- **Town layout:** a 1600×1000 walled encampment. TO MAP is on the west, TO ADVENTURE on the east, with tents, the campfire shrine, the supply crate and Harbor Friend between them.
- **Spawns:** default/Joppa return (640,1000); Jerusalem return (2240,700).

## Code Map

- `game/scripts/player.gd` — `top_down`, `allow_plane_jump`, `_physics_top_down`, `get_facing_dir`, 8-way hitbox pose.
- `game/project.godot` — `move_up` / `move_down` actions.
- `game/scenes/overworld.tscn`, `game/scripts/overworld.gd` — top-down atlas and new default spawn.
- `game/scenes/hub_town.tscn`, `game/scripts/hub_town.gd` — top-down encampment and new overworld return spawns. The HUD, odd-job and upgrade nodes are unchanged.
- `game/scripts/smoke_verify_top_down.gd` (new) — 8-dir and diagonal-speed checks, no idle drift, jump stubbed, poke targets reachable on foot in both towns, adventure stub still under gravity.
- `game/scripts/smoke_verify_hub.gd` — return-position checks use the new 2D spawns.
- `game/scripts/smoke_verify_dialogue.gd` — sets `_facing_dir` alongside `_facing` before the NPC hit test.

## Acceptance

- [x] Overworld: 8-direction WASD on a plane; Joppa and Jerusalem labeled and placed as an atlas
- [x] Towns: 8-direction walk; Harbor Friend, odd-job crate and campfire blessing reachable and usable
- [x] Portals, gate arrow (overworld only), autosave/Continue, and poke rules unchanged (`smoke_verify_hub`, `_dialogue`, `_odd_job`, `_upgrade`, `_saves` green)
- [x] Adventure exit still loads the side-scroller stub (`smoke_verify_hub`, `smoke_verify_top_down`)
