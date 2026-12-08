---
title: 'Jonah Beat Script'
status: 'pending-approval'
owner: 'Tony DaWundaful'
approver: 'Tony DaWundaful'
---

# Jonah Beat Script

Dialogue pages are deliberately paraphrased. Stable IDs and state effects are authoritative; final line polish may change without changing scene intent, route, or outcome.

| Order | Chapter / beat | Trigger and player action | Required staging and dialogue | State effect | Safe boundary |
| ---: | --- | --- | --- | --- | --- |
| 1 | Gath-hepher arrival | New Jonah run opens in town. Move, inspect controls, and meet the town. | `dlg.gath.neighbor_greeting`: Neighbor orients Jonah; animal-nuisance route is visible but optional. | `chapter=the_call`, `site=gath_hepher`, Active Gate shows call location. | Start-of-chapter save |
| 2 | Optional animal aid | Interact with the harmless local animal and complete the local nuisance. | No required line; short reaction rewards care. Ignoring it never blocks progression. | Optional local reward/flag only. | Before and after interaction |
| 3 | The call | Enter the call marker. Control locks for the required Story Scene. | `dlg.gath.call_receive`: Skyward light and heaven balloon direct Jonah to Nineveh and the required warning. No physical God figure. | `narrative_charge=nineveh_warning`; call received flag. | Replay full unfinished scene or resume before call |
| 4 | Remembered reply | Select one reply once. Held input advances no more than one page. | `dlg.gath.reply_choice`: guarded-duty or run-away tone. | `reply.call.initial=reply.guard-duty` or `reply.run-away`. | Store reply atomically |
| 5 | Opposite departure | Follow the newly visible Active Gate toward Joppa. | `dlg.gath.departure`: brief self-routing line clarifies choice without changing canon. | Active Gate points Joppa; Narrative Charge remains Nineveh. | After call reply |
| 6 | Gath-hepher clear | Reach the Joppa exit. | Neighbor callback may reflect the stored reply without repeating the required call. | `chapter=gath_hepher_complete`, visited state persists. | Chapter clear |
| 7 | Joppa boarding | Enter harbor handoff and board the ship. | `dlg.ship.boarding`: Captain orients Jonah; sailors are visibly protected Innocents. | `chapter=ship_storm`, `site=ship_deck`. | Boarding boundary |
| 8 | Storm framing | Deck begins moving. | `dlg.ship.storm_escalation.1`: The storm is sent by the Lord; Demons are separate manifestations. | Wave phase 1 starts. | Before wave 1 |
| 9 | Demon wave 1 | Defeat 2 Demons while preserving sailors/ship objectives. | Short action bark. No sailor can be targeted. | Wave 1 complete; optional rescue setup. | Phase Checkpoint |
| 10 | Ship rescue interlude | Complete the brief stabilization/protection action. | `dlg.ship.rescue`: Captain points to a protected sailor or ship object. | Rescue flag durable; no optional power requirement. | After rescue |
| 11 | Demon wave 2 | Defeat 3 Demons. | `dlg.ship.storm_escalation.2`: Pressure rises, but the storm source remains the Lord. | Wave 2 complete. | Phase Checkpoint |
| 12 | Demon wave 3 | Defeat 4 Demons. | `dlg.ship.storm_escalation.3`: Jonah and crew realize the final handoff is unavoidable. | Wave 3 complete. | Phase Checkpoint |
| 13 | Overboard | Enter the required climax trigger. | `dlg.ship.overboard`: Jonah is thrown overboard; transition is staged without gore. | `chapter=great_fish`, fish entry boundary. | Overboard handoff |
| 14 | Fish entry | Arrive in the alive, luminous interior. | `dlg.fish.entry`: concise orientation and no-horror cue. | Puzzle 1 state initialized. | Fish entry |
| 15 | Fish puzzle 1 | Redirect one harmless current/structure to open the first route. | Local cue; no trivia gate. | Puzzle 1 durable, fresh Checkpoint. | After puzzle 1 |
| 16 | Fish puzzle 2 | Complete the second local route change and reach the reflection space. | Local cue plus a playful environmental twist. | Puzzle 2 durable, reflection unlocked. | Before reflection |
| 17 | Reflection and recommission | Complete the compact pause/interaction. | `dlg.fish.reflection`: Jonah reflects and receives the renewed Nineveh obligation. | `narrative_charge=nineveh_warning`, recommissioned flag. | Before escape |
| 18 | Fish escape | Reach the authored exit. | `dlg.fish.escape`: a clear safe completion line. | `chapter=road_to_nineveh`. | Escape boundary |
| 19 | Road to Nineveh | Follow the persistent direct guidance; optional encounters remain off-route. | Short route observations only. | Active Gate points Nineveh; visited sites persist. | At authored road boundaries |
| 20 | Nineveh arrival | Enter the city district. | `dlg.nineveh.arrival`: establish the public action and rescue pressure. | `chapter=nineveh`, rescue 1 initialized. | City entry |
| 21 | Rescue 1 | Protect or guide resident A from the localized disruption. | `dlg.nineveh.rescue_1`: short protection cue. | Resident 1 safe; durable rescue flag. | Rescue Checkpoint |
| 22 | Rescue 2 | Protect or guide resident B from the localized disruption. | `dlg.nineveh.rescue_2`: short protection cue. | Resident 2 safe; delivery unlocked. | Rescue Checkpoint |
| 23 | Public delivery | Reach the public action marker. | `dlg.nineveh.public_delivery`: Jonah delivers the warning. | Warning delivered flag; response staging begins. | Before public scene |
| 24 | Repentance | Watch the bounded response. | `dlg.nineveh.repentance`: collective response; no quiz or alternate outcome. | Repentance state and relented-judgment state persist. | Campaign result save |
| 25 | Plant coda | Enter the non-combat shelter scene and witness loss. | `dlg.coda.mercy_lesson`: Jonah reacts; the closing divine cue explains the mercy lesson. | `chapter=complete`, final Campaign state. | Final Safe Resume Point |

## Convergence Rules

- Beats 4 and 5 are the only tonal branch.
- Both replies merge before the departure gate.
- No scene after beat 6 checks the reply for route, reward, difficulty, completion, or ending.
- Only `dlg.gath.neighbor_memory` may produce a later two-line callback keyed to the stored reply.
