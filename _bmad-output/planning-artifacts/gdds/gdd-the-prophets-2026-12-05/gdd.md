---
title: The Prophets
game_type: adventure
platforms:
  - Windows desktop
created: 2026-12-05
updated: 2026-12-12
status: finalized
needs_narrative: true
---

# The Prophets — Game Design Document

**Author:** Tony DaWundaful  
**Game Type:** Adventure  
**Target Platform(s):** Windows desktop, keyboard

**Status:** Finalized on 2026-12-05; Demon combat-behavior framework updated 2026-12-12

---

## Executive Summary

### Core Concept

*The Prophets* is a family-friendly 2D adventure series in which children play through Old Testament stories as ordinary game adventures. The intended result is fun, with passive familiarity with the stories, places, and cultural heritage gained through enactment rather than instruction.

### Target Audience

Children approximately 6–12 years old, with parents or caregivers able to observe or play alongside.

### Unique Selling Points

- Playable prophet stories rather than biblical trivia or lesson delivery.
- A connected ancient-world geography experienced through movement and landmarks.
- Parent-assured family content without gore, moral punishment, or doctrine-incompatible framing.
- A multi-campaign structure that supports future prophets without redesign.

---

## Goals and Context

### Project Goals

1. Children want to keep playing because the adventure is fun.
2. Parents trust that play is age-appropriate and avoids content contrary to Catholic teaching.
3. Players gain passive familiarity with the geography, narratives, and shared cultural heritage of the Old Testament world.
4. The experience remains a game, not a seminar or preparation for a knowledge-based test.

### Background and Rationale

This GDD is the canonical game-design artifact for the next clean implementation of *The Prophets*. It builds on the approved handoff seed and the finalized Game PRD.

Story and place familiarity are the intended side effect of play, not a scored learning objective. The game must avoid blatant historical inaccuracy and content contrary to Catholic doctrine while keeping doctrine, trivia, and explanation out of the moment-to-moment play contract.

---

## Core Gameplay

### Game Pillars

These three author-confirmed pillars govern every downstream mechanic.

1. **Fun through biblical enactment** — The player acts out a prophet's adventure through movement, conversation, puzzles, and consequence; the game never turns into a test or seminar.
2. **Guided place-and-story familiarity** — Distinct landmarks, travel, repeated names, and playable beats create passive familiarity with the ancient Near Eastern biblical world.
3. **Parent-trusted family play** — Content, failure, visuals, and moral framing remain age-appropriate, readable, non-gory, and free from punitive or guilt-producing systems.

### Core Gameplay Loop

**Repeatable adventure loop:**

1. **Orient** — The player learns the immediate objective through a short in-world conversation, map prompt, landmark, or Active Gate.
2. **Travel and explore** — The player follows the guided route, with clearly marked optional interactions available but never confused with the main path.
3. **Play the beat** — The player performs a story-appropriate challenge: traversal, puzzle, conversation, rescue, exploration, Demon combat, or a scrolling/platform sequence.
4. **Receive the consequence** — Play resolves into a recognizable story event, cliffhanger, revelation, or location change.
5. **Recover and continue** — The game saves at a safe boundary, presents the next Active Gate, and invites the player into the next cycle.

The challenge and reward do not need to repeat mechanically across prophets. They repeat at the level of adventure rhythm: orientation → play → consequence → new destination.

### Win/Loss Conditions

**Win:** Complete the required story beats of the selected Campaign and reach its recognizable resolution.

**Loss:** Fail a local challenge and return to its nearest intended Checkpoint. Ordinary failure does not erase meaningful progress or end the Campaign.

### Guidance and Story State

- **Active Gate** is the immediate route or transition shown to the player. It activates when the objective or route becomes known and completes when that transition is reached.
- **Narrative Charge** is the prophet's present story obligation, such as reaching and addressing Nineveh. It can point in a different direction from the Active Gate.
- **Reply Memory** stores a personality-colored reply and affects later dialogue only. It cannot remove a required objective, Site, route, or outcome.
- These three states persist across Sites and Safe Resume Points.
- If a required scene cannot resume safely, the player replays from the scene's last safe boundary rather than reconstructing a partial state.

| Term | Design meaning | Save behavior |
|---|---|---|
| Campaign | One playable prophet story | Persistent, independently selectable and completable |
| Chapter | Required narrative segment inside a Campaign | Persistent entry and completion state |
| Site | Named explorable world location | Visit state and local content persist |
| Checkpoint | Local recovery state for failure | Persistent at a declared boundary |
| Safe Resume Point | Stable position from which Continue returns to playable control | Persistent and valid for Continue |
| Safe boundary | Moment with no partial scene, menu, or dialogue action in progress | Written as a save point when applicable |
| Story Scene | Controlled in-world narrative staging | Transient; only safe boundaries persist |
| Innocent | Person or animal outside the combat target set | Position/state follows Site scene rules |
| Demon | Unmistakably supernatural combat target | Encounter state resets at its Checkpoint |
| Chapter-clear save | Safe boundary immediately after a required Chapter ends | Persistent and valid for Continue |

---

## Game Mechanics

### Primary Mechanics

#### Movement

- Top-down walk speed target: **3.2 tiles per second** at the 32px world scale.
- Direction change response target: **0.08 seconds**, without slippery momentum.
- Diagonal movement is normalized to the same distance per second as cardinal movement.
- Side-scroll baseline jump target: **3 tiles high**, approximately **0.65 seconds in the air**.
- Coyote time target: **6 frames at 60 FPS** — the player may jump just after leaving a ledge.
- Jump input buffer target: **8 frames at 60 FPS** — a jump pressed just before landing can trigger on contact.
- Movement values are vertical-slice tuning targets and may be adjusted through child playtesting without changing the readability goal.
- Side-scroll run speed target: **3.2 tiles per second** with the same 0.08s direction response.
- A full-speed jump travels approximately **3 tiles horizontally**.

#### Light Combat

- Combat uses one immediate, readable attack action.
- Story action sequences can use Demon encounters frequently when the narrative beat calls for danger.
- Overworld encounters are optional, avoidable, short, and never required to reach the next Active Gate.
- Defeating an optional enemy can yield trophies, cosmetic recognition, or small upgrades, but never a required key, story item, stat gate, or unmissable resource.
- The minimum required route must remain completable without engaging any optional overworld encounter.
- People and animals are always outside the combat target set.
- Attack feel target: **0.20s startup**, **0.18s active hit window**, **0.22s recovery**, and **1.5 tiles of reach**.
- Common Demon attack warnings target **0.6–0.8 seconds** before impact.
- Any single optional movement or attack upgrade is capped at a **15%** change.
- All optional movement and attack upgrades stack to no more than **20%** above the unupgraded baseline.
- Required level, puzzle, and encounter design assumes the unupgraded player.
- A standard attack removes **1 HP** from a valid target.
- Enemy contact or a standard enemy attack removes **1 HP** from the player.
- A successful player hit causes a short readable stagger but does not add combos.
- A harmful hit gives clear flash feedback and up to 1 tile of knockback.
- A wave ends when its active Demons are defeated, before dialogue or Story Scene staging resumes.
- Common Demons attack no more than once every **1.2–1.6 seconds**, warn for 0.6–0.8 seconds, and cover no more than 2 tiles in one lunge.
- A successful player hit staggers a common Demon for **0.15 seconds**.

#### Demon Combat Behavior (General Rules)

Demons are hunters, not punching bags. A Demon that stands still waiting to be hit is a failed combat beat. These rules are framework-level so many Demon types can share them without freezing the roster to one design.

**Universal cadence.** Every Demon uses this combat cadence. Close, Telegraph, and Commit are type-skinned; Acquire and Recover stay shared:

1. **Acquire** — While active in an encounter, the Demon uses a soft-awareness range. Outside that range it does not hunt (waiting far away before notice is fine). When the player enters the range, the Demon acquires and begins Close. Soft-awareness is authored per type/encounter; **close-aggression** (how quickly and how persistently it closes) is a tuning dial. `[ASSUMPTION: common ground Demons start playtest at 8 tiles soft-awareness inside a 6–10 tile band.]` Soft-awareness must stay ≥ Commit range.
2. **Close** — The Demon moves to a valid attack position. After Acquire, standing still as a permanent combat stance (especially winding up from far away) is not allowed. Provisional **Commit range** for common Demons: **2 tiles** center-to-center (same ballpark as the lunge budget).
3. **Telegraph** — Before Commit, the Demon shows a clear, type-fitting attack tell. Prefer freezing or capping Close speed when Telegraph starts so the tell stays readable. Common Demons keep the Light Combat **0.6–0.8 second** warn window. Current baseline attack animation is experimental placeholder only.
4. **Commit** — The Demon performs its type-specific attack. Common Demons use the Light Combat lunge budget (≤ **2 tiles**) and attack cadence rules. Stronger Demons and bosses may use different Commit shapes, still bound by Innocent safety, non-gory defeat, and readable tells.
5. **Recover** — After Commit, the Demon waits in Recover, then returns to Acquire/Close. The Light Combat **1.2–1.6 second** spacing band is the feel target; live warn+active+cooldown totals may sit slightly outside that band until playtest retunes them. Other types may author different Recover budgets inside the same cadence model. Common-Demon hit stagger (**0.15 seconds**) remains desired; ship when practical without inventing combos.

**Grounded pathing baseline.** In most encounters, Demons use walkable, grounded routing around props and across short gaps to reach the player. Jump, climb, fly, perch, or other traversal tricks are **type-specific abilities**, not the default for every Demon. Arenas may author tighter limits when a chase would break the beat.

**Type openness.** Multiple Demon designs are expected. HP tiers (common **5**, stronger **7**, bosses **8–10**) remain balance bands, not a requirement that every type share one attack shape. New types add Close / Telegraph / Commit skins inside this cadence rather than inventing a separate fairness model.

**Explicitly out of this section.** Storm-wave crowding rules, sailor or ship pressure AI, and encounter-specific choreography stay with their encounter or UX specs until promoted here.

### Controls and Input

| Action | Windows keyboard |
|---|---|
| Move | WASD or arrow keys |
| Interact / advance dialogue | E |
| Select dialogue reply | Up / Down |
| Confirm reply | E |
| Attack | Z or J |
| Jump | Space or Up |
| Map | M |
| Pause | Esc |

Held or repeated input cannot accidentally advance irreversible dialogue steps.

---

## Adventure-Specific Design

### Exploration Mechanics

- World structure: a guided pilgrimage through connected Sites in a compressed ancient Near Eastern map.
- Every registered Site remains enterable; story progress changes Site content rather than access.
- The Active Gate and optional destinations are visually distinct.
- The usual detour is designed for **1–3 minutes** and pays off immediately.
- Local detour rewards include jokes, environmental story, trophies, cosmetic recognition, minor convenience, or optional combat.
- The map or landmark guidance can orient the player, but it cannot fast-travel around the pilgrimage.
- The whole map shows current position, every Site name, Active Gate, legend, and region labels.
- The world remains paused while the map is open.
- The map cannot open during dialogue, paused menus, top-down interaction, or active adventure states where opening would break safety.
- The whole map is unavailable in every Town/Site hub; local guidance and the hub exit remain available instead.
- A fallback Site shows its name, a safe walkable exit, and a return position beside the map marker rather than becoming an error or dead end.

**Jonah world registry:** Gath-hepher, Joppa, Jerusalem, Tyre, Sidon, Damascus, Samaria, Bethel, Jericho, Hebron, Beersheba, Gaza, Memphis, Nineveh, and Babylon. "Toward Tarshish" is a sea-edge map label, not an enterable Site. Required route: Gath-hepher → Joppa → ship/fish sequence → coast → Nineveh. Other registered Sites remain enterable optional places.

### Story Integration

- The canonical prophet narrative and outcome are fixed.
- The player can express tone, choose optional detours, choose local approach order, and decide whether to engage optional danger.
- A Campaign may contain a small converging branch when it improves playability of a sparse story.
- Branches reconverge before the next canonical beat and cannot change required doctrine or the Campaign's main outcome.
- Required Dialogue uses nearby speaker bubbles while the world remains visible.
- A visible farewell or closure action ends optional conversations.
- Pausing freezes dialogue and Story Scene state safely.
- A held key cannot advance more than one irreversible dialogue step.

| Beat | Location | Player action | Choice/memory effect | Exit state |
|---|---|---|---|---|
| Call | Gath-hepher | Explore, meet neighbor, receive call, choose tone | Reply changes a later neighbor line only | Active Gate: depart toward Joppa; Narrative Charge: Nineveh |
| Storm | Joppa/ship | Board, survive storm, protect Innocents, defeat Demons | No route or ending branch | Jonah is thrown overboard |
| Fish | Great fish | Redirect two current puzzles, pray/reflect, receive recommissioning | No required story branch | Escape to the coast |
| Road | Coast/Near East route | Follow the route and optionally investigate | Optional discoveries only | Enter Nineveh |
| Finale | Nineveh | Complete two rescue beats, deliver the warning, then witness Jonah's coda | Tone/local approach only | Nineveh repents; plant/worm lesson and God's mercy close the Campaign |

### Puzzle Systems

- Required puzzles connect to the active story, Site, or physical challenge.
- Puzzles do not test scripture, doctrine, memorized facts, or reading comprehension beyond the displayed scene.
- Allowed puzzle families are environmental interaction, observation, dialogue deduction, small key-item use, and occasional abstract logic grids.
- Crafting is not part of the puzzle vocabulary.
- Rescue may occur as a story or action beat, but it is not a default puzzle category.
- After **30 seconds** of no progress, the game offers a contextual cue.
- After **60 seconds**, the cue becomes a stronger spatial or interaction pointer.
- After **90 seconds**, the hint names the next player action explicitly.
- The player can request each hint immediately without waiting or penalty.
- Fish puzzle 1 teaches current redirection with one obvious solution and a target time of 1–2 minutes before hints.
- Fish puzzle 2 combines two learned interactions, allows at least two valid local solution orders, and targets 2–3 minutes before hints.
- Resetting a puzzle restores only its local state and does not replay dialogue or remove inventory.

### Character Interaction

- Canonical companions appear when required by the prophet story, whether or not they are mechanically necessary.
- A companion can be scene-only, temporarily follow the player, or provide a bounded chapter action depending on that story beat.
- Non-canonical supporting companions or quests may reinforce a sparse narrative only if they do not contradict the story, Catholic doctrine, or historical plausibility.
- Companions do not create party management, affection meters, branching romances, or persistent RPG systems unless a future Campaign explicitly earns it.

### Inventory and Items

- The player has a light persistent bag of **up to 8 items**.
- The bag contains story key items and earned special rewards, not loose crafting materials or commodity stacks.
- Trophies and cosmetic recognition live outside the usable-item capacity.
- Items can be examined for a short child-readable description.
- Item combinations and crafting are not supported.
- Story-critical items cannot be lost, sold, or permanently consumed by an optional action.
- A protected key-item reserve exists inside the 8-item capacity, so an optional reward can never block a required story item.

### Environmental Storytelling

- The world communicates first through architecture, props, silhouettes, repeated place names, color, sound, NPC behavior, dialogue, and map landmarks.
- Optional signs, plaques, notices, and labels may contain one short paragraph.
- Environmental writing never blocks the path, gates a story beat, or requires memorization.
- The player can skip or ignore optional reading without consequence.
- Required dialogue targets at least **16px-equivalent text at 1080p**, **4.5:1 contrast**, and no more than **55 characters per line**.
- Essential dialogue is replayable without adult reading assistance or rapid simultaneous input.

### Inventory and Reward Limits

- Each chapter may contain no more than **2 optional trophies or cosmetic/easter rewards**.
- Each reward is finite and local; no reward farm exists.
- Optional movement/attack upgrades remain capped at 15% per improvement and 20% cumulative.
- Reward state persists in the save and appears in the trophy view.

---

## Progression and Balance

### Player Progression

Primary progression is narrative and geographic: new story beats, Sites, challenges, and understood Jonah actions. Optional progression can provide trophies and capped convenience improvements. No optional power level is required for Campaign completion.

### Difficulty Curve

- Visible HP baseline: **8 HP**.
- Optional maximum: **10 HP**.
- A harmful hit gives **1.5 seconds** of post-hit protection.
- HP restores fully at Checkpoints and Safe Resume Points.
- Required Campaign encounters are balanced for 8 HP and never assume optional HP increases.
- Common Demons: **5 HP**.
- Stronger Demons: **7 HP**.
- Chapter bosses: **8–10 HP**, depending on the set piece.
- Player and enemy HP use simple, clearly denoted UI feedback rather than RPG-stat panels.

### Economy and Resources

No loot, economy, or farming loop is part of the initial design. Optional rewards are local, finite, and superfluous to required progress.

---

## Level Design Framework

### Level Types

- **Town/Site hub:** compact eight-direction exploration, characters, local landmarks, one visible main route, and short optional interactions.
- **Guided overworld:** top-down travel among named Sites with an explicit Active Gate and optional nearby encounters.
- **Story adventure:** bounded side-scrolling, puzzle, rescue, exploration, or combat space.
- **Story Scene:** short in-world staging that returns control at a Safe Resume Point.
- Required side-scrolling spaces use authored story structure plus bounded procedural variation in local route dressing, encounter arrangement, or traversal objects, while preserving required outcomes and safe boundaries.

### Level Progression

#### Gath-hepher — Call and Departure

- Direct-route target: **about 5 minutes** for a first-time child.
- The hub establishes local geography, neighboring characters, the call, Reply Memory, and the route toward Joppa.
- One very short optional local interaction is visible without obscuring the required departure. Larger Side Quests belong in later, more established Sites.
- The opening optional interaction helps a harmless local animal out of a minor nuisance and completes in **under 1 minute**.
- The chapter ends when Jonah leaves Gath-hepher toward Joppa.
- The call is delivered by a skyward balloon/light cue without a physical God figure.
- The neighbor greets Jonah, presents the call context, and later reacts to the player's remembered reply.
- Holding the interact key cannot advance more than one irreversible dialogue step.
- The required scene cannot be skipped; displayed lines may be advanced at a controlled pace.

#### Ship and Storm

- The required chapter is a demonic storm battle on a shifting ship deck.
- The Lord sends the storm. Demons are opportunistic supernatural gameplay manifestations within the tempest and must not be presented as its cause.
- The storm functions as changing traversal and visual pressure while supernatural enemies are the combat targets.
- Sailors remain Innocents; the player may protect them or the ship but cannot treat either as a combat target.
- The chapter climax is Jonah being thrown overboard, creating the transition into the great fish.
- Target duration: **6–8 minutes**.
- Structure: boarding/storm framing, **3 Demon waves containing 2, 3, then 4 active enemies**, one brief action or rescue interlude, and the overboard climax.
- Story and sailor reactions remain the dramatic center; waves support the storm and overboard transition rather than replacing the narrative beat.
- Each major phase has a Checkpoint.

#### The Great Fish

- The chapter is a non-horror light puzzle route inside a clearly alive great fish.
- Before escape, Jonah completes a concise prayer/reflection beat, receives recommissioning, and leaves the fish by the required story outcome.
- The player redirects harmless luminous currents and interior structures to create a path outward.
- Puzzles are local and do not require backtracking through a maze.
- Escape is the required chapter climax.
- Target duration: **4–6 minutes**.
- Structure: **2 concise local puzzles**, one playful environmental twist, and the escape.
- Place a Safe Resume Point before the first puzzle and at the escape boundary.

#### Road to Nineveh

- The direct coast-to-Nineveh route remains brisk and preserves the prototype's low-friction travel feel.
- Active guidance uses a clear route arrow, map marker, flashing point, or equivalent persistent HUD cue.
- Optional Demon encounters and passive geography/story discoveries can sit alongside the route but never obstruct direct travel.
- "Trivia" discoveries are optional facts or observations, not questions or knowledge gates.
- Geographic landmarks include the Mediterranean, Nile, Jordan, Dead Sea, major surrounding ranges and deserts, Mesopotamian rivers, the Persian Gulf, and the sea-edge "Toward Tarshish" context.
- Guidance intensity is provisional and may be made stricter through playtesting.
- Direct-route target: **5–7 minutes**, excluding optional encounters or discoveries.

#### Nineveh

- The city beat includes a required rescue of several residents from a short supernatural disruption.
- The player guides or protects Innocents; Demons remain the only combat targets.
- The rescue is a story-mandated good deed, not a morality score or optional virtue test.
- After the rescue, Jonah completes the public delivery or action required by the call.
- The Campaign ends with the recognizable Nineveh reaction and a final Safe Resume Point.
- Target duration: **5–7 minutes**.
- Structure: **2 concise required rescue beats**, Jonah's public action, and the ending reaction.
- Each rescue beat protects 1–2 residents; failure returns residents and Jonah to that beat's Checkpoint without harm or moral judgment.
- The required public action is Jonah delivering the warning/call to Nineveh.
- The rescue is an explicitly adapted local framing beat; it may stage danger and compassion without replacing the canonical response.
- The canonical ending state is Nineveh's repentance, God's relenting of the announced judgment, and Jonah completing the Campaign.
- A compact non-combat Story Scene then shows Jonah's reaction, the plant's shelter and loss, the worm, and God's closing mercy lesson.
- The coda targets **2–3 minutes**, remains readable without a prompt, and ends in the final Safe Resume Point.

---

## Art and Audio Direction

### Art Style

- Historical-gentle expressive pixel art.
- Subdued natural palette with local material and regional variation.
- Clear friendly silhouettes and high text/interaction contrast.
- Calm, reverent story staging with controlled visual comedy.
- Reserved supernatural accent colors and anatomy for Demons.
- 32px baseline grid remains the player-visible scale contract.
- The [PRD addendum](../../prds/prd-the-prophets-2026-12-05/addendum.md) is a blocking production dependency for golden assets, mutation families, anchors, collision/interaction separation, tile transitions, contact points, palette locks, provenance, and generation metadata.
- Epic 1 must prove an Innocent's harmless reaction and a Demon's safe defeat animation with stable animation contact points.

### Audio and Music

- Music uses an ancient Near Eastern/Middle Eastern-adjacent instrumental palette without claiming literal historical reconstruction.
- Regional leitmotifs, ambient Site identity, comic accents, reverent transitions, and supernatural cues are supported.
- Required dialogue remains text-based.
- Conversation scenes use brief muted vowel-like vocal-burble cues to create character cadence without intelligible speech.
- The project author may produce music directly; MIDI sketches may be used for composition suggestions.

---

## Technical Specifications

### Performance Requirements

- Sustain **60 FPS at 1920×1080** during a 10-minute mixed loop on an integrated-graphics-class Windows laptop with **8 GB RAM**.
- Reference floor: Intel Core i5-8265U-class CPU, UHD 620-class integrated graphics or equivalent, and 8 GB RAM.
- Required loop for measurement: town exploration, map transition, side-scroll combat, puzzle interaction, failure recovery, and Story Scene return.
- Performance requirements target ordinary consumer laptops, not the author's high-end RTX 4080 workstation.
- Cold launch completes in **under 10 seconds**.
- Ordinary Site, Chapter, or map returns complete in **under 2 seconds**.

### Platform-Specific Details

- Launch platform: Windows desktop.
- Launch input: keyboard.
- Godot 4 is the target engine.
- Web, mobile, and gamepad are post-launch portability/accessibility considerations rather than launch requirements.

### Asset Requirements

- 32px core tile and baseline actor frame.
- Select larger assets only when the footprint or story moment earns them.
- Production asset sizes, provenance, metadata, and generation details remain in the PRD addendum.

### Save, Resume, and Failure Semantics

| State | Required behavior |
|---|---|
| Death/failure | Restore nearest Checkpoint: position, HP, local enemies/puzzle, and temporary scene props. Durable earned inventory, story flags, Reply Memory, trophies, and upgrades are overlaid and never rolled back. |
| Continue | Restore a Safe Resume Point in playable control, never mid-dialogue, mid-menu, or a partial scene. |
| Close/quit | Save at the last safe boundary; no partial scene state is reopened. |
| Corrupt/unreadable slot | Show a child-readable message and preserve every other slot. |
| Old schema/layout | Migrate safely or re-home to the nearest Site/Safe Resume Point without deleting other slots. |
| Site transition | Autosave at the completed transition and restore the correct entry side on Continue. |

Saved state includes slot display name, Campaign, prophet, Chapter, current/visited Sites, Safe Resume Point, Checkpoint, position, HP, inventory, Narrative Charge, Active Gate, Reply Memory, story flags, optional upgrades/trophies, schema version, and world-layout version.

Checkpoint snapshots restore local position, HP, active enemies, puzzle arrangements, and temporary scene props. Durable progress—Campaign, Site history, earned inventory, Reply Memory, story flags, trophies, and upgrades—survives ordinary failure and overlays the restored local snapshot. Autosave is required at Chapter clear, Site transition completion, Story Scene boundary, safe close/quit, and explicit Safe Resume Points.

The title flow supports up to **5 Named Save Slots** with create, name, select, delete, New Game, Continue, and clear Campaign identification. No unimplemented future Campaign is selectable.

If the player attempts a sixth slot, the UI prompts selection or deletion and never overwrites a slot silently. Continuing a completed Campaign loads its final Safe Resume Point and offers final-scene replay or Campaign Selector; it cannot reopen a partial finale scene.

---

## Development Epics

| Order | Epic | Playable deliverable |
|---|---|---|
| 1 | Playable 32px Foundation | Move, interact, pause, save, Continue, recover, and display a readable pixel-art actor in top-down and side-scroll test spaces. |
| 2 | Gath-hepher Proving Hub | Complete the five-minute call flow, remembered reply, short animal interaction, and route to Joppa. |
| 3 | Jonah's Storm | Complete ship framing, three Demon waves, Checkpoint recovery, and the overboard climax. |
| 4 | Great-Fish Route | Complete two local current-routing puzzles and the escape sequence. |
| 5 | Guided Road to Nineveh | Follow a five-to-seven-minute route with optional combat and passive discoveries. |
| 6 | Nineveh Finale | Complete two rescue beats, Jonah's warning, the plant/worm mercy coda, Campaign completion, and final save. |
| 7 | Playtest and Product Polish | Meet technical, child playtest, save-recovery, guidance, readability, and content-provenance gates. |

Detailed goals, scope, exclusions, dependencies, and high-level stories are in [epics.md](./epics.md).

Before Epic 2 production begins, complete two blocking packages:

1. **Narrative Package** — same checklist as `epics.md`: beat script, character arcs, dialogue IDs, all Reply Memory effects, scene staging, convergence, lore/provenance, canon/adaptation classification, approver, approval criteria, artifact path, owner, status, and sign-off. Produce through `gds-create-narrative`.
2. **32px Production Package** — golden set, transition families, pivots/bounds, mutation rules, provenance/license metadata, palette/silhouette locks, and approval record. Owner and artifact path are assigned before broad asset production.

Expected Narrative Package path: `_bmad-output/planning-artifacts/narratives/narrative-the-prophets-2026-12-05/`. Owner/approver: Tony DaWundaful. Status: pending; sign-off required before Epic 2.

Expected 32px Production Package path: `_bmad-output/planning-artifacts/art-production/the-prophets-32px/`. Owner/approver: Tony DaWundaful. Status: pending; sign-off required before broad asset production.

---

## Success Metrics

### Technical Metrics

- 60 FPS sustained at the stated Windows laptop target over the measured mixed loop.
- Cold launch under 10 seconds.
- Ordinary Site, Chapter, and map returns under 2 seconds.
- 30 minutes of repeated launch/save/Continue/failure testing without a crash, lost slot, or unsafe partial scene state.

### Gameplay Metrics

- At least 4 of 5 children complete Jonah without adult route/action coaching.
- At least 4 of 5 ask or choose to continue without a leading prompt.
- At least 4 of 5 independently recall at least 3 of 4 major sequences: call/flight, storm, fish, and Nineveh.
- At least 4 of 5 do not describe play as a quiz, test, or sermon.
- 5 of 5 recover from failure and Continue without caregiver repair.
- 5 of 5 distinguish Demons from people and animals.
- The opening Gath-hepher direct route lands near 5 minutes rather than becoming an abandoned hub.
- The required Campaign remains completable with baseline 8 HP and no optional upgrades.
- In a five-caregiver review, 5 of 5 confirm they observed no age-inappropriate content and no content contrary to Catholic teaching; a failure blocks that content from release until reviewed.
- Required text is comprehensible to a typical 8-year-old without adult reading assistance, using short lines, high contrast, and replayable dialogue without rapid-input pressure.

---

## Out of Scope

- A second playable prophet Campaign for MVP.
- Simultaneous Windows, web, and mobile launch.
- Gamepad launch support.
- Full voice acting.
- Trivia questions, doctrinal tests, assessment, or curriculum reporting.
- A loot economy, required crafting, commodity stack economy, or farming loop.
- Party management, relationship meters, romance, or affection systems as a universal feature.
- Required optional combat, Side Quests, trophies, or upgrades.
- Fast travel within the pilgrimage.
- Open-world resource sandbox play.

---

## Assumptions and Dependencies

### Dependencies

- Final story text must use approved public-domain, licensed, or appropriately paraphrased material.
- Story and character treatment must pass Catholic-doctrine and historical-plausibility review before release.
- Final music production depends on the author's composition time and optional MIDI assistance.
- Dedicated Narrative Design is required before Jonah production content locks.
- The PRD remains authoritative for formal requirements and release gates.
- Architecture remains authoritative for Godot structure, save implementation, rendering decisions, and data ownership.

### Deferred Design Decisions

- `[NOTE FOR DESIGNER]` Road-to-Nineveh guidance intensity is provisional; playtesting may require stronger or lighter HUD guidance.
- `[NOTE FOR DESIGNER]` Select the second prophet Campaign only after Jonah passes the expansion gates.
- `[NOTE FOR DESIGNER]` Soft-awareness range and close-aggression dials are playtest-tuned per Demon type; promote hardened defaults only after child playtesting.
- `[NOTE FOR DESIGNER]` Storm-wave crowding, sailor/ship pressure, and type roster skins stay deferred until those encounters need general promotion into this GDD.

### Explicit Author Overrides

- The 5–7 minute coast-to-Nineveh target intentionally supersedes the prototype's shorter travel timing as the current experience goal.
- The 0.20s startup / 0.18s active / 0.22s recovery attack target intentionally supersedes the prototype's single 0.2s calibration.
- Visible 8-HP player, tiered enemy HP, and optional capped HP boosts intentionally supersede the prototype's restraint on visible HP UI.

### Assumptions Index (2026-12-12 Demon behavior Update)

- `[ASSUMPTION: common ground Demons start playtest at 8 tiles soft-awareness inside a 6–10 tile band; Commit range 2 tiles center-to-center.]` — replace with hardened type defaults after playtesting.
- `[ASSUMPTION: live Demon warn+active+cooldown (~1.58–1.78 s) may sit outside the 1.2–1.6 s feel band until playtest retunes.]`
