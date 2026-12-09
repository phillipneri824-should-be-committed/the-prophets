---
title: 'Jonah Beat Script'
status: 'approved'
owner: 'Tony DaWundaful'
approver: 'Tony DaWundaful'
---

# Jonah Beat Script

Dialogue pages are deliberately paraphrased. Stable IDs and state effects are authoritative; final line polish may change without changing scene intent, route, or outcome.

| Order | Chapter / beat | Trigger and player action | Required staging and dialogue | State effect | Safe boundary |
| ---: | --- | --- | --- | --- | --- |
| 1 | Gath-hepher arrival | New Jonah run opens in town; chapter-start save runs. | Town loads; call Story Scene auto-starts after a short entry delay. | `chapter=the_call`, `site=gath_hepher`. | Start-of-chapter save |
| 2 | Optional animal aid | Interact with the harmless local animal and complete the local nuisance. | No required line; short reaction rewards care. Ignoring it never blocks progression. | Optional local reward/flag only. | Before and after interaction |
| 3 | The call | Required in-world Story Scene auto-plays. | Prototype `jonah_call`: neighbour greeting, skyward light/heaven balloon, no physical God figure. | `narrative_charge=nineveh_warning`; `heard_call`. | Replay unfinished scene from start |
| 4 | Remembered reply | Select one reply once (`enemies` or `silent`). | Ask step in `jonah_call`; both replies still flee west. | `call_reply=enemies` or `silent` (committed only on scene finish). | Store reply atomically at scene end |
| 5 | Opposite departure | Jonah walks west; neighbour reacts by reply. | Face left, walk toward Joppa gate; neighbour `text_by_reply`. | Active Gate points Joppa; Narrative Charge remains Nineveh. | After call scene finish |
| 6 | Gath-hepher clear | Reach the Joppa exit / overworld handoff. | Neighbour hub line may still reflect `call_reply`. | `chapter_clear_pending_the_call` / chapter clear. | Chapter clear |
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

- Beats 4 and 5 are the only tonal branch (`enemies` / `silent`).
- Both replies merge into the same west-to-Joppa departure; neither offers going to Nineveh.
- No scene after beat 6 checks the reply for route, difficulty, completion, or ending.
- Only neighbour memory lines may reflect the stored `call_reply`.
