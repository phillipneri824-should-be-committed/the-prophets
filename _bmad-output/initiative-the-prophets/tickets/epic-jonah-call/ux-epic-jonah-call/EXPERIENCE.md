---
name: Jonah — the call (experience contract)
status: final
updated: 2026-12-03
sources:
  - ../epic-jonah-call.md
  - ./ux-epic-jonah-call.md
  - ./DESIGN.md
  - ../../../../../docs/art-standards.md
---

# Jonah: the call — experience contract

Stories for [epic-jonah-call](../epic-jonah-call.md) link to the sections below. Visual specs (sizes, colours, fonts) are in [DESIGN.md](DESIGN.md), and the reasoning behind each decision is in [ux-epic-jonah-call.md](ux-epic-jonah-call.md). The mockups in [mockups/](mockups/) show the intent; where they disagree with this file or DESIGN.md, this file and DESIGN.md win.

## Foundation

- Godot 4, Windows, keyboard only in this epic: arrow keys, Enter or Space, Esc.
- Everything is drawn in the 640 × 360 art-pixel canvas under the [art standards](../../../../../docs/art-standards.md).
- Story scenes play in the town view itself. There are no letterbox bars, no storybook panels and no on-screen "Story" tag.
- The conversation pieces here (speaker bubble, reply list, heaven balloon, emotes) are the game-wide standard. They replace the old bottom-centre conversation box everywhere, and later Jonah beats and later prophets reuse them.

## Screens

| # | Surface | Reached from | Purpose | Covers |
|---|---------|--------------|---------|--------|
| S1 | Title screen | Game boot | Game title over the Gath-hepher scene, dimmed. "Continue" (with the saved prophet and chapter under it) and "New game" | R1, R2 |
| S12 | Prophet selection | Title screen, New game | One open card per prophet whose story is built, showing sprite, name and chapter count. Nothing is ever locked. In this epic the only entry is Jonah | R1 |
| S2 | Gath-hepher town | Jonah's new game; its map marker | Jonah's top-down home town, built on the hub town pattern | R1 |
| S3 | Gath-hepher map marker | Overworld | Enterable site on the Near East map | R1 |
| S8 | Story scene | Scripted triggers | Movement locks, lines and emotes play, then control returns. Nothing on screen marks the scene | R3 |
| S4 | Speaker bubble | Every conversation and story line | A line above the speaker's head | R3, R5 |
| S5 | Reply list | Inside Jonah's speaker bubble | Choose Jonah's reply | R5 |
| S6 | Heaven balloon and light | Story scenes where God speaks | God's words, pinned to the top of the screen, tail pointing up off the screen, no figure | R4 |
| S7 | Emote | Scenes and NPC reactions | "!" or "?" with a hop | R3 |
| S9 | Autosave note | Chapter start and chapter clear | "Saved" for about 1 s | R2 |
| S10 | Pause menu slots and Continue | Esc, including mid-scene and mid-chat | Slot labels name the prophet and chapter; Continue restores campaign progress | R2 |
| S11 | Overworld guidance arrow | Overworld after the call | The existing upper-left arrow, now pointing to Joppa | R1 |

Mockups: [title-and-select.html](mockups/title-and-select.html) covers S1 and S12; [call-scene.html](mockups/call-scene.html) covers S4–S8.

## Key Flows

**F1 — First play: the call (R1, R3, R4, R5)**
1. Title screen → New game → Jonah on prophet selection.
2. Fade into Gath-hepher. The chapter-start autosave runs and "Saved" shows.
3. The scene starts and movement locks. A neighbour greets Jonah in a speaker bubble, and Jonah answers.
4. Jonah faces the sky with "!". The light fades in, and God speaks in the heaven balloon: Jonah's name, then the charge to go to Nineveh. *This is the climax.*
5. "?" appears, then Jonah's reply list. The player picks a reply, and the choice is stored.
6. Jonah turns and walks west, the wrong way. The neighbour's reaction depends on the stored reply.
7. Control returns. Jonah leaves by the west gate onto the overworld. The chapter-clear autosave runs, "Saved" shows, and the arrow points to Joppa.

**F2 — Quit and Continue (R2, R5)**
1. After the call, the player opens the pause menu and quits.
2. On the next launch, the title screen shows Continue with "Jonah · The call" under it. Continue returns to the last save with the arrow still pointing to Joppa.
3. If Jonah walks back into Gath-hepher, the neighbour's line still reflects the stored reply. This proves R5.

**F3 — Pause during a scene (R3)**
- Esc opens the pause menu and freezes the type-out. Resume continues the same line.
- Quitting mid-scene saves nothing from the scene. On Continue the scene replays from its start and asks the reply again.

**F4 — Hub chat with the new bubble (game-wide)**
- NPCs in Joppa and Jerusalem talk in speaker bubbles over their heads, with the same pace controls.
- Esc opens the pause menu. A chat ends with the "Shalom and farewell" reply, or when the player walks away from the NPC.
- Odd-job and upgrade choices use the reply list.

## Component Patterns

These are behavioural rules. Visual specs are in [DESIGN.md › Components](DESIGN.md#components).

| Component | Behavioural rules |
|-----------|-------------------|
| Speaker bubble | Floats above the speaker's head with its tail pointing down at them, Monkey Island style. Text types out at a normal reading pace. The first Enter or Space finishes the line; the next one advances. Holding the button does nothing more. A ▼ bobs when the line is complete. At most 5 lines, 210 px wide. |
| Reply list | Lives inside Jonah's own bubble. 2 to 4 options, one line each, written as Jonah's own words. Up and Down move the ▶ cursor, which starts on the first option and wraps. Enter or Space picks. Input is ignored for about 0.25 s after the list appears. The choice is stored in campaign progress. It changes later lines and reactions, never the story path. |
| Heaven balloon | Always pinned top-centre, with the tail pointing up off the screen. No figure or face is ever shown. The light fades in over about 0.6 s before it and fades out before the reply list; it never flashes. Same pace controls as the speaker bubble. |
| Emote | "!" or "?" pops above a character with a 4 px hop, holds about 0.8 s, then goes. No longer acting than that. |
| Story scene | Locks player movement. Cannot be skipped. Esc opens the pause menu. Each scene plays once; afterwards the town is in its after-scene state. |
| Autosave note | Shows "Saved" for about 1 s at chapter start and chapter clear. Shows "Couldn't save" in the same place if writing fails, and play continues. |
| Title menu | Same ▶ cursor as the reply list. Continue is hidden when there's no save. New game over an existing save asks first, with No selected. Esc goes back on title and selection screens. |
| Prophet selection | Shows every built prophet, all open, as cards in a row. The arrow keys move between cards; Enter starts that prophet's new game. No locked cards, and no one-line hooks for now. |

## State Patterns

| State | Surface | Treatment |
|-------|---------|-----------|
| Speaker near the left or right edge | S4 | The bubble slides back inside the screen; the tail moves to keep pointing at the speaker |
| Speaker near the top, or the heaven balloon is showing | S4 | The bubble flips below the speaker, with the tail pointing up |
| Line longer than 5 lines | S4, S6 | Not allowed: writers split it into two lines |
| Speaker off camera | S8 | Scenes frame every speaker on screen |
| Mashing Enter | S4, S5, S6 | One step per press; the reply-list input guard stops accidental picks |
| Pause during type-out | S8 | The type-out freezes and resumes where it stopped |
| Quit mid-scene | S8 | Nothing from the scene is saved; it replays from the start on Continue |
| No save yet | S1 | Continue hidden; New game selected |
| Save can't be read | S1 | "That save couldn't be loaded." New game still works |
| Save from before this epic | S1, S10 | Loads into its saved scene; Jonah's story counts as not started; the arrow points to Gath-hepher |
| New game while a save exists | S1 | "Start a new game? Your Continue save will be replaced. Saves in your slots are kept." No selected by default |
| Autosave fails | S9 | "Couldn't save"; play continues |

## Voice and Tone

| Do | Don't |
|----|-------|
| Short spoken sentences a parent can read aloud to a 6-year-old | Long speeches, or more than 5 lines in a bubble |
| Paraphrase God in plain modern English: "Get up and go to Nineveh, that great city." | Quote any Bible translation on screen (epic C2) |
| Write replies as Jonah's words: "Nineveh? But they're our enemies!" | Describe the reply: "Refuse angrily" |
| Let "…" be a real reply the world reacts to | Write a reply that reads as the wrong answer |
| "Saved" · "Couldn't save" · "That save couldn't be loaded." | Error codes or blame |
| End hub chats with "Shalom and farewell" | "Bye" or "Leave (Esc)" |
| Enact the story | Quiz the player (epic C1) |

## Accessibility

- Brown text on white, the palette's highest contrast, at 11 px or larger.
- The selected option is shown by the ▶ cursor as well as by colour.
- No flashing; the heaven light fades over about 0.6 s.
- Keyboard only in this epic. Gamepad, joystick, touch pad and phone controls, a text-speed setting, and text sounds are deferred (see [System impact](ux-epic-jonah-call.md#system-impact-and-deferred)).
