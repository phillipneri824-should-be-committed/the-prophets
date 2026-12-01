---
title: 'Fight only clearly supernatural demons'
type: feature
ticket: '3'
created: '2026-12-01'
status: built
baseline_revision: '4c88bd288afd410434bd2816761e3efc01cb68d0'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: ["quick"]
review_loop_iteration: 0
context: []
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** The sample shell has traversal and soft-fail/saves but no combat, so the epic cannot yet prove that light hits only affect clearly supernatural demons and never treat people/animals as enemies.

**Approach:** Add one light attack verb plus a clearly supernatural demon and an innocent on the existing sample space so playtesters can hit the demon (Lego/Mario weight) and get only a short non-harmful reaction from the innocent.

## Boundaries & Constraints

**Always:**
- Keep story 1 traversal (START→END, move/jump, camera) and story 2 soft-fail/saves (FailPit gap, checkpoint, Esc slots, quit autosave) working.
- Demons are unmistakably non-human/supernatural; innocents are readable as person/animal next to them.
- Same attack action for both; lasting harm / enemy defeat only for demons.
- Innocent reaction API must not rule out later comedy chains (e.g. progressive anger → stampede).
- Godot 4 GDScript under `game/`; verify with Godot 4.7.2 mono at `C:\Godot_v4.7.2-stable_mono_win64\`.

**Never:**
- RPG depth, HP bars, loot, ability trees, or combat progression pass.
- Chapter-cap bosses, puzzle combat, Jonah/hub content (later epics / siblings).
- Environmental harm framed as hurting or killing innocents.
- Removing or redesigning FailPit gap, SaveGame payload/slots, or `MOVE_SPEED` / `JUMP_VELOCITY`.
- Designing out future innocent comedy escalation.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Hit demon | Attack overlaps clearly supernatural demon | Demon takes light hit and can be defeated/banished Mario-weight | Miss → no crash; no RPG feedback |
| Hit innocent | Same attack overlaps person/animal | Short non-harmful reaction (e.g. bounce/bleat); not defeated/removed as enemy | Repeat hits still non-harmful; still present |
| Visual read | Demon and innocent both visible | Demon reads non-human without tutorial text | N/A |
| Pause during attack | Esc pause while attacking | No combat while tree paused; resume safe | Ignore attack input when paused |
| Soft-fail still works | Fall into FailPit after combat present | Respawn at checkpoint; abilities unchanged | SaveGame path unchanged |

</frozen-after-approval>

## Code Map

- `game/scripts/player.gd` (L3–4 constants; L9–22 input/move; L25–26 soft-fail) — Add `attack` handling + brief hitbox enable; do not change move/jump constants or `soft_fail_respawn`
- `game/scenes/player.tscn` — Child `Area2D` attack hitbox (disabled by default); keep collision layer 2 / mask 1 for body
- `game/project.godot` `[input]` — Add `attack` (e.g. Z / J); keep existing move/jump/pause
- _(new)_ `game/scripts/demon.gd` + `game/scenes/demon.tscn` — Supernatural foe; method to receive hit → light reaction → defeat/banish; group or type distinguishable from innocent
- _(new)_ `game/scripts/innocent.gd` + `game/scenes/innocent.tscn` — Person/animal placeholder; `react_to_hit()` (or similar) bounce/bleat only; never queue_free as combat win; leave hook for later anger escalation
- `game/scenes/sample_space.tscn` — Instance one demon + one innocent on Platform B or C (on surface, clear of FailPit/checkpoint center); keep START/END/platforms/FailPit/CheckpointMid
- `game/scripts/smoke_verify.gd` / _(new)_ `game/scripts/smoke_verify_combat.gd` — Headless: attack hits demon (defeated), hits innocent (still present + reacted), prior smokes still pass
- `README.md` — Document attack key and combat targeting rule
- Continuity: story 1/2 plans — CharacterBody2D player, ColorRect placeholders, Area2D patterns (`checkpoint.gd` / `fail_volume.gd`)

## Tasks & Acceptance

**Execution:**
- [x] `game/project.godot` + `game/scripts/player.gd` + `game/scenes/player.tscn` -- Add `attack` input and brief attack hitbox -- Light combat verb
- [x] `game/scenes/demon.tscn` + `game/scripts/demon.gd` -- Clearly supernatural foe that can be hit and lightly defeated -- AC1 + AC3
- [x] `game/scenes/innocent.tscn` + `game/scripts/innocent.gd` -- Innocent reacts without lasting harm; escalation-friendly hook -- AC2 + C1
- [x] `game/scenes/sample_space.tscn` -- Place demon + innocent on sample platforms without breaking traversal/soft-fail -- Proving ground
- [x] `game/scripts/smoke_verify_combat.gd` (+ keep prior smokes green) + `README.md` -- Headless combat targeting proof and controls note -- Matrix coverage

**Acceptance Criteria:**
- Given a clearly supernatural demon is in the sample space, when the playtester uses the light combat action against it, then the demon can be hit and reacts in a Lego/Mario-weight way, and combat depth stays light (no RPG progression)
- Given a person or animal is in the sample space, when the playtester uses the same combat action against them, then they are not defeated, damaged as an enemy, or removed as if fought, and a short non-harmful reaction is allowed
- Given both a demon and an innocent are visible, when a playtester looks without a tutorial lecture, then the demon is unmistakably non-human/supernatural and not readable as a person or animal

## Implementation Notes

- 2026-12-01: Attack on Z/J; Demon/Innocent on Platform B; smoke_verify_combat covers hit demon, hit innocent, visual labels, pause-ignored attack, soft-fail. Prior smokes green. Plan tasks checked by implementer.

## Plan Change Log

## Review Triage Log

- 2026-12-01 quick: high=0 medium=1 low=0 false=0 maybe-false=0
- medium | patch | `player.gd` soft_fail_respawn / `_start_attack` — live AttackHitbox survives FailPit respawn and can hit Platform B demon at CheckpointMid when facing left; soft_fail only moves player and never clears `_attacking`/hitbox while swing awaits continue.

## Design Notes

- Attack: short-lived `Area2D` in front of facing direction (~0.15–0.25s); detect targets via method (`receive_hit` / `react_to_hit`) rather than HP systems.
- Demon look: exaggerated non-human silhouette (extra horns/glow ColorRects, odd proportions, saturated “monster” palette) + optional “DEMON” label; innocent: simple sheep/person-shaped ColorRect stack, softer colors, optional “SHEEP” label — no Bible text on screen.
- Defeat = queue_free or hide + disable collision after a tiny flash/squash; no score/XP.
- Innocent: tween bounce + brief Label “!”, stay in tree; `react_to_hit` may increment a private `_annoyance` counter unused beyond 0 for now so stampede can hook later without redesign.
- Place both on Platform B (~y 510) offset from CheckpointMid so soft-fail walk and pit gap stay valid.
- Do not extend SaveGame payload for combat state in this story.

## Verification

**Commands:**
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify.gd` -- expected: exit 0 (traversal unchanged)
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_saves.gd` -- expected: exit 0 (soft-fail/saves unchanged)
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_combat.gd` -- expected: exit 0; demon hit/defeat and innocent non-harm proven

**Manual checks (if no CLI):**
- F5 sample space: attack key hits demon → light defeat; same key on innocent → bounce only, still there
- Demon vs innocent readable at a glance; Esc save / FailPit soft-fail still work; walk START→END
