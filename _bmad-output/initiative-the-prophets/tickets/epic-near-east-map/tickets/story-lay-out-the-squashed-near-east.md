---
id: 1
type: story
title: "Lay out the squashed Near East"
parent: epic-near-east-map
covers: [R1, R2, R4, R6]
after: ["4.2"]
refined: true
hitl: false
risk: medium
---

# Lay out the squashed Near East

## Description

The overworld becomes the world of the game: one top-down, TileMap-painted map of the ancient Near East on a compressed scale. Land, water, mountains and towns sit in roughly the right places relative to each other.

## Requirements

1. **Geography** (R1)
   **Given** the player is on the overworld
   **When** they explore or look at the whole map in the editor
   **Then** these features are present in correct relative positions:
   - the Mediterranean ("Great Sea") coast running south to north
   - the Nile and delta to the southwest, and Sinai and the Negev to the south
   - Galilee's sea, the Jordan, and the Dead Sea in a line down the rift
   - the Lebanon and Hermon ranges to the north, and the Judean hills inland from Joppa
   - the Syrian and Arabian desert filling the middle
   - the Euphrates and the Tigris to the east, with the Zagros edge beyond and a hint of the Persian Gulf at the southeast

2. **Sites** (R2)
   **Given** the map
   **When** the player reads the labels
   **Then** the required sites appear in plain-spelling labels, each placed correctly relative to coast, rivers and each other:
   - Gath-hepher, Joppa, Jerusalem, Nineveh, and a "toward Tarshish" sea edge to the west
   - Tyre, Sidon, Damascus, Samaria, Bethel, Jericho, Hebron, Beersheba, Gaza, Memphis and Babylon

3. **Routes and squashed time** (R4)
   **Given** normal walking speed
   **When** the player walks Joppa → Jerusalem and Joppa → Nineveh
   **Then** deep sea, high mountains and open desert block the way, so the eastern route bends north along the Fertile Crescent
   **And** Joppa → Jerusalem takes well under a minute and Joppa → Nineveh a few minutes at most, with the measured times and the scale written in `docs/world-map.md`

4. **Hub loop and saves intact** (R6, C3)
   **Given** the new map
   **When** the player enters and leaves Joppa and Jerusalem, follows the gate arrow, and Continues from autosave
   **Then** everything the hub epic built still works and the return spawns sit outside each town's marker
   **And** older saves whose overworld positions now fall in blocked or empty terrain load at a safe spawn instead of inside a wall or the sea

## Boundaries

- Locked-site behaviour and the registry are story 2. Here non-Jonah sites are labels and markers only.
- No map encounters, fast travel or Jonah beats.
- Tiles come only from the 4.2 TileSet. Gaps go on a follow-up list rather than into off-standard art.

## References

- parent — `_bmad-output/initiative-the-prophets/tickets/epic-near-east-map/epic-near-east-map.md`, R1 R2 R4 R6, C1–C4
- needs — epic-art-standards 4.2 (terrain TileSet)
- code — `game/scenes/overworld.tscn`, `game/scripts/overworld.gd`, `game/scripts/hub_town.gd` (return spawns), `game/scripts/smoke_verify_hub.gd`, `game/scripts/smoke_verify_top_down.gd`

## Notes

- A modern atlas is enough for the shape. Positions only need to be relatively right, not survey-true.
- Keep the map grid big enough to stay readable, but small enough that a child never feels lost. The whole-map view (story 3) helps.
