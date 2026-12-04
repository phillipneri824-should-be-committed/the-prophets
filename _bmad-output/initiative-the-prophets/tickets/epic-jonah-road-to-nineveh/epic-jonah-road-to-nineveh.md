---
tracker_id: ""
id: 9
type: epic
title: "Jonah: road to Nineveh"
parent: initiative-the-prophets
covers: ["R1", "R5", "R7"]
sources:
  - "_bmad-output/initiative-the-prophets/initiative-the-prophets.md"
  - "_bmad-output/initiative-the-prophets/tickets/epic-jonah-tutorial/epic-jonah-tutorial.md"
companions: []
after: ["epic-jonah-great-fish"]
risk: medium
refined: true
---

# Jonah: road to Nineveh

## Description

The fourth beat of Jonah's campaign and the payoff of the Near East map. Jonah lands on the coast, Nineveh's story opens, and he walks the long road north around the desert to reach it. On the way, a traveler needs help. Helping costs something now and pays off in Nineveh, which epic-jonah-tutorial builds. It starts from the fish's hand-off (Jonah on the coast).

## Outcome

A child feels the distance from the sea to Nineveh by walking it, and chooses for themselves whether to stop and help someone on the way.

## Requirements

- **R1 (parent R7) — Road to Nineveh:** After Jonah lands, Nineveh's story opens and the guidance arrow points to it. Nineveh was always enterable (initiative C7), in a before-the-story state until now. The player walks the overworld to Nineveh; there is no cut or fast travel. Met when Nineveh's story opens and Nineveh can be reached on foot with the arrow pointing to it the whole way.
- **R2 (parent R5) — Roadside mercy, the choice:** On the road to Nineveh, an optional traveler needs help. Helping costs the player something now (a detour or an item), and the campaign remembers that Jonah helped. Walking past is framed as a missed bonus. No guilt text, no karma meter. Met when both choices reach Nineveh and the save records which one was made.

## Constraints

- **C1 — No karma (initiative R5):** No meter, score or guilt text for passing the traveler by.
- **C2 — Innocents unharmable (initiative C2):** The traveler cannot be harmed.
- **C3 — Pilgrimage, not sandbox (initiative C6):** The road and the arrow guide play.

## Done when

- From the coast, the player walks to Nineveh with the arrow pointing to it, and Nineveh can be entered.
- The traveler can be helped or passed by, and the choice is saved.
- Saves and Continue work along the road.

## Boundaries

- Not the payoff of the mercy (epic-jonah-tutorial, in Nineveh).
- Not overworld encounters (epic-overworld-encounters, after Jonah).
- Not fast travel.

## References

- parent — `_bmad-output/initiative-the-prophets/initiative-the-prophets.md`, Requirements R5 R7, Constraint C6
- source — `_bmad-output/initiative-the-prophets/tickets/epic-jonah-tutorial/epic-jonah-tutorial.md` (beat design settled 2026-12-03; old R4 and the choice half of R5 moved here)
- map — `docs/world-map.md`
- after — epic-jonah-great-fish (Jonah on the coast)

## Notes

- Decision: 2026-12-03 — Split out of the Jonah tutorial epic as its own beat epic.
- Decision: 2026-12-03 — No site is ever locked (initiative C7): Nineveh is always enterable, and this beat opens Nineveh's story rather than unlocking the site.
- Decision: 2026-12-03 — Draft story cut, to be confirmed when this epic is sliced: walk the road to Nineveh · help or pass the traveler.
