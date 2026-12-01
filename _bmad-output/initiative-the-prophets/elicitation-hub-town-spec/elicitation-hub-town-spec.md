# Advanced elicitation — hub town spec

Target: `_bmad-output/initiative-the-prophets/tickets/epic-hub-town/epic-hub-town.md`

## Round 1

### Proposed revision

1. **Done when (first bullet)** — before: one NPC interaction + one odd-job **or** upgrade; after: explore + ≥1 NPC **conversation tree** + one odd-job **and** one upgrade + always-available clear path onward. Driven by Consistency Check, Pre-mortem, User Focus Group (kid).
2. **Done when / Constraints (new observable leave rule)** — before: “clear path” / “must not optionalize” with no test; after: after hub entry, path onward is always available and never gated on finishing NPC / odd-job / upgrade / discoverables; hub activities optional relative to campaign. Driven by Pre-mortem, User Focus Group (parent + kid).
3. **Done when (autosave bullet)** — before: entering hub autosaves; after: also quit-and-resume returns a playable hub with no parent file repair; hub-entry autosave still is not chapter start/clear (Jonah). Driven by User Focus Group (parent), Pre-mortem.
4. **Outcome** — before: “poke around usefully”; after: short optional poke (talk / odd-job / upgrade) then leave; campaign path onward is the default exit, not earned by clearing the hub. Driven by User Focus Group (kid + parent).
5. **Description + R1** — before: lists hints and easter eggs as peer capabilities; after: explore, NPCs, odd-jobs, upgrades only; hints/easter eggs moved to Boundaries as light flavor / non-goals for this epic’s Done when. Driven by Consistency Check, Pre-mortem.
6. **Frontmatter `covers`** — before: `["R2", "R4"]` unlabeled; after: keep both ids; YAML comment + R2 titled “(parent R4, partial)” for hub-entry only. Driven by Consistency Check.
7. **Constraints / Boundaries (side-content safety)** — before: C3 protects core-loop soft-fail only; after: NPC conversation and odd-job support cancel/leave back to free explore; failing/abandoning the odd-job does not brick progress or gate leave; hub poke stays short-session (minutes, not a multi-hour town loop). Driven by User Focus Group (parent + kid).
8. **Notes** — add: leave/path onward remains available during explore; optional poke never gates chapter exit (folded into applied decision note + C5). Driven by User Focus Group (kid + parent).

### Decision (resolved with apply-all)

- **Hints / easter eggs:** Demoted to Boundaries light flavor / non-goals for Done when (round default).

### Set aside

- Kid “≥2 poke spots (props/areas)” — story-level layout detail for enter/explore/leave, not epic-level (rescue if you want it in Done when).
- Kid full Done-when stack that forces hint **and** easter egg alongside everything — superseded by the Decision above.
- Pre-mortem “exit must not be a non-chapter stub scene” as a standalone Done-when line — partially covered by always-available leave + handoff wording in #2; full Jonah chapter entry ownership stays with the sibling epic.

### Push files

- `round-1-push-1-consistency-check.md`
- `round-1-push-2-user-focus-group.md` (voices: kid, parent)
- `round-1-push-3-pre-mortem-analysis.md`

### Apply / reject log

- 1 applied — Done when first bullet (conversation tree; odd-job and upgrade; always-available path)
- 2 applied — C1 observable optional rule + new C5 leave-always-available; Done when third bullet tightened
- 3 applied — Done when autosave + quit-resume playable hub
- 4 applied — Outcome reworded
- 5 applied — Description/R1 dropped hints/eggs; Boundaries light-flavor non-goal
- 6 applied — partial R4 called out in frontmatter comment + R2 title
- 7 applied — C3 cancel/soft-fail; Boundaries short-session
- 8 applied — Notes elicitation decision (leave never gates exit)
- Decision: demote hints/easter eggs — applied with #5

## Round 2

Named method: Edge Case Sweep (happy-path leave/optionality settled; save/resume/leave/upgrade extremes still soft).

### Proposed revision

1. **R2 / Done when (autosave)** — before: hub-entry autosaves using existing quit + ≤5 named slots context; after: hub-entry writes the existing quit/autosave progress path (not a new named slot), so a full named-slot set never blocks hub-entry save. Driven by Edge Case Sweep.
2. **Done when (quit-and-resume) / C3** — before: playable hub on resume; after: resume lands in free explore; mid-tree or mid-odd-job state is treated as canceled/abandoned under soft-fail (not required to restore stuck interaction). Driven by Edge Case Sweep. **Settled decision over Round 3 #4.**
3. **C3 / C5** — before: leave always available + in-hub cancel for odd-job; after: taking the path onward with an active odd-job counts as abandon with the same soft-fail / no-gate behavior. Driven by Edge Case Sweep.
4. **Done when (upgrade) / Notes** — before: one upgrade touchpoint; after: touchpoint remains reachable and cancel/leave-able even when empty or maxed (durable upgrade still required once for Done when per Round 3). Driven by Edge Case Sweep.
5. **C5 / Done when / Outcome** — before: always “next adventure chapter”; after: leave control always exists after hub entry; if no further chapter, it resolves to the campaign’s normal end/continue surface (not a missing exit). Driven by Edge Case Sweep.

### Set aside

- Conversation tree with only Cancel/Leave and no content branch — story-2 depth bar, not epic edge (rescue if you want a minimum non-cancel branch in Done when).
- Odd-job persistence across chapter leave and hub re-entry — optional side-content bookkeeping; soft-fail + never-gate already settle safety.
- Corrupt hub save blob fallback — core-loop SaveGame resilience, not hub pattern wording.
- First hub before chapter 1 — campaign/Jonah structure; covered enough by always-available onward control once #5 lands.

### Push files

- `round-2-push-1-edge-case-sweep.md`

### Apply / reject log

- 1 applied — hub-entry writes quit/autosave path (not a new named slot)
- 2 applied — resume = free explore; mid-interaction canceled under soft-fail
- 3 applied — leave with active odd-job = abandon
- 4 applied — empty/maxed upgrade still cancel/leave-able
- 5 applied — terminal hub leave → campaign end/continue surface

## Round 3

Named method: Red Team (adversary greens placard touchpoints, one-off Jonah camp, stub leave, wipe-on-resume). Round 2 Edge Case Sweep revision remains pending (not applied).

### Proposed revision

1. **Done when (odd-job / upgrade)** — before: “touchpoint”; after: odd-job must be startable, soft-fail/cancel/abandonable, and completable once; upgrade must change durable player/hub state once — labeled props alone do not count. Driven by Red Team.
2. **Done when (hub scene)** — before: “A hub scene”; after: reusable authored hub pattern (not Jonah-narrative-hardcoded); prove reuse via parameterized/instanced pattern. Driven by Red Team.
3. **Done when or Constraint** — before: short-session only in Boundaries; after: intended full optional poke (talk + odd-job + upgrade + leave) must fit a short session in minutes. Driven by Red Team.
4. **Done when / R2 (resume state)** — rejected — restore in-progress poke state (see Decision).
5. **Done when / C5 (leave target)** — before: always-available path onward; after: leave loads a playable next adventure beat or approved chapter harness; empty/quit/crash stubs do not satisfy. Driven by Red Team.

### Decision (resolved)

- **Resume mid-interaction:** Round 2 cancel-into-explore (resume = free explore; mid-tree/mid-job treated as canceled under soft-fail). Round 3 #4 restore-progress rejected.

### Set aside

- Hello→Bye as the conversation-tree minimum — story-2 depth; epic already says “conversation tree.”
- Forcing a second full hub map in this epic’s Done when if “parameterized pattern” is enough — rescue if you want two authored towns before epic close.
- Round 3 #4 restore poke progress on resume — rejected alternative.

### Push files

- `round-3-push-1-red-team.md`

### Apply / reject log

- Decision: resume mid-interaction = Round 2 cancel-into-explore — settled
- 1 applied — completable odd-job + durable upgrade (no props-only)
- 2 applied — reusable authored pattern (parameterized/instanced; not Jonah-hardcoded)
- 3 applied — short-session elevated to C6 + Done when
- 4 rejected — restore poke progress on resume
- 5 applied — leave must load playable next beat / chapter harness

## Done

Accepted version: `_bmad-output/initiative-the-prophets/tickets/epic-hub-town/epic-hub-town.md`
Rounds 1�3 applied (Round 3 #4 rejected; resume = cancel-into-explore). Session closed 2026-12-01.
