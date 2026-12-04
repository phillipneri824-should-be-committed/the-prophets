---
sources:
  - ../epic-jonah-call.md
  - ../../../initiative-the-prophets.md
  - ../../../../../docs/art-standards.md
  - ../../epic-hub-town/epic-hub-town.md
  - ../../../../../game/scenes/dialogue_ui.tscn
title: "Jonah: the call — epic UX"
template: ux-epic
companions: [EXPERIENCE.md, DESIGN.md]
status: final
created: 2026-12-03
updated: 2026-12-03
---

# Jonah: the call — epic UX

## Table of Contents

The builder contract is [EXPERIENCE.md](EXPERIENCE.md), with visual specs in [DESIGN.md](DESIGN.md). This file records how the design was decided.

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
- **Epic:** [Jonah: the call](../epic-jonah-call.md): the call in Gath-hepher (R1), chapter saves (R2), in-world story scenes (R3), God's voice (R4), remembered choices (R5). No `prd-epic`.
- **Parent system:** no initiative `ux-system`. The visual rules are [art standards](../../../../../docs/art-standards.md): 640 × 360 logical canvas, integer scaling, Kenney Tiny pixel style, the shared palette, demon-only accent colours.
- **Shipped UI this epic replaces:** the hub conversation box ([dialogue_ui.tscn](../../../../../game/scenes/dialogue_ui.tscn)): a bottom-centre panel (380 × 98 px) with speaker name, line, choice buttons and "Leave (Esc)", a 35 % black dimmer, and the game paused while it is open. The speaker bubble replaces it everywhere, hub NPCs included. Saves and Continue currently live in the pause menu ([pause_menu.gd](../../../../../game/scripts/pause_menu.gd)), which has five named slots and Continue from autosave.
- **Carried-in decisions:** heaven bubble from above, NPC-balloon style, no figure (hub epic C8); in-world scenes, not letterbox or storybook; speed through but no skip; choices change lines, never the path.
- **DESIGN.md:** a small local delta, because no parent exists and this epic adds new UI pieces (speaker bubble, heaven bubble, reply list, emotes).

## Screens and IA
| # | Surface | Reached from | Purpose | Covers |
|---|---------|--------------|---------|--------|
| S1 | Title screen | Game boot | New game (to prophet selection) and Continue, which names the saved prophet and chapter | R1, R2 |
| S12 | Prophet selection | Title screen, New game | Lists every prophet whose story is built, all open to pick; nothing is ever shown locked. Each card shows the prophet's sprite, name and chapter count, with no one-line hook. In this epic the only entry is Jonah, and picking him opens Gath-hepher | R1 |
| S2 | Gath-hepher town | New game; the overworld site marker | Jonah's home town, top-down, built from the hub town pattern | R1 |
| S3 | Gath-hepher map marker | Overworld | Enterable site on the Near East map | R1 |
| S4 | Speaker bubble | Any conversation or story line, game-wide | One line above the speaker's head; type-out, then advance | R3, R5 |
| S5 | Reply list | Inside Jonah's speaker bubble | Pick Jonah's reply with Up, Down and Enter or Space | R5 |
| S6 | Heaven balloon and light | Story scenes where God speaks | God's words, pinned to the top, tail up off the screen | R4 |
| S7 | Emote pop-up | Story scenes and NPC reactions | "!" or "?" with a hop | R3 |
| S8 | Story scene (no visible frame) | Scripted triggers such as entering Gath-hepher on a new game | Movement locked; lines and emotes play; control returns at the end | R3 |
| S9 | Autosave moments | Chapter start and chapter clear | Writes campaign progress and shows a small "Saved" note for about a second | R2 |
| S10 | Pause menu slots and Continue | Esc, including during a story scene | Slot labels show campaign progress; Continue restores it | R2 |
| S11 | Overworld guidance arrow | Overworld after the call | Existing upper-left arrow, now pointing to Joppa | R1 |

Decided with the user on 2026-12-03: the game gets a small title screen (S1). New game always offers every implemented prophet, with no locked entries (S12). Esc opens the pause menu even during a story scene; quitting there replays that scene from its start on Continue. Autosaves show a brief "Saved" note.

## Flows and journeys
**F1 — First play: the call (R1, R3, R4, R5)**
1. The game boots to the title screen (S1). The player picks New game, then Jonah on prophet selection (S12).
2. The screen fades into Gath-hepher (S2). The chapter-start autosave runs and "Saved" blinks (S9).
3. The story scene starts (S8) and movement locks. A neighbour greets Jonah in a speaker bubble (S4), and Jonah answers.
4. Jonah turns to face the sky with a "!" (S7). The light comes down and God speaks in the heaven balloon (S6): Jonah's name, then the charge to go to Nineveh. *This is the climax.*
5. A "?" appears, then Jonah's reply list (S5). The player picks a reply, and the choice is stored (R5).
6. Jonah turns and walks west, the wrong way. The neighbour reacts with a line that depends on the reply.
7. The scene ends and control returns. The player walks out of the west gate onto the overworld, where the arrow points to Joppa (S11). The chapter-clear autosave runs here, the moment Jonah steps onto the map, and "Saved" blinks.

**F2 — Quit and Continue (R2, R5)**
1. After the call, the player presses Esc and quits from the pause menu.
2. On the next launch, the title screen shows Continue, labelled with the saved prophet and chapter ("Jonah · The call"). It returns the player to the last save with the arrow still pointing to Joppa.
3. If Jonah walks back into Gath-hepher, the neighbour's line still reflects the stored reply. This is the line that proves R5.

**F3 — Pause during a scene (R3)**
1. Mid-scene, Esc opens the pause menu. Resume continues the same line.
2. Quitting from there leaves no half-played scene: on Continue, the scene replays from its start.

**F4 — Hub chat with the new bubble (game-wide)**
1. The player walks up to an NPC in Joppa or Jerusalem and talks to them. Their lines appear in a speaker bubble over their head, with the same pace controls.
2. Esc opens the pause menu here too, the same as in scenes. A chat ends with a "Shalom and farewell" reply in the reply list or when the player walks away from the NPC. Odd-job and upgrade choices use the reply list.

## States and edge cases
Loading, offline and permission states don't apply: the game is offline and single-player. These are the cases that matter instead.

| Surface | Case | Behaviour |
|---------|------|-----------|
| Speaker bubble (S4) | Speaker near the left or right edge | The bubble slides back inside the screen and the tail moves so it still points at the speaker |
| Speaker bubble (S4) | Speaker near the top edge, or the heaven balloon is showing | The bubble flips below the speaker, with the tail pointing up at them |
| Speaker bubble (S4) | Long line | Wraps at 210 px wide, at most 5 lines; writers split anything longer into two lines |
| Speaker bubble (S4) | Speaker would be off camera in a scene | Scenes frame every speaker on screen; in hubs, a chat ends when the player walks away |
| Speaker bubble, heaven balloon (S4, S6) | Button mashing | Each press does one step: the first finishes the line, the next advances; holding the button does nothing more |
| Reply list (S5) | Appears right after a mashed press | Ignores input for about 0.25 s so a child can't pick a reply by accident; the cursor starts on the first option and wraps top to bottom |
| Reply list (S5) | Number of options | 2 to 4, one line each |
| Story scene (S8) | Pause during type-out | The type-out freezes and resumes where it stopped |
| Story scene (S8) | Quit mid-scene | Nothing from the scene is saved; on Continue it replays from its start, and the reply is asked again |
| Story scene (S8) | Scene already played | It doesn't replay; the town is in its after-the-call state |
| Title screen (S1) | No save yet | Continue is hidden; New game is selected |
| Title screen (S1) | Save can't be read | "That save couldn't be loaded." stays on the title screen; New game still works |
| Title screen (S1) | Save from before this epic | Loads into its saved scene. Jonah's story counts as not started, and the arrow points to Gath-hepher. |
| Title screen (S1) | New game while a save exists | Asks "Start a new game? Your Continue save will be replaced. Saves in your slots are kept." with No selected by default |
| Autosave (S9) | Save fails | A "Couldn't save" note shows in the same spot; play goes on |

**Keyframes, the call (S6):** K0 Jonah faces up with "!" → K1 the light fades in (about 0.6 s) → K2 the balloon scales in and types → K3 ▼ waits for a press → K4 the light fades out before the reply list appears.

## Component and visual deltas
The exact sizes, colours and component tokens are in the local [DESIGN.md](DESIGN.md). Every colour comes from the existing master palette, so nothing new is added.

| Component | Key specs |
|-----------|-----------|
| Speaker bubble | White paper, 1 px outline, 7 px corners, 11 px text, max 210 px wide and 5 lines, tail points at the speaker, 38 characters per second |
| Reply list | Inside Jonah's bubble; ▶ cursor in water blue; selected option in navy; 2–4 options |
| Heaven balloon | 300 px wide, pinned 22 px from the top, 10 px corners, gold border with a pale-yellow glow and light rays, 12 px OFL-licensed serif (to be chosen; the default font stands in until then), tail up off the screen, 30 characters per second |
| Emote | White chip, "!" or "?", 4 px hop, holds about 0.8 s |
| Saved note | Small navy chip at the bottom right for about 1 s; "Couldn't save" uses the same chip |
| Title screen | Game title, New game and Continue, the same ▶ cursor as the reply list; the Gath-hepher scene, dimmed, behind it |

Decided with the user on 2026-12-03:

- **Speaker bubble:** each line appears in a text bubble that belongs to the character speaking, in the style of classic Final Fantasy (FF7 and earlier), Monkey Island and Shining Force. The text types out at a normal reading pace and the player can fast-forward it. Text sounds come later, with sound design.
- **Bubble placement:** like Monkey Island. The bubble floats above the speaker's head with its tail pointing down at them.
- **Pace controls:** the first press of Enter or Space finishes the line, and the next press moves on. Holding the button does not race ahead: every line needs its own press.
- **Scope:** the speaker bubble replaces the conversation box everywhere in the game, hub NPCs included.
- **Sketch reviewed:** the user played the interactive sketch and found it "VERY close". Changes: rounder bubble corners and slightly larger text (speech about 10.5 px and God's balloon about 11.5 px on the 640 × 360 canvas, up from 9 and 10). There is no on-screen "Story" tag while control is paused; the user called it noise.
- **Choosing Jonah's reply:** Up and Down move between reply options; Enter or Space picks one.
- **Heaven bubble (R4):** God always speaks in a balloon pinned to the top of the screen. Its tail points up, off the screen, toward Someone who is not shown. It gets its own visual flair, and later its own sound, so it reads as set apart from ordinary speech.
- **Character acting (R3):** limited to small emote pop-ups ("!", "?") with a hop or a similar quick reaction. No longer scripted acting.

## Microcopy and accessibility
**Interface wording**

| Where | Text |
|-------|------|
| Title screen | "New game" (leads to prophet selection) · "Continue" with the saved prophet and chapter under it, for example "Jonah · The call" |
| New game over a save | "Start a new game? Your Continue save will be replaced. Saves in your slots are kept." · "No" (selected) · "Yes" |
| Unreadable save | "That save couldn't be loaded." |
| Autosave | "Saved" · "Couldn't save" |
| Ending a hub chat | "Shalom and farewell" as the last reply option |

**Writing lines**
- Do: short, spoken sentences a 6-year-old can follow when a parent reads aloud. One idea per bubble, at most 5 lines.
- Do: paraphrase God's words in plain modern English, for example "Get up and go to Nineveh, that great city." (epic C2; no Bible translation text on screen).
- Do: write replies as Jonah's own words ("Nineveh? But they're our enemies!"), not as descriptions ("Refuse angrily").
- Do: let a silent reply ("…") be a real choice that the world reacts to.
- Don't: quiz the player or ask them to recall scripture (epic C1).
- Don't: write a reply that reads as a wrong answer. Both choices are fine, and they only change how people react (R5).

**Readability and comfort**
- Text is brown on white, the strongest contrast in the palette, at 11 px or larger.
- The selected reply is marked by the ▶ cursor and by colour, never by colour alone.
- The heaven light fades over about 0.6 s and never flashes or strobes.
- Controls are keyboard only in this epic: Up and Down, Enter or Space, and Esc. Gamepad, joystick, touch pad and phone controls may come later; see System impact.
- A text-speed setting is deferred; see System impact.

## Mockups and visual references
| Mockup | Shows | Linked from |
|--------|-------|-------------|
| [mockups/call-scene.html](mockups/call-scene.html) | Interactive run-through of the call in Gath-hepher, using the game's real tiles and sprites: speaker bubbles, the heaven balloon and light, emotes, Jonah's reply list, and the remembered-reply line. The user reviewed it and called it "VERY close"; corners, text size and palette colours were then adjusted. | [EXPERIENCE.md#key-flows](EXPERIENCE.md#key-flows), [EXPERIENCE.md#component-patterns](EXPERIENCE.md#component-patterns) |
| [mockups/title-and-select.html](mockups/title-and-select.html) | Title screen over the dimmed Gath-hepher scene; Continue labelled "Jonah · The call" and hidden when there's no save; the new-game prompt with No selected; prophet selection as open cards with sprite, name and chapter count (Jonah only, with a P preview of how a second built prophet sits beside him). On these menu screens Esc goes back, because there is no game to pause. | [EXPERIENCE.md#screens](EXPERIENCE.md#screens) |

Open either one in a browser and use Enter or Space, the arrow keys, and R to restart. Where the mockup and [DESIGN.md](DESIGN.md) disagree, DESIGN.md wins.

## System impact and deferred
**Changes outside this epic**

| Change | Where | When |
|--------|-------|------|
| Allow the SIL Open Font License (OFL) for fonts only | [art standards §10](../../../../../docs/art-standards.md) | Its own PR, before the heaven-balloon font lands |
| The speaker bubble replaces the conversation box game-wide, and Esc opens the pause menu in hub chats | Hub towns (Joppa, Jerusalem): NPC trees, odd job, upgrade | Inside this epic; hub conversation trees keep working, with "Shalom and farewell" as the exit reply |
| Title screen and prophet selection become the front door | Boot flow from the overworld epic, which booted straight onto the map | Inside this epic |
| Conversation UI rules ([DESIGN.md](DESIGN.md)) | Every later Jonah beat and every later prophet | Adopted as-is; fold into a game-wide `ux-system` if one is ever written |

**Deferred past this epic**

| Item | Revisit when |
|------|--------------|
| Text sounds and a heaven-balloon sound | Sound design work |
| Gamepad, joystick, touch pad and phone controls | A port or controller epic |
| Text-speed setting | Kids playtest says the speed is wrong for some readers |
| One-line hooks on prophet cards (for example "Called to Nineveh. He runs the other way.") | Testers ask for them; off for now by the user's choice |
| Text sizes (11 px speech, 12 px heaven) and type speeds | Kids playtest calibration |

## Open questions
None of these block slicing the epic into stories.

| Question | Who decides | Needed by |
|----------|-------------|-----------|
| Which OFL serif to use for God's balloon | The user, after the art-standards OFL PR | The heaven-balloon story; the default font stands in until then |
| Keep the title tagline ("stories you can walk into") and the chapter count on prophet cards, or change them | The user | The title-screen story |
| Exact paraphrased wording of the call and Jonah's two replies | The user, with the story's writer | The call-scene story |
