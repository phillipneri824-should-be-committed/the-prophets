---
title: 'Jonah Dialogue and Reply Memory Map'
status: 'approved'
owner: 'Tony DaWundaful'
approver: 'Tony DaWundaful'
---

# Dialogue and Reply Memory Map

## Shared Contract

- Required meaning is text-based.
- Every page has `speaker`, `text`, optional `emotion`, and optional `state_effect`.
- A Story Scene pauses controls and opens no gameplay map/dialogue overlap.
- Pressing or holding a key advances at most one irreversible page/action per press.
- Unknown dialogue IDs fail explicitly in development.

## Dialogue IDs

| ID | Chapter | Purpose | Required convergence |
| --- | --- | --- | --- |
| `jonah_call` (scene) | Gath-hepher | Auto-started call scene: neighbour greeting, heaven lines, reply, walk west | Main route to Joppa |
| `dlg.gath.animal_optional` | Gath-hepher | Optional help reaction | No progression effect |
| `dlg.gath.neighbor_memory` | Later/local callback | Reflect `call_reply` | One of two lines, then same route |
| `dlg.ship.boarding` | Ship | Establish protected crew | Same storm route |
| `dlg.ship.storm_escalation.1` | Ship | Frame wave 1 and storm source | Wave 1 |
| `dlg.ship.rescue` | Ship | Protected sailor/ship action | Same post-rescue state |
| `dlg.ship.storm_escalation.2` | Ship | Frame wave 2 | Wave 2 |
| `dlg.ship.storm_escalation.3` | Ship | Frame wave 3 | Overboard |
| `dlg.ship.overboard` | Ship | Required handoff | Fish entry |
| `dlg.fish.entry` | Fish | Establish non-horror interior | Puzzle 1 |
| `dlg.fish.reflection` | Fish | Prayer/reflection and recommission | Same escape route |
| `dlg.fish.escape` | Fish | Confirm escape | Road |
| `dlg.road.observation.optional` | Road | Optional geography/tone lines | No required effect |
| `dlg.nineveh.arrival` | Nineveh | Establish rescue/public action | Rescue 1 |
| `dlg.nineveh.rescue_1` | Nineveh | First rescue cue | Rescue 1 save |
| `dlg.nineveh.rescue_2` | Nineveh | Second rescue cue | Rescue 2 save |
| `dlg.nineveh.public_delivery` | Nineveh | Required warning | Repentance |
| `dlg.nineveh.repentance` | Nineveh | Canonical response | Coda |
| `dlg.coda.mercy_lesson` | Coda | Closing lesson and response | Final save |

## Reply Memory

`call_reply` (prototype key)

| Value | Immediate player meaning | Later Neighbor callback |
| --- | --- | --- |
| `enemies` | Jonah protests that Nineveh are enemies, then flees west. | Neighbour notes he shouted about Nineveh then ran west toward Joppa. |
| `silent` | Jonah answers with silence, then flees west. | Neighbour notes he went quiet then ran off. |

Required persistence:

- Store once when the call Story Scene finishes (not mid-scene).
- Preserve through save migration, checkpoint recovery, and completion.
- Read by neighbour reaction / hub memory lines only.
- Never use as inventory, combat, difficulty, route, reward, or ending state.
- Both values still Active-Gate to Joppa.

## Page-Level Input

1. A single non-echo key press advances one page.
2. Held keys do not repeat irreversible advances.
3. Choice focus moves up/down without confirming.
4. Pause stops the scene; Resume preserves the current page.
5. Close/unsafe save never commits a partial page.
