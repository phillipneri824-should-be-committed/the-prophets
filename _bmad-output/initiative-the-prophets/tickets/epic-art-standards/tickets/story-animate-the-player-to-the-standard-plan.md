---
title: 'Animate the player to the standard'
type: feature
ticket: '3'
created: '2026-12-02'
status: built
baseline_revision: '126f187fb4e758d1b2d41b8d0f9e703dd10f7a8c'
route: full
risk: medium
review: quick
---

## Intent

**Problem:** The prophet is a blue rectangle.

**Approach:** Draw one 16×16 sprite set in the Kenney Tiny style, in-house, because Kenney's characters are single front-facing frames. Build a SpriteFrames resource with a script, and have `player.gd` choose the animation from the movement state it already has. Physics stays untouched.

## Decisions

- **Look:** a bearded prophet with a light head cloth and blue band, a brown robe, a shawl and sandals. All colours are from the Kenney palette, with no demon accents. The staff appears only in the attack frames.
- **Drawn facing right; left = `flip_h`** on both planes, per standards §4. Top-down has down, up and right (mirrored for left); diagonals use the horizontal facing via `plane_facing_name()`, the same `_facing_dir` that places the attack hitbox.
- **Frames:**
  - idle ×2 (a breathing dip) and walk ×4 (dip, stride, dip, stride) per facing.
  - Side-scroll: idle and run reuse the right-facing row; jump ×1, fall ×1, attack ×3 (windup, thrust, thrust).
  - FPS follow standards §5.
- **One-shots hold their last frame:** jump, fall and attack don't replay. A looping animation restarts only on a change.
- **Collision unchanged (C4):** the body is still 14×22 at y −11, the attack box 18×18 and reach 14. The art is 16 px tall, so the body box extends 6 px above the head. Changing that is a behaviour change, left as a follow-up.
- **`_plane_hop`** now tweens the `Sprite` instead of the removed `Visual` rect. Plane jump is still stubbed off.

## Code Map

- `tools/art/draw_player.py`: frames as ASCII grids, writes `game/art/characters/player/player.png`.
- `game/tools/build_player_frames.gd`: builds `player.tres` from the table of animation name, row, frames, fps and loop.
- `game/scenes/player.tscn`: the `Visual` ColorRect is replaced by an AnimatedSprite2D `Sprite` with offset (0, −8), so the feet are at the origin.
- `game/scripts/player.gd`: `plane_facing_name()` and `_update_animation()`, called after `move_and_slide` on both planes.
- `game/scripts/smoke_verify_player_anim.gd`: frame counts and sizes, eight-direction facings and idle on release, side-scroll set, shape checks.
- `docs/art-standards.md` §5 (player sheet and rebuild), `README.md`.

## Acceptance

- [x] Eight directions show the right one of four facings: walk while moving, idle when still, diagonals horizontal, and facing in agreement with the attack hitbox.
- [x] Side-scroll idle, run, jump, fall and attack play, mirrored for left.
- [x] Collision, interact, attack, soft-fail and saves behave as before. All 10 smoke suites pass.
- [x] Rendered at 2× in the overworld: crisp, walking down.
- [ ] Playtest feel (manual).

## Follow-ups

- Possibly shrink the body collider to the 16 px art, or to the feet on the top-down plane per standards §3. This is a behaviour change and needs its own call.
