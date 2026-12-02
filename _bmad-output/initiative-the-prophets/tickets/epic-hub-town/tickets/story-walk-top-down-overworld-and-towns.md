---
id: 5
type: story
title: "Walk top-down overworld and towns"
parent: epic-hub-town
covers: [R4, R3, R1]
after: [4]
refined: true
hitl: false
risk: medium
---

# Walk top-down overworld and towns

## Description

The pilgrimage overworld and hub towns stop feeling like side-strips: the player walks a true top-down 2D plane in eight directions with WASD (Final Fantasy / Shining Force weight), while enter/leave, guidance, autosave, and the existing town poke still work.

## Requirements

1. **Top-down overworld plane** (R4, R3)
   **Given** the playable project boots to the overworld
   **When** the playtester walks with WASD (including diagonals)
   **Then** movement is on a top-down map plane toward Joppa and Jerusalem (not limited to a left/right platform strip)
   **And** labels/relative placement still read as a pilgrimage atlas

2. **Top-down towns** (R4, R1)
   **Given** the player enters Joppa or Jerusalem
   **When** they explore with WASD in eight directions
   **Then** the town is a top-down encampment they can walk around on a plane
   **And** Harbor Friend talk, odd-job, and campfire blessing remain reachable and usable

3. **Prior loop still works** (R3, R1, R2)
   **Given** top-down movement is in place
   **When** the playtester travels town↔overworld, uses the gate arrow, Continues from autosave, and runs the short poke
   **Then** enter/leave, upper-left arrow (overworld only), autosave/Continue, and poke cancel/leave rules still hold
   **And** adventure exit still loads the side-scroller adventure path (not converted to top-down)

## Boundaries

- Must not change: stress-free saves/soft-fail; innocents unharmable; poke never gates leave; odd-job still visit-only; blessing still durable and odd-job-gated.
- Not a full art pass or tilemap polish beyond placeholder top-down readability.
- Not map combat / farm encounters.
- Not converting adventure chapters to top-down.
- Must not rewrite frozen acceptance of stories 1–4 plans; this story owns the plane conversion.

## References

- parent — `_bmad-output/initiative-the-prophets/tickets/epic-hub-town/epic-hub-town.md`, Requirements R4 R3 R1; Done when (top-down)
- siblings — stories 1–4 (built scaffolding; map plane incomplete)

## Notes

- Decision: 2026-12-02 — Eight-direction WASD on overworld and towns (epic replan).
- Open question: Jumping on overworld/towns (keep / remove / adventure-only)—undecided; stub clearly until settled.
- High-risk check if build goes wrong: confirm town poke and portals still work after the movement rewrite.
