# PRD Decision Log: The Prophets

## 2026-12-05 — Bootstrap

### Source

- [next-iteration-seed.md](../../../../docs/next-iteration-seed.md)
- Status recorded in source: approved product/technical handoff seed.

### Decisions carried forward

1. The next iteration is a clean implementation using a 32×32 px core world grid; legacy 16px implementation geometry is reference evidence, not an implementation template.
2. The primary player is a child approximately 6–12 years old; parents or caregivers may play along.
3. Jonah is the first proving campaign, but the seed distinguishes a vertical slice from the complete Jonah campaign.
4. The game prioritizes enactment and fun over quiz-ware, lectures, or moral scoring.
5. Innocents cannot be harmed; combat targets unmistakable supernatural enemies and uses non-gory outcomes.
6. There is no karma, guilt, virtue, or punishment system.
7. Progress is stress-free, autosaved, recoverable, and never degraded by failure.
8. The world is a guided pilgrimage with active-gate guidance, not an open-world quest/resource sandbox.
9. Initial implementation evidence must be produced for both top-down and side-scrolling play, dialogue memory, a demon, an innocent, checkpoints, save/Continue, and map transition.
10. Windows desktop is the initial proving target, with Godot 4/GDScript and portability constraints for web/mobile.

### 2026-12-05 — Initial release and product extensibility

- The initial PRD delivery commitment is the complete Jonah proving campaign: the call, ship/storm, great fish, road to Nineveh, and Nineveh finale.
- The product is not Jonah-only. A selectable campaign model that can support multiple playable prophets is a core product constraint.
- Jonah is the first campaign used to prove the model; adding a second playable prophet is not an initial-release content commitment.

### 2026-12-05 — Platform acceptance

- The initial proving release formally targets Windows desktop with keyboard support.
- Gamepad support is not a launch requirement.
- Web and mobile support are not launch requirements, but architecture must preserve a viable path to later web/mobile builds.

### 2026-12-05 — Representative player session

- Representative player: Joshua, age 8. `[ILLUSTRATIVE]`
- Prior experience: Mario, LEGO games, light RPGs, and familiar game concepts including overworlds, quests, side quests, NPCs, conversation choices, platforming, procedural side-scrolling, and puzzles.
- Expected flow: choose a character/Campaign and complete the basic narrative without instructions outside the game.
- The next required destination must be obvious.
- Optional Side Quests must be clearly optional and must not interfere with Campaign progress.

### 2026-12-05 — Playtest release gates

- The initial pilot requires five children in the target age range, observed in uncoached proving sessions.
- Completion without pressure, desire to continue or replay, recall of Jonah's major actions, and avoiding quiz/sermon fatigue must each pass for at least 4 of 5 children.
- Saving/failure recovery without parent repair and clear demon/innocent distinction must each pass for 5 of 5 children.
- These are hard release gates for expansion beyond the Jonah proving campaign.
- "Without being pushed" means no adult route/action advice and no more than one neutral reminder to resume.
- Continue intent passes when the child asks, chooses Continue/Replay, or states the desire without a leading prompt.
- Recall passes when the child independently recalls at least 3 of 4 major sequence beats: call/flight, ship/storm, fish, and Nineveh outcome.
- The no-quiz/sermon gate fails if the child describes play as a test/lesson or needs repeated adult explanation.
- The caregiver corroborates both no-repair and Demon/Innocent distinction.

### 2026-12-05 — Viewport and scale boundary

- The PRD requires a 32×32 px core world grid, pixel-safe presentation, and readable player/camera framing.
- Exact base viewport, camera scale, world-unit conversion, and engine constants are architecture decisions.

### Open decisions

- Select the next prophet only after Jonah meets the expansion gates.
- Approve the final story text source/licensing policy before narrative content ships.

### Working state

- PRD skeleton created.
- No decisions were silently inferred as confirmed.
- Discovery mode: Facilititative.
- First draft created from the approved seed and Joshua session.
- Seed reconciliation and PRD discipline validation completed.
- Source gaps, requirement numbering, journey acceptance, save contract, Site behavior, Jonah beats, controls, accessibility, and 32px production boundaries were reconciled.
- Final mechanical verification: 75 unique sequential FRs, 19 unique sequential NFRs, no assumption/placeholders, and clean patch whitespace.
- PRD finalized on 2026-12-05.
- Deferred non-blockers: select the next prophet after Jonah passes expansion gates; approve story-text provenance before narrative content ships.
