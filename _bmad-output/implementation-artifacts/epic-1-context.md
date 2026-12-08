# Epic 1 Context: Playable 32px Foundation

<!-- Compiled from planning artifacts. Edit freely. Regenerate with compile-epic-context if planning docs change. -->

## Goal

Prove that the new 32px visual contract and shared game foundation support readable top-down and side-scroll play, responsive keyboard controls, safe combat, camera transitions, saving, Continue, and failure recovery before Jonah production content carries any legacy prototype values forward.

## Stories

- Story 1.1: Control and visual foundation
- Story 1.2: Safe save and title flow
- Story 1.3: Combat, target safety, and puzzle foundation
- Story 1.4: Synthetic Campaign, migration, and shared-state proof

## Requirements & Constraints

- Target Godot 4 with GDScript on Windows desktop with keyboard-only launch input. Preserve a viable later path to web and mobile, but do not implement those platforms or gamepad support in this epic.
- Support move, jump, interact, attack, pause, and map actions in both relevant play planes. Launch bindings are WASD/arrows to move, E to interact or advance, Z/J to attack, Space/Up to jump, M for map, Esc for pause, and Up/Down for reply selection.
- Sustain 60 FPS at 1920×1080 through a 10-minute mixed loop on integrated-graphics-class hardware with 8 GB RAM. Cold launch must remain under 10 seconds and ordinary Site, Chapter, or map returns under 2 seconds.
- Establish the 32px baseline with readable actor silhouettes, feet/contact points, interaction anchors, camera transitions, and at least three coherent terrain variants including cardinal and corner transitions.
- Use 8 baseline HP, 1 HP per standard damage event, and 1.5 seconds of post-hit protection. Failure restores the local Checkpoint state but never the player's durable campaign progress.
- Innocents cannot take damage, become enemy targets, or be defeated; attacking one may only cause a harmless reaction. Demons must be unmistakably supernatural, and their defeat must use a safe non-gory puff, squash, fade, banishment, or equivalent.
- Create, name, select, delete, identify, and Continue from up to five independent Named Save Slots. A sixth slot, corrupt slot, completed slot, failed migration, or unsafe map/save attempt must never overwrite or damage another slot.
- Continue must always return to playable control at a Safe Resume Point, never a partial dialogue, modal menu, Story Scene, or transition. Autosave at completed Site/Chapter transitions, Story Scene boundaries, explicit Safe Resume Points, and safe close/quit boundaries.
- A Checkpoint restores position, HP, active enemies, local puzzle arrangement, and temporary scene props while durable inventory, items, replies, flags, trophies, upgrades, Site history, and campaign completion survive.
- Provide a 30/60/90-second no-progress hint escalation plus immediate, penalty-free hint requests. Puzzle reset changes only local puzzle state.
- The map must show useful whole-map guidance while paused, but it cannot open when doing so would break dialogue, menus, interaction, or active adventure state.
- Exclude Jonah production content, final maps and story scripting, optional progression, voice, gamepad, web, and mobile.

## Technical Decisions

- Use a 32×32 px core world grid, terrain tile, and baseline actor frame. Larger artwork is allowed only when its gameplay footprint earns it; never scale or port legacy 16px geometry, coordinates, collision shapes, atlas regions, placeholders, saved positions, or constants.
- Keep visual frame, gameplay footprint, physical collision, and interaction bounds as separate concerns. Use stable feet/bottom-center anchors, feet-based top-down collision, normalized diagonal speed, and shared contact points across animation frames.
- Treat 3.2 tiles/second and 0.08-second direction response as top-down and side-scroll run targets. Use a 3-tile, roughly 0.65-second side-scroll jump target, 6-frame coyote time, and 8-frame jump buffer, subject to 32px playtest retuning.
- Target a 0.20-second attack startup, 0.18-second active window, 0.22-second recovery, and 1.5-tile reach. Do not carry these values from prototype implementation data; verify them in the vertical slice.
- Use data-driven registries for Campaigns, Chapters, Sites, actors, dialogue/Story Scenes, state flags, Reply Memory, Active Gate, map guidance, terrain transitions, and assets. Scenes should consume shared definitions rather than duplicate state rules or world geometry.
- Save schema and world-layout versions must support explicit migration or safe re-homing. Saved state includes slot name, Campaign/prophet identity, Chapter, Sites, Safe Resume Point, Checkpoint, position, HP, inventory, Narrative Charge, Active Gate, Reply Memory, flags, durable rewards/upgrades, and both version fields.
- Viewport dimensions, integer scaling policy, world-unit conversion, camera behavior, and snapping/filtering remain architecture-owned decisions not resolved by the supplied planning artifacts. Verify the preferred GL Compatibility baseline; establish one coherent scale policy before broad production.
- The 32px Production Package is still pending; broad asset production is blocked on approved anchors, pivots, bounds, transition families, palette/silhouette locks, provenance, generation metadata, and mutation rules.

## UX & Interaction Patterns

- Make every launch action and control discoverable without an instruction-heavy setup. Required guidance must not rely on color alone.
- Keep the player legible during top-down movement, side-scrolling, combat, dialogue, and camera motion. Use high-contrast, child-readable text and stable speaker bubbles inside the viewport.
- Keep held or repeated input from advancing more than one irreversible dialogue step. Pause freezes dialogue and Story Scene progression safely.
- Distinguish the Active Gate clearly from optional destinations, and keep whole-map guidance useful without offering fast travel.
- Preserve an obvious synthetic Campaign select/start/save/resume/complete route, with future Campaign capacity visible but unavailable Campaigns not selectable.
- Keep failure recovery child-manageable and immediate: restore control at the intended Checkpoint without returning to the title screen or requiring caregiver repair.

## Cross-Story Dependencies

- Epic 1 has no predecessor epic, but its stories should build in order: controls/visual proof, then save/title flow, then combat/puzzle behavior, and finally the synthetic Campaign that proves the shared systems together.
- Later Campaign epics depend on the common title, control, save, state, map, combat, recovery, and extensibility contracts established here; the synthetic Campaign must prove those systems without Campaign-specific rewrites.
