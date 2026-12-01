# Voice A — child (~8)

One user's reaction in their own words: what they would use, what puts them off, and what would change their mind

I’m 8. Between the prophet adventure levels I want a little town like in Lego games—walk around, peek behind stuff, talk to funny people, do one tiny job, get something cool, then go to the next story. I would use the explore part the most, then talking to NPCs, then the odd-job and the upgrade if they’re obvious and short. What puts me off is this draft feels like “you can poke around” but Done when only says one NPC and one job or upgrade—that’s barely a town, and it doesn’t say I get to find secrets or hints, so I think grown-ups will make me leave before I get to look. Also “poke around usefully” sounds like homework, not fun. Autosave when I enter is fine; I don’t care about that. What would change my mind: say the town has a few places to poke (even with placeholder blocks), that hints and easter eggs are part of Done when so I actually get to find something, that the leave door is always there so I’m not stuck, and that the job and upgrade feel like toys I notice in the town—not long chores. Keep it between chapters. Don’t make it the whole game. Just don’t make the town empty.

## Findings

1. **Location:** Outcome
   **Wrong/missing:** “Poke around usefully” reads chore-like and doesn’t promise kid-visible poke-around fun before leaving.
   **Proposed change:** Reword Outcome to: Between chapters, the player can enter a hub, poke around for short fun (talk, find a hint or easter egg, touch one job and one upgrade), and leave into the next adventure beat without the hub becoming the whole game.

2. **Location:** Requirements (new **R3**)
   **Wrong/missing:** Hints and easter eggs are named in Description/R1 but have no requirement that makes them part of the pattern deliverable.
   **Proposed change:** Add **R3 — Discoverables in the hub pattern:** The hub pattern includes at least one hint touchpoint and at least one easter egg / secret poke spot (placeholder art OK), discoverable during explore without open-world travel.

3. **Location:** Done when (first bullet)
   **Wrong/missing:** Acceptance is too thin for “Lego-town weight”: one NPC + one odd-job *or* upgrade, and no discoverables or always-available leave.
   **Proposed change:** Replace first bullet with: A hub scene supports explore with at least two poke spots (props/areas), at least one NPC conversation, one odd-job touchpoint, one upgrade touchpoint, at least one hint or easter egg, and a clear always-available path onward to the next chapter.

4. **Location:** Boundaries
   **Wrong/missing:** No kid-facing guard that the hub stay short so explore doesn’t eat the session.
   **Proposed change:** Add: Hub poke-around content stays short-session (pattern target: a few minutes of optional poke before leaving is enough; no multi-hour town loop).

5. **Location:** Notes
   **Wrong/missing:** Story split lists explore → NPCs → odd-job → upgrade but doesn’t lock that leave stays available during poke-around.
   **Proposed change:** Add decision note: Leave/path onward remains available during explore (player is never forced to finish NPC/job/upgrade before exiting); optional poke must not gate chapter exit.

---

# Voice B — parent (supervising 6–10yo)

One user's reaction in their own words: what they would use, what puts them off, and what would change their mind

I’d use this hub exactly how it sounds on paper: a short between-chapter stop where my 6–10 year old can poke around, talk to someone, maybe do a little odd-job or upgrade, then go on with the Bible story. Autosave when they enter is a big deal for me—I don’t want to babysit save files or fix a broken progress state when they slam the laptop shut mid-town. What puts me off is how thin the “always can leave / won’t get stuck forever” promise is next to all the fun side stuff. NPCs with conversation trees, odd-jobs, upgrades, hints, easter eggs—that’s a lot of sticky surface for a kid who won’t ask for help. If they can wander into a talk or a side job and somehow lose the way into the next chapter, or if quitting mid-hub means I have to repair something, I won’t let them play unsupervised. What would change my mind: say out loud in the epic that the path to the next chapter is always available and not gated on finishing side content; that talk and odd-jobs can be backed out of; that failing a side job doesn’t brick progress; and that after the hub autosave, quit-and-come-back drops them into a playable hub again without me touching files. Keep the Lego-town weight and the story-first campaign—I want the side stuff optional, not a maze they have to clear.

## Findings

1. **Location:** `## Done when` (and/or `## Constraints`)
   **Wrong/missing:** “Clear path onward” does not say the next-chapter exit stays available if the kid ignores or abandons side content.
   **Proposed change:** Add a done-when / constraint line that the next-chapter exit is always available and is not gated on completing NPCs, odd-jobs, upgrades, hints, or easter eggs.

2. **Location:** `## Outcome` or `## Done when` (near hub-entry autosave)
   **Wrong/missing:** Hub-entry autosave is required, but resume after quit mid-hub is not spelled as “playable again without parent file repair.”
   **Proposed change:** State that after hub-entry autosave (with existing quit autosave / named slots from core loop), quit-and-resume returns the player to a playable hub state with no parent file repair.

3. **Location:** `## Notes` story-split decision (stories 2–3) or `## Boundaries`
   **Wrong/missing:** Conversation trees and the odd-job/side-quest can soft-lock a supervising-parent scenario; cancel/leave is not required.
   **Proposed change:** Add that NPC conversation and the odd-job must support cancel/leave back to free hub explore, and must not permanently block the path onward.

4. **Location:** `## Constraints` (C3) or `## Done when`
   **Wrong/missing:** Soft-fail from core loop is protected at system level, but hub odd-job failure is not explicitly non-bricking.
   **Proposed change:** Add that failing or abandoning the hub odd-job inherits soft-fail / stress-free progress—no permanent stuck state and no requirement to finish it before leaving for the next chapter.

5. **Location:** `## Description` / `## Outcome` (“poke around usefully”)
   **Wrong/missing:** “Usefully” can be read as “must exhaust hub content,” which fights unsupervised kid play.
   **Proposed change:** Clarify that “usefully” means optional helpful touchpoints (hint/upgrade/odd-job) while the campaign path onward remains the default exit, not something earned by clearing the hub.
