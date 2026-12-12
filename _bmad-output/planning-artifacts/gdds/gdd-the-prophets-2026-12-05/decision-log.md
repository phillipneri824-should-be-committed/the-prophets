# GDD Decision Log: The Prophets

## 2026-12-05 — Bootstrap

### Inputs

- Approved handoff: [next-iteration-seed.md](../../../../docs/next-iteration-seed.md)
- Finalized Game PRD: [prd.md](../../prds/prd-the-prophets-2026-12-05/prd.md)
- PRD technical addendum: [addendum.md](../../prds/prd-the-prophets-2026-12-05/addendum.md)

### Working state

- Intent: Create.
- Primary game type confirmed: Adventure.
- Game-type rationale: story-driven exploration, Sites, dialogue, puzzles, guided travel, and campaign progression define the game; top-down and side-scrolling modes are chapter-level expressions.
- Narrative handoff flag: true. Dedicated narrative design is required before Jonah production content locks.
- Working mode: Facilititative.
- GDD workspace created.

### Major approved constraints carried from inputs

1. Complete Jonah is the initial Proving Campaign.
2. The game is a multi-prophet campaign framework, not Jonah-only.
3. The player enacts the story rather than answers quizzes.
4. Innocents cannot be harmed; only unmistakable supernatural Demons are combat targets.
5. Progress uses generous checkpoints, autosave, and Safe Resume Points.
6. The world is a guided pilgrimage: the Active Gate is clear and optional content cannot obscure it.
7. Launch target is Windows desktop with keyboard.
8. The 32px art contract is approved, but engine and production implementation belong downstream.

### Open design questions

1. Playtest the provisional road-guidance intensity.
2. Select the second prophet Campaign only after Jonah passes the expansion gates.

### 2026-12-05 — Author intent and guardrails

- Primary outcomes, in order: children have fun; parents trust that content is age-appropriate; players gain passive familiarity with Old Testament stories and geography.
- The product is a series of adventures that familiarizes and normalizes biblical stories as shared cultural heritage.
- The game is not a seminar, doctrinal test, or knowledge-based assessment.
- Content must not be blatantly inaccurate or contrary to Catholic doctrine.
- Catholic compatibility is a release content guardrail, not a scored mechanic or separate curriculum.

### 2026-12-05 — Game pillars

The author confirmed these governing pillars:

1. Fun through biblical enactment.
2. Guided place-and-story familiarity.
3. Parent-trusted family play.

### 2026-12-05 — Core-loop intent

- The player should know the next goal and route through familiar adventure-game prompts, conversation, and map guidance.
- The game should not reinvent basic adventure orientation; familiar patterns are preferred.
- Challenge type comes from the prophet narrative rather than a fixed per-chapter feature checklist.
- Strong narrative transitions, such as Jonah being thrown into the sea, should create cliffhangers for the next play beat.
- Creative additions are acceptable where scripture provides sparse gameplay moments, provided they preserve doctrine, tone, and fun.
- Combat, puzzles, and scrolling/platform challenges are available design modes, not quotas.
- The author confirmed the core loop: Orient → Travel/explore → Play the story beat → Receive consequence/cliffhanger → Safe save and next route.

### 2026-12-05 — Movement baseline

- Movement target selected: forgiving/familiar.
- Top-down walk: 3.2 tiles per second.
- Direction response: 0.08 seconds without slippery momentum.
- Side-scroll jump: 3 tiles high, approximately 0.65 seconds air time.
- Coyote time: 6 frames at 60 FPS.
- Jump buffer: 8 frames at 60 FPS.
- Values are vertical-slice tuning targets rather than engine constants.

### 2026-12-05 — Combat and optional progression intent

- Light combat should be a frequent option in narrative action sequences and an occasional, avoidable opportunity in overworld travel.
- Overworld combat must not become compulsory, repetitive farming, or a barrier to the story.
- Optional rewards may include superfluous trophies, cosmetics, and minor player upgrades.
- No reward may be game-defining, game-breaking, required for a story route, or necessary for a standard-effort Campaign completion.
- More advanced or older children may gain extra reasons to take optional challenges; minimum-effort play remains sufficient from beginning to end.
- Attack feel selected: 0.20s startup, 0.18s active hit, 0.22s recovery, 1.5-tile reach.
- Common Demon warnings: 0.6–0.8 seconds.
- Optional upgrade ceiling: one movement/attack bonus may reach 15%; cumulative bonuses may reach 20%.
- Required play is balanced for the unupgraded player.

### 2026-12-05 — Exploration rewards

- Standard exploration detours last 1–3 minutes and provide an immediate local payoff.
- Payoffs may be humor, environmental story, a trophy, cosmetic recognition, a small convenience, or optional combat.
- Detours do not become a required campaign-scale power chain.

### 2026-12-05 — Story agency

- Canonical prophet narratives and outcomes remain fixed in general.
- Local tone choices, detour choices, approach order, and optional danger choices are available.
- Small local branches may be added to make sparse narratives entertaining.
- Any branch reconverges before the next canonical beat and cannot change required doctrine or the main outcome.

### 2026-12-05 — Puzzle fairness

- Puzzles use three-step help escalation.
- Contextual cue at 30 seconds, stronger pointer at 60 seconds, explicit next action at 90 seconds.
- Hints can be requested immediately without waiting or penalty.
- Puzzles do not become scripture, doctrine, reading, or trivia tests.
- Allowed puzzle families: environmental interaction, observation, dialogue deduction, small key-item use, and occasional logic grids.
- Spatial traversal remains a platforming/traversal mechanic, not a required puzzle family.
- Crafting and rescue are not default puzzle families.

### 2026-12-05 — Companion rule

- Companion presence is determined by the prophet narrative.
- Canonical companions appear when the story calls for them even if they are not mechanically necessary.
- Companions may be scene-only or temporarily follow within a bounded chapter.
- Invented companions or non-canonical quests may bolster sparse story only within historical, doctrinal, and tone guardrails.
- Companions do not imply a universal party, relationship, or affection system.

### 2026-12-05 — Inventory scope

- Light persistent bag, maximum 8 items.
- Inventory holds story key items and special rewards only.
- Trophies and cosmetics are separate from usable-item capacity.
- Items may have short examination text but no combinations, crafting, stacks, or loss of required items.

### 2026-12-05 — Environmental storytelling

- Show-first world presentation.
- Architecture, props, sound, NPC behavior, map landmarks, color, and place names carry the main meaning.
- Optional short one-paragraph signs, plaques, notices, or labels are permitted.
- Environmental reading is never required or penalized when skipped.

### 2026-12-05 — Gath-hepher pacing

- Corrected author intent: the first story beat targets about 5 minutes.
- Gath-hepher is a compact opening hub rather than a full town-playtest.
- It supports a very short optional local interaction; a multi-step Side Quest is deferred to a later, established Site.
- The required route to Joppa remains clear throughout.
- Opening optional interaction: help a harmless local animal in under one minute.

### 2026-12-05 — Ship and storm direction

- Primary chapter mechanic: required demonic storm battle on a shifting ship deck.
- Sailors are Innocents.
- The storm changes movement/arena pressure; supernatural enemies are attack targets.
- Jonah being thrown overboard is the required climax and handoff to the great-fish chapter.
- Ship/storm target: 6–8 minutes with 3 short Demon waves, one interlude, and phase checkpoints.

### 2026-12-05 — Great-fish direction

- The fish chapter is a light, non-horror puzzle route.
- The player redirects harmless luminous currents and interior structures to create a path outward.
- Puzzle areas stay local; no maze-like backtracking.
- The required climax is a memorable escape.
- Great-fish target: 4–6 minutes, 2 concise puzzles, one playful twist, safe boundaries before the first puzzle and at escape.

### 2026-12-05 — Road to Nineveh intent

- Keep the prototype's brisk coast-to-Nineveh travel.
- Guidance may use a route arrow, flashing map point, or equivalent persistent HUD cue.
- Optional Demon encounters and passive lore may sit along the route without blocking direct travel.
- Discoverable "trivia" means optional passive facts, not quiz questions.
- Guidance intensity is provisional and may be tightened in playtesting.
- Direct coast-to-Nineveh target: 5–7 minutes, excluding optional detours.

### 2026-12-05 — Nineveh finale

- Required city rescue: guide or protect several residents during a short supernatural disruption.
- Demons are targets; residents remain Innocents.
- The rescue is a story-mandated good deed, not a scored virtue action.
- The rescue precedes Jonah's required public delivery/action.
- The ending uses the recognizable Nineveh reaction and a final Safe Resume Point.
- Nineveh target: 5–7 minutes with 2 concise rescue beats, Jonah's public action, and ending reaction.

### 2026-12-05 — Health model correction

- The author accepted a simple visible HP model.
- LEGO-like readability is the desired reference: child-clear, forgiving, and not an RPG stat system.
- Typical range should remain 5–10 hit points.
- HP boosting can be an optional older-child pursuit, but baseline HP must complete every Campaign.
- HP contract: 8 baseline, 10 optional maximum, 1.5s post-hit protection, full restore at checkpoints and safe boundaries.
- Storm wave density: 2, then 3, then 4 active Demons.
- Enemy HP: common Demons 5, stronger Demons 7, bosses 8–10.
- Player and enemy HP use clear simple UI, not RPG-stat panels.

### 2026-12-05 — Visual direction

- Historical-gentle expressive pixel art.
- Subdued natural palette, material and regional variation, and clear friendly silhouettes.
- Reverent moments may include controlled visual comedy.
- Supernatural accent colors and anatomy are reserved for Demons.

### 2026-12-05 — Audio direction

- Music uses ancient Near Eastern/Middle Eastern-adjacent regional color without claiming literal reconstruction.
- The author is a trained musician and may produce much or all of the score.
- MIDI suggestions are acceptable as composition aids.
- Required dialogue is text-only.
- Nonverbal muted vowel-like burble cues may accompany dialogue; no spoken lines are planned.

### 2026-12-05 — Technical experience targets

- The launch performance target is a standard Windows laptop, not the author's RTX 4080 workstation.
- Acceptance target: 60 FPS at 1920×1080 over a 10-minute mixed loop on integrated-graphics-class hardware with 8 GB RAM.
- Mixed loop includes town, map transition, side-scroll combat, puzzle, failure recovery, and Story Scene return.
- Load targets: cold launch under 10 seconds; ordinary Site/Chapter/map returns under 2 seconds.

### 2026-12-05 — Development epic sequence

Proposed and written to gdd.md/epics.md, pending author confirmation:

1. Playable 32px Foundation
2. Gath-hepher Proving Hub
3. Jonah's Storm
4. Great-Fish Route
5. Guided Road to Nineveh
6. Nineveh Finale
7. Playtest and Product Polish

- Author confirmed this sequence on 2026-12-05.

### 2026-12-05 — Finalization

- Decision-log audit reviewed and approved by the author.
- Seed and PRD reconciliation completed.
- GDD discipline validation completed; only pre-production Narrative and 32px Production package gates remain by design.
- Canonical Jonah ending includes Nineveh repentance, Jonah's plant/worm coda, and God's closing mercy lesson.
- Failure rollback semantics distinguish transient local Checkpoint state from durable earned progress.
- Seven playable epics and numbered Given/When/Then acceptance criteria are complete.
- GDD and epics status: finalized.
- Narrative handoff choice: start `gds-create-narrative` now in a fresh context.

### 2026-12-12 — Demon combat behavior framework (Update)

- Intent: Update existing GDD; Express working mode.
- Change signal: general rules for enemy behavior in combat scenarios (design intent, not engine AI architecture).
- Author decisions:
  1. Demons must move to attack the player; idle punching-bag stance is out.
  2. Aggression is a tuning dial, not a single fixed law.
  3. Soft-awareness range gates when hunting begins.
  4. Basic obstacles = walkable/grounded routing around props and short gaps; jump/climb/fly are type-specific.
  5. Universal cadence: Acquire → Close → Telegraph → Commit → Recover, with type-specific Close/Telegraph/Commit skins.
  6. Attack tells must be clearer and type-fitting; current baseline attack animation is experimental placeholder only.
  7. Rules stay framework-level for a future manifold of Demon types.
  8. This pass is general combat-behavior only — not storm-wave crowding or sailor/ship pressure AI.
- Conflicts checked: no pillar or Light Combat number rewrite; extends existing warn/lunge/HP rules. Soft tension with Epic 3 UX rigging/perch fantasy is resolved by keeping climb/fly type-specific rather than universal.
- Written into `gdd.md` under **Demon Combat Behavior (General Rules)**; deferred notes added for soft-awareness hardening and storm-specific promotion.
- Author review 2026-12-12: approved as a starting experimental framework. Playthrough is the real test; any rule may change from playtesting.
- Discipline spot-check: CONCERNS → autofixed Recover cadence wording and Telegraph readability language; no FAIL issues.
- Update finalized 2026-12-12.
- Broken into Epic 3 stories: **E3-S05** hunt (`3-5-demon-acquire-close-hunt`, ready-for-dev), **E3-S06** cadence loop (`3-6-demon-behavior-cadence-loop`, backlog until 3-5 done).
- Review follow-up 2026-12-12 (plain-language pass): 3-5 owns chase + Commit-range gate; 3-6 owns full loop; Commit range default 2 tiles; soft-awareness default 8 tiles; idle-far-away is OK; live cadence totals may sit outside 1.2–1.6 s until playtest; chase freezes/caps during Telegraph; list_push merges with hunt in one physics pass.
