# Addendum: The Prophets

## 1. Purpose and Authority

This addendum carries approved implementation-shaping context from the
[next-iteration handoff seed](../../../../docs/next-iteration-seed.md) into architecture,
GDD, and production planning. It does not replace the [PRD](./prd.md), introduce
player requirements, or promote technical calibration into product policy.

Use the sources in this order:

1. **The PRD** defines approved player outcomes, product scope, constraints, and
   acceptance.
2. **The handoff seed** is the provenance record for the approved restart and its
   retained technical direction.
3. **This addendum** organizes that technical direction for downstream consumers.
4. **The legacy prototype** supplies evidence about feel and behavior. It is not a
   source of canonical dimensions, geometry, assets, saved coordinates, or
   implementation values.

Where this addendum assigns a decision to architecture or the GDD, the assigned
document must resolve it without changing the corresponding PRD requirement.

## 2. Approved Technical Baseline

### 2.1 Implementation and Target

- **Godot 4 with GDScript** is the approved starting direction. A later change
  requires an explicit architecture decision.
- **Windows desktop with keyboard play** is the launch target. Shared architecture
  must preserve a viable later path to web and mobile builds.
- **Godot GL Compatibility** is the preferred baseline to verify; it is not yet an
  immutable rendering requirement.

### 2.2 Production Scale Contract

- Use a **32×32 px core world grid and terrain tile**.
- Use a **32×32 px baseline frame for people and small actors**.
- Use the seed's approved larger asset classes only where their gameplay footprint
  and purpose justify them:

  | Asset class | Seed-approved production range |
  |---|---|
  | Terrain tile | 32×32 px |
  | Person, NPC, player, or small animal | 32×32 px |
  | Common prop | 32×32, 32×48, 48×32, or 64×32 px |
  | Larger animal or creature | 48×48, 64×48, or 64×64 px |
  | Demon | 48×48, 64×64, or a selected 32-multiple frame |
  | Building, tent, or gate | 64–128 px on a 32px gameplay footprint |
  | Boss or special Story object | 64px-based size where justified |

- Large artwork may extend beyond its footprint. Gameplay footprint, visual frame,
  collision bound, and interaction bound remain separate concerns.
- Any 48px asset dimension is an explicitly justified exception; the 32px grid and
  32px-multiple gameplay footprints remain the production default.
- Do **not** recreate the prototype through nearest-neighbor enlargement, global
  zoom, coordinate conversion, or direct transfer of its 16px tiles, atlas regions,
  collision shapes, scene geometry, placeholders, saved positions, or generated
  resources.
- The 32px baseline is a new production contract, not a request to preserve the
  prototype's 640×360 viewport or 16px-era implementation constants.

## 3. Architecture-Owned Decisions

### 3.1 Display, World Units, and Camera

Architecture must select and document:

- The logical base viewport and supported Windows scaling modes.
- The single world-unit convention: either one world unit equals one authored art
  pixel, or a smaller gameplay unit with one central conversion policy.
- Pixel-safe integer scaling, nearest-neighbor filtering, snapping, and camera
  behavior.
- Camera framing for top-down play, side-scrolling play, dialogue and Story Scenes,
  and map transitions.
- How player height, available look-ahead, UI readability, and display scale inform
  camera and viewport choices.

Camera zoom and global display zoom must not compensate for undersized production
assets. Once selected, one scale policy must prevent drift between art, collision,
movement, interaction, and scene tooling.

### 3.2 Collision, Anchors, and Layering

Architecture and the vertical-slice implementation must establish:

- Bottom-center or feet anchors for actors.
- Stable contact points and shared bounds across normal animation frames, with
  documented exceptions.
- Feet/body-footprint collision smaller than the visible silhouette where this
  improves top-down overlap and depth.
- Separate visual, physical, and interaction bounds, especially for large props,
  terrain features, and buildings.
- Four drawn top-down facings, with diagonal movement displayed using a horizontal
  facing when needed.
- Normalized diagonal speed and feet-based collision, plus rules for natural
  overlap with scenery.

### 3.3 Data-Driven Registries and Shared Actors

Define data-driven ownership and schemas for:

- Campaign and Chapter registries.
- Site registry and Site-state content.
- Dialogue, Story Scene scripts, Reply Memory, and story flags.
- Active Gate, Narrative Charge, map guidance, and current location state.
- Actor definitions shared across top-down and side-scrolling contexts.
- Animation mapping, terrain-kind and transition mapping, procedural-adventure
  generation, encounter data, asset metadata, and build validation.

Scene scripts should consume these registries rather than repeat content names,
geometry, or state rules.

### 3.4 Save and Recovery Contract

Keep save data independent of prototype coordinates. The schema must support:

- Named Save Slot display name.
- Campaign, Chapter, and prophet identity.
- Current and visited Sites.
- Safe Resume Point and Checkpoint identifiers with safe positions.
- Narrative Charge, Active Gate, Reply Memory, and required story flags.
- Earned upgrades or blessings.
- World-layout version and save-schema version.

Architecture must define schema versioning, explicit migration, unreadable-save
handling, and safe re-homing. Corruption or migration failure must preserve other
Named Save Slots and return the player to a child-readable recovery path. Continue
must restore playable state rather than a partial dialogue, modal, or non-replayable
Story Scene.

## 4. Asset Production and Provenance

### 4.1 Golden Assets

Before broad production, approve a small golden set that establishes silhouette,
materials, palette, framing, anchors, outline, lighting, and animation expectations:

- Jonah: four top-down facings and one side-facing action set.
- One friendly NPC and one harmless small animal.
- One small supernatural Demon.
- Grass, sand, dirt/road, water, coast, and stone.
- Mountain and hill transition sets.
- One Joppa/coastal building family and one Jerusalem/highland family.
- At least one animated prop, such as fire or water.

The golden set supplies both human-readable style rules and machine-readable
production constraints for later variants.

### 4.2 Mutation Families

Every AI-mutable production family must define:

- Identity, palette, required silhouette, and forbidden anatomy or palette drift.
- Frame dimensions, orientation, anchors, and animation-contact points.
- Locked and mutable regions.
- Allowed expression, pose, weathering, regional dress, or story-state variation.
- Neighboring terrain or tile-transition expectations.
- Expected variant count and review method.
- Reproducible prompt, model, LoRA, seed, and generation settings.

Named characters must remain identifiable across frames and contexts. Terrain
families must be generated and validated as coherent transition sets, including
cardinal edges, inner and outer corners, bends, crossings, and relevant biome
boundaries. An isolated tile is not accepted if its neighboring transitions fail.

### 4.3 Licensing and Audit Record

For every external or generated production asset, record its author or source,
license, intended use, mutations, model, LoRA, prompt, seed, and relevant generation
parameters in asset metadata or an asset manifest.

Production must reject:

- Ripped or extracted assets.
- Assets with NC, ND, unclear-provenance, or no-redistribution terms.
- Reuse whose license, source, or permitted mutation rights cannot be documented.
- AI-generated output that lacks human provenance and suitability review.

Inspection or automation must validate frame dimensions, pivots, anchors,
collision/interaction metadata, locked and mutable regions, palette, silhouette,
identity, orientation, and tile-neighbor rules.

## 5. Calibration Evidence from the Prototype

The following values are reference points from the 16px prototype, **not fixed
production values**:

| Attribute | Prototype evidence |
|---|---|
| Side-scrolling walk speed | 110 old art-px/s |
| Jump velocity | 210 old art-px/s upward |
| Gravity | 490 old art-px/s² |
| Attack duration | 0.2 s |
| Attack reach | 14 old art-px |
| Optional speed blessing | 15% increase |
| Scripted Story Scene walk speed | 48 old art-px/s |

Retune movement, jump, gravity, attack, checkpoints, encounter spacing, camera
framing, and scripted movement through 32px vertical-slice playtests. Preserve the
experienced timing and readability; do not copy old pixel values into the new world.

Animation names and role classes should remain stable where useful: top-down idle
and walk, side-scroll idle/run/jump/fall/attack, NPC or Innocent idle/react, Demon
idle/hit/defeat, and animated-prop default. The seed's animation counts and frame
rates are calibration evidence rather than release constants.

## 6. Story Scene and Dialogue Implementation Notes

The PRD defines the player-facing dialogue and Story Scene behavior. Implementation
should realize those requirements by:

- Keeping the nearby world visible and placing speaker bubbles inside the active
  viewport.
- Using simple actor emotes and limited scripted movement where they support the
  scene.
- Representing God's voice through a skyward balloon, light, or upward attention
  direction rather than a physical figure.
- Freezing sequence and dialogue progression safely while paused.
- Preventing repeated or held input from advancing multiple irreversible steps.
- Ending conversations through a visible farewell or closure state.

These notes are presentation constraints and implementation evidence; exact chapter
staging and dialogue content remain GDD concerns.

## 7. Downstream Ownership Boundaries

### GDD

The GDD owns:

- Exact chapter beats, dialogue content, puzzles, level shapes, and encounter pace.
- Art and audio direction within the approved safety and production contracts.
- Demon and boss behavior.
- Progression, upgrades, optional rewards, and Side Quest balance.
- Authored versus procedural side-scrolling variation.
- Required versus optional Site interactions and campaign-specific staging.

### Architecture

Architecture owns:

- Engine integration, viewport, scaling, world-unit conversion, camera behavior, and
  rendering validation.
- Collision, anchors, shared Actor models, registries, persistence, migrations, and
  system boundaries.
- Asset metadata, build validation, generation tooling, and technical enforcement of
  production constraints.
- Vertical-slice technical evidence and the resolution of the 32px implementation
  questions.

### PRD

The PRD remains authoritative for:

- The complete Jonah Campaign commitment.
- Safety and non-punitive product rules.
- Child-readable guidance, saving, and recovery.
- Multi-prophet Campaign extensibility.
- Platform scope and playtest acceptance.

Do not reinterpret prototype implementation details as new product requirements,
and do not route player-facing acceptance changes into architecture or the GDD.
