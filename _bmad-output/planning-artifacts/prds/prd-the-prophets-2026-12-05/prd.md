---
title: The Prophets
created: 2026-12-05
updated: 2026-12-05
---

# PRD: The Prophets

## 0. Document Purpose

This PRD converts the approved decisions in [next-iteration-seed.md](../../../../docs/next-iteration-seed.md) into formal product requirements for the next clean implementation of *The Prophets*. It is intended for the product owner and the downstream UX, architecture, implementation, test, and playtest workflows.

This document builds on the seed without duplicating its low-level implementation guidance. Functional requirements describe player and system capabilities. Engine, asset-production, and technical-design details belong in [addendum.md](./addendum.md), while the GDD will elaborate mechanics, level design, visual and audio direction, and progression.

## 1. Vision

*The Prophets* is a family-friendly 2D adventure in which children play Old Testament prophet stories rather than answer questions about them. A player should finish a Campaign because it is fun and want to continue because the world and next story beat are inviting.

The product is a multi-prophet framework, not a Jonah-only game. The initial proving release delivers the complete Jonah Campaign while establishing a Campaign model that can support future prophets without redesigning the core experience.

The product teaches through enactment: a child learns Jonah's story by receiving the call, attempting the journey, facing consequences, reaching Nineveh, and completing the story. Moral framing is carried by action and consequence, not quizzes, virtue meters, guilt, or lectures.

## 2. Target User

### 2.1 Primary Player

The primary player is a child approximately 6–12 years old. The player may be accompanied by a parent or caregiver, but the game must not depend on that adult to interpret instructions, repair progress, or direct the child where to go.

Players in this audience do not need prior experience with role-playing, adventure, or platform games. Familiar genre conventions may be used where they make play more immediate.

### 2.2 Representative Session Persona

**Joshua, age 8.** `[ILLUSTRATIVE]`

Joshua has played Mario, LEGO games, and light RPGs. He understands familiar game concepts such as overworld exploration, quests, side quests, NPCs, conversation choices, platform stages, procedural side-scrolling spaces, and puzzles.

He is expected to choose a Campaign, understand the immediate objective, complete the core narrative, identify optional detours, and reach the next stopping point without instructions outside the game.

### 2.3 Jobs to Be Done

- Complete an enjoyable adventure rather than a lesson disguised as a game.
- Understand what action the story asks of the player and perform it.
- Know the next main destination at all times.
- Recognize and choose optional content without losing the main thread.
- Recover from mistakes without fear of permanent loss.
- Continue the adventure later without reconstructing where it stopped.
- Recognize people and animals as Innocents and Demons as supernatural opponents.
- Recall the prophet story's major actions after play.

### 2.4 Non-Users for the Initial Release

- Schools procuring a classroom curriculum product.
- Adults requiring a separate writing, content, or difficulty track.
- Players seeking an open-world resource loop, loot economy, skill tree, or competitive system.
- Players requiring mobile, browser, or gamepad support at launch.

### 2.5 Key Player Journeys

- **UJ-1 — Start a Campaign.** Joshua starts the game, chooses Jonah, and enters the Campaign without external instructions.
- **UJ-2 — Follow the call.** Joshua explores Gath-hepher, talks to a neighbor, chooses a personality-colored reply, understands the active route to Joppa, and leaves the town with the call intact.
- **UJ-3 — Complete the Jonah Chapters.** Joshua progresses through the ship/storm, great fish, road to Nineveh, and Nineveh finale, with every required next destination clearly indicated.
- **UJ-4 — Take an optional detour.** Joshua recognizes an optional interaction as a Side Quest, completes or skips it, and returns to the main route without a penalty or story ambiguity.
- **UJ-5 — Fail and recover.** Joshua fails an encounter, returns to a nearby Checkpoint with meaningful progress preserved, and continues without caregiver repair.
- **UJ-6 — Stop and resume.** Joshua leaves at a safe story boundary and uses Continue later to enter a playable state without replaying an unsafe dialogue or scene.
- **UJ-7 — Select future content.** Joshua or a future player sees that Campaign selection is part of the product model and can choose another prophet once additional Campaigns exist.

### 2.6 Journey Acceptance

- **UJ-1 acceptance:** From a clean launch, Joshua can enter Jonah using only visible instructions on the title screen and in the Campaign Selector.
- **UJ-2 acceptance:** Without route coaching, Joshua identifies the Active Gate to Joppa and explains that Nineveh remains the Narrative Charge.
- **UJ-3 acceptance:** Joshua completes every required Jonah beat and can distinguish required beats from optional content.
- **UJ-4 acceptance:** Joshua recognizes a Side Quest as optional before committing, can abandon it, and retains the Active Gate afterward.
- **UJ-5 acceptance:** After failure, Joshua regains control at a Checkpoint with no lost meaningful progress and no caregiver repair.
- **UJ-6 acceptance:** After closing at a Safe Resume Point, Joshua enters a playable state rather than a partial Story Scene.
- **UJ-7 acceptance:** A synthetic or future Campaign follows the same select/start/save/resume/complete flow as Jonah without changing that common flow.

## 3. Glossary

- **Campaign** — One playable prophet story, including its required Chapters, Sites, story state, progression, and completion boundary.
- **Campaign Selector** — The title-level interface used to choose an available Campaign.
- **Chapter** — A required narrative segment within a Campaign.
- **Site** — A named world location that can contain free-play areas, scenes, interactions, and Chapter transitions.
- **Active Gate** — The current required route or transition the player is expected to take.
- **Narrative Charge** — The Campaign's current story objective or obligation, distinct from the route the player is presently expected to travel.
- **Story Scene** — A staged in-world sequence used to deliver required narrative or transition the Campaign state.
- **Reply Memory** — A stored dialogue choice that can alter later lines or reactions without changing the required Campaign route.
- **Side Quest** — Optional content that is visibly separate from the Active Gate and is never required for main progression.
- **Checkpoint** — A recoverable position and state boundary used after failure.
- **Safe Resume Point** — A Campaign state from which Continue always returns the player to playable, stable content.
- **Demon** — An unmistakably supernatural opponent that may be the target of light combat.
- **Innocent** — A person or animal that cannot be harmed, defeated, or treated as an enemy target.
- **Named Save Slot** — One of up to five persistent player-named save records.
- **Proving Campaign** — The first Campaign used to validate the product experience and system model. Jonah is the Proving Campaign.

## 4. Features

### 4.1 Campaign Framework

**Description:** The product must present itself as a library of playable prophet Campaigns even when Jonah is the only available Campaign. The Campaign model owns narrative progression, Sites, story state, dialogue state, and completion while sharing the common player experience. This supports UJ-1 and UJ-7.

**Functional Requirements:**

- **FR-1** — A player can create a game from the Campaign Selector.
- **FR-2** — The initial Campaign Selector presents Jonah as an available Proving Campaign.
- **FR-3** — A player can select an available Campaign without requiring any other Campaign's content to be present.
- **FR-4** — Adding another Campaign must not require redefining the title flow, save model, Active Gate model, dialogue framework, or common player controls.
- **FR-5** — Completing one Campaign does not make another Campaign unavailable or mark it complete.
- **FR-6** — The initial release must visibly communicate capacity for future Campaigns without presenting unimplemented prophets as playable. `[NON-GOAL for MVP: ship a second playable Campaign]`
- **FR-7** — A synthetic Campaign acceptance fixture must prove Campaign selection, start, independent saving and resuming, and completion without changing the common title flow, controls, save schema, or Active Gate behavior.

### 4.2 Start, Save, and Continue

**Description:** A child must be able to stop and resume without parent intervention. Saving occurs at predictable narrative and Site boundaries and restores a Safe Resume Point rather than a partially active Story Scene. This supports UJ-5 and UJ-6.

**Functional Requirements:**

- **FR-8** — A player can create, name, select, and delete up to five Named Save Slots.
- **FR-9** — The system autosaves at Chapter transitions, Site transitions, safe close or quit boundaries, and other safe narrative boundaries.
- **FR-10** — Continue restores the most recent Safe Resume Point for the selected Named Save Slot.
- **FR-11** — Continue never starts in a partially advanced dialogue, modal menu, or unsafe Story Scene state.
- **FR-12** — Failure returns the player to the nearest intended Checkpoint without reducing permanent abilities, meaningful progress, or prior Campaign completion.
- **FR-13** — Failure never returns the player to the title screen unless the player explicitly chooses to leave the Campaign.
- **FR-14** — If a save cannot be read or migrated, the game reports the problem in child-readable language without damaging other Named Save Slots.
- **FR-15** — A save record must preserve the Campaign and Chapter; prophet identity; current and visited Sites; Safe Resume Point; Checkpoint; Narrative Charge; Active Gate; Reply Memory; required story flags; and earned upgrades.

**Feature-specific NFRs:**

- **NFR-1** — A successful Continue must present a playable state without requiring a caregiver to perform a recovery action.
- **NFR-2** — Save writes must occur at state boundaries that do not create partially replayable scenes.

### 4.3 Title Flow and Player Guidance

**Description:** The title and pause interfaces keep the player oriented to the available Campaign and current route. This supports UJ-1, UJ-3, and UJ-6.

**Functional Requirements:**

- **FR-16** — The title screen provides **New Game** and **Continue** actions.
- **FR-17** — The New Game flow leads to a Campaign choice and then to an initial Named Save Slot when one is required.
- **FR-18** — The Continue flow identifies each available save and Campaign clearly enough for a child to choose the intended session.
- **FR-19** — The game must indicate the Active Gate in-world, on the local map, or through equivalent child-readable guidance.
- **FR-20** — A player must be able to distinguish the Active Gate from an optional destination.
- **FR-21** — Guidance remains available after leaving and returning to a Site.
- **FR-22** — The player can understand the current Narrative Charge without confusing it with the immediate route indicated by the Active Gate.

### 4.4 Guided Pilgrimage and Map

**Description:** The world connects meaningful Sites through brief guided travel; it is not an open-ended resource or quest sandbox. A Site may change content as the Campaign progresses, but required progress never makes a registered Site mechanically inaccessible. This supports UJ-2, UJ-3, and UJ-4.

**Functional Requirements:**

- **FR-23** — A player can enter any registered Campaign Site.
- **FR-24** — Every registered Site remains enterable throughout the Campaign; story progress changes Site content rather than access.
- **FR-25** — The Jonah world includes Gath-hepher, Joppa, Nineveh, the great-fish route, and the relevant Near East Sites and regions. "Toward Tarshish" is a sea-edge map label and direction, not an enterable Site.
- **FR-26** — The whole map shows the player's location, every Site name, the Active Gate, a legend, and region labels.
- **FR-27** — The map may orient travel but does not provide fast travel.
- **FR-28** — Entering or leaving a Site from either transition direction produces the expected navigation result.
- **FR-29** — Site content can change according to Campaign progress without making that Site a dead end.
- **FR-30** — If a Site has not yet received authored content, entering it presents the Site name, a clear exit, and a return location beside its map marker.
- **FR-31** — The map pauses the active world while open.
- **FR-32** — The map is unavailable during dialogue, paused menus, top-down town interaction, and active adventure segments when opening it would compromise state safety.

**Feature-specific NFRs:**

- **NFR-3** — Local map crossings must feel brief relative to the surrounding Chapter. Exact authored and procedural segment lengths are GDD or architecture decisions.

### 4.5 Top-Down Exploration and Town Play

**Description:** Towns and the overworld support eight-direction exploration, NPC interaction, optional activities, and short transitions into story or adventure content. Movement and interaction are readable before the player is given a puzzle or encounter. This supports UJ-2, UJ-3, and UJ-4.

**Functional Requirements:**

- **FR-33** — A player can move in eight directions through supported top-down spaces.
- **FR-34** — Diagonal movement covers distance at the same speed as cardinal movement.
- **FR-35** — A player can interact with marked or clearly discoverable NPCs and objects.
- **FR-36** — Top-down dialogue and interaction do not require text-entry input.
- **FR-37** — Optional town interactions can provide small practical, cosmetic, or shortcut benefits.
- **FR-38** — Each town remains compact and reusable, with no more than a few clearly identified optional local interactions.
- **FR-39** — Skipping an optional town interaction never blocks required Campaign progress or penalizes the player morally.
- **FR-40** — The first town gives enough in-world guidance to begin the Campaign without a separate instruction screen.
- **FR-41** — A town always provides a path back to the Site or world-map exit.

### 4.6 Side-Scrolling Adventures and Puzzles

**Description:** Chapters can transition into side-scrolling traversal spaces with responsive movement, jumping, light interaction, puzzles, and Checkpoint-based encounters. A side-scrolling space in the proving slice does not redefine the product as fixed platformer courseware. This supports UJ-3 and UJ-5.

**Functional Requirements:**

- **FR-42** — A player can move, jump, and interact in side-scrolling Chapters.
- **FR-43** — Side-scrolling spaces can combine authored structure with repeatable procedural variation without changing required story outcomes.
- **FR-44** — A puzzle can block a local route without becoming a trivia or scripture quiz.
- **FR-45** — A failed platforming or encounter segment returns the player to its intended Checkpoint.
- **FR-46** — A side-scrolling segment must use keyboard controls consistent with the rest of the player experience.
- **FR-47** — Required side-scrolling challenges must be understandable without external guidance.

### 4.7 Light Combat and Innocent Safety

**Description:** Combat is light and limited to Demons. By design, people and animals are Innocents: they cannot become targets, take damage, or be defeated. This supports UJ-3.

**Functional Requirements:**

- **FR-48** — A player can use a light attack in supported combat contexts.
- **FR-49** — A combat action can affect a Demon but cannot damage or defeat an Innocent.
- **FR-50** — An attack directed at an Innocent can at most produce a harmless bounce, emote, interruption, comic nuisance, or equivalent response.
- **FR-51** — A defeated Demon resolves as a puff, squash, fade, banishment, or similarly non-gory transformation.
- **FR-52** — Demons must be visually and behaviorally distinguishable from people and animals.
- **FR-53** — Boss encounters, when used, cap a Chapter rather than introduce a deep RPG combat system.

### 4.8 Dialogue, Story Scenes, and Reply Memory

**Description:** Dialogue appears in the world, keeps required scenes brief, and lets the player make a small personality-colored choice without branching away from the required story. This supports UJ-2 and UJ-3.

**Functional Requirements:**

- **FR-54** — A player can advance dialogue explicitly one step at a time.
- **FR-55** — A single interaction cannot accidentally advance multiple dialogue steps.
- **FR-56** — Dialogue appears in nearby speaker bubbles while the world remains visible.
- **FR-57** — A player can use Up or Down to focus a reply, the interact control to confirm it, and a visible farewell path when they do not wish to choose an optional response.
- **FR-58** — A required Story Scene is presented in-world and returns control predictably to the player.
- **FR-59** — Required story cannot be skipped, though the player may advance through displayed content at a controlled pace.
- **FR-60** — Story and dialogue state freeze safely when the game is paused.
- **FR-61** — Conversation choices may express tone or personality but cannot move the player onto a different required Campaign route.
- **FR-62** — A choice can be stored as Reply Memory and affect a later line or reaction.
- **FR-63** — Reply Memory cannot remove an objective, Site, or required Campaign action.
- **FR-64** — Dialogue and Story Scenes use short child-readable language rather than long exposition.

### 4.9 Jonah Proving Campaign

**Description:** The complete Jonah Campaign is the initial proving release and must make its major beats playable. Its structure validates the multi-prophet Campaign model, eight-direction exploration, side-scrolling play, Reply Memory, light combat, saving, and child-readable guidance. This supports UJ-2–UJ-6.

**Functional Requirements:**

- **FR-65** — The Campaign begins in Gath-hepher with a neighbor greeting, an in-world presentation of Jonah's call to Nineveh, and two brief personality-colored replies.
- **FR-66** — Jonah's initial reply is remembered and changes at least one later neighbor line without changing the Campaign route.
- **FR-67** — Leaving Gath-hepher through the Active Gate toward Joppa completes the Chapter even though Joppa lies opposite the Narrative Charge toward Nineveh.
- **FR-68** — The ship/storm Chapter includes a staged boarding at Joppa, a playable storm sequence, and Jonah being thrown overboard as a recognizable transition.
- **FR-69** — The great-fish Chapter gives the player a readable local objective and a memorable escape into the next story state without horror presentation.
- **FR-70** — The road to Nineveh is a grounded Near East journey with an obvious Active Gate and no claim that the player has entered the city early.
- **FR-71** — The Nineveh sequence includes a short recognizable city beat, the required delivery or action, and a concluding reaction.
- **FR-72** — The Nineveh finale includes a required good deed that belongs to the story.
- **FR-73** — Optional mercies or interactions can provide later practical or cosmetic benefits without moral judgment.
- **FR-74** — The Campaign reaches a recognizable completion state and saves a final Safe Resume Point.
- **FR-75** — Skipping optional content cannot block any behavior or milestone required by FR-65–FR-74.

## 5. Aesthetic, Accessibility, and Tone

### 5.1 Visual and Interaction Character

- Visuals are readable, expressive pixel art built on the approved 32 px core contract.
- The player must remain visually legible during exploration, combat, dialogue, and camera motion.
- Demons use an unmistakable non-human and supernatural language; frightening presentation is avoided.
- People and animals remain visually and mechanically distinct from combat targets.
- Optional rewards are sparse and primarily cosmetic, easter-egg-like, or convenience-oriented.

### 5.2 Tone

- The narrative voice is family-friendly, concise, and direct.
- The game may be playful and scary-silly, but it may not be gory or emotionally punitive.
- Required story is sincere without becoming sermon-like or lecture-heavy.
- Scripted language uses verified public-domain scripture, appropriately licensed text, or clear paraphrase.

### 5.3 Accessibility Baseline

- Core play must be supported by keyboard controls.
- Essential route guidance cannot rely on color alone.
- Text and speaker bubbles must remain readable within the supported base viewport and all supported integer display modes.
- Critical interaction state uses both visual language and in-world feedback where practical.
- Story and dialogue timing must not require simultaneous rapid input.
- The pause, interact, movement, map, attack, dialogue-choice, and jump actions must each be discoverable in the game.
- Initial keyboard bindings must support WASD or arrow-key movement, E for primary interaction, Z or J for attack, M for map, Esc for pause, Up or Down for reply selection, and Space or Up for side-scrolling jump.

## 6. Constraints and Guardrails

### 6.1 Content Safety

- **NFR-4** — Innocents can never be damaged, defeated, or marked as enemy targets.
- **NFR-5** — The game contains no gore and represents Demon defeat without graphic imagery.
- **NFR-6** — The player is not given a karma, virtue, guilt, morality, or punitive failure meter.
- **NFR-7** — Missed optional content is a missed bonus, never a moral failure or permanent penalty.

### 6.2 Progress and Recovery

- **NFR-8** — Meaningful progress is preserved after ordinary failure.
- **NFR-9** — Continue and failure recovery do not require a parent or caregiver to repair game state.
- **NFR-10** — The game never knowingly saves into an unsafe partial Story Scene state.

### 6.3 Visual and Runtime

- **NFR-11** — Player-visible art must remain coherent with the approved 32 px grid and scale system.
- **NFR-12** — Pixel art must remain pixel-safe and readable under all supported Windows display modes.
- **NFR-13** — Camera framing must remain readable during top-down movement, side-scrolling play, dialogue, and map transitions.
- **NFR-14** — Exact viewport dimensions, asset-footprint classes, camera scale, world-unit conversion, and animation timing must be fixed by the GDD or architecture rather than specified in this PRD.

### 6.4 Platform and Portability

- **NFR-15** — The initial proving release must be fully playable on Windows desktop with keyboard controls.
- **NFR-16** — Launch requirements do not include web, mobile, or gamepad support.
- **NFR-17** — Shared architecture must not prevent a later web or mobile build.

### 6.5 Domain Integrity

- **NFR-18** — Story text must not imply a theology curriculum, quiz system, or adjudicated moral score.
- **NFR-19** — Scripture-derived and paraphrased content must have documented provenance or licensing status before release.

## 7. Non-Goals

- The initial release is a Proving Campaign, not a permanent Jonah-only product.
- Additional playable prophet Campaigns are out of scope for MVP, and the core framework does not imply delivery of a second Campaign. `[v2 — out of MVP]`
- Site locking through story progress is not part of the world model. `[NON-GOAL]`
- A separate adult writing track is out of scope for MVP.
- School procurement, classroom reporting, curriculum alignment, or assessment is out of scope for MVP.
- Trivia gates and knowledge quizzes are not part of the product.
- Karma, guilt, virtue, sin, and "good child/bad child" systems are not part of the product.
- Open-world resource gathering, loot farming, required crafting, and skill trees are not part of the product.
- Required random encounters and unlimited procedural levels are not part of the product.
- Gamepad, browser, and mobile launch support are out of scope for MVP.

## 8. MVP Scope

### 8.1 In Scope

- Complete Jonah Campaign.
- Multi-prophet Campaign framework and Campaign Selector.
- New Game and Continue flows.
- Up to five Named Save Slots.
- Guided Site travel and Active Gate.
- Top-down towns and overworld.
- At least one side-scrolling adventure model with jumping, interaction, puzzles, and Checkpoints.
- Story dialogue with Reply Memory.
- People/animal Innocent protection.
- Light combat against Demons.
- In-world optional Side Quests.
- Full Windows keyboard playability.
- Hard playtest release gates for expansion beyond Jonah.

### 8.2 Required Jonah Milestones

1. **Call and departure:** Gath-hepher, neighbor dialogue, remembered reply, and the route to Joppa.
2. **Ship and storm:** Playable Chapter action and the storm transition.
3. **Great fish:** A non-horror puzzle or traversal Chapter.
4. **Road to Nineveh:** A guided return to the required narrative route.
5. **Nineveh finale:** The required good deed, a recognizable ending, and the final save.

### 8.3 Vertical-Slice Acceptance Evidence

Before full Jonah production is treated as proven, an internal vertical slice must demonstrate that:

- Jonah, a friendly NPC, an animal, and a Demon are immediately distinguishable.
- At least three terrain variants have coherent cardinal and corner transitions without visible seams.
- 32 px baseline art is readable; any 64 px or larger art has a justified footprint.
- Contact points and interaction anchors remain stable across movement and camera transitions.
- A complete start → play → save → Continue → map → return round trip succeeds.

### 8.4 Out of Scope for MVP

- A second playable Campaign. `[v2 — out of MVP]`
- Simultaneous platform release parity. `[v2 — out of MVP]`
- A large optional-content library. `[v2 — out of MVP]`
- Mandatory cosmetic collection, robust economy, or procedural endgame. `[v2 — out of MVP]`

## 9. Success Metrics

### 9.1 Playtest Method

Run five uncoached proving sessions with children in the target age range. A caregiver may be present but must not supply route guidance or repair game state during a proving session.

Use the following observer rubric:

- **Without being pushed:** No adult gives route or action advice, and no more than one neutral reminder to resume after a child stops.
- **Desire to continue:** The child asks to continue, chooses Continue or Replay, or states that they want to keep playing without a leading prompt.
- **Recall of major actions:** The child independently recalls the call and flight, ship or storm, fish, and Nineveh outcome as a recognizable sequence, identifying at least three of the four beats.
- **Not quiz-ware or sermon:** The child does not describe play as a test or lesson and completes the relevant flow without repeated adult explanation.
- **Caregiver corroboration:** The observing caregiver confirms that no repair was required and that the child distinguished Demons from people and animals.

These observer definitions are resolved and are ready for handoff to playtest planning.

### 9.2 Primary Release Gates

- At least 4 of 5 children complete Jonah without being pushed, as defined in §9.1.
- At least 4 of 5 children demonstrate a desire to continue, as defined in §9.1.
- At least 4 of 5 children recall Jonah's major actions, as defined in §9.1.
- At least 4 of 5 children do not experience the game as quiz-ware or a sermon with platform controls, as defined in §9.1.

### 9.3 Trust-Critical Release Gates

- 5 of 5 children complete Continue and failure-recovery flows without a caregiver repairing progress.
- 5 of 5 children, with caregiver corroboration where needed, distinguish Demons from people and animals.

### 9.4 Counter-Metrics

Do not optimize:

- Number of simultaneous platforms.
- Amount of content beyond the complete Jonah Campaign.
- Quantity of optional quests, upgrades, or collectibles.
- Correct-answer rate for trivia, because trivia is not a product goal.
- Playtime extension through repetition, backtracking, or filler travel.

## 10. Assumptions and Open Questions

### 10.1 Open Questions

- Which future prophet should be selected first after Jonah meets the release gates? This is not a current-release blocker.
- Which exact paraphrase or public-domain source policy will be approved for final story text?

Scripture provenance is a release blocker for final content. Its approval must be assigned and completed before narrative content ships, even though it does not block this PRD's structural drafting.

### 10.2 Assumptions Index

There are no unconfirmed assumptions in the current PRD. Items requiring implementation decisions are assigned to the GDD, architecture, or addendum rather than treated as assumptions.
