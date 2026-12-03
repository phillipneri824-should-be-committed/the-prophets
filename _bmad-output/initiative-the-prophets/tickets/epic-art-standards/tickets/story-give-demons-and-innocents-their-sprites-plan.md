---
title: 'Give demons and innocents their sprites'
type: feature
ticket: '5'
created: '2026-12-02'
status: built
baseline_revision: '6cc273ca7ae4af0139d81e185963f63955964767'
route: full
risk: medium
review: quick
---

## Intent

**Problem:** The core-loop demon and innocent are stacks of coloured rects that rely on text labels (DEMON and SHEEP) to be read.

**Approach:** Draw both in-house in the Kenney Tiny style. Make the demon unmistakably supernatural through silhouette and the reserved accents, and keep the sheep plainly friendly. Drop the labels, and change the combat smoke from checking label text to checking palette and animation.

## Decisions

- **Imp (demon):** a floating horned blob with one big acid-green eye, a goofy fanged grin, stubby arms and an ember-tipped tail. It's scary-silly, not frightening.
  - Frames are 24×32, inside the standards' 24–32 range.
  - `idle` ×4 (bob, tail sway, blink), `hit` ×2 (white flash, squash), `defeat` ×4 (puff of smoke, no gore).
- **Sheep (innocent):** 16×16 in whites and greys with a slate face. `idle` ×2 (chewing) and `react` ×2 (startled hop with splayed legs).
  - It faces the player (`flip_h`) and has no hit or defeat animations.
- **Labels removed:** the DEMON and SHEEP labels are gone; the sheep keeps its "!" react bang.
- **Reserved accents made concrete** (standards §6): magenta `#D176D0`, acid green `#43E1B3` / `#69FFD4`, ember `#E84537` / `#FF706D`.
  - `smoke_verify_combat` reads the sheets: the imp must use them, and the player, Harbor Friend and sheep must not.
- **Defeat timing:** hit (2 frames at 12 fps) then defeat (4 frames at 16 fps) is about 0.42 s before `queue_free`, inside the combat smoke's window. The old tween remains as a fallback if the sprite is missing.
- **Colliders unchanged:** demon 22×28 at y −14, innocent 20×18 at y −9.
- **One frames builder:** `build_hub_frames.gd` is renamed to `build_sprite_frames.gd` and now covers every single-row strip (hub props, Harbor Friend, imp, sheep).

## Code Map

- `tools/art/draw_combat_art.py` (new) writes `game/art/characters/demons/imp.png` and `.../innocents/sheep.png`.
- `game/tools/build_sprite_frames.gd` (renamed, + imp and sheep), producing `imp.tres` and `sheep.tres`.
- `game/scenes/demon.tscn` and `innocent.tscn`: AnimatedSprite2D `Sprite` replaces the rects and labels.
- `game/scripts/demon.gd`: plays hit, then defeat, then frees. `innocent.gd`: plays react during the hop, then idle.
- `game/scripts/smoke_verify_combat.gd`: visual checks without labels, the accent palette audit, and that the hit/defeat and react animations play.
- `docs/art-standards.md` (§5 demon and innocent, §6 accents), `CREDITS.md`, `README.md`.

## Acceptance

- [x] The demon reads as supernatural (silhouette plus reserved accents) and plays idle, hit and defeat as a puff.
- [x] The innocent plays only a harmless react and never uses demon accents.
- [x] smoke_verify_combat and smoke_verify_saves pass. All 11 suites pass.
- [x] Rendered in the sample space at 2×.
- [ ] Playtester check: tell them apart without labels (manual).
