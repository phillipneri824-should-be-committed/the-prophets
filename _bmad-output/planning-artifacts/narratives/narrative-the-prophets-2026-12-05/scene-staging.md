---
title: 'Jonah Scene Staging Contract'
status: 'approved'
owner: 'Tony DaWundaful'
approver: 'Tony DaWundaful'
---

# Scene Staging Contract

## Shared Story Scene Rules

- Real-time in-world scenes use speaker bubbles and readable text.
- Required controls lock; the scene records a replay-safe page or explicit Safe Resume Point.
- The map, save, title return, and quit actions preserve partial-scene state or perform only the approved replay-before/after behavior.
- Pause freezes dialogue and animation.
- The Lord is never represented by a physical body, face, hand, or avatar.
- The call and recommission use skyward light plus text; the coda uses a neutral environmental/divine cue.

## Required Scenes

### Gath-hepher Call

- Camera: stable medium frame around Jonah, neighbour, and sky.
- Control: player locked for the whole auto-started `jonah_call` scene; choice focus only on the `ask` step (`enemies` / `silent`).
- Visual: warm town contrast, upward light + heaven balloon with upward tail cue; no heavenly character/figure.
- Staging: neighbour greeting, emotes, light in/out, heaven lines, reply, walk west, neighbour reply-colored reaction.
- Exit: Active Gate toward Joppa; controls return; call does not replay once `heard_call` is set.

### Ship Overboard

- Camera: bounded deck frame; sailors remain visible and protected.
- Control: normal combat until phase completion; lock only for the climax page.
- Visual: storm movement, separate supernatural Demon accents, non-gory overboard.
- Audio: sent-storm cue is distinct from Demon hit/banish cues.
- Exit: atomic save at fish-entry boundary.

### Fish Reflection

- Camera: readable living interior, Jonah centered, no organ-horror detail.
- Control: locked only for concise reflection and recommissioning pages.
- Visual: gentle luminous current; living structures remain nonthreatening.
- Audio: muffled ambience, restrained reverent cue.
- Exit: safe playable control before escape path.

### Nineveh Public Delivery

- Camera: rescued residents visible but secondary to Jonah's speaker bubble.
- Control: locked for the delivery and bounded response.
- Visual: public-action marker, readable regrouping, no alternate moral panel.
- Audio: city tension resolves into restrained relief.
- Exit: canonical repentance save and coda transition.

### Plant Coda

- Camera: compact static framing of Jonah, shelter plant, worm/loss, and skyward cue.
- Control: text progression only; no combat.
- Visual: warm shelter, clear loss, quiet reaction.
- Audio: minimal motif and environmental silence.
- Exit: final Campaign Safe Resume Point.

## Story-Scene Save Matrix

| State | Autosave allowed? | Resume behavior |
| --- | --- | --- |
| Before required scene | Yes | Load to entry and begin normally |
| Page in progress | No | Continue restarts the full unfinished scene from its boundary |
| Choice waiting | No | Continue restarts call scene before selection |
| Scene complete at stable handoff | Yes | Continue restores next playable control |
| Pause/menu/map within scene | No | Existing scene remains unchanged |
