# Epic 1 Context: Playable 32px Foundation

<!-- Compiled from planning artifacts. Edit freely. Regenerate with compile-epic-context if planning docs change. -->

## Goal

Prove a clean, playable 32px foundation before producing Campaign content: establish readable top-down and side-scrolling control, safe combat and puzzle recovery, camera and guidance behavior, and a durable multi-Campaign save model. The slice must demonstrate start, play, failure, save, close, Continue, migration, and completion through a synthetic Campaign without copying legacy geometry, save coordinates, or 16px implementation constants.

## Stories

- Story E1-S01: Control and visual foundation
- Story E1-S02: Safe save and title flow
- Story E1-S03: Combat, target safety, and puzzle foundation
- Story E1-S04: Synthetic Campaign, migration, and shared-state proof

## Requirements & Constraints

- Target Godot 4 on Windows desktop with keyboard input. Preserve a viable later web/mobile path, but do not require gamepad, web, or mobile support.
- Prove movement, jump, interact, attack, pause, map, and dialogue-choice actions. Support WASD/arrow movement, E interaction, Z/J attack, Space/Up jump, M map, Esc pause, and Up/Down reply focus. Direction changes must feel immediate, diagonal movement must be distance-normalized, and held input must not advance more than one irreversible dialogue step.
- Use a 32×32px world grid and baseline actor frame. Keep visual frame, gameplay footprint, collision bound, and interaction bound distinct; prove stable feet/contact points, actor readability, and coherent transitions among at least three terrain variants. Use larger artwork only when its footprint is justified, without relying on global zoom to compensate for undersized assets.
- Sustain 60 FPS at 1920×1080 during a mixed 10-minute loop on an integrated-graphics-class Windows laptop with 8 GB RAM.
- Establish an 8-HP baseline, 1 HP damage, 1.5 seconds of post-hit protection, and full HP restoration at Checkpoints or Safe Resume Points. Required play must remain viable without optional upgrades.
- Attacks may damage or defeat only unmistakable Demons; people and animals are Innocents and may react only harmlessly. Demon defeat must be non-gory, such as a puff, fade, squash, or banishment.
- Provide local puzzle help at 30/60/90 seconds, escalating from contextual cue to stronger pointer to explicit next action. Hints must also be requestable immediately without penalty. Reset restores only local puzzle state.
- Failure restores transient local Checkpoint state without rolling back durable items, flags, Reply Memory, trophies, upgrades, or other meaningful progress.
- Support up to five independently identified Named Save Slots with create, name, select, delete, New Game, and Continue. A sixth-slot attempt must prompt selection or deletion and never overwrite silently.
- Autosave only at safe boundaries: Chapter clear, completed Site transition, safe Story Scene boundary, explicit Safe Resume Point, and safe close/quit. Continue must return to playable control rather than partial dialogue, menus, or scenes.
- Unreadable, corrupt, or migratable saves must use a child-readable recovery path while preserving every other slot. Legacy schema/world-layout fixtures must migrate or re-home safely without prototype coordinates. Continuing a completed slot must offer final replay or Campaign selection, not reopen a partial finale.
- Use a synthetic Campaign to prove that select/start/save/resume/complete flows, controls, Active Gate behavior, and the common save model do not require Campaign-specific rewrites. Show future Campaign capacity without making unimplemented prophets selectable.
- Protected key-item capacity must prevent a full optional-reward bag from blocking required progress. Trophies/cosmetics remain outside usable-item capacity and ordinary optional rewards must never be required.
- Cold launch must remain under 10 seconds and ordinary Site, Chapter, or map returns under 2 seconds.
- The map must show useful whole-map guidance while paused, but it cannot open when doing so would break dialogue, menus, interaction, or active adventure state.

## Technical Decisions

- Build shared, data-driven registries for Campaigns, Chapters, Sites and Site state, actors, animations, terrain/transition mappings, dialogue and Story Scene scripts, Reply Memory, story flags, Active Gates, Narrative Charges, and current location/guidance state. Scenes should consume these registries instead of duplicating content identity or save rules.
- Persist the slot display name, Campaign/Chapter/prophet, current and visited Sites, Safe Resume Point, Checkpoint and safe positions, position, HP, inventory, Narrative Charge, Active Gate, Reply Memory, story flags, optional upgrades/trophies, save-schema version, and world-layout version.
- Define Checkpoint snapshots for local position, HP, active enemies, puzzle arrangement, and temporary props, then overlay durable progress after restoration. Save identifiers—not prototype coordinates—and explicit schema/layout versions are the migration boundary.
- Keep one documented world-unit, viewport/scaling, pixel-snap/filtering, and camera policy across art, collision, movement, interaction, and scene tooling. Establish bottom-center/feet actor anchors, smaller feet/body collision where useful, shared animation contact points, and explicit exceptions.
- Keep actor definitions and animation contracts usable in both top-down and side-scroll contexts while preserving separate visual, physical, and interaction metadata.
- Treat movement and combat values as vertical-slice tuning targets: roughly 3.2 tiles/s movement, 0.08s direction response, a 3-tile/0.65s side-scroll jump, 6-frame coyote time, 8-frame jump buffer, and a 0.20s/0.18s/0.22s attack cadence with 1.5-tile reach. Do not copy prototype 16px-era values.
- Viewport dimensions, integer scaling policy, world-unit conversion, camera behavior, and snapping/filtering remain architecture-owned decisions not resolved by the supplied planning artifacts. Verify the preferred GL Compatibility baseline; establish one coherent scale policy before broad production.
- The 32px Production Package is still pending; broad asset production is blocked on approved anchors, pivots, bounds, transition families, palette/silhouette locks, provenance, generation metadata, and mutation rules.

## UX & Interaction Patterns

- All essential controls, current objectives, and available recovery actions must be discoverable without caregiver instruction. Use clear, child-readable text and in-world prompts.
- Map use pauses the active world. It must be unavailable when opening would compromise dialogue, pause/menu state, top-down interaction, or active adventure state.
- Guidance must distinguish the immediate Active Gate from the longer-term Narrative Charge and remain available after returning to a Site. Town/Site presentation may remain local when whole-map access is unsafe.
- Keep the visible loop oriented around movement, immediate interaction, consequence, safe recovery, and the next destination—not menus, reconstruction of state, or punitive failure.
