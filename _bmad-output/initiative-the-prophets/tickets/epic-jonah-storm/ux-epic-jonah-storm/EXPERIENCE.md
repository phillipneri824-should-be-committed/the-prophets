---
name: Jonah — ship and storm (experience contract)
status: final
updated: 2026-12-04
sources:
  - ../epic-jonah-storm.md
  - ./ux-epic-jonah-storm.md
  - ../../epic-jonah-call/ux-epic-jonah-call/DESIGN.md
  - ../../epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md
  - ../../../../../docs/art-standards.md
---

# Jonah: ship and storm — experience contract

Stories for [epic-jonah-storm](../epic-jonah-storm.md) link to the sections below. Conversation visuals stay in the call's [DESIGN.md](../../epic-jonah-call/ux-epic-jonah-call/DESIGN.md). The reasoning is in [ux-epic-jonah-storm.md](ux-epic-jonah-storm.md). Where a mockup disagrees with this file, this file wins.

## Foundation

- Inherits the call's conversation and story-scene rules: speaker bubbles, reply lists, the heaven balloon only when God speaks, emotes, in-world scenes, the "Saved" note, and Esc opening the pause menu.
- Godot 4, Windows, keyboard: arrow keys, Enter or Space, Esc, and the attack control already used on adventure chapters.
- Drawn on the 640 × 360 art-pixel canvas under the [art standards](../../../../../docs/art-standards.md). Towns stay top-down. This chapter's deck and hold are side-scrolling.
- Decided 2026-12-04: the call's talk layer holds. This chapter adds no new on-screen piece.

## Screens

| # | Surface | Reached from | Purpose | Covers |
|---|---------|--------------|---------|--------|
| S4–S10 | Call conversation pieces | Any talk, scene, save, or pause | Speaker bubble, reply list, heaven balloon, emote, story scene, "Saved", pause menu. Unchanged. | R1, R2 |
| S13 | Joppa boarding | The call's arrow, already pointing at Joppa | Jonah boards a ship sailing west toward Tarshish | R1 |
| S14 | Storm deck | Boarding | Side-scrolling crossing. Wind, waves, and cargo make the deck dangerous while the sailors struggle to keep the ship. Jonah is crossing to them. No ordinary enemies. Sailors cannot be harmed. The hatch is where the devil has gone below. | R1 |
| S15 | The hold | The hatch at the end of the deck | A short duel among the crates against the floating imp. He flashes when hit, then breaks into smoke and vows to come back. Jonah climbs back to the deck. | R1 |
| S16 | Overboard | The deck, after the climb | The sailors do not want to throw him. Jonah insists, in a reply. They throw him because he keeps asking. The last picture is the great fish coming and swallowing him. The inside of the fish is the next chapter. The devil's vow already happened in the hold. | R1 |

The hatch and the climb are the way between the deck and the hold. Checkpoints and the "Saved" note are states of these places.

## Key Flows

**F1 — Through the storm (R1)**
1. On the Joppa dock, a sailor hails Jonah. The player picks Jonah's words. He boards either way.
2. He crosses the deck to the sailors who are struggling to keep the ship. Wind, waves, and cargo are the danger. Sailors cannot be harmed.
3. He drops through the hatch. In the hold he fights a short duel among the crates against the floating imp. The imp flashes when hit, breaks into smoke, and vows to come back.
4. He climbs back to the deck. The sailors do not want to throw him over. *The climax:* Jonah insists, and they throw him because he keeps asking.
5. The last picture is the great fish coming and swallowing him. The inside of the fish is the next chapter.

**F2 — A fall or a lost fight (R2)**
- A fall on the deck returns Jonah to the last safe footing.
- A loss in the hold starts the duel again among the crates.
- Boarding stays done. Nothing is taken away.

**F3 — Quit and Continue (R2)**
- Quitting before the first safe spot replays the dock talk.
- After that, Continue returns him to the last safe footing. An unfinished duel starts again.
- Quitting during the overboard scene replays that scene. The swallow is the clear save.

## Mockups

[staging.html](wireframes/staging.html) is the approved rough staging of the path: dock, deck, hatch, hold, rail, and the four beats of the fish. Styled scenes wait until the stories are built. Where the sketch and this file disagree, this file wins.

## Voice and Tone

Plain spoken lines. The call's rules still apply: short enough for a parent to read aloud, paraphrased scripture, replies in Jonah's own words, and no reply that is the wrong one. He boards either way, and he is thrown either way.

| Where | Text |
|-------|------|
| Continue | "Jonah · The ship" |
| Dock, sailor | "This ship is bound for Tarshish. Coming aboard?" |
| Dock, Jonah | "Yes. Far from Nineveh." / "I need to get away." / "…" |
| Devil, as he turns to smoke | "I'll be back, with more of us. This ship is going down." |
| Sailors | "We can't throw you into the sea!" |
| Jonah insisting | "Throw me in. The storm wants me, not you." / "Please. You will be safe if I go." |
| Autosave | "Saved" / "Couldn't save" |

"…" on the dock is silence. At the rail both replies are spoken. The reply Jonah gave God in Gath-hepher does not change any line on the ship.

## Accessibility

- Brown text on white, the cursor as well as color, keyboard only, and no flashing. Same as the call.
- The swallow darkens the screen as a fade.

## Component Patterns

Behavior only. Sizes and colors for the talk pieces stay in the call's [DESIGN.md](../../epic-jonah-call/ux-epic-jonah-call/DESIGN.md). This chapter adds no new on-screen piece, so it has no DESIGN.md of its own.

| Piece | Behavioral rules |
|-------|------------------|
| Speaker bubble and reply list | Same as the call. Used for the dock talk, the devil's vow, and Jonah insisting. The imp's words use an ordinary bubble. Demon colors stay on his sprite. |
| Emote | Same as the call. On this ship, a sailor flinches with "!" when a swing passes through. Other chapters may show an unharmed person differently. |
| Saved note | Same as the call. |
| Heaven balloon | Unused in this chapter. God does not speak. |
| Deck danger | The ship shows it. The deck tilts, a wave's shadow crosses, a crate wobbles, and then it hits. No new icon. |
| Imp | The existing floating imp. Flashes when hit, then breaks into smoke. |

## State Patterns

| State | Surface | Treatment |
|-------|---------|-----------|
| Chapter start save | Deck, first safe spot | "Saved" shows once the crossing has begun. Later safe footings are quiet. Quitting before the first one replays the dock talk |
| Continue mid-chapter | Deck or hold | Returns Jonah to the last safe footing, the same place a fall would. An unfinished duel starts again |
| Quit during the overboard scene | Deck, after the climb | The scene replays from its start. The swallow is not saved yet |
| Chapter clear | The swallow | K0 the sailors throw him → K1 he hits the water → K2 the fish rises and opens its mouth → K3 the screen goes dark as he is swallowed, "Saved" shows, and the chapter ends. The inside of the fish is the next chapter |
| Swing at a sailor | Deck, wherever sailors stand | The swing passes through. The sailor flinches with "!". No harm |
| Save fails, pause, bubble edges, mashing | Carried from the call | Same treatment as the call |
| Offline, empty, permission | — | Do not apply. The game is offline and single-player |
