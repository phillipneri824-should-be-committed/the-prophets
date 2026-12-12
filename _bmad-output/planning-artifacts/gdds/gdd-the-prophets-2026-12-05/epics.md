# The Prophets — Development Epics

## Recommended Sequence

Each epic ends in a playable milestone. Foundations precede Campaign content, but the player experience is proven early.

## Pre-Production Dependencies

Before Epic 2 locks Jonah content, produce a blocking package with this exact checklist: beat script, character arcs, dialogue IDs, all Reply Memory effects, scene staging, convergence points, lore/provenance, canon/adaptation classification, approver, approval criteria, artifact path, owner, status, and sign-off. Recommended workflow: `gds-create-narrative`.

Also produce a blocking 32px Production Package before broad asset creation: golden set, transition families, pivots/bounds, mutation rules, provenance/license metadata, palette/silhouette locks, approval criteria, artifact path, owner, status, and sign-off.

**Narrative Package:** path `_bmad-output/planning-artifacts/narratives/narrative-the-prophets-2026-12-05/`; owner/approver Tony DaWundaful; status **approved** 2026-12-08.

**32px Production Package:** path `_bmad-output/planning-artifacts/art-production/the-prophets-32px/`; owner/approver Tony DaWundaful; status **golden-signed-off** 2026-12-08 (palette confirmed; Jonah sheet, sheep, full terrain including mountain/hill + coast/road, architecture pool, campfire prop signed off; `assets/manifest.json` family policies `locked`). Broad library generation may proceed under locked family rules; Epic 2 may consume signed-off goldens.

## Epic 1 — Playable 32px Foundation

**Goal:** Prove the new art scale, controls, combat readability, camera, save, and recovery before carrying legacy prototype values forward.

**In scope:**

- Godot project shell and Windows keyboard input.
- 32px actor/terrain readability in top-down and side-scroll test spaces, including stable anchors/contact points and three readable terrain variants.
- Walk, jump, interact, attack, pause, and map actions.
- 8 HP baseline, 1.5-second post-hit protection, and Checkpoint recovery.
- Named save slot, safe autosave, Continue, and corrupted-slot-safe handling.
- Create, name, select, delete, and identify five Named Save Slots.
- Shipped Campaign Selector: Jonah playable, future Campaign capacity visible, unimplemented prophets not selectable.
- Synthetic Campaign select/start/save/resume/complete fixture.
- Safe-boundary save-state matrix, schema/world-layout migration, and close/quit behavior.
- Puzzle/hint interaction foundation and local reset behavior.
- Map pause/restriction behavior and whole-map guidance test.
- Innocent harmless-reaction test and safe Demon defeat/animation test.
- Trophy/reward persistence foundation, protected key-item capacity, and no-reward baseline viability.

**Out of scope:** Jonah production content, final map/story scripting, optional progression, voice, gamepad, web, and mobile.

**Dependencies:** None.

**Playable deliverable:** Start a synthetic Campaign, move in both planes, attack a Demon test target, fail, Continue, and complete the fixture.

## Epic 2 — Gath-hepher Proving Hub

**Goal:** Deliver the first complete player journey and establish tone, guidance, and Reply Memory.

**In scope:**

- Compact Gath-hepher town and landmarks.
- Neighbor scene, in-world call, and two tone replies.
- Skyward balloon/light call cue without a physical God figure.
- Active Gate and Narrative Charge guidance.
- Under-one-minute optional animal rescue.
- Departure toward Joppa and Chapter-clear save.
- Whole-map, Site entry, and fallback Site behavior.
- Later neighbor line responds to the initial Reply Memory without changing route.
- Dialogue speaker bubbles, E confirm, farewell path, pause freeze, and safe viewport placement.
- Artifacts and optional rewards stay below the two-per-chapter ceiling.

**Out of scope:** Multi-step town Side Quest and additional prophet Campaigns.

**Dependencies:** Epic 1.

**Playable deliverable:** A child starts Jonah, completes or skips the animal interaction, receives the call, and departs toward Joppa through the five-minute direct route.

## Epic 3 — Jonah's Storm

**Goal:** Validate light-combat feel and produce the first major action set piece.

**In scope:**

- Joppa boarding scene.
- Shifting-deck storm framing.
- Three waves containing 2, then 3, then 4 active Demons.
- Forgiving 0.20/0.18/0.22 attack timing and visible enemy HP tiers.
- Rescue/action interlude, phase Checkpoints, and ship safety.
- Jonah-overboard climax.
- Story, sailors, and Jonah being thrown overboard remain the dramatic center; this event is forced and waves support the beat rather than replace it.
- The Lord sends the storm; Demons are gameplay manifestations within it, not its stated cause.

**Out of scope:** RPG combat, combos, loot, required upgrades, or persistent farming.

**Dependencies:** Epic 1 combat/recovery and Epic 2 Chapter state.

**Playable deliverable:** Complete the 6–8 minute storm, recover after failure if needed, and transition safely into the great fish.

## Epic 4 — Great-Fish Route

**Goal:** Create a short, non-horror puzzle chapter.

**In scope:**

- Great-fish interior traversal and visual identity.
- Two local luminous-current/structure puzzles.
- A concise prayer/reflection and recommissioning beat before escape.
- Three-step hint escalation.
- One playful environmental twist.
- Safe boundaries before the first puzzle and at escape.

**Out of scope:** Horror, body horror, gore, or maze-scale backtracking.

**Dependencies:** Epic 1 puzzle/input/save systems and Epic 3 handoff.

**Playable deliverable:** Complete the 4–6 minute route, request hints if needed, and escape into the road state.

## Epic 5 — Guided Road to Nineveh

**Goal:** Prove the pilgrimage, geography familiarity, and optional-content rhythm.

**In scope:**

- Five-to-seven-minute direct road.
- Persistent arrow/map/point guidance and all required Site names, region labels, legend, and no-fast-travel behavior.
- Optional Demon encounters.
- Optional passive geography/story discoveries.
- Enterable registered Sites and safe fallback content.
- Bidirectional entry/exit tests from every Site transition.
- Gath-hepher/Joppa/Jerusalem/Tyre/Sidon/Damascus/Samaria/Bethel/Jericho/Hebron/Beersheba/Gaza/Memphis/Nineveh/Babylon registry.
- "Toward Tarshish" as a sea-edge label, not a Site.
- Authored route spine with bounded local encounter/variation changes, preserving the same story outcome.
- Optional trophy/cosmetic discovery and capped convenience rewards.

**Out of scope:** Fast travel, required detour, open-world progression, or resource loop.

**Dependencies:** Epic 1 map/travel, Epic 2 Active Gate, and Epic 4 escape state.

**Playable deliverable:** Follow the road or take an optional detour and reach Nineveh without losing the route.

## Epic 6 — Nineveh Finale

**Goal:** Finish the Campaign with a required good deed, Jonah's action, and a recognizable conclusion.

**In scope:**

- Nineveh Site and short city beat.
- Two rescue beats during a supernatural disruption.
- Each beat protects 1–2 residents and restores safely to that beat's Checkpoint on failure.
- Demons as targets and residents as protected Innocents.
- Jonah's public action.
- Jonah delivers the warning/call to Nineveh.
- The rescue is classified as an approved adaptation, separate from Nineveh's canonical repentance and God's mercy.
- Final repentance/relenting reaction, Campaign completion, and Safe Resume Point.
- Jonah's 2–3 minute post-city Story Scene: reaction, plant, worm, and God's mercy lesson.

**Out of scope:** Moral scoring, long epilogue, and doctrine-changing alternatives.

**Dependencies:** Epic 5 arrival, Epic 3 combat, Epic 1 save, and approved narrative script.

**Playable deliverable:** Enter Nineveh, perform the rescue, complete Jonah's action, and save the final state.

## Epic 7 — Playtest and Product Polish

**Goal:** Meet technical, child-playtest, content, and parent-trust gates.

**In scope:**

- 60 FPS integrated-laptop loop and load budgets.
- Accessibility/readability pass.
- Accessibility checks for non-color guidance, text contrast/size, supported viewport, every control's discoverability, and non-rapid dialogue/story timing.
- Five-child playtest and rubric.
- Repeated save/Continue/failure testing.
- Music, burble SFX, and story-provenance review.
- Catholic-doctrine and historical-plausibility review.
- Five-caregiver content review for age appropriateness and Catholic-doctrine compatibility.
- Golden-asset, mutation-family, metadata, tile-transition, provenance, and license release checks.

**Out of scope:** Starting the second prophet Campaign or shipping web/mobile/gamepad/voice variants.

**Dependencies:** Epics 1–6.

**Playable deliverable:** A release-candidate Jonah build that meets the PRD and GDD gates.

## Story and Acceptance Breakdown

### Epic 1 Stories

#### E1-S01 — Control and visual foundation

- **E1-S01-AC01:** Given the standard 1080p laptop target, when the player moves, jumps, attacks, interacts, pauses, and opens the map in both planes, then the mixed loop sustains 60 FPS and controls remain discoverable.
- **E1-S01-AC02:** Given 32px terrain and actors, when the player crosses tile transitions and scene boundaries, then silhouettes, anchors, feet collision, and interaction contact remain visually stable.

#### E1-S02 — Safe save and title flow

- **E1-S02-AC01:** Given an empty title flow, when the player creates and names up to five slots, then each slot can be identified, selected, deleted, or continued without overwriting another.
- **E1-S02-AC02:** Given a safe save and close, when the game restarts and Continue is chosen, then playable control returns without partial dialogue/menu/scene state.
- **E1-S02-AC03:** Given a completed or unreadable slot, when Continue or recovery is chosen, then the UI preserves other slots and routes only to a valid state.
- **E1-S02-AC04:** Given a completed bidirectional Site transition, when autosave and Continue occur, then the player restores on the correct entry side with durable progress intact.

#### E1-S03 — Combat, target safety, and puzzle foundation

- **E1-S03-AC01:** Given an Innocent and a Demon test target, when attacked, then the Innocent reacts harmlessly without damage while the Demon loses visible HP and defeats safely.
- **E1-S03-AC02:** Given a baseline 8-HP player at a Checkpoint, when a harmful hit occurs, then 1 HP is removed, 1.5s protection begins, and failure restores the declared Checkpoint state.
- **E1-S03-AC03:** Given a local test puzzle, when the player makes no progress for 30/60/90 seconds or requests help, then clues escalate from contextual to direct without penalty and a reset restores only local puzzle state.

#### E1-S04 — Synthetic Campaign, migration, and shared-state proof

- **E1-S04-AC01:** Given a synthetic Campaign, when it is selected, started, saved, resumed, and completed, then common title, control, save, and gate flows require no Campaign-specific rewrite.
- **E1-S04-AC02:** Given a safe legacy schema/layout fixture, when opened, then migration or Site re-homing succeeds without deleting another slot.
- **E1-S04-AC03:** Given a sixth-save attempt or map-open attempt in an unsafe state, then the player receives a safe prompt and no slot, scene, or dialogue state is overwritten or broken.
- **E1-S04-AC04:** Given a full optional-reward bag, when a required key item is acquired, then protected key-item capacity prevents the bag from blocking Campaign progress.
- **E1-S04-AC05:** Given a Checkpoint failure after a durable item, flag, reply, or reward is earned, when local state restores, then only transient challenge state rolls back and the durable progress survives.

### Epic 2 Stories

#### E2-S01 — Gath-hepher call

- **E2-S01-AC01:** Given a new Jonah Campaign, when the child follows normal guidance, then the neighbor, call, two replies, and Joppa departure complete in about five minutes.
- **E2-S01-AC02:** Given the call scene, when the skyward cue appears and dialogue is paused or advanced, then no physical God figure is shown and no held key advances more than one step.

#### E2-S02 — Optional aid and remembered reply

- **E2-S02-AC01:** Given the animal interaction, when it is completed or ignored, then the child loses no route, story, or objective access.
- **E2-S02-AC02:** Given either initial reply, when the player later meets the neighbor again, then the line reflects Reply Memory without changing the route or outcome.

#### E2-S03 — Departure and map

- **E2-S03-AC01:** Given the completed call, when the player follows the Active Gate toward Joppa, then Chapter clear saves and the next state is boarding, not completed arrival.
- **E2-S03-AC02:** Given a map-open attempt during dialogue, pause, top-down interaction, or active unsafe adventure state, then the map remains unavailable without state loss.

#### E2-S04 — Town fallback and reward boundary

- **E2-S04-AC01:** Given Gath-hepher or another Town/Site hub, when whole-map is requested, then local guidance remains available but the whole map does not open.
- **E2-S04-AC02:** Given an authored or fallback Site, when it is entered and exited from either direction, then its name, safe exit, marker-side return, and chapter state remain valid.
- **E2-S04-AC03:** Given all optional rewards in the chapter, then no more than two trophies/cosmetics exist and none is required.

### Epic 3 Stories

#### E3-S01 — Boarding and storm staging

- **E3-S01-AC01:** Given the Joppa boarding state, when the scene begins, then sailors are visibly protected Innocents and the storm is described as sent by the Lord.
- **E3-S01-AC02:** Given Demon manifestations, when combat begins, then Demons are not credited with causing the storm.

#### E3-S02 — Three-wave encounter

- **E3-S02-AC01:** Given the ship arena, when the storm advances, then three waves contain 2, 3, and 4 active Demons with phase Checkpoints.
- **E3-S02-AC02:** Given an 8-HP unupgraded player, when the required storm is attempted, then it can be cleared without optional upgrades or mandatory farming.
- **E3-S02-AC03:** Given player failure, when a Checkpoint restores, then sailors, wave state, HP, and meaningful story progress match the declared phase.

#### E3-S03 — Overboard transition

- **E3-S03-AC01:** Given the final storm beat, when its required conditions are met, then Jonah is thrown overboard as a forced story event with no player choice.
- **E3-S03-AC02:** Given the overboard transition, when the fish state opens, then Continue resolves at the fish boundary rather than mid-transition.

#### E3-S04 — Combat cadence and bounded variation

- **E3-S04-AC01:** Given the 0.20/0.18/0.22 attack cycle, a 1.5-tile player reach, and a Demon warning/attack cadence, then the unupgraded player can recognize and respond to each threat.
- **E3-S04-AC02:** Given repeated storm runs, local route dressing and encounter arrangement may vary, but required wave outcomes, Checkpoints, narrative state, and safe boundaries remain stable.

#### E3-S05 — Demon acquire and close hunt

- **E3-S05-AC01:** Given an attacks-enabled Demon outside soft-awareness range, when the player remains outside that range, then the Demon does not hunt or begin a telegraph.
- **E3-S05-AC02:** Given an attacks-enabled Demon that acquires the player, when the player is beyond Commit range, then the Demon closes using walkable grounded routing around props and short gaps rather than standing still as a punching bag.
- **E3-S05-AC03:** Given soft-awareness and close-aggression tuning dials, when playtest values change within the authored bands, then hunt behavior updates without rewriting wave counts, Checkpoints, or Innocent safety.

#### E3-S06 — Demon behavior cadence loop

- **E3-S06-AC01:** Given an attacks-enabled Demon, when combat runs, then it follows Acquire → Close → Telegraph → Commit → Recover rather than telegraphing from permanent idle stance.
- **E3-S06-AC02:** Given Close has reached Commit range, when the Demon attacks, then existing warning (0.6–0.8 s) and common-Demon Commit/Recover cadence still apply, and the gold warning ring remains readable while moving or planted for Commit.
- **E3-S06-AC03:** Given headless behavior tests, when the suite runs, then cadence phase transitions, soft-awareness gating, and no-hunt-outside-awareness are covered without requiring jump/climb/fly type abilities.

### Epic 4 Stories

#### E4-S01 — First fish puzzle

- **E4-S01-AC01:** Given the first interior route, when the player redirects one luminous current, then the taught solution can complete in 1–2 minutes without backtracking through a maze.
- **E4-S01-AC02:** Given no progress, when hints are requested, then the approved 30/60/90-second escalation applies.

#### E4-S02 — Combined route and fair reset

- **E4-S02-AC01:** Given the second interior route, when the player combines two learned interactions, then at least two valid local solution orders work.
- **E4-S02-AC02:** Given a puzzle reset, when the player retries, then only that local puzzle resets and inventory/dialogue state remains.

#### E4-S03 — Prayer and escape

- **E4-S03-AC01:** Given both puzzles completed, when Jonah's prayer/reflection beat begins, then the player can advance at a controlled pace and the recommissioning is concise.
- **E4-S03-AC02:** Given the escape trigger, when Jonah leaves the fish, then the 4–6 minute chapter saves a Safe Resume Point on the coast route.

#### E4-S04 — Fish variation and environmental beat

- **E4-S04-AC01:** Given the two puzzles, when local traversal dressing varies, then the two learned solutions, hint ladder, and safe escape state remain valid.
- **E4-S04-AC02:** Given the playful environmental twist, then it cannot block the prayer/reflection, recommissioning, or escape.

### Epic 5 Stories

#### E5-S01 — Direct guided route

- **E5-S01-AC01:** Given the coast state, when the player follows the Active Gate without detours, then arrival in Nineveh takes 5–7 minutes.
- **E5-S01-AC02:** Given route movement, when the player looks for guidance, then a persistent arrow/map/point, Site names, region labels, and a legend identify the route without color alone.
- **E5-S01-AC03:** Given the world and map presentation, then the Mediterranean, Nile, Jordan, Dead Sea, major regional ranges/deserts, Mesopotamian rivers, Persian Gulf, and Toward Tarshish sea context are represented as appropriate geographic context.

#### E5-S02 — Optional encounter and passive lore

- **E5-S02-AC01:** Given an optional Demon or lore discovery, when ignored, then the direct route and required Campaign state remain unchanged.
- **E5-S02-AC02:** Given a completed optional reward, then its effect respects chapter reward and 15%/20% upgrade caps and cannot become required.

#### E5-S03 — Enterable Site graph

- **E5-S03-AC01:** Given every registered Site, when entered and exited from either travel direction, then it returns to the correct map-side position without dead ending.
- **E5-S03-AC02:** Given an un-authored fallback Site, when entered, then it displays its name, safe walkable exit, and valid return marker.

### Epic 6 Stories

#### E6-S01 — Nineveh rescue adaptation

- **E6-S01-AC01:** Given the supernatural city disruption, when two rescue beats are completed, then 2–4 residents are protected without damage, moral scoring, or treating them as targets.
- **E6-S01-AC02:** Given rescue failure, when the Checkpoint restores, then that beat and its residents reset safely without restarting the city entry.

#### E6-S02 — Warning and canonical response

- **E6-S02-AC01:** Given the completed rescue, when Jonah performs the required public action, then he delivers the warning/call to Nineveh.
- **E6-S02-AC02:** Given the city response, when the scene resolves, then Nineveh's repentance and God's relenting of judgment are visibly recognizable, with the rescue identified as an adaptation.

#### E6-S03 — Mercy coda and Campaign completion

- **E6-S03-AC01:** Given the compact 2–3 minute coda, when Jonah sees the plant, its worm-caused loss, and God's closing question/mercy lesson, then the scene remains readable and non-horror.
- **E6-S03-AC02:** Given the end of the coda, when Campaign complete is recorded, then it saves at a stable final Safe Resume Point.
- **E6-S03-AC03:** Given Continue from a completed slot, when selected, then the final replay or Campaign Selector is offered without reopening a partial finale.

### Epic 7 Stories

#### E7-S01 — Technical gate

- **E7-S01-AC01:** Given the integrated-graphics 8 GB reference floor, when a 10-minute mixed loop runs at 1080p, then the game sustains 60 FPS without a crash or unsafe state.
- **E7-S01-AC02:** Given cold launch and ordinary transitions, then launch completes under 10 seconds and Site/Chapter/map returns under 2 seconds.

#### E7-S02 — Child playtest gate

- **E7-S02-AC01:** Given five target-age uncoached sessions, then all PRD 4/5 and 5/5 engagement, comprehension, recovery, and distinction thresholds meet pass criteria.
- **E7-S02-AC02:** Given the five-caregiver review, then 5/5 corroborate age appropriateness and no content contrary to Catholic teaching.

#### E7-S03 — Content and accessibility release gate

- **E7-S03-AC01:** Given all required text, then it meets target readability, contrast, line-length, pacing, and no-adult-reading-assistance criteria.
- **E7-S03-AC02:** Given final content and production assets, then doctrine/history review, story provenance, asset licenses, golden sets, mutation metadata, and tile-transition checks all have recorded sign-off.

#### E7-S04 — Soak and audio gate

- **E7-S04-AC01:** Given a 30-minute repeated launch/save/Continue/failure soak, then no slot, save, scene, or recovery state corrupts and no unsafe partial state reopens.
- **E7-S04-AC02:** Given all dialogue and required scenes, then text remains readable and nonverbal burble/music cues never mask content or cross prohibited tone boundaries.
