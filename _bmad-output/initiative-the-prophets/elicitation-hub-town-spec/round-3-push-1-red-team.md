Attack it as an adversary would, then harden it.

Hostile implementer ships a single ColorRect “hub” with one walkable strip. “NPC conversation tree” is two Dialogue nodes: Hello → Bye, with Cancel labeled Exit. “Odd-job touchpoint” and “upgrade touchpoint” are labeled StaticBody2D props that print `TODO`—Done when only demands touchpoints, not a completable job or a state-changing upgrade. Leave is a giant door from frame one into `NextChapter.tscn` that immediately `get_tree().quit()` or loads an empty Node2D; C4 is “satisfied” because nothing hand-placed-platformer was wired, and C5 is green because the door was never locked on NPC/job/upgrade. Hub-entry autosave writes a slot that restores the player standing in the hub with zero NPC/job/upgrade memory—still a “playable hub,” no parent repair. The scene is hard-named `JonahCamp` with Jonah-only flags; title said “pattern,” Done when only asked for “A hub scene.” Optional poke is a forty-minute fetch that soft-fails and never gates leave, so Boundaries’ “few minutes” is ignored while every checkbox stays green. Scope attacker then argues Stories 2–4 were “met” by the placards, closes the epic, and leaves the real hub loop for a later “polish” that never ships—campaign path onward exists as a door, but the between-chapters stop never became the reusable short poke the Outcome promised.

## Findings

1. **Location:** Done when — “one odd-job/side-quest touchpoint, one upgrade touchpoint”
   **Gap:** “Touchpoint” allows non-interactive or no-op props that never run a soft-failable job or apply an upgrade.
   **Harden:** Require one odd-job that can be started, canceled/abandoned or failed under C3 soft-fail, and completed at least once; and one upgrade interaction that changes durable player/hub state at least once—props alone do not count.

2. **Location:** Description / title (“Reusable hub … pattern”) vs Done when (“A hub scene”)
   **Gap:** Singular scene acceptance allows a Jonah-hardcoded one-off that is not a reusable pattern.
   **Harden:** Done when must require the hub as a reusable authored pattern (e.g. parameterized/instanced scene or second distinct instance using the same pattern) without embedding exclusive Jonah narrative beats.

3. **Location:** Boundaries — “short-session (a few minutes…)” vs Done when / Constraints
   **Gap:** Minutes budget is advisory only; a long optional loop still checks green.
   **Harden:** Add an observable Done when or Constraint that the intended full optional poke (talk + odd-job + upgrade + leave) fits a short session measured in minutes, not a multi-hour town loop.

4. **Location:** Done when — “quit-and-resume returns a playable hub”; R2 hub-entry auto-save
   **Gap:** “Playable hub” can mean spawn-only with wiped NPC/odd-job/upgrade progress while still green.
   **Harden:** State that hub-entry autosave and quit-resume restore in-progress hub poke state (conversation/odd-job/upgrade progress) as well as position, distinct from Jonah chapter autosave.

5. **Location:** Done when / C5 — “clear always-available path onward to the next adventure chapter”
   **Gap:** Leave can target a non-playable stub or quit sink and still pass “path available,” gutting Outcome’s campaign-default exit.
   **Harden:** Require leave to load a playable next adventure beat (or approved chapter harness) with no hub-completion flags required—empty/crash/quit stubs do not satisfy.
