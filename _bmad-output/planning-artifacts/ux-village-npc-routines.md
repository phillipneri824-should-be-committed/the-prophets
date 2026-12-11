---
title: 'UX Spec: Village NPC Routines & Trivial Greetings (Gath-hepher)'
status: 'approved-direction'
owner: 'UX (Sally)'
approver: 'johnh'
date: '2026-12-10'
extends: 'ux-towns-and-overworld.md'
---

# Village NPC Routines & Trivial Greetings

This spec sets the rules for how ordinary villagers move through Gath-hepher and how the player can talk to them. It builds on the universal entry/exit rules in `ux-towns-and-overworld.md`.

## 0. Design Principle: RPG Defaults First

When a design question has a well-established answer in RPG conventions, use that answer as the first guess. Deviate only with a stated reason. Concretely:

- **A standing NPC means something.** If an NPC is stationary and standing in the open, they have a purpose: a quest, a clue, a joke, or a story beat. Ambient villagers are never stationary by default. They walk, pause, and go in and out of buildings.
- **Talking is one button.** Any talkable NPC uses the same `[E]` prompt (see the entry rule in `ux-towns-and-overworld.md`). Players learn it once.
- **Buildings are off-screen while occupied.** A villager who goes indoors disappears, as in classic RPG towns. No fade, no interior scene.
- **Nobody blocks the player for long.** Ambient NPCs yield. They never shove the player and never wedge permanently.

## 1. Routines

- **Each villager has a home** (one of the houses) **and 2–3 waypoints** on the footpath, side-street, and road network. Examples: home → shop doorway → well or market square → home.
- **Loop:** Walk the route. At each waypoint, pause for 3–8 seconds. At some waypoints the villager enters the building, stays 4–12 seconds, and comes back out.
- **Routes follow the paths.** Villagers walk only on road, side-street, and footpath tiles. They never cut across grass.
- **Villagers are never idle in the open for more than about 8 seconds.** This is the rule that keeps the village from reading as a set of statues.

## 2. Doorway & Spacing Etiquette

- **One occupant per doorway.** A doorway is reserved by a villager as they approach it and released when they come back out.
- **Queueing:** If a doorway is reserved, the villager waits one or two steps short of the threshold rather than clipping through anyone.
- **Indoors:** The villager is removed from the world while inside. They take no tile and cannot be talked to.
- **Density:** At most two villagers outdoors within the same small area at once. Otherwise the village reads as crowded, and the player's sightlines get messy.
- **Player priority:** A villager who meets the player on their path steps aside or waits about one second, then continues.

## 3. Trivial `[E]` Greetings

- **Reach and state:** When the player is in reach of a villager who is **walking or pausing** (not indoors), the `[E] Talk` prompt appears above them. This follows the universal entry rule.
- **Response:** Pressing `E` stops the villager, turns them to face Jonah, shows one greeting line, and then resumes the route after a short beat.
- **Pool:** Each villager draws from a shared pool of everyday lines. A villager does not repeat the same line on consecutive talks. Lines are generic and non-quest.
- **Story gate:** Before the Call is heard, villagers still exist and move, but they show no `[E] Talk` prompt. This keeps the opening call staging clean. After the Call is heard, greetings are enabled. (Approved default. Tune later if playtesting shows players want to talk to villagers before the Call.)
- **Neighbour unchanged:** The Neighbour remains a scripted story NPC with its own dialogue. It is not part of the ambient routine system.

## 4. Tuning Knobs (Starting Values)

| Knob | Starting value | Notes |
| --- | --- | --- |
| Ambient villagers | 10 | Current count is 4 plus 6 routine-driven villagers (approved at routines checkpoint) |
| Waypoint pause | 3–8 s | Per waypoint |
| Indoor stay | 4–12 s | Randomized per visit |
| Max outdoor villagers in one area | 2 | Soft cap, enforced by routing |
| Line pool | 8–12 lines | Shared across villagers |

## 5. Out of Scope (Deferred)

- Villager roles, names, and story significance.
- Villager dialogue trees. Only the one-line greeting pool is in scope.
- Routines inside interiors. Interiors are a separate spec.
- Pre-Call greetings (possible later, as a playtest-driven change).
