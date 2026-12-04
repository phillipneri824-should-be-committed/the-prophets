---
tracker_id: ""
id: 5
type: epic
title: "Squashed-scale Near East overworld"
parent: initiative-the-prophets
covers: ["R7", "R2", "R4"]
sources:
  - "_bmad-output/initiative-the-prophets/initiative-the-prophets.md"
  - "_bmad-output/initiative-the-prophets/tickets/epic-hub-town/epic-hub-town.md"
companions: []
after: ["epic-hub-town"]
risk: medium
refined: true
status: done
---

# Squashed-scale Near East overworld

## Description

Grow the two-town calibration map into the world of the game: one squashed-scale top-down map of the ancient Near East, from Egypt and the Nile to Mesopotamia. The great seas, rivers, mountains and deserts and the major towns sit in roughly true relative positions, so walking the map teaches the lay of the land. Jonah's sites are active. Other prophets' cities appear as labeled sites that open a blank default place until their stories are built, so the map already holds future campaigns.

## Outcome

A child walking from Joppa to Nineveh feels the shape of the world: the sea at their back, the hills of Judah, and the long road north around the desert along the Fertile Crescent. They get there in minutes, not hours.

## Requirements

- **R1 (parent R7) — Geography roughly true:** The map shows the Mediterranean, Nile and delta, Sinai and Negev, the Sea of Galilee, the Jordan, the Dead Sea, the Lebanon and Hermon ranges, the Judean hills, the Syrian and Arabian desert, the Euphrates, the Tigris, the Zagros edge and a hint of the Persian Gulf, all in correct relative positions on a compressed scale.
- **R2 (parent R7) — Sites in place:** Required sites:
  - Jonah's: Gath-hepher, Joppa, Jerusalem, Nineveh, plus a "toward Tarshish" sea edge to the west.
  - Major sites: Tyre, Sidon, Damascus, Samaria, Bethel, Jericho, Hebron, Beersheba, Gaza, Memphis (Egypt), Babylon.

  Each sits where it belongs relative to the coast, rivers and the others.
- **R3 (parent R7, R2; initiative C7) — Every site open, from a registry:** A data-driven site registry lists every site and marks it active or visited, never locked. Every site can be entered at any time. A site with no content yet opens a blank default place with its name and a way back to the map, never a dead end or an error. The gate arrow follows the registry's active gate.
- **R4 (parent R7) — Squashed travel time:** Crossing the land of Israel takes well under a minute of walking. Joppa to Nineveh takes a few minutes at most. Exact numbers are a playtest calibration recorded in the map doc. Impassable terrain (deep sea, high mountains, open desert) shapes the routes the way real geography did.
- **R5 (parent R7) — Map reading:** The player can open a whole-map view that shows "you are here", labels and the active gate, so the map teaches the lay of the land through play (no quiz).
- **R6 (parent R4) — Saves still stress-free:** Overworld autosave and Continue work anywhere on the larger map. Visited-site state persists, and older saves still load.

## Constraints

- **C1 — Pilgrimage, not sandbox (initiative C6):** Roads and the active gate guide play. No resource farming, random battles or open-world quest dump.
- **C2 — Art standards:** All map tiles and markers follow epic-art-standards (the TileSet from 4.2).
- **C3 — Hub pattern intact:** Joppa and Jerusalem keep everything the hub epic built. Entering, leaving, the gate arrow, autosave and town poke still work.
- **C4 — Kid-readable labels:** Names in plain spelling. No copyrighted Bible text on screen (initiative C4).

## Done when

- The overworld is the full Near East map, painted with standards tiles, with R1 geography and R2 sites in correct relative positions, labeled.
- Joppa and Jerusalem are enterable from the new map and all hub smoke suites pass. Every other site can be entered and opens its blank default place. The gate arrow follows the registry.
- Joppa → Jerusalem and Joppa → Nineveh walk times meet the R4 calibration and are recorded.
- A whole-map view with "you are here" opens and closes without breaking play. Saves and Continue work across the map.

## Boundaries

- Not Jonah story beats (call, ship, storm, fish, Nineveh city). Nineveh is a placed site here, and the Jonah epic gives it a town or chapter.
- Not map encounters, demons on the map, or fast travel (later if playtests ask).
- Not historical-period accuracy debates. One timeless "prophets era" map is enough (initiative vision: shared timeless map).
- Not a full roster of every Old Testament place.

## References

- parent — `_bmad-output/initiative-the-prophets/initiative-the-prophets.md`, R7 R2 R4, C4 C6
- sibling — epic-hub-town (map scale was a calibration dial; this epic settles the first real geography), epic-art-standards (TileSet and markers)

## Notes

- Decision: 2026-12-02 — The map covers the whole Near East (Egypt to Mesopotamia), not only Jonah's region. Non-Jonah sites are labeled and locked.
- Decision: 2026-12-03 — No site is ever locked (initiative C7, the user's rule). This supersedes the line above. Story 2 (built, in review) shipped locked sites, so story 4 "Every site can be entered" opens them all; Jonah story 6.1 waits on it.
- Decision: 2026-12-02 — The map is built after the art standards and the licensed TileSet (4.2) and before the Jonah tutorial epic.
- Assumption: Map scale is about 1 tile ≈ 4–6 km near Israel. The east may compress further, with roads, so Mesopotamia stays minutes away. Recorded in the map doc and tuned by playtest.
- Open question: Tarshish is shown only as a sea edge or sign toward the far west, not as a placed site. Revisit when the Jonah epic designs the ship beat.
