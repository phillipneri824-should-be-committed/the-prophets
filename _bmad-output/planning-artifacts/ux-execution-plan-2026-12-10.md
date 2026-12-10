---
title: 'UX Execution Plan: Whole-Map Skin → Sketch Desert & Gap Pass → Epic 3 Storm UX'
status: 'ready-for-execution'
owner: 'UX (Sally)'
approver: 'johnh'
date: '2026-12-10'
order: '2 -> 3 -> 1'
---

# UX Execution Plan (Multi-Session Handoff)

This plan sequences three UX workstreams in the approved order (**Whole-Map Skin → Sketch Desert & Corpus Gap Pass → Epic 3 UX Spec**). Each phase is sized to fit cleanly inside a single agent session, with explicit entry reads, deliverables, verification gates, and a copy-pasteable handoff prompt for starting the next session.

## Shared Context (All Phases)

- **Baseline:** 16 × 16 px grid, `640 × 360` virtual viewport, `canvas_items` integer scale, `camera_zoom` = `1.0×` overworld / `1.5×` towns & side-scroll (`_bmad-output/planning-artifacts/decision-2026-12-10-16px-baseline.md`).
- **UI Tokens:** `scripts/ui/ui_theme.gd` (`PAPER`, `INK`, `SELECTED`, `CURSOR`, `GOLD_BORDER`, `GOLD_GLOW`, `default_theme_scale = 0.5`). Spec: `_bmad-output/planning-artifacts/ux-port-prototype-ui.md`.
- **Corpus & Shortlist:** `H:\game-assets\catalog-2026-12-09-current.sqlite` (read-only via `mode=ro`; guide in `CORPUS_DATABASE_GUIDE.md`), `H:\Kenney Game Assets All-in-1 3.8.0\`, shortlist at `_bmad-output/planning-artifacts/art-production/corpus-shortlist-16px/shortlist.md`.
- **Consistency Policy:** "For the most part" consistency on the 16px Tiny baseline, with **deliberate narrative exceptions** allowed to break the rules for divine visions/cutscenes (e.g., Ezekiel, Isaiah). Tiers evolve with johnh + playtester feedback.

---

## Phase A — Whole-Map Panel Storybook Skin (Item #2)

**Goal:** Remove the last remaining graybox skin in Epics 1–2 by styling the `M` whole-map panel in `scripts/ui/graybox_hud.gd` and `scripts/map/whole_map_view.gd` with the storybook paper-card + ink language, and optionally wiring verified `Input Prompts Pixel` keycap glyphs for `[M]` / `[Esc]` hints.

### Entry Reads (New Session)
1. `_bmad-output/planning-artifacts/ux-port-prototype-ui.md` (§2 tokens, §3.5 HUD, §4 Step 3).
2. `scripts/ui/ui_theme.gd`
3. `scripts/ui/graybox_hud.gd` (whole-map panel container, open/close, `MapSafety` integration).
4. `scripts/map/whole_map_view.gd` (frame, legend, ring colors, label placement).
5. `tests/test_ui_theme.gd` and `tests/test_map_safety.gd`.

### Scope & Tasks
1. **Panel chrome (`graybox_hud.gd`):** Replace graybox panel styling around `WholeMapView` with `UiTheme` paper-card (`StyleBoxFlat`, `PAPER` fill, `INK` border, `7 px` radius, bottom lip) and `55%` dim backdrop consistent with `PauseDimmer`. Keep all existing node names, `MapSafety` guards, and `M`/`Esc` toggle behavior intact.
2. **Map framing & legend (`whole_map_view.gd`):** Harmonize `Frame`, `Legend`, and header styling with `UiTheme` tokens (`INK`, `GOLD`, `CREAM`, `CURSOR`) while keeping `placement_misses() == 0` and preserving `site_label()`, `site_point()`, and `refresh()` signatures for tests.
3. **Optional keycap glyphs:** Decide with johnh whether to keep crisp text (`[M] / [Esc] Close`) or drop in `Input Prompts Pixel` (`tile_0433` M, `tile_0289` Esc) — or `Input Prompts Pixel 1-Bit` for ink-on-paper contrast.
4. **Tests & visual check:** Add a skin assertion in `tests/test_ui_theme.gd`, run the full headless Godot test suite (`tests/run_tests.gd`), and verify visually at 720p (2×) and 1080p (3×).
5. **Doc update:** Mark the whole-map panel done in `_bmad-output/planning-artifacts/ux-port-prototype-ui.md` §4.

### Exit Gate
- Full headless test suite passes (including `test_ui_theme.gd`, `test_map_safety.gd`, `test_near_east_map.gd`).
- Zero label placement misses (`placement_misses() == 0`).
- Visual sign-off by johnh.

### Handoff Prompt for Phase A
> Activate `/bmad-agent-ux-designer`. We are executing **Phase A (Whole-Map Panel Storybook Skin)** from `_bmad-output/planning-artifacts/ux-execution-plan-2026-12-10.md`. Read the listed Entry Reads first, propose the exact visual treatment for `graybox_hud.gd` and `whole_map_view.gd`, and then implement and test it.

---

## Phase B — `Sketch Desert` → 16px Style Guide & Corpus Gap Pass (Item #3)

**Goal:** Turn `Sketch Desert`'s palette and ancient Near Eastern architectural vibe into a reusable 16px style guide for towns/buildings/custom art, and run targeted SQL queries against `H:\game-assets\catalog-2026-12-09-current.sqlite` to close the gaps in `shortlist.md` (boats/harbor props, mountains/hills, campfire, highland buildings, arrow/gamepad prompts).

### Entry Reads (New Session)
1. `_bmad-output/planning-artifacts/art-production/corpus-shortlist-16px/shortlist.md`
2. `CORPUS_DATABASE_GUIDE.md`
3. `H:\Kenney Game Assets All-in-1 3.8.0\2D assets\Sketch Desert\Preview.png` and `Sample.png`

### Scope & Tasks
1. **Extract `Sketch Desert` palette & cues:** Sample exact hex values from `Sketch Desert\Preview.png` / `Sample.png` (sandstone cream, terracotta clay, oasis water blue, palm/awning green, warm outline) and document how they map onto 16×16 top-down tiles and buildings (flat roofs, domes, arches, exterior stairs, awnings) alongside `Tiny Town` / `Tiny Dungeon`.
2. **Targeted corpus gap queries (read-only SQLite):** Query `H:\game-assets\catalog-2026-12-09-current.sqlite` (`mode=ro`) for:
   - **Boats, sails, docks, waves, storm/water props** (directly feeds Phase C / Epic 3 Joppa & Storm).
   - **Mountains, cliffs, hills, desert rocks** (feeds overworld & highland sites).
   - **Campfire / flames / light masks** (e.g., `2D assets/Light Masks` or pixel packs).
   - **Highland / Near Eastern town & prop stand-ins** (e.g., `RPG Urban Pack`, `Roguelike City Pack`, `Monochrome RPG Tileset`, `Pirate Pack` for ship/harbor props).
   - **Arrow-key & gamepad prompt indices** in `Input Prompts Pixel` and `Input Prompts Pixel 1-Bit`.
3. **Contact sheets & spot-checks:** Render labeled 1× / 1.5× / 3× contact sheets for the top gap candidates into `_bmad-output/planning-artifacts/art-production/corpus-shortlist-16px/contact-sheets/` and verify license (`CC0`) + SHA-256.
4. **Deliverables:**
   - `_bmad-output/planning-artifacts/art-production/corpus-shortlist-16px/sketch-desert-16px-guide.md` (palette hexes, architectural motifs, and deliberate-exception note for visions).
   - Updated `shortlist.md` with gap candidates and verified arrow-key indices.

### Exit Gate
- `sketch-desert-16px-guide.md` written with verified sampled hexes.
- Harbor/boat/storm candidates identified and visually verified so Phase C can cite concrete assets.
- johnh signs off on the palette direction and gap picks.

### Handoff Prompt for Phase B
> Activate `/bmad-agent-ux-designer`. We are executing **Phase B (`Sketch Desert` → 16px Style Guide & Corpus Gap Pass)** from `_bmad-output/planning-artifacts/ux-execution-plan-2026-12-10.md`. Read the listed Entry Reads first, sample the `Sketch Desert` palette, query the corpus catalog read-only for the listed gaps (especially boats/harbor/storm for Epic 3), render labeled contact sheets, and update the shortlist + style guide.

---

## Phase C — Epic 3 UX & Visual Spec: Jonah's Storm (`3-1` to `3-4`) (Item #1)

**Goal:** Produce a complete, implementation-ready UX & visual spec for Epic 3 (Joppa boarding, shifting-deck storm arena, 3-wave encounter of 2/3/4 Demons with protected Innocent sailors, and forced Jonah-overboard transition into the great fish) grounded in the 16px baseline and the assets curated in Phase B.

### Entry Reads (New Session)
1. `_bmad-output/planning-artifacts/gdds/gdd-the-prophets-2026-12-05/epics.md` (§Epic 3 and Stories `E3-S01` through `E3-S04`).
2. `_bmad-output/planning-artifacts/narratives/narrative-the-prophets-2026-12-05/scene-staging.md` and `beat-script.md` (Joppa boarding & storm beats).
3. `_bmad-output/planning-artifacts/decision-2026-12-10-16px-baseline.md`
4. `_bmad-output/planning-artifacts/art-production/corpus-shortlist-16px/shortlist.md` and `sketch-desert-16px-guide.md` (from Phase B).
5. `scenes/campaigns/jonah/joppa.tscn` and `scripts/actors/side_scroll_player.gd` (or current side-scroll arena scripts) to align with existing 16px physics (`walk 110`, `jump -210`, `gravity 490`, `attack 0.2 s`).

### Scope & Tasks
1. **Joppa Boarding Staging (`E3-S01`):**
   - Port/complete Joppa harbor UX (dock, ship silhouette, sailor NPCs clearly framed as protected Innocents with friendly palette & `NameTag`/`[E] Talk` rhythm).
   - Dialogue & framing ensuring **the Lord sends the storm** and Demons are clearly gameplay manifestations within it, never credited as its cause.
2. **Shifting-Deck Storm Readability (`E3-S01`, `E3-S02`, `E3-S04`):**
   - `640 × 360` @ `1.5×` zoom (24 virtual px per 16px tile) deck framing: clear playable floor vs. background waves/rain/lightning so combat silhouettes never get lost in storm noise.
   - Comfort-safe storm motion (no flashing/strobing; readable deck pitch or wave cues that don't break pixel readability or child accessibility).
3. **Three-Wave Combat & Checkpoint UX (`E3-S02`, `E3-S04`):**
   - HUD & feedback for 8-HP unupgraded player survivability: clear HP indicator, wave progress (2 → 3 → 4 Demons), attack/hit telegraphing, non-gory harmless Demon defeat transformation, and Checkpoint restore state communication (sailors, wave, HP).
   - Bounded variation rules (`E3-S04`): what deck dressing/spawn pacing can vary without destabilizing readability or checkpoints.
4. **Forced Overboard Climax & Fish Boundary (`E3-S03`):**
   - Story-first staging of sailors + Jonah thrown overboard (forced beat, zero false-choice UI).
   - Clean visual & save-boundary handoff so `Continue` resolves safely at the great fish boundary, never mid-plunge.
5. **Asset Mapping:** Map every Epic 3 visual need (dock, ship, sailors, waves, storm effects, Demon sprites, HUD hearts/icons) to verified corpus candidates from Phase B or explicitly flag custom 16px assets needed.

### Deliverable
- `_bmad-output/planning-artifacts/ux-epic-3-jonahs-storm.md` (ready for architect/dev story creation).

### Exit Gate
- Every acceptance criterion in `E3-S01` through `E3-S04` has explicit UX/visual coverage.
- Comfort/child-accessibility constraints (no flashing, high figure-ground contrast, clear 8-HP feedback) are verified in the spec.
- johnh reviews and approves before Epic 3 dev stories are drafted.

### Handoff Prompt for Phase C
> Activate `/bmad-agent-ux-designer`. We are executing **Phase C (Epic 3 UX & Visual Spec — Jonah's Storm)** from `_bmad-output/planning-artifacts/ux-execution-plan-2026-12-10.md`. Read the listed Entry Reads first (including Phase B's `sketch-desert-16px-guide.md` and updated `shortlist.md`), then draft `_bmad-output/planning-artifacts/ux-epic-3-jonahs-storm.md` covering `E3-S01` through `E3-S04`.
