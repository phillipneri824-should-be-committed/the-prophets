**Pair 1**
- Claim A: Notes story split requires (3) one odd-job **and** (4) one upgrade touchpoint, ordered 1→2→3→4 as this epic’s work.
- Claim B: Done when accepts “one odd-job **or** upgrade touchpoint.”
- **Keep A.** The approved split treats both as in-epic deliverables; “or” lets the epic close with one of them missing.

**Pair 2**
- Claim A: Description and R1 list hub capabilities as explore, NPCs, odd-jobs, upgrades, **hints, and easter eggs**.
- Claim B: Done when and the Notes story split (1–4) never require hints or easter eggs.
- **Keep B.** Buildable Done when / approved stories define what’s in; Description/R1 currently promise scope with no checkable story.

**Pair 3**
- Claim A: Frontmatter `covers: ["R2", "R4"]` (full parent R4).
- Claim B: R2, Boundaries, and Notes say only hub-entry autosave is here; chapter start/clear stay with Jonah (“partial parent R4”).
- **Keep B.** The body already scopes a slice of R4; `covers` overstates coverage.

**Pair 4**
- Claim A: Done when — “at least one NPC interaction.”
- Claim B: Notes story (2) — “NPCs + conversation trees.”
- **Keep B.** Story (2) is the settled bar; Done when’s singular “interaction” can pass without conversation trees.

## Findings

1. **Location:** Done when (first bullet) vs Notes story split (3)/(4)
   **Wrong/missing:** Epic acceptance uses odd-job **or** upgrade; settled split requires both.
   **Change:** Require one odd-job **and** one upgrade touchpoint (match stories 3 and 4).

2. **Location:** Description + Requirements R1 vs Done when + Notes stories 1–4
   **Wrong/missing:** Hints and easter eggs are claimed as hub pattern content with no Done-when or story ownership.
   **Change:** Drop hints/easter eggs from Description/R1, or add an explicit out-of-Done-when / later-story note so they aren’t implied as epic scope.

3. **Location:** Frontmatter `covers` vs R2 / Boundaries / Notes on R4
   **Wrong/missing:** `covers` lists full parent R4 while the ticket only owns hub-entry autosave.
   **Change:** Mark R4 as partial in `covers` (or document the slice next to `covers`) so it matches “partial parent R4.”

4. **Location:** Done when (NPC bullet) vs Notes story (2)
   **Wrong/missing:** “One NPC interaction” undercuts “NPCs + conversation trees.”
   **Change:** Align Done when with story (2)—e.g. NPC conversation-tree support, not a single one-shot interaction.
