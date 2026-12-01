| Boundary input | What the draft does | Fail? |
|---|---|---|
| Hub entry with zero poke (leave immediately) | C1/C5: activities optional; leave always available; R2 still auto-saves on entry | OK |
| Hub entry when all ≤5 named slots are full | R2 cites existing quit autosave + named slots; does not say which slot hub-entry writes, or overwrite vs refuse vs use quit-only | **FAIL** |
| Quit mid-NPC tree or mid-odd-job, then resume | Done when: playable hub, no parent repair; C3: cancel/leave in-session; silent on whether mid-tree / mid-job state restores, soft-fails, or resets | **FAIL** |
| Leave while odd-job is in progress (not explicitly canceled) | C3 cancel/leave + C5 always-available leave; no rule that leave implies abandon/soft-fail of the job | **FAIL** |
| Odd-job abandoned/failed, then leave chapter and re-enter same hub | Soft-fail / no stuck / no leave gate on abandon; no persistence rule for job progress or offer on re-entry | Gap |
| Upgrade touchpoint with zero affordance (broke / already maxed / empty catalog) | Done when requires “one upgrade touchpoint”; no empty/zero/max outcome | **FAIL** |
| Conversation tree that is openable but only Cancel/Leave (zero content depth) | “At least one NPC conversation tree”; no minimum non-cancel branch | Gap |
| Player lingers hours in authored hub (content still short) | Boundaries: few minutes enough; no multi-hour town loop — reads as content budget, not linger policy | OK (content) |
| Leave when there is no next adventure chapter (last / terminal hub) | C5 / Done when always name “next adventure chapter”; no terminal-hub / no-next case | **FAIL** |
| Re-enter hub after a chapter without having “cleared” optional side content | Optional + never gates path; hub-entry autosave again implied by “entering”; progress of prior optional poke unspecified | Gap |
| Corrupt / unreadable hub-specific save blob on resume | “Playable hub” + “no parent file repair”; no fallback if hub state is malformed | Gap |
| Hub before any adventure chapter (campaign start) | “Between chapters” / path onward; no first-hub-before-chapter-1 case | Gap |

## Findings

1. **Location:** Requirements R2; Done when (hub-entry autosave)
   **Wrong/missing:** Hub-entry autosave does not say which save surface it uses when named slots are at the existing ≤5 cap (or whether it is always the quit/autosave surface).
   **Proposed change:** State that hub-entry writes the existing quit/autosave progress path (not a new named slot), so a full named-slot set never blocks or forks hub-entry save.

2. **Location:** Done when (quit-and-resume); Constraints C3
   **Wrong/missing:** Resume after quit mid-conversation or mid-odd-job is unspecified (restore vs discard vs soft-fail).
   **Proposed change:** On resume, return free explore in the hub; any mid-tree or mid-odd-job interaction is treated as canceled/abandoned under the existing soft-fail rule (no stuck dialogue/job state required to be restored).

3. **Location:** Constraints C3 + C5
   **Wrong/missing:** Always-available leave does not say what happens to an in-progress odd-job when the player takes the path onward without an explicit cancel.
   **Proposed change:** Clarify that taking the path onward while an odd-job is active counts as abandon and inherits the same soft-fail / no-gate behavior as in-hub cancel.

4. **Location:** Done when (upgrade touchpoint); story split note (story 4)
   **Wrong/missing:** “One upgrade touchpoint” has no empty/zero/max edge (cannot buy, nothing left to upgrade).
   **Proposed change:** Require a reachable upgrade touchpoint that remains usable as a view/interact exit even when no purchase is available (empty or maxed still supports cancel/leave back to explore; purchase not required for Done when).

5. **Location:** Constraints C5; Done when (path onward); Outcome
   **Wrong/missing:** “Next adventure chapter” is assumed always to exist; terminal / no-next hub is undefined.
   **Proposed change:** Keep leave always available after hub entry; when no further adventure chapter exists, the clear onward control still exists and resolves to the campaign’s normal end/continue surface (not a hub gate or missing exit).
