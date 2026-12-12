# Deferred Work

- source_spec: `_bmad-output/implementation-artifacts/spec-transactional-save-boundaries.md`
  summary: A simultaneous failure of normal save rollback and all recovery-artifact restoration can leave a slot unreconciled on catastrophic storage failure.
  evidence: The save layer attempts in-memory artifact restoration, but a storage device that rejects both rename and restore cannot guarantee byte recovery. A fault-injection mode for failed restoration and a recovery workflow would settle the remaining behavior.

- source_spec: _bmad-output/implementation-artifacts/2-3-departure-and-map.md (whole-map port) and docs/world-map.md
  summary: Known gaps in the 32px Near East overworld. Art: no snow tile (snow falls back to mountain_1..3); dunes use blocked dirt tiles, so the deserts are not walkable; grass/sand, grass/dirt, grass/hill and stone/hill transitions and coast caps are unused (hard edges); 31 of 84 atlas roles are mirrored or rotated and flagged derived in terrain_atlas.json. Data: the terrain_* families in the terrain manifest are stale; the atlas JSON drives the map. Presentation: site markers are drawn shapes (SiteDot), not the prototype's site_markers.png; visited sites look the same as active ones.
  evidence: Brown Rock production set lacks snow and dune edge tiles (assets/golden/terrain/production); build_terrain_atlas.py and build_near_east_map.py flag derived roles and blocked dune cells; docs/world-map.md "Known gaps" section.

- source_spec: _bmad-output/planning-artifacts/ux-towns-and-overworld.md (Gath-hepher enterable buildings, deferred from spec-gath-hepher-village-layout.md)
  summary: Enterable buildings and interiors. Build the universal [E] Enter prompt and fade-cut into one-room interiors for Jonah's house and the 2 shops. Add open doorway cues for the shops, and a personal porch detail on Jonah's house, once those interiors exist. Exit is frictionless by default.
  evidence: The village spec ships closed shop fronts and a non-enterable Jonah's house. No interior scene pattern exists yet. StoryInteractable's [E] Talk prompt is NPC-only.

- source_spec: _bmad-output/implementation-artifacts/spec-gath-hepher-village-layout.md (playtest feedback)
  summary: Gath-hepher village polish & UX/art pass. (1) Priority UX/art replacement for house and shop sprites (current 2-tile kenney_tiny_town strips have a vertical seam and look unsuitable). (2) Enable Y-sort roof occlusion so walking behind a building hides the player behind the roof. (3) Break up the rote two-row building grid into organic clusters with wider spacing, dirt paths, and side-streets. (4) Add NPC model/palette variation so villagers do not all share harbor_friend.tres. (5) Add collision to free-roaming village sheep so the player cannot walk through them.
  evidence: Playtest review of feat/gath-hepher-village-layout (commit 93e191e).

- source_spec: _bmad-output/planning-artifacts/ux-village-npc-routines.md (split from spec-village-npc-routines.md)
  status: resolved (spec-village-greetings, branch feat/village-greetings)
  summary: Trivial [E] greetings for village villagers. After heard_call, a walking or pausing villager shows "[E] Talk" in reach; E stops it, faces Jonah, shows one line from a shared pool (no repeat for the same villager), then resumes. Needs a Prompt and Speech label on each villager and a conflict decision with the layout spec's no-interact rule.
  evidence: Split at the spec-village-npc-routines checkpoint. Routines ship first; the layout spec's "no interact(), no [E] prompt" rule for villagers stays in force until this follow-up renegotiates it.

- source_spec: _bmad-output/implementation-artifacts/spec-3-4-combat-cadence-bounded-variation.md (split at checkpoint, 2026-12-11)
  status: resolved (3-4b Demon attack telegraph and HP pips)
  summary: 3-4b Demon attack telegraph and HP pips. Headless DemonAttackState (WARNING 0.6-0.8 s with steady GOLD_BORDER ring, 0.18 s ACTIVE contact window, COOLDOWN). Replace the Demon DEMON HP n label with 3x3 px pips (GOLD_GLOW filled, INK empty, count = starting_hp). attacks_enabled export stays false on the Epic 1 arena Demon. Turns on for storm waves in 3-2.
  evidence: E3-S04-AC01 (warning/attack cadence). UX spec section 6.2, 6.3, and decision D4 notes.

- source_spec: _bmad-output/implementation-artifacts/spec-3-4-combat-cadence-bounded-variation.md (split at checkpoint, 2026-12-11)
  status: resolved (3-4c bounded storm deck variation)
  summary: 3-4c bounded storm deck variation. Seeded choice of 3 presets that change far-sea silhouettes and rain placement outside the 3-tile combat band only. Test that wave counts (2/3/4), Demon HP tiers, Checkpoint positions, and sailor positions are identical across all presets and seeds.
  evidence: E3-S04-AC02. Depends on 3-2 wave data existing for the invariant test to be meaningful.
