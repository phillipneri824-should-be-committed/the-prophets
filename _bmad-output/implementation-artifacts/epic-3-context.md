# Epic 3 Context: Jonah's Storm

<!-- Compiled from planning artifacts. Edit freely. Regenerate with compile-epic-context if planning docs change. -->

## Goal

Deliver the 6–8 minute Joppa boarding and storm set piece that validates light-combat readability and carries Jonah safely into the great fish. The sailors, story framing, and forced overboard climax remain the dramatic center, while three escalating Demon waves and phase Checkpoints support the beat without requiring upgrades, combos, or farming.

## Stories

- Story E3-S01: Boarding and storm staging
- Story E3-S02: Three-wave encounter
- Story E3-S03: Overboard transition
- Story E3-S04: Combat cadence and bounded variation
- Story E3-S05: Demon acquire and close hunt
- Story E3-S06: Demon behavior cadence loop

## Requirements & Constraints

- **Narrative & theological framing:** The Lord sends the storm; Demons are separate supernatural manifestations within it and must never be credited with causing the storm. Never depict the Lord with a physical body, face, hand, or avatar.
- **Protected Innocents:** Sailors and the Captain are visibly protected Innocents and must never be combat targets; player attacks pass through them without registering hits.
- **Unupgraded viability:** An unupgraded 8-HP player must be able to clear all three waves (2, 3, then 4 active Demons) without optional upgrades, loot, or farming.
- **Non-gory presentation:** No blood, gore, wounds, or body-impact animations anywhere. Demon defeat uses the non-gory banish puff/sparkle animation, and the overboard climax cuts to blue water as Jonah leaves the rail edge.
- **Forced climax:** After wave 3 clears, Jonah being thrown overboard is a forced story event with no player choice UI or branch.
- **Bounded variation:** Repeated runs may vary local deck dressing or encounter arrangement, but wave counts, phase Checkpoints, narrative state, and safe save boundaries must remain stable.
- **Audio separation:** The sent-storm cue (low wind swell and single deep bell) must remain distinct from Demon hit (short bright tone), Demon banish (soft airy chime), and player hurt (short low thud) cues.
- **Dialogue & input safety:** A single non-echo key press advances at most one page; held keys never repeat irreversible advances; pause freezes dialogue, animation, and timers; no map/save/quit action commits partial-page state.

## Technical Decisions

- **16px baseline & camera:** Terrain grid is 16 × 16 art px in a 640 × 360 virtual viewport (integer window scale) with 1.5× storm camera zoom (24 virtual px per tile, ~26.7 × 15 tiles visible). Keep the 24 × 32 `imp` Demon sprite as a tall-tile exception rather than redrawing at 16 × 16.
- **Scene & world registration:** Register `ship_deck` (chapter `ship_storm`, site `ship_deck`) and a stub `great_fish` scene (reusing the blank-site layout so the fish-entry atomic save works end-to-end before Epic 4) in `GrayboxConfig` and `CampaignRegistry`. Give `ship_deck` an 864 × 360 world-bounds rect (the 640 × 360 default fails position validation for x ≥ 640). Widen `transition_area.gd` scene-id exports and make `side_scroll_player.gd` consume the current scene id rather than hardcoding `"arena"`.
- **Transient vs. durable storm state:** No save-schema version bump or migration is required. Keep `demon_hp` in `RunState.transient` for existing tests and add a `storm` transient entry (`{"wave": 0, "demons": []}`). Persist only durable story flags (`ship.cp3_reached` and the rescue completion flag) across disk saves.
- **Four Checkpoints & save boundaries:** Register `ship_deck-cp0` through `ship_deck-cp3` in `GrayboxConfig.SAFE_CHECKPOINTS` and `SaveSchema`.
  - **CP0** (boarding boundary): autosaved to disk; Continue after quit/crash before CP3 resumes here.
  - **CP1** (after wave-1 rescue interlude, not wave-1 clear, so failure never replays the rescue) and **CP2** (after wave 2): in-session local snapshots only, not written to disk.
  - **CP3** (after wave 3 clear): atomic Safe Resume Point written to disk with `ship.cp3_reached`; Continue during the climax resumes at CP3, never mid-plunge.
  - **Fish-entry boundary:** atomic disk save (`chapter=great_fish`) at the end of the overboard sequence.
- **Combat state machines:** Keep `TargetState` unchanged so existing innocent-reaction tests pass; add a `hit_inert` export on `target_actor.gd` for sailors. Implement headless `PlayerAttackState` (IDLE → STARTUP 0.20 s → ACTIVE 0.18 s → RECOVERY 0.22 s, 0.60 s total; movement allowed during recovery, attack disallowed; 1.5-tile / 24 art px reach) and Demon-owned `DemonAttackState` (IDLE → WARNING 0.6–0.8 s → ACTIVE 0.18 s → COOLDOWN).
- **Restore grace:** Every storm restore (0-HP Checkpoint recovery or Continue into CP0/CP3) grants full 8 HP and a 2.0 s restore grace (game time, paused when game is paused) that blocks damage, cancels/prevents Demon warnings, and takes precedence over the 1.5 s post-hit protection without stacking.

## UX & Interaction Patterns

- **Joppa boarding:** Extend `joppa.tscn` with a south-edge dock, gangplank boarding trigger (`dlg.ship.boarding`, one-way for this chapter, controls locked for the page), ship silhouette, Captain (distinct hat/helmet silhouette, no combat role), and at least 3 sailors using friendly townsfolk/harbor sprites (never pirate figures).
- **Deck framing & layering:** Lock camera vertically so the floor stays in the lower third; horizontal follow only across a ≤ 2-screen deck (≤ 852 art px). Keep sailors on the near half behind Jonah's starting side; spawn Demons on the sea-side (right) rail after a visible warning, never behind Jonah. Never draw rain/spray over the 3-tile combat band at actors' feet, and never draw Demons over dark/mid-sea backdrops.
- **Visual readability & motion safety:** Use `#E0C4A2` deck boards and a 1 px `#3F2631` INK outline on every actor to maintain figure-ground contrast. Represent deck pitch with a pixel-safe 1 px vertical bob (never rotate pixel art), no storm screen shake, and no strobing (lightning is a sky-band brighten at ≤ 20% white, at most once per 4 s, never over HUD).
- **Combat feedback:** Draw Jonah's swing arc across the 1.5-tile reach during startup. Telegraph Demon attacks with a steady, non-flashing gold ring (`#FDBE53`) filling beneath the Demon over 0.6–0.8 s (do not reuse the white hit frame). Display Demon HP as 3 × 3 virtual-px pips above each Demon (tiered: 1 pip in wave 1, 2 pips in waves 2–3), replacing text HP labels. Display Jonah's 8 HP as top-left hearts (12 × 12 virtual px), with a steady gold outline during restore grace and plain "Back to the last Checkpoint" recovery copy. Hide the `H` hint keycap on `ship_deck`.
- **Overboard climax sequence:** Hold 1.0 s after wave 3 banish → lock controls for Captain line (`dlg.ship.overboard`) → single sky-band brighten + 1.0 s deck bob → Jonah `fall` animation off the rail edge → 1.0 s fade to `#1D3B53` water → atomic fish-entry save.

## Cross-Story Dependencies

- **From Epic 1:** Baseline 8-HP combat/recovery, 1.5 s post-hit protection, Checkpoint/autosave framework, and dialogue/pause input rules.
- **From Epic 2:** Completed Gath-hepher call and Joppa departure chapter state (`joppa.tscn` coastal hub and overworld exit).
- **Recommended internal build order:** E3-S01 (boarding, `ship_deck` registration, hit-inert sailors) → E3-S04 (0.20/0.18/0.22 attack state, Demon telegraph/pips) → E3-S02 (3-wave encounter, rescue interlude, CP0–CP3 & restore grace) → E3-S03 (forced overboard climax and `great_fish` stub handoff) → E3-S05 (Acquire/Close hunt + grounded pathing) → E3-S06 (Acquire → Close → Telegraph → Commit → Recover orchestration on top of `DemonAttackState`).
- **Demon behavior (2026-12-12 GDD Update):** Demons are hunters, not punching bags. Soft-awareness gates Acquire; Close uses walkable grounded routing around props/short gaps; jump/climb/fly stay type-specific and out of E3-S05/S06. Aggression and soft-awareness distances are tuning dials. Playthrough may change any rule.
- **To Epic 4:** The `great_fish` stub scene and atomic fish-entry save boundary produced in E3-S03 serve as Epic 4's entry point.
