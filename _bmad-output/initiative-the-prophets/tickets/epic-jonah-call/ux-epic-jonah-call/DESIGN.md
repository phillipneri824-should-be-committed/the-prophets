---
name: The Prophets — conversation and story-scene UI (Jonah call delta)
description: Speaker bubble, heaven balloon, reply list, emotes, Saved note and title screen, drawn inside the 640 × 360 pixel-art canvas.
status: final
updated: 2026-12-03
sources:
  - ../../../../../docs/art-standards.md
  - ./ux-epic-jonah-call.md
colors:
  outline: '#3F2631'
  paper: '#FFFFFF'
  ink: '#3F2631'
  reply-selected: '#262B44'
  cursor: '#0099DB'
  heaven-paper: '#FFFFFF'
  heaven-ink: '#763B36'
  heaven-border: '#FDBE53'
  heaven-glow: '#FEE761'
  note-surface: '#262B44'
  note-ink: '#FFFFFF'
typography:
  speech:
    fontFamily: 'Game default sans (Godot default font) [calibration]'
    fontSize: 11px
    fontWeight: 600
    lineHeight: 1.3
  heaven:
    fontFamily: 'An OFL-licensed serif (to be chosen) [calibration]'
    fontSize: 12px
    fontWeight: 700
    lineHeight: 1.35
  emote:
    fontFamily: 'Game default sans'
    fontSize: 11px
    fontWeight: 900
  note:
    fontFamily: 'Game default sans'
    fontSize: 8px
    fontWeight: 600
rounded:
  sm: 3px
  md: 7px
  lg: 10px
spacing:
  '1': 2px
  '2': 4px
  '3': 7px
  '4': 11px
  bubble-max-width: 210px
  heaven-width: 300px
  heaven-top: 22px
  tail: 6px
components:
  speaker-bubble:
    background: '{colors.paper}'
    text: '{colors.ink}'
    border: '1px {colors.outline}'
    radius: '{rounded.md}'
    padding: '{spacing.2} {spacing.3}'
    maxWidth: '{spacing.bubble-max-width}'
    maxLines: 5
    typography: '{typography.speech}'
    tail: '{spacing.tail}, points at the speaker (down by default, up when flipped below)'
    typeSpeed: '38 characters per second [calibration]'
  reply-list:
    container: '{components.speaker-bubble}'
    selectedText: '{colors.reply-selected}'
    cursor: '▶ in {colors.cursor}, nudges 1 px'
    options: '2–4, one line each'
  heaven-balloon:
    background: '{colors.heaven-paper}'
    text: '{colors.heaven-ink}'
    border: '2px {colors.heaven-border}, plus 1px {colors.outline}'
    glow: '{colors.heaven-glow} halo and light rays from the top edge'
    radius: '{rounded.lg}'
    width: '{spacing.heaven-width}'
    top: '{spacing.heaven-top}'
    typography: '{typography.heaven}'
    tail: 'tapered, points up off the top edge'
    typeSpeed: '30 characters per second [calibration]'
  emote:
    background: '{colors.paper}'
    text: '{colors.ink}'
    border: '1px {colors.outline}'
    radius: '{rounded.sm}'
    typography: '{typography.emote}'
  saved-note:
    background: '{colors.note-surface}'
    text: '{colors.note-ink}'
    radius: '{rounded.sm}'
    typography: '{typography.note}'
---

# Conversation and story-scene UI

This file adds to the [art standards](../../../../../docs/art-standards.md) and doesn't replace them. Where the two conflict, the art standards win. All sizes are in art pixels on the 640 × 360 canvas.

## Brand & Style

Classic 90s adventure-game talk: a bubble belongs to the character speaking and floats over their head, the way Monkey Island, Shining Force and the early Final Fantasy games did it. It should feel warm, chunky and easy to read for a 6-year-old. God's voice is the one moment that is set apart: brighter, glowing and calm, with no figure ever shown.

## Colors

Every colour comes from the master palette in the art standards (Kenney Tiny plus deep water), so nothing new is added.

- `{colors.paper}` and `{colors.ink}` are white with the outline brown, the highest contrast the palette offers for body text.
- `{colors.reply-selected}` and `{colors.cursor}` mark the chosen reply in navy and water blue.
- The heaven colours are white paper, `{colors.heaven-border}` gold, `{colors.heaven-glow}` pale yellow and `{colors.heaven-ink}` warm brown. They stay warm and holy.
- The heaven balloon never uses the reserved demon accents: magenta, acid green, or ember red (`#E84537`, `#FF706D`).

## Typography

- Speech uses the game's default sans at `{typography.speech.fontSize}`. The approved sketch used 10.5 px; Godot needs whole sizes, so this is 11 px.
- God's words use a **serif under the SIL Open Font License (OFL)** at `{typography.heaven.fontSize}`. The serif is part of what sets them apart. The user chose to allow OFL for fonts only; that change to the license whitelist (art standards §10) needs its own PR before the font lands. The font is still chosen and approved like any pack, and the default font stands in until then.
- Both sizes are calibration for the kids playtest.

## Shapes

- Speech bubbles are rounded at `{rounded.md}`, and the heaven balloon is rounder at `{rounded.lg}`. The user asked for rounder corners than the first sketch.
- Emotes and the Saved note are small chips at `{rounded.sm}`.

## Components

- **Speaker bubble:** sits above the speaker's head with its tail pointing down at them. It slides back inside the screen near the edges, with the tail following the speaker, and flips below them near the top or while the heaven balloon shows. A ▼ bobs in the corner when the line is finished.
- **Reply list:** lives inside Jonah's own bubble. A ▶ cursor marks the selected option, which is drawn in `{colors.reply-selected}`.
- **Heaven balloon:** pinned at the top centre, `{spacing.heaven-top}` from the edge, with its tail going up off the screen. Two slow sparkles twinkle at its corners. The light fades in before it and out after it.
- **Emote:** "!" or "?" pops in with a 4 px hop, holds about 0.8 s, then goes.
- **Title screen:** the Gath-hepher scene, dimmed, behind the game title, with New game and Continue under it and the reply-list ▶ cursor. Continue carries a second, smaller line naming the saved prophet and chapter ("Jonah · The call").
- **Saved note:** blinks at the bottom right for about 1 s. "Couldn't save" uses the same chip.

## Do's and Don'ts

- Do keep every speaker on screen during a scene.
- Don't dim the world for conversations. Scenes play in the world, and the old 35 % dimmer is gone.
- Don't put any figure, face or silhouette with God's words.
- Don't show a "Story" tag or bars during scenes.
- Don't use demon accent colours in any conversation UI.
