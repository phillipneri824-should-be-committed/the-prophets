---
title: "Jonah: ship and storm — epic UX"
template: ux-epic
companions: [EXPERIENCE.md]
status: final
created: 2026-12-04
updated: 2026-12-04
sources:
  - ../epic-jonah-storm.md
  - ../../epic-jonah-call/ux-epic-jonah-call/ux-epic-jonah-call.md
  - ../../epic-jonah-call/ux-epic-jonah-call/DESIGN.md
  - ../../epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md
  - ../../../../../docs/art-standards.md
  - ../../../initiative-the-prophets.md
---

# Jonah: ship and storm — epic UX

## Table of Contents

The builder contract is [EXPERIENCE.md](EXPERIENCE.md). This file records how the design was decided.

- [Context and inherited system](#context-and-inherited-system)
- [Screens and IA](#screens-and-ia)
- [Flows and journeys](#flows-and-journeys)
- [States and edge cases](#states-and-edge-cases)
- [Component and visual deltas](#component-and-visual-deltas)
- [Microcopy and accessibility](#microcopy-and-accessibility)
- [Mockups and visual references](#mockups-and-visual-references)
- [System impact and deferred](#system-impact-and-deferred)
- [Open questions](#open-questions)

## Context and inherited system

- **Epic:** [Jonah: ship and storm](../epic-jonah-storm.md). Boarding at Joppa, a side-scrolling storm deck, one devil fight, then overboard at Jonah's request (R1). Chapter autosave at start and clear, with checkpoint retry (R2). No `prd-epic`. No architecture spine for this epic.
- **Parent system:** no initiative `ux-system`. Conversation and story-scene rules are inherited read-only from the call: [DESIGN.md](../../epic-jonah-call/ux-epic-jonah-call/DESIGN.md) and [EXPERIENCE.md](../../epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md). Visual floor is [art standards](../../../../../docs/art-standards.md): 640 × 360 canvas, Kenney Tiny, demon-only accent colours.
- **What the call already settles, and this epic reuses:** in-world story scenes with movement locked and no letterbox, "Story" tag, or skip; speaker bubbles over the speaker's head; reply lists inside Jonah's bubble (2–4 options, words not labels, choices change lines and never the path); heaven balloon and light only when God speaks, with no figure; "!" and "?" emotes; "Saved" / "Couldn't save"; Esc opens the pause menu even mid-scene, and quitting mid-scene replays that scene from the start.
- **What the game already has underneath:** adventure chapters use side-scroller physics (jump, fall, attack) while towns stay top-down; chats and story scenes lock walking, jumping, and attacking; Joppa is already a top-down hub; a tiny adventure stub exists and is not this chapter; the core-loop demon is a floating imp with idle, hit, and a smoke-puff defeat.
- **Local DESIGN.md:** omitted. Decided with the user on 2026-12-04: the call's talk layer holds, and this chapter adds no new on-screen piece.

## Screens and IA

Confirmed with the user on 2026-12-04. The devil's space is the hold. The run finishes at a hatch, Jonah drops in and fights among the cargo, then climbs back to the deck. The overboard scene plays on the deck after that. Boarding at Joppa stays, because the chapter still starts there. The hatch and the climb are the way between the deck and the hold.

Inherited surfaces keep their call ids (speaker bubble S4, reply list S5, heaven balloon S6, emote S7, story scene S8, autosave S9, pause S10). New places continue from S13.

| # | Surface | Reached from | Purpose | Covers |
|---|---------|--------------|---------|--------|
| S13 | Joppa boarding | The call's arrow, already pointing at Joppa | Jonah boards a ship sailing west toward Tarshish | R1 |
| S14 | Storm deck | Boarding | Side-scrolling crossing. Wind, waves, and cargo make the deck dangerous while the sailors struggle to keep the ship. Jonah is crossing to them. No ordinary enemies. Sailors cannot be harmed. The hatch is where the devil has gone below. | R1 |
| S15 | The hold | The hatch at the end of the deck | A short duel among the crates against the floating imp. He flashes when hit, then breaks into smoke and vows to come back. Jonah climbs back to the deck. | R1 |
| S16 | Overboard | The deck, after the climb | The sailors do not want to throw him. Jonah insists, in a reply. They throw him because he keeps asking. The last picture is the great fish coming and swallowing him. The inside of the fish is the next chapter. The devil's vow already happened in the hold. | R1 |

Checkpoints and the "Saved" note are states of these places, carried from the call and from R2.

## Flows and journeys

Confirmed with the user on 2026-12-04. The steps are in [EXPERIENCE.md](EXPERIENCE.md#key-flows).

**F1 — Through the storm (R1).** A sailor hails Jonah on the dock and the player picks his words. He boards either way, crosses to the sailors, drops through the hatch, and fights a short duel. The imp vows as he turns to smoke. Jonah climbs back. *The climax:* the sailors hold back, he insists, and they throw him because he keeps asking. The great fish comes and swallows him.

**F2 — A fall or a lost fight (R2).** A fall returns him to the last safe footing. A lost duel starts again among the crates. Boarding stays done. Nothing is taken away.

**F3 — Quit and Continue (R2).** Quitting before the first safe spot replays the dock talk. After that, Continue returns him to the last safe footing. Quitting during the overboard scene replays that scene. The swallow is the clear save.

## States and edge cases

Confirmed with the user on 2026-12-04.

Decided with the user on 2026-12-04: the first "Saved" shows at the first safe spot on the deck, once the crossing has begun. Quitting before that replays the dock talk. The cleared "Saved" is the great fish swallowing Jonah.

Decided with the user on 2026-12-04: after that first save, Continue returns Jonah to the last safe footing, the same place a fall would. An unfinished duel starts again. Quitting during the overboard scene replays that scene. The swallow is the clear save.

Decided with the user on 2026-12-04. The swallow plays in four beats: K0 the sailors throw him → K1 he hits the water → K2 the fish rises and opens its mouth → K3 the screen goes dark as he is swallowed, "Saved" shows, and the chapter ends. The inside of the fish is the next chapter.

Decided with the user on 2026-12-04: a swing at a sailor passes through. The sailor flinches with a "!". Nothing else happens. Sailors cannot be harmed.

| State | What happens |
|-------|----------------|
| First "Saved" | At the first safe spot on the deck. Later safe footings are quiet. Quitting before the first one replays the dock talk |
| Continue after that | Last safe footing, the same place a fall would. An unfinished duel starts again |
| Quit during overboard | The scene replays from its start |
| Swallow | K0 thrown → K1 hits the water → K2 the fish rises and opens its mouth → K3 the screen goes dark as he is swallowed, "Saved" shows, chapter ends |
| Swing at a sailor | Passes through. A "!" flinch. No harm |
| "Couldn't save", pause, bubble edges, button mashing | Same as the call |

Bubble, pause, and save-failure behavior is carried from the call. The rows above are the storm's own cases.

## Component and visual deltas

Confirmed with the user on 2026-12-04.

God does not speak in this chapter, so the heaven balloon is unused here. The vow, the dock talk, and Jonah's insisting use the call's speaker bubble and reply list. The sailor's flinch is the call's "!" emote. "Saved" is the call's note.

Decided with the user on 2026-12-04: the ship itself shows the danger. The deck tilts, a wave's shadow crosses, a crate wobbles, and then it hits. No new icon.

No new on-screen piece is needed. The call's bubble, reply list, "!" emote, and "Saved" note cover the talk and the flinch. The imp keeps the demon colors on his sprite. His words stay in an ordinary speaker bubble. Local DESIGN.md stays omitted.

| Piece | Where it comes from |
|-------|---------------------|
| Speaker bubble, reply list | The call. Dock talk, the vow, Jonah insisting |
| "!" emote | The call. Sailor flinch, and any other reaction |
| "Saved" note | The call |
| Heaven balloon | Unused. God does not speak in this chapter |
| Deck danger | The ship: tilt, wave shadow, wobbling crate, then the hit. No new icon |
| Imp | Existing demon. Flash on hit, smoke when beaten. Demon colors on the sprite only |

## Microcopy and accessibility

Confirmed with the user on 2026-12-04.

The call's writing rules still apply: short spoken sentences a parent can read to a 6-year-old, paraphrased scripture, replies in Jonah's own words, and no reply that reads as the wrong answer. "Saved" and "Couldn't save" stay as they are.

Decided with the user on 2026-12-04: the lines are plain. Jonah's insistence sounds like "Throw me in. The storm wants me, not you."

Decided with the user on 2026-12-04. On the dock the sailor says "This ship is bound for Tarshish. Coming aboard?" Jonah can answer "Yes. Far from Nineveh.", "I need to get away.", or "…". He boards either way.

Decided with the user on 2026-12-04. As he turns to smoke, the devil says "I'll be back, with more of us. This ship is going down."

Decided with the user on 2026-12-04. The sailors say "We can't throw you into the sea!"

Decided with the user on 2026-12-04. Jonah's replies are "Throw me in. The storm wants me, not you." or "Please. You will be safe if I go." He is thrown either way. There is no silent reply at the rail.

Decided with the user on 2026-12-04: Continue names this chapter "Jonah · The ship".

| Where | Text |
|-------|------|
| Continue | "Jonah · The ship" |
| Dock, sailor | "This ship is bound for Tarshish. Coming aboard?" |
| Dock, Jonah | "Yes. Far from Nineveh." / "I need to get away." / "…" |
| Devil, as he turns to smoke | "I'll be back, with more of us. This ship is going down." |
| Sailors | "We can't throw you into the sea!" |
| Jonah insisting | "Throw me in. The storm wants me, not you." / "Please. You will be safe if I go." |
| Autosave | "Saved" / "Couldn't save" |

"…" on the dock is a quiet answer. At the rail both replies are spoken, and he is thrown either way. He boards either way. Readability stays with the call: brown on white, the cursor as well as color, keyboard, and no flashing. The swallow darkens the screen as a fade.

## Mockups and visual references

Confirmed with the user on 2026-12-04. The rough staging is the reference. Styled scenes wait until the stories are built.

| Sketch | Shows |
|--------|--------|
| [wireframes/staging.html](wireframes/staging.html) | Dock, deck, hatch, hold, rail, and the four beats of the fish. Arrow keys move between them. On the fish, the numbered buttons step the beats. Where this sketch and the experience contract disagree, the contract wins. |

## System impact and deferred

Confirmed with the user on 2026-12-04.

Decided with the user on 2026-12-04: the "!" flinch when a swing passes through a sailor belongs to this ship. Other chapters show "you cannot hurt them" in their own way. The swing still does nothing to a person. That rule is already the whole game.

No new visual spec, and no new piece for the rest of the game. Talk, "Saved", pause, and Continue stay as the call defined them. This chapter only adds the name "Jonah · The ship".

| Item | Where it lives |
|------|----------------|
| Sailor flinch | This chapter |
| Styled scenes of the six places | Deferred until the stories are built. The rough staging is the reference until then |
| Inside the fish | The next chapter. This one ends on the swallow |

## Open questions

Decided with the user on 2026-12-04: this chapter stands alone. The dock and the rail use the lines already written, whatever Jonah said to God in Gath-hepher. No open questions remain.
