---
title: "UX Plan: Storm Setpiece Look & Feel (Jonah's Storm)"
status: 'draft-for-review'
version: '0.13'
owner: 'UX (Sally)'
approver: 'johnh'
date: '2026-12-12'
parent: 'ux-epic-3-jonahs-storm.md (v1.3)'
---

# UX Plan: Storm Setpiece Look & Feel

## 0. Why this is its own epic

`ux-epic-3-jonahs-storm.md` defines the core Epic 3 contract: beats, 3 waves (2/3/4 Demons, tiered 1/2/2 HP), 8-HP balance, CP0–CP3 save/restore rules, protected sailors, and the forced non-gory overboard climax.

This epic transforms `ship_deck` into the **first true setpiece of the game** — a deliberate art-style shift (allowed by `shortlist.md` "Deliberate narrative exceptions") that conveys **real danger, panic on deck, a rocking ship at sea, and swashbuckling vertical combat** up in the masts and rigging.

**Contract preserved:** All Epic 3 story beats, wave counts, HP tiers, checkpoint/save rules, and non-gory overboard rules stay intact. What changes is the **art style, arena layout, camera/ship motion, and combat staging**.

---

## 1. Creative direction (locked by johnh, 2026-12-11)

1. **Art-style shift — High-contrast storybook / inked illustration:**
   - Breaks away from the 16 px Tiny-tile grid for this setpiece.
   - Bold ink linework (`#3F2631`), dramatic silhouettes, warm lantern/deck light against a cold, painterly storm sky and churning sea.
   - Because we are no longer bound to strict 16 px pixel-art tiles, **smooth camera rotation and diagonal storm effects look crisp instead of shimmering**.
2. **Danger & panic on deck (not Lovecraftian horror):**
   - The crew is visibly panicking — bracing against the rail, hauling ropes, shouting warnings, reacting to swells and Demons — while Jonah is the one who has to step up and deal with the crisis.
   - Sailors remain **protected Innocents** (never combat targets), but they feel alive and endangered.
3. **Rocking ship — Visual roll + subtle physical "list" nudge:**
   - Local ship geometry and collision stay flat so jumping, climbing, and hitboxes remain rock-solid.
   - `Camera2D` rolls smoothly (`±4°` to `±7°` scaled by `storm_intensity`) on a slow ocean swell, while the far-sea horizon and storm sky counter-roll and heave behind the ship.
   - At peak swells, a subtle horizontal "list" impulse nudges Jonah down-slope (strong enough to *feel* the deck tilting underfoot, gentle enough never to break platforming or push Jonah into unfair hits).
4. **Full swashbuckling ship layout:**
   - **Main deck:** where the Captain and sailors brace and panic; primary ground-level fighting space.
   - **Raised quarterdeck (stern, left) & forecastle (bow, right):** natural elevation, stairs/ramps, and dramatic sightlines.
   - **Climbable central mast, ratlines (rope ladders), yardarms, and crow's nest:** Jonah can climb up into the rigging, fight Demons perched/swooping along the yardarms, and drop back down onto the deck.
5. **Immersive, stylized storm (not photorealistic):**
   - Wind-swept diagonal rain sheets, periodic wave spray bursting over the bow rail, billowing/tattered storm sails, and dramatic sky-band lightning — always keeping the immediate combat silhouettes readable.

---

## 2. Value structure & palette

- **Cold, dark sky & churning sea** (`#132638`, `#1D3B53`, `#264B66`, `#88B5C3`, `#E0F9FE`) vs. **warm, lantern-lit timber deck & rigging** (`#E0C4A2`, `#C77857`, `#83553E`, warm lantern gold `#FDBE53`).
- **Ink linework (`#3F2631`)** anchors every actor, mast, rail, and foreground prop so silhouettes stay unmistakable even during peak rain and camera roll.
- **Demons** carry the only saturated supernatural purple (`#9B4CA3`) plus bright gold warning telegraphs (`#FDBE53`), so they pop immediately on both the deck and the high rigging.
- **Safety rules kept:** no strobing (lightning ≤ 1 event per 4 s, ≤ 20% sky-band brighten, never over HUD), HUD stays level and unrotated above everything.

---

## 3. Intensity script across the storm

One `storm_intensity` value (`0.0` → `1.0`), driven by beat and wave state, scales camera roll angle, list nudge strength, rain density, wave spray frequency, sea heave, and lightning cadence.

| Beat | Intensity | Camera roll | List nudge | Atmosphere & crew |
| --- | ---: | --- | --- | --- |
| Framing (CP0) | 0.25 | ±2.5° | Off | Heavy overcast, wind picking up, crew bracing. |
| Wave 1 (2 Demons) | 0.45 | ±4.0° | Light | Steady diagonal rain; Demons enter on deck & low rail. |
| Rescue (CP1) | 0.30 | ±2.0° | Off | Brief lull; lantern/rail catches light as Jonah saves a sailor. |
| Wave 2 (3 Demons) | 0.75 | ±5.5° | Medium | Bow spray erupts; Demons begin using the yardarms/rigging. |
| Wave 3 (4 Demons) | 1.00 | ±7.0° | Peak | Darkest sky, lightning at 4 s limit, full-ship swashbuckling scramble. |
| Overboard hold & peak | 1.00 | Holds tilt | Off | One sky-band brighten (≤ 20%), crew frozen in panic. |
| Throw & water fade | release | Levels out | Off | Jonah goes over the rail into `#1D3B53` sea (non-gory, cut at sea). |

---

## 4. Workstreams (prototype-first order)

Because this is a bold style and feel shift ("maybe it will work, maybe it won't, no way to know until we try"), we front-load a **playable feel spike** before investing in full art polish.

1. **Feel spike — Rocking ship + vertical rigging greybox:**
   - Build the multi-level ship layout (main deck, quarterdeck, forecastle, climbable mast/ratlines, yardarm platforms) and wire `Camera2D` roll + counter-rolling horizon + subtle list nudge.
   - Playtest immediately to verify that rocking + climbing + fighting in the rigging *feels* thrilling and fair.
2. **Storybook / inked visual prototype & screenshot harness:**
   - Establish the inked/painterly look on one vertical slice of the ship (sky, churning sea, timber, lantern glow, billowing sail, diagonal rain, bow spray).
   - **Sky + far/near sea plates:** look approved (Tony, 2026-12-12). Integration tracked as `spec-3-x-storm-backdrop-plates.md`. Temporary source package: `storm-backdrop-package/` (delete after art lands in `art/backdrops/storm/`).
   - Remaining WS2 slice: timber, lantern glow, billowing sail, diagonal rain, bow spray (deck/rigging already procedural).
   - Add a windowed screenshot harness that captures 1 PNG per beat so we review real frames.
3. **Panicking crew & actor silhouettes:**
   - Upgrade Jonah, the Captain, and the sailors to match the storybook/inked style (replacing the square `InkOutline` boxes).
   - Add panic/bracing animations and reactions to swells/waves so the deck feels alive with urgency.
4. **Swashbuckling Demon staging & combat readability:**
   - Allow Demons to patrol/perch across deck levels and yardarms while keeping the 0.6–0.8 s gold warning ring, 1/2/2 HP pips, 1.5-tile swing arc, and banish puff crisp during camera roll.
5. **Storm UI skin (level, unrotated):**
   - Storybook paper card for storm dialogue (`StormDialogueLayer`), styled 8-HP hearts with restore-grace gold outline, and wave indicator.
6. **Overboard climax staging:**
   - Choreograph the peak swell, single sky brighten, throw off the bow/rail, and fade to `#1D3B53` sea (non-gory, atomic fish-entry save).
7. **Verification & playtest:**
   - Screenshot review per beat, contrast check, 8-HP unupgraded full-run playtest, and green headless test suite.

---

## 5. Done means

- The rocking ship + rigging climb feel spike is playtested and confirmed fun/readable by johnh.
- The screenshot harness produces one PNG per beat, and johnh approves the storybook/inked look.
- The deck conveys genuine panic and danger (bracing crew, bow spray, diagonal rain, pitching horizon) without obscuring combat telegraphs.
- Jonah can climb the mast/ratlines and fight Demons on both the deck and the yardarms.
- All Epic 3 rules and the headless test suite remain green.

---

## 6. Change log

- **v0.1 (2026-12-11):** First draft (16 px baseline, flat deck, corpus findings).
- **v0.2 (2026-12-11):** Pivoted per johnh's creative direction to a deliberate art-style shift (high-contrast storybook / inked illustration), rocking ship (camera roll + subtle list nudge), full swashbuckling vertical layout (quarterdeck, forecastle, climbable mast/ratlines/yardarms), and prototype-first feel spike.
- **v0.3 (2026-12-11, workstream 1 spike built, branch `feat/storm-setpiece-feel-spike`):**
  - Rocking: `Camera2D` rolls on a 5.5 s swell, scaled by storm intensity (peak ±7°). The sea and sky counter-roll at 1.3× the camera's angle, so the horizon tilts opposite the deck. Intensity follows the wave beats (`storm_ship_motion.gd`). The climax holds the tilt through the hold and peak, then levels out for the throw.
  - List nudge: a steep lean pushes Jonah sideways at up to 36 px/s, fading in and out with the lean.
  - Vertical layout: quarterdeck (left, one-way platform, 36 px up, within jump apex), yardarm (top y 158), crow's nest (top y 70), and a climbable mast ladder (`MastLadder`) from the deck to the crow's nest. Jonah climbs with up/down, passes through the one-way platforms while climbing, and lets go by stepping sideways or jumping. Drop-through on down-press.
  - **Forecastle (bow, right):** one-way platform at x 800–848, top y 252, same build as the quarterdeck. Wave 3 spawns moved off the bow to x 552/624/696/768 (was 576/656/736/816), so no Demon stands under it. Test guards the clearance.
  - Demons do not yet perch on the rigging (workstream 4).
  - Verified headless only: 224 passing, including a physics test that climbs the mast and lands on the crow's nest. Feel (roll amplitude, nudge strength, climb speed, platform placement) still needs in-engine playtesting.
- **v0.4 (2026-12-12, visual deck counter-roll):** Lowest-impact rock refinement. Camera peak roll eased to ±4°. Painted `DeckVisual` + `BelowDeck` counter-roll opposite the camera (`DECK_COUNTER_RATIO` 0.55) about the midship pivot, so the deck-vs-horizon split reads harder while absolute camera motion stays mild. Collision, actors, and platforms stay flat. List nudge still Jonah-only (broader cargo/crew nudge and climb-facing fix still queued).
- **v0.5 (2026-12-12, feet follow painted deck):** Actor sprites (`Visual`, ink placeholders, warning ring) get a local offset from `surface_follow_offset` so feet track the tilting planks. Physics bodies stay on the flat floor — fixes apex clipping without rotating collision.
- **v0.6 (2026-12-12, outlines off + list follows deck):** Removed the temporary black `InkOutline`/`Hat` boxes from the storm deck cast (they read as frames against the sea). List nudge now pushes opposite the camera roll so it slides downhill on the painted deck, not with the horizon.
- **v0.7 (2026-12-12, list nudge for everything loose):** Same downhill `list_push` as Jonah now reaches protected crew, storm Demons, and any `storm_loose` props (plain Node2Ds translate; bodies with `list_push` drive themselves). Storm actors get world `collision_mask` so walls/floor stop the slide; arena targets stay mask 0. Locked dialogue pages and climax still hold footing. Cargo chaos (more sliding crates/barrels) still queued.
- **v0.8 (2026-12-12, cargo chaos):** Thirteen live `storm_loose` crates/barrels slide with the list and collide on the flat deck (`storm_loose_cargo.gd`). Painted edge cargo removed from `DeckVisual` (rope coil stays nailed down). Layout keeps clear of Demon `spawn_x` and the mast ladder; barrels get a light visual roll while sliding.
- **v0.9 (2026-12-12, cargo friction + convoy):** Cargo-only feel model: barrels outrun Jonah (`2.5×` list push), crates `0.25×` and only after `|push| ≥ 14`. Contacting pieces share the slowest rate while nudge sign holds (wall pin = 0 stops the group); sign flip returns each to native rate. Actors keep the shared Jonah nudge but collide with cargo (no clip-through).
- **v0.10 (2026-12-12, DK rolling barrels):** Barrels spawn tipped — end-on circular lid with ink X (`storm_barrel_face.gd`), circle collider, rotation synced to travel distance. Procedural stand-in until storybook barrel art exists; crates stay upright boxes.
- **v0.11 (2026-12-12, convoy peel on reverse):** List-nudge sign flip breaks cargo couples: peeling pairs use native rates and temporary collision exceptions until they no longer touch, then may re-couple on a fresh hit. Wall pins ignore other `storm_loose` so crate jams stay convoy logic.
- **v0.12 (2026-12-12, barrel inertia coast):** Barrels ease toward convoy target with fast accel / slow decel (`320` / `28` px/s²) so they keep rolling after the list softens; crates still snap. Wall contact kills coast.
- **v0.13 (2026-12-12, painted sky + far-sea plates):** WS2 sky/sea art delivered and look approved by Tony: 1264×560 storybook/inked plates in the storm palette + ink (sky base, clouds, lightning-lit clouds, far sea, near sea), registered at world (−200, −120), horizon y 190, X-tileable. Bleed covers ±4° roll with ≥ 50 px margin (32 px at ±7°). Cloud flash rides existing lightning, capped so the sky-band brighten stays ≤ 20 %. Settled for integration: retire `SeaSilhouettes`; scroll speeds scale with `storm_intensity`; ink lightning bolts are a follow-up art pass; start from live ±1 px sea bob; prefer layered plates first (flattened optional by feel); default `Clouds`/`CloudsFlash` into `BACKDROP_SKY_NODES` (playtest may fold under parent). Intensity-tinted sky variants deferred. Integration pending as `spec-3-x-storm-backdrop-plates`. Package (temporary): `storm-backdrop-package/` — delete once plates live under `art/backdrops/storm/`. Handoff: `HANDOFF-ux-storm-backdrop-plates.md`.
