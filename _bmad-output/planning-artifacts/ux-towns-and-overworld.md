---
title: 'UX Spec: Town Layouts (Gath-hepher Baseline) & Overworld Foundations'
status: 'approved-direction'
owner: 'UX (Sally)'
approver: 'johnh'
date: '2026-12-10'
---

# Town Layouts & Overworld Foundations

This specification establishes the baseline spatial UX, interaction rules, and visual hierarchy for **interior town layouts** (anchored by Gath-hepher) and the **Near East overworld** so that downstream architecture, art production, and story work stay aligned.

All spatial measurements assume the approved 16 px baseline (`640 × 360` virtual viewport, `camera_zoom` = `1.0×` overworld / `1.5×` towns).

---

## 1. Universal Entry & Exit Interaction Rules

These rules apply consistently across **overworld towns, building doorways, and junctures into adventure/action segments**:

- **Entering is always intentional:**
  - Every enterable threshold uses a **two-layer affordance**:
    1. **Visual cue** readable from across the screen (e.g., open dark doorway, warm threshold mat, shop awning/sign, personal porch detail, or distinct overworld landmark).
    2. **Explicit keypress prompt** (e.g., `[E] Enter`, `[E] Enter Shop`, `[E] Enter Gath-hepher`) when the player is within the interaction zone.
  - No bump-to-enter triggers. Players learn one consistent mental model: *if you see `[E]`, you can go in; if not, it is scenery.*
- **Exiting is frictionless by default:**
  - Walking onto an interior exit mat or through an open town gate exits immediately with no prompt.
  - **Story-gated exceptions:** High-stakes narrative rooms (e.g., Elijah speaking with King Ahab in his throne room) may optionally display a confirmation prompt (*"Do you really want to leave?"*) before exiting.

---

## 2. Interior Town Layouts — Gath-hepher Baseline

Grounded in St. Jerome's description of Gath-hepher as *"an inconsiderable village"*, the town should feel like a settled, rural Galilean home — **not** a desert encampment. Tents belong in wilderness camps and oases, not inside settled towns.

### 2.1 Footprint & Rural Character
- **Expanded bounds:** Expand Gath-hepher beyond the initial `640 × 360` graybox box (target `~960 × 540` to `~1120 × 640`) so buildings, lanes, pasture edges, and the west departure gate have comfortable breathing room at `1.5×` town zoom.
- **Rural dressing:** Packed-earth lanes, low stone walls/fences, humble village props, and **roaming sheep** wandering the pasture/edges to accentuate the rural character.
  - *Readability note:* The optional stuck sheep in the brambles (`gath_hepher_sheep_aid`) must remain visually distinct from free-roaming sheep (bramble enclosure + clear proximity/status cue).
- **Villagers:** Add several additional NPCs around the village (roles, significance, and dialogue trees deferred to later story passes).

### 2.2 Buildings & Enterable Interiors
- **Building mix (~12 structures):**
  - **10 humble houses** (flat-roofed stone/mudbrick architecture aligned with the `Sketch Desert` 16 px palette). Only **1** — **Jonah's house** — is enterable; the remaining 9 are non-enterable exterior structures with closed doors/shutters.
  - **2 enterable shops** (visually distinguished from houses via awnings, display crates, or hanging signs).
- **Interior transition style:** Classic RPG **quick fade-cut** into a separate **one-room interior** scene for each enterable building (the 2 shops and Jonah's house).

---

## 3. Overworld Foundations

### 3.1 Settlement Visual Hierarchy (3 Tiers)
Cities and towns on the overworld must visually communicate their real-world status at a glance:

| Tier | Examples | Overworld Silhouette |
| :--- | :--- | :--- |
| **Grand Capitals** | Jerusalem, Damascus, Memphis, Nineveh | Multi-tile walled cities with domes, towers, and monumental presence. |
| **Mid-Tier Cities / Regional Centers** | Samaria | Fortified or clearly structured town cluster — noticeably larger than a village, more modest than a capital. |
| **Rural Villages** | Gath-hepher, Gaza | Small, humble cluster of mudbrick houses/huts with open ground around them. |

### 3.2 Stone-Paved Roads
- Primary overworld travel routes are generally **stone-paved roads**, visually distinct from dirt trails and open desert/terrain, acting as natural leading lines across the map.

### 3.3 Discoverable Geographical Features (`[I]` Inspect)
- Major geographical features (**rivers, deserts, mountain ranges, seas**, etc.) are inspectable: when the player is adjacent to a feature and presses `[I]`, the UI displays the name of that place/feature.
- **Affordance (deferred):** Start with **no on-screen affordance** and focus on getting the core `[I]` inspect mechanic working cleanly. Any discovery cues/hints will be refined in a later design-and-experiment pass.

### 3.4 Crossable Water Movement Penalty
- Fording crossable water (shallows, river crossings) **slows player movement by approximately 50%**, giving water tactile weight and making stone-paved roads and crossings feel meaningfully faster.
