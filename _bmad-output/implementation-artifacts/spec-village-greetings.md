---
title: 'Village Greetings: trivial [E] Talk for ambient villagers'
type: 'feature'
created: '2026-12-10'
status: 'done'
baseline_commit: '590e551ea7d321ef13bd2f80593cee1da49370f9'
context: ['{project-root}/_bmad-output/planning-artifacts/ux-village-npc-routines.md', '{project-root}/_bmad-output/implementation-artifacts/spec-village-npc-routines.md']
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** Ambient villagers walk their routes and never respond to Jonah. The approved UX doc (section 3) asks for a one-line greeting after the Call is heard, but villagers have no interaction path, and the layout and routines specs forbid one.

**Approach:** After `heard_call`, a villager that is walking or pausing outdoors shows `[E] Talk` when it is the nearest talkable villager in reach. Pressing E stops it, turns it toward Jonah, shows one line from a shared pool of ten, then resumes the same stop after 2.5 s. The Neighbour and other story interactables keep priority.

## Boundaries & Constraints

**Always:**
- Greetings are enabled only when `RunState.durable["story_flags"]["heard_call"]` is set. Before that, villagers show no prompt and E does nothing.
- At most one villager prompt shows at a time: the nearest talkable villager in reach. E greets that same villager.
- A non-villager interactable in reach (Neighbour, sheep, stuck animal, pickup, portal) takes E. The villager prompt is hidden while one is in reach.
- Talkable only in states WALK and PAUSE, outdoors. Not in DOOR_WAIT, INSIDE, or IDLE.
- A greeting stop never happens in the gate approach (street cells x < 20 on rows 15–16).
- After a greeting the villager re-routes to the same stop from its current position. It does not resume a stale path.
- No line repeats on the same villager's next greeting. Pool size is 10.
- Greetings write no durable state. Routine and greeting state is transient.
- E does nothing while `dialogue_active` is set. Routines still freeze during dialogue.
- Villagers stay solid `CharacterBody2D` bodies with no nameplate. The Neighbour is unchanged.

**Ask First:**
- Any greeting line beyond the ten below.
- Greetings before the Call is heard.

**Never:**
- Names, quests, story roles, multi-line talk, or branching replies for villagers.
- Villager speech through `SpeakerBubble` or `StorySceneRunner`.
- Changes to Neighbour or sheep behaviour.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
| --- | --- | --- | --- |
| Pre-Call | `heard_call` unset, villager in reach, E | No prompt, no speech, route continues | N/A |
| Two villagers | Both walking, Jonah between them, E | One prompt on the nearer; E greets the nearer | N/A |
| Neighbour in reach | Neighbour and villager both in reach, E | Neighbour's `interact()` runs; no villager speech | N/A |
| Door or inside | Villager DOOR_WAIT or INSIDE, E | No prompt, E does nothing | N/A |
| Repeat talk | Same villager greeted twice | Two different lines | N/A |
| Chat open | `dialogue_active` set, E | Nothing happens | N/A |

**Pool (10 lines):** "Morning, Jonah." / "Dry road today." / "Mind the ruts by the well." / "Bread's still warm, if you're passing the house." / "The olives are coming in early this year." / "Those sheep are getting out again." / "Hot one. Take some water." / "Good to see you up and about." / "Heard the wind off the hills last night?" / "Keep to the path, the fields are soft."

</frozen-after-approval>

## Code Map

- `scripts/campaigns/jonah/village_villager.gd` -- routine state machine; add GREET state, `interact()`, `talkable()`, Prompt and Speech handling, pool and no-repeat pick
- `scripts/actors/top_down_player.gd` -- `_interact_nearby` returns the first body with `interact()`; must try non-village bodies first
- `scripts/actors/story_interactable.gd` -- reference for the existing `[E] Talk` prompt pattern and reach test (`_player_in_reach`); gains `can_interact()`
- `scripts/actors/call_marker.gd` -- landmark with a no-op `interact()`; gains `can_interact()` (always false)
- `scripts/actors/stuck_animal.gd` -- gains `can_interact()` (call heard and aid not done)
- `scripts/ui/ui_theme.gd` -- `style_world_label`, `PROMPT_TEXT`, `NAMETAG_TEXT`; reused, not modified
- `scenes/campaigns/jonah/gath_hepher.tscn` -- each of the 10 villagers gets `Prompt` and `Speech` Label children
- `tests/test_gath_hepher_village.gd` -- `test_village_villagers_are_inert` is superseded: `interact()` is now allowed but gated; no nameplate still applies
- `tests/test_gath_hepher_greetings.gd` -- new; register in `tests/run_tests.gd`
- `_bmad-output/implementation-artifacts/deferred-work.md` -- mark the greetings entry resolved

## Tasks & Acceptance

**Execution:**
- [x] `scripts/actors/top_down_player.gd` -- in `_interact_nearby`, try bodies outside group `village_villager` first, then villagers -- story interactables keep priority
- [x] `scripts/campaigns/jonah/village_villager.gd` -- add GREET state with `interact()`, `talkable()`, nearest-villager selection, Prompt and Speech show/hide, pool and no-repeat pick, 2.5 s resume to same stop -- the greeting itself
- [x] `scenes/campaigns/jonah/gath_hepher.tscn` -- add `Prompt` and `Speech` Labels to all 10 villagers, styled via `UiTheme` -- labels
- [x] `tests/test_gath_hepher_village.gd` -- rewrite `test_village_villagers_are_inert` to check no nameplate and that interact is gated -- supersedes the layout rule
- [x] `tests/test_gath_hepher_greetings.gd` -- new, one test per acceptance criterion below -- coverage
- [x] `tests/run_tests.gd` -- register the new file -- wiring
- [x] `_bmad-output/implementation-artifacts/deferred-work.md` -- mark the greetings entry resolved -- bookkeeping

**Acceptance Criteria:**
- Given `heard_call` is unset, when Jonah stands in reach of a walking villager and presses E, then no prompt shows and no line appears.
- Given `heard_call` is set and two talkable villagers are in reach, when Jonah stands between them, then only the nearer shows `[E] Talk`, and E greets that villager.
- Given a villager is greeting, when 2.5 s pass, then it resumes walking to the stop it was heading for.
- Given a villager is INSIDE or DOOR_WAIT, when Jonah is in reach and presses E, then nothing happens.
- Given the Neighbour and a villager are both in reach, when E is pressed, then the Neighbour's `interact()` runs and no villager line appears.
- Given `dialogue_active` is set, when E is pressed, then nothing happens.
- Given the same villager is greeted twice, then the two lines differ.
- Given a greeting completes, then durable state is unchanged.
- Given the full suite runs, then every previous test passes, with the inert test rewritten as above.

## Spec Change Log

<!-- Append-only. -->
- Review loop 1 (step-04): Three reviewers ran against the diff: blind hunter (8 findings), edge-case hunter (6), acceptance auditor (2 unmet items plus notes). Patched: a greeting resumes at the next path point when the first one is already behind the villager, so it never steps backward. E and the prompt are blocked while controls are locked, not only during dialogue. The prompt hides as soon as E greets. `greet_target` guards against a missing `can_greet`. Tests now cover the two-villager nearest-target rule with both villagers verified in reach, assert the pool is exactly 10, assert Speech is visible during the greeting, and await a frame in cleanup. The deferred-work greetings entry is resolved. Rejected: the blind finding that a walk cycle keeps playing during a greeting, because walking uses `idle_down` with `flip_h` by spec.
- Human decision (step-04 intent gap): A non-villager interactable takes E only when it can act right now. The frozen rule "A non-villager interactable in reach takes E" is read this way. Implemented as an optional `can_interact()`: CallMarker is always false (a landmark), StuckSheep is true only when the call is heard and the aid is not done (the hub's own gate), StoryInteractable is true only when talkable and not mid-line. Other interactables without `can_interact()` keep taking E as before. Test: `test_no_op_landmark_in_reach_does_not_block_greetings`.
- Implementation: `can_greet` also requires that the villager is not holding a door, so a greeting never extends a door hold. The gate-approach check is in `can_greet`. The player is looked up through the villager's parent hub, because the tree's current scene is not the hub under test.

## Design Notes

Standard RPG semantics: one prompt for the nearest target, story interactables before ambient ones, and a greeting is a short beat that does not change the world.

## Verification

**Commands:**
- `& "$HOME\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --script res://tests/run_tests.gd` -- expected: full suite passes, including the new greetings file

**Manual checks (if no CLI):**
- Open `gath_hepher.tscn` at 1.5× zoom with `heard_call` set. Walk up to a villager on the road: `[E] Talk` appears; E shows one line for about 2.5 s, then the villager walks on. Walk up to the Neighbour alongside a villager: E talks to the Neighbour.

## Suggested Review Order

**Entry point: when a villager can greet**

- Greet gate: heard call, outdoors, walking or pausing, not holding a door, not in the gate approach
  [`village_villager.gd:246`](../../scripts/campaigns/jonah/village_villager.gd#L246)

- Player's E press: the villager sets a short GREET state and one pool line
  [`village_villager.gd:258`](../../scripts/campaigns/jonah/village_villager.gd#L258)

**Who answers E**

- One rule for both the prompt and the E press: nearest talkable villager, unless a story interactable acts
  [`top_down_player.gd:158`](../../scripts/actors/top_down_player.gd#L158)

- A non-villager takes E only when it reports it can act
  [`top_down_player.gd:150`](../../scripts/actors/top_down_player.gd#L150)

- Landmark never acts, so it never blocks a greeting
  [`call_marker.gd:26`](../../scripts/actors/call_marker.gd#L26)

- Aid sheep acts only once the call is heard and the aid is not done
  [`stuck_animal.gd:42`](../../scripts/actors/stuck_animal.gd#L42)

- Neighbour acts only when talkable and not mid-line
  [`story_interactable.gd:64`](../../scripts/actors/story_interactable.gd#L64)

**Greeting behaviour**

- Prompt and speech show or hide each frame; both hide during chat
  [`village_villager.gd:84`](../../scripts/campaigns/jonah/village_villager.gd#L84)

- GREET timer ends by resuming the same stop
  [`village_villager.gd:110`](../../scripts/campaigns/jonah/village_villager.gd#L110)

- Resume skips a path point already passed, so no backward step
  [`village_villager.gd:134`](../../scripts/campaigns/jonah/village_villager.gd#L134)

- Shared pool, never the same line twice in a row
  [`village_villager.gd:291`](../../scripts/campaigns/jonah/village_villager.gd#L291)

**Scene**

- Prompt and Speech labels on each of the ten villagers
  [`gath_hepher.tscn:288`](../../scenes/campaigns/jonah/gath_hepher.tscn#L288)

**Peripherals**

- New greeting tests, one per acceptance criterion
  [`test_gath_hepher_greetings.gd:9`](../../tests/test_gath_hepher_greetings.gd#L9)

- Inert test now checks the labels, not the absence of interact
  [`test_gath_hepher_village.gd:146`](../../tests/test_gath_hepher_village.gd#L146)