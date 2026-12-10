# The Prophets: Next Iteration Seed

> **Status:** approved product/technical handoff seed, **partly superseded** on 2026-12-10 by `_bmad-output/planning-artifacts/decision-2026-12-10-16px-baseline.md` (16px prototype baseline, 640 × 360 viewport with 1.0×/1.5× camera rule). Sections on the 32px grid, display, and "what not to carry forward" no longer apply.
>
> **Applies to:** the next clean implementation of *The Prophets*
>
> **Decision date:** 2026-12-05
>
> **Purpose:** preserve the prototype's successful intent, feel, mechanics, world, and content decisions while replacing its 16px implementation and assets.

## 1. Executive decision

Treat the existing game as a prototype and start a new implementation from this document.

Do **not** mechanically retrofit the prototype from 16px to 32px. Its artwork, scene geometry, collision shapes, sprite regions, saved positions, map coordinates, and tooling all assume one 16px art unit equals one world unit. Carry forward the product behavior and design evidence, not those implementation details.

The new iteration uses:

- **32 × 32 px as the core world grid and terrain tile.**
- **32 × 32 px as the baseline frame for people and small actors.**
- **64 × 64 px or larger artwork for selected heroes, major creatures, bosses, large props, buildings, and special-story pieces.**
- All sizes and footprints based on sensible multiples of 32.
- A constrained, AI-mutable asset system designed for local LoRA variation before building the full content library.

The key reason for the restart is not only on-screen size. The 16px assets do not give an image-generation or editing workflow enough pixels to mutate silhouettes, materials, regional variants, expressions, and environment details reliably. Enlarging or nearest-neighbor scaling the existing assets would preserve the limitation and is not an acceptable substitute.

The existing prototype remains a reference for:

- Product intent and moral constraints.
- Mechanics and feel.
- World structure and geography.
- Story beats already staged.
- Save, guidance, dialogue, and accessibility behavior.
- Screenshots, playtest evidence, and smoke-test intent.

The prototype is not an implementation template for coordinates, sprite regions, collision values, scene layouts, or generated resources.

## 2. Product north star

*The Prophets* is a family-friendly 2D adventure in which children play Old Testament prophet stories rather than being quizzed about them.

### Primary audience

- Children approximately 6–12 years old.
- Children are the primary players.
- Parents or caregivers may sit nearby or play along.
- There is no separate adult writing track and no school procurement requirement in the first proving version.

### Core promise

Kids should want to continue because the game is fun, while becoming more familiar with a prophet's story through enactment. A child who finishes Jonah should be able to describe the major beats in their own words because they played them.

### Success gates

The new iteration is successful when:

1. Children finish the Jonah proving slice without being pushed.
2. They ask to continue or play again.
3. They can name Jonah's major actions after play.
4. Saves and failure recovery never require a parent to repair progress.
5. Parents can clearly distinguish demons from people and animals.
6. Children do not experience the game as quiz-ware or a sermon with platform controls.

If playtesting reveals quiz fatigue, an abandoned first hub, confusing moral framing, or poor feel, revise the product assumptions before expanding the prophet roster.

## 3. Non-negotiable design pillars

### 3.1 Fun first

Fun is the primary gate, within the moral constraints below. Story and educational value arrive through play, not through lectures, answer checking, or forced exposition.

### 3.2 Enactment, not quiz-ware

The child performs the prophet's actions and experiences the consequences through traversal, dialogue, puzzles, rescue, exploration, and story staging.

Avoid:

- Scripture trivia.
- Multiple-choice theology questions.
- Correct/incorrect moral quizzes.
- Long explanatory monologues.
- Knowledge gates that block play.

Short conversation choices may reveal tone, personality, or remembered reactions, but they do not change the required story path.

### 3.3 Innocents are never harmable

- People and animals cannot be defeated or treated as enemy targets.
- Attacking an innocent may cause a harmless reaction such as a bounce, bleat, emote, or comic nuisance.
- Enemies are unmistakably supernatural and non-human.
- Environmental comedy is allowed when the payoff targets demons, not innocents.
- There is no gore.
- Demon defeat is a puff, squash, fade, banishment, or similarly harmless transformation.

### 3.4 No karma or guilt systems

Do not implement:

- A virtue score.
- A morality meter.
- Sin penalties.
- A “good child” or “bad child” judgment.
- Punishment for optional missed content.

Story-mandated good deeds are main progression when they are part of the call. Optional mercies may cost effort now and provide a later practical or cosmetic bonus, but skipping one is a **missed bonus**, never a moral failure.

### 3.5 Stress-free progress

- Generous checkpoints.
- No game-over boot to the title screen.
- Failure never drains permanent abilities, upgrades, or meaningful progress.
- Auto-save removes manual-save rituals.
- Continue and save recovery should be obvious and resilient.
- Never save a partial story scene that cannot be resumed safely; either save before it or replay it from a safe boundary.

### 3.6 Guided pilgrimage, not sandbox

The overworld connects meaningful Biblical sites. The player may roam, but the game is not an open-world resource or quest dump.

Use:

- Active-gate guidance.
- Clear geography and labels.
- Roads and landmarks.
- Optional short detours.
- A whole-map view for orientation.

Avoid:

- Loot farming.
- Mandatory random encounters.
- Dense quest markers.
- Skill trees.
- Open-world sandbox expectations.

### 3.7 Kids-primary presentation

- Clear silhouettes.
- Readable contrast.
- Short text.
- Familiar keyboard and gamepad patterns.
- Scary-silly, never frightening.
- At most one or two optional cosmetic/easter rewards per level, and they never block or shame a younger player.

### 3.8 Scripture text policy

Do not place a copyrighted Bible translation into the game unless licensing is settled. Use clear paraphrase or verified public-domain text. This policy applies to dialogue, story scenes, signs, and marketing captures.

## 4. Gameplay structure

### 4.1 Repeating game grammar

The intended large-scale grammar is:

1. Select a prophet campaign.
2. Arrive in a home or campaign town.
3. Experience a short in-world call or story setup.
4. Use the guided overworld to reach the next site.
5. Explore short towns for optional NPCs, odd-jobs, blessings, hints, or flavor.
6. Enter a story adventure.
7. Traverse a procedurally varied side-scrolling space with puzzles, platforming, and demon encounters.
8. Reach a chapter climax or boss.
9. Resolve the beat and autosave.
10. Return to the world or continue into the next chapter.

Adventure areas should be procedural or procedurally varied enough to avoid defining the product as a sequence of fixed platformer courses. The intended verbs are traversal, problem solving, light combat, story staging, and occasional boss encounters at a friendly Lego/Mario weight.

### 4.2 Top-down plane

Overworlds and towns use a true top-down plane:

- Eight-direction movement.
- Standard WASD and arrow-key support.
- Cardinal and diagonal speed normalized.
- Four drawn facing directions; diagonal movement displays one horizontal-facing direction.
- Collision follows feet/footprints rather than the full rendered silhouette.
- Layering lets characters overlap the upper portions of scenery naturally.

Jumping on the top-down plane is not required. If tested later, it should be cosmetic and must not change collision.

### 4.3 Adventure plane

Story adventure chapters use side-scrolling movement:

- Left/right movement.
- Jump.
- Light attack.
- Traversal/platforming.
- Puzzle interactions.
- Clearly bounded, checkpointed encounter spaces.
- Procedural variation within an authored chapter feel.

Prototype calibration to preserve as a starting feel, not as fixed pixel values:

- Walk speed: 110 old art-px/s.
- Jump velocity: 210 old art-px/s upward.
- Gravity: 490 old art-px/s².
- Attack duration: 0.2 s.
- Attack reach: 14 old art-px.
- Optional speed blessing: 15% increase.
- Scripted story walk speed: 48 old art-px/s.

These values must be recalibrated in 32px-relative world units. Preserve timing and screen feel rather than copying numbers blindly. Use camera framing and player height to derive a comparable jump arc and encounter spacing.

### 4.4 Combat

Combat is light and immediately legible:

- A short attack with a clear hitbox and readable wind-up.
- Demons react, then disappear in a puff, squash, flash, fade, or banishment.
- No HP bars, loot treadmill, score pressure, or RPG growth are required.
- Innocents can react but are never defeated.
- Repeated innocent hits may support later comedy chains but must remain harmless.
- Bosses are chapter caps, not deep action-RPG systems.

### 4.5 Towns

A reusable town pattern should support:

- A recognizable, compact explorable space.
- One or more friendly NPCs.
- Short in-world conversations.
- One optional odd-job.
- One optional lasting upgrade or blessing.
- A camp/rest visual landmark.
- A return-to-map exit that is always available.
- An onward adventure exit when relevant.
- Town-specific signs, palette, weather, architecture, and generated variants.

The intended optional town poke should take minutes, not become a required chores loop. Leaving town abandons an unfinished odd-job; it should not punish or restore a partial ritual on re-entry.

The prototype demonstrates:

- Gath-hepher as a quiet home town.
- Joppa as a harbor-oriented town.
- Jerusalem as a highland/city-oriented town.
- A portable Harbor Friend interaction.
- A supply-crate odd-job.
- A one-time speed blessing.

Those characters and activities are examples of the town grammar, not content that must be preserved without redesign.

### 4.6 Dialogue and story staging

Dialogue is presented in speaker bubbles near the speaking character.

- The world remains visible.
- The player is locked while a conversation or story scene runs.
- Text can be advanced quickly.
- Repeated presses and held keys must not accidentally skip choices.
- Up/down selects replies.
- Every tree provides a clear farewell path.
- A speaker bubble places itself safely inside the viewport.
- Campaign-relevant replies can be remembered and influence later lines.
- Remembered replies do not change the main story path.

Story scenes play inside the current world:

- No quiz overlay.
- No letterboxed cutscene required.
- The player and actors may turn, emote, or walk.
- `!` and `?` emotes should remain simple and readable.
- God's voice is represented without a physical figure.
- A heaven balloon is pinned above, with light and a tail pointing upward off screen.
- Story scenes can be advanced quickly but not skipped.
- Pause freezes the sequence and dialogue.
- Continue from a safe boundary replays the entire unfinished scene or resumes from an explicitly safe checkpoint.

## 5. Jonah proving campaign

Jonah is the first proving campaign. The long-term roster is intentionally deferred until Jonah is fun and understandable in play.

### Campaign chapters

1. **The call**
2. **The ship and storm**
3. **The great fish**
4. **The road to Nineveh**
5. **Nineveh**

The current prototype names the first chapter `the_call` and stores later chapter concepts, not complete implementations.

### 5.1 The call

Playable intent:

1. The title screen presents New game, Continue, and named save slots.
2. Prophet selection presents every prophet that has a built story, with none locked. Initially only Jonah is available.
3. A new Jonah campaign opens in Gath-hepher.
4. A neighbor greets Jonah.
5. God calls Jonah to go to Nineveh and speak against what is happening there.
6. Jonah reacts and chooses one of two personality-colored replies.
7. Jonah runs toward Joppa, in the opposite direction from Nineveh.
8. The active gate points to Joppa.
9. Leaving the town records the chapter clear.
10. The remembered reply changes the neighbor's later line but not the campaign route.

Required presentation:

- In-world story scene.
- Player control briefly locked.
- God's call paraphrased in a heaven balloon.
- Jonah replies in his own speaker bubble.
- A visible light cue may accompany God's call.
- The scene cannot be skipped.
- Controls return when the scene ends.

### 5.2 The ship and storm

The intended next beat carries Jonah from Joppa onto a ship, into a storm, and toward the pivotal choice to be thrown overboard. It should preserve the chapter's recognizable actions through play without depending on a fully licensed Bible quotation.

Known prototype boundary:

- Boarding is a staged handoff from the Joppa adventure exit to a basic ship deck.
- Saves and Continuation must land safely.
- The ship, storm mechanics, deck traversal, sailors, and narrative staging remain implementation work for the next iteration.

### 5.3 The great fish

Treat the fish as a chapter-sized puzzle/dungeon or traversal space:

- Readable direction and goals.
- No horror framing.
- A memorable escape/conclusion.
- Soft-fail checkpoints.
- A light adventure grammar rather than a combat-heavy dungeon.

### 5.4 The road to Nineveh

The road is supported by the guided overworld:

- Travel through the Near East.
- Use geography and route constraints to make the journey feel grounded.
- Optional town interactions may enrich but must not gate the story.
- Jonah moves toward Nineveh while the active gate stays clear.

### 5.5 Nineveh

The finale should contain:

- A short city beat.
- One story-mandated good deed or act required by the prophetic call.
- A recognizable ending.
- Optional flavor only where it does not obscure the story.
- A final save and satisfying campaign state.

## 6. World specification

### 6.1 Overall map

The game uses one compressed, top-down map of the ancient Near East from Egypt to Mesopotamia.

It is a **guided pilgrimage map**, not a geospatial simulation and not an open-world sandbox.

The map should teach relative geography through play:

- Mediterranean Sea.
- Nile and Nile Delta.
- Sinai and Negev.
- Sea of Galilee.
- Jordan River.
- Dead Sea.
- Lebanon and Hermon ranges.
- Judean hills.
- Syrian and Arabian desert.
- Euphrates and Tigris.
- Zagros edge.
- Persian Gulf hint.
- “Toward Tarshish” at the far western sea edge.

The existing generator warps longitude and latitude piecewise to preserve more detail in the land of Israel and compress distant regions. The new implementation may retain that geographic source data and procedural topology, but it should emit 32px world facts rather than copy old 16px positions.

### 6.2 Map-scale targets

The prototype measured:

- Joppa to Jerusalem: approximately 5 seconds at its calibrated walking speed.
- Joppa to Nineveh: approximately 46 seconds.
- Joppa to Memphis: approximately 19 seconds.
- Nineveh to Babylon: approximately 25 seconds.

The requirement is not exact time equality. Preserve the intended experience:

- Local crossings happen in under a minute.
- The longest major early route takes only a few minutes.
- Landmarks and blocking terrain create a meaningful journey.
- Travel can be tuned without changing logical geography.

### 6.3 Registry sites

Every site is enterable at all times. Story progress changes what happens inside a site, never whether the site can be entered.

Carry forward:

#### Jonah sites

- Gath-hepher
- Joppa
- Jerusalem
- Nineveh
- Toward Tarshish, initially as a sea-edge label rather than a full site

#### Major sites

- Tyre
- Sidon
- Damascus
- Samaria
- Bethel
- Jericho
- Hebron
- Beersheba
- Gaza
- Memphis
- Babylon

A site with no custom scene opens a shared, walkable fallback place:

- Shows the site's name.
- Provides a clear exit back to the map.
- Returns to open ground beside its map marker.
- Contains no dead end and no error-only state.

The registry remains data-driven so a new site is one record, plus optional custom content.

### 6.4 Site state and guidance

Each site can be:

- Active/unvisited.
- Visited.

No site becomes locked.

The current active gate may be different from the narrative charge or divine direction. Keep these as separate fields:

- `active_gate`: where the on-screen route guidance points.
- `charge`: what the player is called to do.

The prototype's upper-left guidance arrow is a valid starting presenter. A glow path or minimap marker may be added later, but map guidance must remain clear before any novel interaction is attempted.

### 6.5 Whole-map view

The overworld needs an orientation view:

- Current player location.
- Every registry site's name.
- Active gate.
- Simple legend.
- Map-region labels where they fit without clutter.
- Open/close from the map without saving or fast-traveling.
- Pause the world while open.
- Not available in dialogue, paused menus, towns, or adventures.

It should teach geography without becoming a quiz and should not support fast travel unless future playtesting establishes that need.

## 7. 32px art and AI-mutation system

### 7.1 Why 32px

The 32px baseline provides enough pixels for:

- Clear face and clothing mutations.
- Material changes in terrain.
- Regional architecture variants.
- Weather and seasonal variants.
- More animation poses without indistinct noise.
- Better LoRA edits while preserving silhouette and tile topology.

Do not solve the problem by globally zooming 16px art.

### 7.2 Base grid

| Asset class | Baseline |
|---|---|
| Terrain tiles | 32 × 32 |
| Person / NPC / player frame | 32 × 32 |
| Small animal | 32 × 32 |
| Common props | 32 × 32, 32 × 48, 48 × 32, or 64 × 32 |
| Larger animal or creature | 48 × 48, 64 × 48, or 64 × 64 |
| Demon | 48 × 48, 64 × 64, or selected 32-multiple frame |
| Building / tent / gate | 64–128px, on a 32px footprint |
| Boss or story object | 64px multiples where justified |

All gameplay footprints, anchor points, and contact areas snap to the 32px world grid where possible. Oversized artwork may extend above or beyond its footprint.

### 7.3 Pixel density

Use a deliberately readable pixel-art vocabulary:

- One coherent base palette.
- A controlled dark outline system, typically 1–2 source pixels.
- No texture noise introduced simply to use the extra pixels.
- Large readable color masses first.
- Interior detail second.
- Silhouette must remain legible at actual game scale.
- Demons use reserved supernatural accents not shared by friendly characters.
- Human and animal mutation sets must not drift into demon-like anatomy or color.

The old 16px palette and Kenney-inspired flat-color language are useful style references, but the next iteration is not required to preserve each exact color or the licensed pack.

### 7.4 Golden assets

Before broad generation, establish and approve a small golden set:

- Jonah: four facings and one side-facing action set.
- One friendly NPC.
- One sheep or harmless animal.
- One small supernatural demon.
- Grass, sand, dirt/road, water, coast, and stone.
- One mountain and one hill set.
- One Joppa tent/building family.
- One Jerusalem/highland building family.
- One animated prop such as fire or water.

These assets define the machine-readable and human-readable rules used by every subsequent variation.

### 7.5 Mutation families

Every mutable asset should belong to a named family:

- `terrain_sand_*`
- `terrain_grass_*`
- `terrain_stone_*`
- `terrain_water_*`
- `architecture_coastal_*`
- `architecture_highland_*`
- `architecture_desert_*`
- `architecture_mesopotamian_*`
- `jonah_*`
- `friendly_npc_*`
- `animal_*`
- `demon_*`

Each family should document:

- Allowed palette.
- Forbidden palette.
- Required silhouette.
- Required orientation and anchor.
- Frame dimensions.
- Animation constraints.
- Mutable regions.
- Locked regions.
- Neighbor/tile transition expectations.
- Expected count of variants.
- Reproducible prompt/model/settings metadata.

### 7.6 Character consistency

LoRA output for a named character must preserve:

- Hair and head shape.
- Costume silhouette.
- Palette family.
- Proportions.
- Facing conventions.
- Feet and anchor.
- Distinguishing accessories.
- Animation-contact points.

Allowed character variation may include pose, expression, regional dress, weathering, damage, or outfit within a defined story state. It must not silently change the character's identity between frames or scenes.

### 7.7 Tile consistency

Terrain generation needs explicit transition rules:

- Cardinal edges.
- Inner and outer corners.
- River channels and bends.
- Coastlines.
- Roads and crossings.
- Mountains adjacent to foothills.
- Sand adjacent to grass.
- Palette bands and edge-contrast.
- Repeating marks that avoid obvious seams.

Generate and validate transition families together. A tile that looks correct alone is not accepted if its set does not tile coherently.

### 7.8 Animation consistency

For the player, maintain named animations such as:

- Top-down: idle/walk in down, up, and right; left may mirror right.
- Side-scroll: idle, run, jump, fall, attack.

For NPCs and innocents:

- Idle.
- React.

For demons:

- Idle.
- Hit.
- Defeat.

For animated props:

- Default.

Baseline frame/timing expectations from the prototype:

- Player top-down idle: 2–4 frames, approximately 4 fps.
- Player top-down walk: 4 frames, approximately 8 fps.
- Player side run: 4 frames, approximately 10 fps.
- Jump/fall: 1–2 frames.
- Attack: 3 frames, approximately 12 fps.
- NPC/innocent idle: 2–4 frames, approximately 4 fps.
- NPC/innocent react: 2 frames, approximately 10 fps.
- Demon idle: 2–4 frames, approximately 6 fps.
- Demon hit: 2 frames, approximately 12 fps.
- Demon defeat: 3–5 frames, approximately 12–16 fps.
- Animated prop: 3–6 frames, approximately 6–8 fps.

These timings are playtest dials, but animation names and class intent should remain stable.

### 7.9 Anchors and collision

Anchor every character at feet, bottom-center. Anchor player origin at the bottom-center of the collision body.

Collision should:

- Cover a character's feet or body footprint.
- Be smaller than visible artwork where overlap improves depth.
- Use simple shapes.
- Be shared across animation frames unless a documented exception exists.
- Never include decorative hair, robes, tails, emote marks, or attack swishes.

Large props and buildings get separate interaction and collision bounds. Visual size is not automatically physical size.

### 7.10 Licensing and provenance

- Preserve licenses for every external pack/model-generated source as required.
- Record author, source, license, intended use, and mutations in project credits.
- Never import ripped, extracted, NC, ND, unclear-provenance, or no-redistribution assets.
- Record AI model, LoRA, prompts, seed, and relevant generation parameters in asset metadata or an asset-manifest file.
- Do not assume generated output has acceptable provenance without reviewing it.

## 8. Technical architecture for the new iteration

### 8.1 Engine and targets

Use Godot 4 and GDScript unless a future architecture decision explicitly changes them.

Targets:

- Windows desktop first.
- Keep the project portable for web and mobile.
- GL Compatibility remains a sensible default unless a proven requirement changes it.

### 8.2 Display

The next iteration should preserve the prototype's low-resolution/pixel-art look, but the 32px basis may require a new logical resolution.

Do not inherit 640 × 360 merely because it was the prototype viewport. Choose a viewport through camera and playtest evidence after the 32px vertical slice.

Required characteristics:

- Integer or pixel-safe scaling.
- Nearest-neighbor texture filtering.
- Snapping as needed for clean pixels.
- UI typography remains readable at display resolution.
- Camera behavior is designed around player size and upcoming-view needs.
- Camera zoom should not become a workaround for undersized assets.

### 8.3 World units

Prefer an explicit scale policy:

- One world unit equals one authored art pixel, or
- One world unit equals one gameplay unit smaller than the authored source, with documented conversion.

Choose one convention at project start and do not mix them.

If one world unit equals one art pixel, all movement and physics are recalibrated for 32px art. If not, add a single central conversion type/service and never scatter scale assumptions through scenes.

### 8.4 Reusable systems

Build the new iteration around data-driven systems for:

- Site registry.
- Campaign and chapter registry.
- Dialogue and remembered replies.
- Story-scene scripts.
- Save schema and migrations.
- Actor class/animation mapping.
- Tile/terrain kind mapping.
- Guidance/active gate.
- Procedural adventure generation.
- Asset metadata and build validation.

Scene scripts should consume these registries rather than duplicate content names and geometry.

### 8.5 Save contract

The new save format should preserve the following concepts:

- Active scene and safe position.
- Checkpoint identifier and position.
- Campaign/progress.
- Prophet and chapter.
- Story flags.
- Remembered replies.
- Active gate and charge.
- Visited sites.
- Current site.
- Named slot display name.
- Blessings/upgrades.
- Schema version.
- World-unit/layout version.

Stress-free behavior:

- One auto-save path plus up to five named slots.
- Autosave at relevant chapter start/clear and site arrival boundaries.
- Close/quit saves at a safe free-explore boundary when possible.
- Continue restores to free play, never mid-dialogue or a non-replayable cutscene state.
- Unreadable saves return a friendly error without destroying existing named slots.
- Old schema versions migrate or intentionally re-home to a safe spawn.

Prototype saves used `world_units` and overworld layout versions to re-home old positions. The new iteration should improve this by making migrations explicit rather than trying to preserve exact prototype coordinates.

### 8.6 Guidance

Keep these state concepts separate:

- Campaign chapter.
- Current location/site.
- Active gate.
- Narrative charge.
- Story flags.
- Saved reply values.

Guidance should follow active gate. Story progress may modify content at a site but must not lock the site.

## 9. Controls

Preserve these baseline bindings, subject to accessibility review:

### Global

- Pause: Esc.
- Interact/talk: E or gamepad A.
- Attack: Z or J.

### Top-down

- Move: WASD or arrow keys.
- Map: M or gamepad Back.
- Jump on the plane: not required.

### Side-scroll

- Move: A/D or left/right.
- Jump: Space or up.
- Attack: Z/F.

### Menus and dialogue

- Confirm: Enter or Space.
- Select: up/down.
- Close/back: Esc where it is safe.
- Held/repeated input must not advance multiple irreversible steps.

Any change to controls should include keyboard-only, controller, and small-screen/accessibility consideration.

## 10. What the prototype proved

The next iteration should preserve these validated concepts as evidence:

- A Godot Windows project can run the basic shell and smoke suite.
- Top-down eight-direction movement works for the overworld and towns.
- A side-scrolling adventure can be retained as a distinct mode.
- Soft failure and checkpoint respawn are viable.
- Auto-save plus named slots can preserve campaign and scene state.
- Friendly NPC conversation works as in-world speaker bubbles.
- Conversations can remember choices and change later lines.
- Story scenes can lock the player, stage actors, advance dialogue, and replay safely.
- A data-driven map can render the Near East and place registry sites.
- Every site can be open even when it has no authored scene.
- A whole-map view can show player, sites, and active guidance.
- Light combat can target demons while innocents only react.
- A small hub odd-job and one-time blessing can be optional and durable.
- The title/progress flow can name the prophet and chapter.

## 11. What not to carry forward

Do not preserve:

- 16px cell dimensions.
- 16px tile polygons or sprite atlas regions.
- Hard-coded 800 × 500 town geometry unless it independently survives layout prototyping.
- Prototype prop placement as canonical.
- Old 16px generated `SpriteFrames` or `TileSet` resources.
- Prototype world positions in save files.
- Placeholder ColorRect art as final visual language.
- Kenney pack dependence unless licensing and style decisions still favor it.
- The prototype's 640 × 360 viewport without a 32px-specific review.
- Locking or grayboxing sites as a navigation pattern.
- Any exact movement or collision value without a feel pass at the new scale.
- A single monolithic asset sheet as the only source of truth if modular manifests better support AI generation.

## 12. Restart plan

### Phase 0: Archive and fork

1. Tag or archive the prototype build as a reference.
2. Record a playable capture and representative screenshots.
3. Preserve the current data, story scripts, and documentation as reference inputs.
4. Create a clean next-iteration branch/project.

### Phase 1: Lock the 32px standard

1. Confirm the new logical viewport.
2. Confirm world-unit conversion.
3. Produce the golden asset set.
4. Build the asset manifest schema.
5. Define animation/export and LoRA metadata conventions.
6. Validate one complete terrain transition family.

### Phase 2: Vertical slice

Build one thin vertical slice:

- Jonah at 32px.
- One top-down Gath-hepher/Joppa-like town.
- Several coherent terrain variants.
- One friendly NPC conversation.
- One remembered reply.
- One optional interaction or odd-job.
- A small side-scrolling space.
- One demon.
- One innocent.
- One soft-fail checkpoint.
- One save/Continue round trip.
- One transition to the map.

The purpose of the slice is to validate the new art system and gameplay feel together, not to build infrastructure in isolation.

### Phase 3: Vertical-slice playtest

Playtest for:

- Character readability.
- Environment mutation coherence.
- Tile seams.
- Animation consistency.
- Player speed and camera framing.
- Jump arc and platform readability.
- Dialogue readability.
- Innocent/demon distinction.
- Save and recovery clarity.
- Parent confidence.
- Child desire to continue.

Revise standards before scaling the asset library.

### Phase 4: Build the Jonah baseline

1. Recreate the title and prophet flow.
2. Build Gath-hepher and the call.
3. Recreate the site/world registry.
4. Build Joppa and boarding.
5. Build the ship/storm chapter.
6. Build the great fish.
7. Build the road and Nineveh finale.
8. Run a complete Jonah playthrough and kids playtest.

### Phase 5: Expand after evidence

Only after Jonah passes the fun, familiarization, trust, and stress-free gates:

- Expand environmental variant sets.
- Add optional overworld encounters.
- Add another prophet.
- Consider multi-platform release work.
- Tune mercy/bonus economics.

## 13. Vertical-slice acceptance criteria

The new iteration is ready to replace the prototype's art/implementation direction when all of the following pass:

### Art

- Jonah remains identifiable in all required frames.
- Mutated NPCs and animals remain friendly and unambiguous.
- Demons are unmistakably supernatural.
- At least three local variants of each selected environment tile are coherent.
- Cardinal and corner transitions have no visible seams.
- A 32px frame remains readable at intended display scale.
- 64px assets are justified and use documented 32px footprints.

### Gameplay

- Top-down movement feels responsive and normalized diagonally.
- Side-scroll movement, jump, and attack feel comparable to the prototype.
- One NPC conversation can be completed without accidental input advancement.
- A remembered reply affects a later line.
- One demon can be defeated with no lingering target.
- One innocent only reacts.
- A failure returns to a checkpoint with no degradation.
- A save/Continue cycle restores a safe, usable state.
- The map transition works from either direction.

### Story

- The player can understand the call without reading a long text block.
- The required action is clear.
- The choice reveals personality without branching the main path.
- The presentation is in-world and cannot be accidentally skipped.

### Production

- Every generated asset records its model/LoRA and settings.
- Asset dimensions, anchors, and palettes are machine-validated.
- Tiles are tested as neighbors, not only viewed as isolated files.
- Animation contact points remain stable across frames.
- No external dependency lacks a license/provenance record.

## 14. Open decisions to settle during the vertical slice

These are not reasons to revive the 16px implementation. They are calibration questions for the new baseline:

1. Exact logical viewport and integer scaling behavior.
2. Whether one world unit equals one source art pixel.
3. Camera framing per mode and selected map speed.
4. Player, NPC, and demon frame sizes at 32/48/64 scales.
5. Whether the 64px scale is reserved for special actors or becomes the general character standard.
6. Number of LoRA-produced variants required per terrain/material family.
7. Whether animation frames are generated as complete strips or assembled from pose-guided keyframes.
8. Exact terrain transition/autotile taxonomy.
9. Whether top-down cosmetic hopping is retained.
10. Character palette lock strategy for LoRA mutation.
11. Script format for portable story scenes.
12. Which prototype text and art assets require licensing review before reuse.
13. Which prophet follows Jonah.
14. Mercy/bonus framing after Jonah playtests.

## 15. Source record

This seed was derived from:

- `README.md`
- `docs/art-standards.md`
- `docs/world-map.md`
- `game/data/sites.json`
- `game/scripts/campaign.gd`
- `game/scripts/player.gd`
- `_bmad-output/initiative-the-prophets/brief-the-prophets/brief-the-prophets.md`
- `_bmad-output/initiative-the-prophets/forge-the-prophets/forge-the-prophets.md`
- `_bmad-output/initiative-the-prophets/initiative-the-prophets.md`
- Initiative epic records under `_bmad-output/initiative-the-prophets/tickets/`
- Implemented title, town, overworld, dialogue, save, story, and combat behavior in `game/`

Where old documents conflict, this seed takes the newer product decisions:

- The overworld is a guided pilgrimage spine.
- Every site is open.
- Overworld and towns are top-down; adventures remain side-scrolling.
- Story scenes are in-world and cannot be skipped.
- Dialogue uses speaker bubbles.
- Jonah is split into small beat epics.
- The art baseline is now 32px with selected larger assets.

## 16. Final direction

The next iteration is a clean implementation of a proven prototype concept, not an attempt to rescue old asset geometry.

Its first job is to prove:

> A 32px, LoRA-friendly world can preserve the fun, clarity, story enactment, and stress-free behavior of the prototype while giving assets enough structure to support rich, coherent variation.

Once that proposition passes a playable vertical slice, expand the content. If it does not pass, adjust the art and feel standards—not the game by silently reintroducing 16px-era assumptions.
