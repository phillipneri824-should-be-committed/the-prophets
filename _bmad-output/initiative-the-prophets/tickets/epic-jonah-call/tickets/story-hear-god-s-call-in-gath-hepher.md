---
id: 3
type: story
title: "Hear God's call in Gath-hepher"
parent: epic-jonah-call
covers: [R3, R4, R5]
after: [2]
refined: true
hitl: true
risk: high
---

# Hear God's call in Gath-hepher

## Description

Jonah's new game plays the call as an in-world story scene: the neighbour's greeting, emotes, the light and God's words in the heaven balloon, ending in Jonah's reply list. The user approves the paraphrased call and Jonah's replies.

This builds the story scene every later Jonah beat reuses (R3) and God's voice (R4). Story 4 plays what happens after the reply.

## Requirements

1. **The scene starts on its own** (R3)
   **Given** Jonah's new game has just faded into Gath-hepher and the chapter-start autosave has run
   **When** the scene's trigger fires
   **Then** player movement locks, the neighbour greets Jonah in a speaker bubble and Jonah answers in his
   **And** nothing on screen marks the scene: no bars, panels or "Story" tag

2. **Emotes** (R3)
   **Given** the scene reaches Jonah turning to the sky, and later his reply
   **When** the emote plays
   **Then** "!" (and later "?") pops above Jonah with a small hop, holds about 0.8 s and goes

3. **God speaks in the heaven balloon** (R4)
   **Given** Jonah faces the sky
   **When** God speaks
   **Then** the light fades in over about 0.6 s, then God's words, Jonah's name and then the charge to go to Nineveh, appear in a balloon pinned top-centre with its tail going up off the screen
   **And** no figure, face or silhouette appears; the light fades out before the reply list; nothing flashes

4. **Jonah's reply** (R5)
   **Given** God has spoken
   **When** the reply list appears in Jonah's bubble
   **Then** the player picks one of the approved replies, and it is stored in campaign progress

5. **Sped through, never skipped** (R3)
   **Given** the scene is playing
   **When** the player mashes or holds Enter or Space, or presses any other key
   **Then** each line still shows, one step per press, and no input skips the scene

6. **Pause and quit mid-scene** (R3)
   **Given** the scene is playing
   **When** the player presses Esc
   **Then** the pause menu opens and the type-out freezes; Resume continues the same line
   **And** if they quit instead, nothing from the scene is saved, and Continue replays it from its start and asks the reply again

7. **Paraphrase, approved** (R4)
   **Given** the call's wording and Jonah's replies
   **When** the user reviews them before the story closes
   **Then** God's words are plain modern paraphrase with no Bible translation text (epic C2), each line fits in 5 lines, the replies are Jonah's own words with none reading as a wrong answer, and the user has approved them

8. **Ready for later beats** (R3)
   **Given** the story scene pattern built here
   **When** a smoke drives a second, test-only scene written as data (lines, emotes, a heaven line and a reply) from start to end with no person
   **Then** it plays with the same rules as the call: movement locks, no skip, control returns at the end, and the reply is stored

## Boundaries

- Must not change: the hub conversations from story 2, and Gath-hepher's map entry and saves from story 1, except that the quit autosave skips a half-played scene (criterion 6).
- No reaction to the reply, walk west, chapter clear or arrow change; those are story 4.
- No quiz or recall of scripture (epic C1); no voice, text sounds, or longer scripted acting than emotes.
- God's balloon uses the default font until the OFL serif is chosen (epic Notes, Parked).

## References

- parent — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/epic-jonah-call.md, R3 R4 R5, C1 C2 C3
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md#key-flows (F1 steps 3–5, F3)
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md#component-patterns (Heaven balloon, Emote, Story scene)
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md#state-patterns
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md#voice-and-tone
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/EXPERIENCE.md#accessibility
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/DESIGN.md (heaven-balloon, emote)
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/mockups/call-scene.html
- design — _bmad-output/initiative-the-prophets/tickets/epic-jonah-call/ux-epic-jonah-call/ux-epic-jonah-call.md#states-and-edge-cases (keyframes K0–K4)

## Notes

- hitl: the user writes or approves the paraphrased call and Jonah's two replies (UX open question); the builder drafts from the Voice and Tone examples.
- Risk high: it sets the scene pattern every later beat reuses. Extra check: a smoke also drives the call itself from start to reply without a person.
- The quit autosave (on window close) must not save a half-played scene; on Continue the scene replays from its start (criterion 6).
