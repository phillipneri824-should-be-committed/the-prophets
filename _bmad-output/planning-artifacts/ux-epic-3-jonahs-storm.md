---
title: "UX & Visual Spec: Epic 3 — Jonah's Storm (Joppa boarding, shifting deck, three waves, overboard)"
status: 'approved-for-story-creation'
version: '1.3'
owner: 'UX (Sally)'
approver: 'johnh'
date: '2026-12-11'
stories: 'E3-S01, E3-S02, E3-S03, E3-S04 (epics.md)'
baseline: '_bmad-output/planning-artifacts/decision-2026-12-10-16px-baseline.md'
art_inputs:
  - '_bmad-output/planning-artifacts/art-production/corpus-shortlist-16px/shortlist.md'
  - '_bmad-output/planning-artifacts/art-production/corpus-shortlist-16px/sketch-desert-16px-guide.md'
narrative_inputs:
  - '_bmad-output/planning-artifacts/narratives/narrative-the-prophets-2026-12-05/scene-staging.md'
  - '_bmad-output/planning-artifacts/narratives/narrative-the-prophets-2026-12-05/beat-script.md'
  - '_bmad-output/planning-artifacts/narratives/narrative-the-prophets-2026-12-05/dialogue-map.md'
---

# UX & Visual Spec: Epic 3 — Jonah's Storm

This spec is approved by johnh for architect and dev story creation. Decisions D1–D8 are recorded in §11. **v1.1** adds D9–D13 (answers to the architect's open questions, plus restore grace and save rules). See §15. It covers every acceptance criterion in `E3-S01` through `E3-S04` (coverage matrix in §12). Values are in **art pixels** unless marked "virtual px" (the 640 × 360 screen space).

---

## 1. Goal and non-goals

**Goal.** A 6–8 minute storm sequence where the unupgraded 8-HP Jonah can read every threat, protect the sailors, survive three Demon waves with Checkpoints, and reach the overboard climax. The sailors and the story stay at the centre. Waves support the beat; they do not replace it.

**Non-goals.** No RPG combat, combos, loot, required upgrades, or farming (`epics.md` Epic 3 out of scope). No Demon blood or gore anywhere. No Lord figure, face, hand, or body (`scene-staging.md`).

---

## 2. Constraints carried in (verified)

| Constraint | Value | Source |
| --- | --- | --- |
| Virtual viewport | 640 × 360, integer window scale | baseline decision |
| Storm camera zoom | **1.5×**, so 24 virtual px per 16 px tile; view ≈ **26.7 × 15 tiles** (426 × 240 art px) | `side_scroll_player.gd`, baseline decision |
| Walk / jump / gravity | 110 / −210 / 490 art px/s | `graybox_config.gd` |
| Jump apex | ≈ 45 art px ≈ **2.8 tiles**; airtime ≈ 0.86 s; horizontal reach ≈ 94 art px ≈ **5.9 tiles** | derived from the values above |
| Player attack reach | **1.5 tiles** (24 art px; `attack_area.position.x = facing × 24`) | GDD §combat, code |
| Player attack timing (GDD target) | **0.20 s startup / 0.18 s active / 0.22 s recovery** = 0.60 s cycle | `gdd.md` line 133, 500 |
| Player attack timing (current code) | 0.2 s active, 0.16 s cooldown | `graybox_config.gd` — **implementation gap, see §11 D4** |
| Demon warning before impact | **0.6–0.8 s** | `gdd.md` line 134 |
| Player HP | **8**, 1 per harmful Demon hit | `graybox_config.gd`, GDD |
| Post-hit protection | 1.5 s | `graybox_config.gd` |
| Knockback on harmful hit | up to 1 tile | GDD line 141 |
| HP at Checkpoints | **restores fully** | GDD line 261 |
| Sailors | Innocents. The player may protect them but **cannot treat them as a combat target** | GDD line 303, E3-S01-AC01 |

### 2.1 Derived layout numbers (art px)

- **Attack reach:** 24 px = 1.5 tiles = **36 virtual px** on screen. A swing touches anything within one and a half tiles of Jonah's front edge.
- **Demon sprite:** `imp.tres` frames are **24 × 32** (1.5 tiles wide × 2 tiles tall; 36 × 48 virtual px). This is taller than a 16 px tile. See §11 D7.
- **Sailor sprite:** `harbor_friend.tres` frames are **16 × 16** (1 tile; 24 virtual px).
- **Floor:** the arena floor top is at world y = 288 (`side_scroll_arena.tscn`, `LeftGround` at y = 324 with 72 px height). The floor sits in the lower third of the 15-tile-tall view (about the bottom 5 tiles). Confirm the exact band in engine.

---

## 3. Current state vs. target (gap table)

| Area | Today (verified in repo) | Target (this spec) | Stories |
| --- | --- | --- | --- |
| Joppa | 16 px layout: two tents, walls, exit to overworld. No dock, no ship, no sailors, no boarding trigger. | Dock, gangplank, ship silhouette, protected sailors, boarding trigger into `ship_deck` | E3-S01 |
| Ship scene | None. The `ship_deck` site and `ship_storm` chapter id are not in `GrayboxConfig` or `campaign_registry`. | `scenes/campaigns/jonah/ship_deck.tscn` plus scene id and safe spawns | E3-S01, E3-S02 |
| Waves | Arena has one Demon (`demon_hp = 2`, single value in `RunState.transient`). | Three waves of 2, 3, 4 Demons, each with its own HP and wave state | E3-S02 |
| Checkpoints | One `arena-checkpoint` at a fixed position. | Phase Checkpoints at the boarding boundary and after each wave (4 total) | E3-S02-AC03 |
| Sailors | Innocent `target_actor` **accepts player attacks** (it reacts, takes no damage). | Sailors are never a hit target. Attacks pass through them. | E3-S01-AC01, GDD 303 |
| Attack cycle | 0.2 s active + 0.16 s cooldown. | 0.20 / 0.18 / 0.22 s (0.60 s cycle) | E3-S04-AC01 |
| Demon HP display | Label text `DEMON HP n` above the demon. | Pips above each Demon (visible tiers: 1 pip in W1, 2 pips in W2–W3), no text panel | E3-S04-AC01 |
| Overboard | None. | Forced climax, no choice, non-gory, atomic save at fish boundary | E3-S03 |

---

## 4. Beat flow (Epic 3 only)

Stable IDs and state effects come from `beat-script.md`. Save boundaries come from `scene-staging.md`.

| # | Beat | Surface | Controls | Checkpoint / save | Notes |
| ---: | --- | --- | --- | --- | --- |
| 7 | Joppa boarding (`dlg.ship.boarding`) | Joppa dock | Normal walk, E to talk | Boarding boundary (`chapter=ship_storm`, `site=ship_deck`) | Captain orients Jonah. Sailors visibly protected. |
| 8 | Storm framing (`dlg.ship.storm_escalation.1`) | `ship_deck` | Locked for the page only | **CP0** (before W1) | Storm is sent by the Lord. Demons are separate. |
| 9 | Demon wave 1 (2 Demons) | Deck | Normal combat | Wave 1 clear | Sailors never targeted. |
| 10 | Rescue interlude (`dlg.ship.rescue`) | Deck | Locked for the action only | **CP1** on completion (recommended, §11 D8) | One action: protect a sailor at the rail. No optional power. |
| 11 | Demon wave 2 (3 Demons; `storm_escalation.2`) | Deck | Normal combat | **CP2** on clear | Pressure rises. Source is still the Lord. |
| 12 | Demon wave 3 (4 Demons; `storm_escalation.3`) | Deck | Normal combat | **CP3** on clear | Final handoff is unavoidable. |
| 13 | Overboard (`dlg.ship.overboard`) | Deck, climax page | Locked for the climax page only | Atomic save at **fish-entry boundary** | Forced. No choice UI. See §8. |

**Why four checkpoints.** Each wave is a declared phase (GDD line 308: "Each major phase has a Checkpoint"). CP0 is the boarding boundary. CP1 is set when the wave-1 rescue is complete, so a later failure never replays the rescue. The beat script puts the wave-1 checkpoint at wave clear; the recommended placement (after the rescue) is decision D8 in §11.

### 4.1 Save and restore rules (v1.1, D9, D12, D13)

| Checkpoint | Written to disk? | Continue after quit or crash resumes at | Failure in session restores to |
| --- | --- | --- | --- |
| **CP0** boarding boundary | Yes. Boarding is an autosave boundary (`scene-staging.md` matrix, "before required scene"). | CP0 (boarding) | CP0 |
| **CP1** rescue complete | No. Local snapshot (D13). | CP0. The wave-1 fight and rescue replay. | CP1 |
| **CP2** wave 2 clear | No. Local snapshot (D13). | CP0. Waves 1–2 and the rescue replay. | CP2 |
| **CP3** wave 3 clear | **Yes.** Atomic Safe Resume Point (D9). | **CP3**, the start of the climax. The rescue does not replay. | CP3 |
| **Fish entry** | Yes. Atomic (`chapter=great_fish`). | Fish entry. | n/a |

Rules:

- CP3 writes the durable story flag `ship.cp3_reached`. The rescue flag is durable, so no restore after CP3 replays it.
- Every storm restore (failure recovery, or Continue into CP0 or CP3) starts the restore grace in §6.7.
- CP0–CP2 are local snapshots, as GDD line 409 describes checkpoint snapshots in general. A quit before CP3 therefore resumes at CP0 (D13, confirmed by johnh).

---

## 5. Deck staging and storm readability

### 5.1 Camera and frame

- Camera locked to the deck frame. Fixed vertical framing: the **floor stays in the lower third of the view**. Horizontal follow only. No free pan.
- Deck length: **≤ 2 screens** (≤ 852 art px, ≈ 53 tiles). Waves spawn on the sea side (right rail), inside the view or entering from the rail edge after a visible warning. No spawns from behind Jonah.
- Sailors stand on the **near** half of the deck, behind Jonah's starting side, so they are visible but never in the attack path while Jonah faces the sea.

### 5.2 Layering (back to front)

| Layer | Content | Rule |
| --- | --- | --- |
| 0. Sky | Stepped 3-band storm-navy gradient (`#132638` → `#1D3B53` → `#264B66`), low storm cloud silhouettes, upper sky-band lightning brighten (`SkyFlash`) | Far background. Never behind the combat band at full value. Ambient lightning ≤ 14% white alpha, ≥ 4.5 s interval, 0.35 s decay. |
| 1. Far sea | Deep trough (`#1D3B53`), horizon swell (`#2B536E`), 3 slow-scrolling pixel wave rows (`#88B5C3` crests, `#E0F9FE` foam highlights), plus seeded `SeaSilhouettes` | Low detail, desaturated, **no sprite overlap with combat band** (strictly above `y = 240`). |
| 2. Deck | Warm wood (`#E0C4A2` main boards, `#C77857` timber highlights, `#83553E` staggered plank seams & lower hull trim), rail & spaced balusters (`#9A744F` with `#3F2631` INK outlines), central mast with yardarm, furled storm sail, rope lashings & diagonal shrouds, and stern/bow crates, barrels, and coiled rope | Main floor. Preserves 3.18:1 Demon contrast (D6). Props stay at deck edges (`x < 56`, `x > 804`) or mast base so actors remain unobstructed. |
| 3. Actors | Jonah, sailors, Captain, Demons | Outlined (§5.4). |
| 4. Foreground | Sparse animated rain streaks (falling & wrapping strictly within `y = 168..238`) | Sparse. **Never drawn over the 3-tile band** (`y >= 240`) at Jonah's feet and the Demons' feet. |
| 5. HUD | Hearts, wave label, pips, prompts | Above everything. Never obscured by rain. |

### 5.3 Measured contrast (WCAG 2.x, measured from the repo sprites and palette)

| Pair | Ratio | Result | Decision |
| --- | ---: | --- | --- |
| Demon fill `#9B4CA3` on deck `#F8D9B3` | 3.93 | Passes 3:1 | OK |
| Demon fill on deck `#E0C4A2` | 3.18 | Passes 3:1 | **Recommended deck tone** |
| Demon fill on deck `#C7AE8F` | 2.50 | Fails | Do not use |
| Demon fill on deep sea `#1D3B53` | 2.19 | Fails | Keep Demons off the dark sea. Use outline. |
| Demon fill on mid sea `#3B6E8C` | 1.04 | **Fails badly** | Never put Demons over mid-sea. |
| Sailor skin `#F7C282` on deck `#F8D9B3` | **1.20** | **Fails. Sailors vanish.** | Use the dark outline (next row). Do not rely on fill. |
| INK outline `#3F2631` on sailor skin | 8.48 | Passes | Outline is the figure-ground carrier. |
| INK outline `#3F2631` on deck `#E0C4A2` | 8.21 | Passes | |
| Deck `#E0C4A2` vs deep sea `#1D3B53` | 6.98 | Passes | Deck and sea separate well at backdrop scale. |
| HUD white `#FFFFFF` on deep sea | 11.65 | Passes | HUD text on the dark sea is safe. |

**Rule (decided by the table):** figures are read by their **INK outline** and silhouette, not by fill. Every actor (Jonah, sailors, Captain, Demons) carries a 1 px outline in `#3F2631` (`UiTheme.INK`). If a sprite lacks one, add it in the art pass.

### 5.4 Storm motion

- **No strobing.** No full-screen flash faster than one event per **4 s**, never above **20%** white overlay, and never over the HUD. Prefer a sky-band brighten (background only) for lightning.
- **Deck pitch is pixel-safe.** Tilt is a **1 px vertical bob** of the deck and sea layers, not a rotation of the playfield. Rotation of pixel art shimmers.
- **Screen shake:** none for the storm. Only the existing 1-tile knockback on a harmful hit (GDD 141).
- **Sea motion** is slow (≈ 0.5–1 cycle per 2 s). Background only.

---

## 6. Combat readability (E3-S04)

### 6.1 Jonah

- **Attack:** startup **0.20 s**, active window **0.18 s**, recovery **0.22 s**. Total 0.60 s (GDD target). During startup the swing arc is drawn in front of Jonah, so the player sees the swing before it hits.
- **Movement during recovery:** allowed, attack not allowed (proposed; §11 D4).
- **Reach:** 1.5 tiles (36 virtual px). The swing arc spans exactly the reach, so the player can see the hit zone.
- **Hit feedback on Demon:** Demon pip removed, Demon flashes once (existing feedback, non-strobing). Hit sound is distinct from the sent-storm cue (§7).

### 6.2 Demon warnings

- Every Demon attack has a **0.6–0.8 s warning** before impact (GDD 134). Use a **steady gold ring** under the Demon that fills over the warning (`UiTheme.GOLD_BORDER` `#FDBE53`). It fills; it does not flash.
- **Why not reuse the white frame:** `imp.tres` `hit` frame 2 is white. That frame already means "hit". Do not use it as a warning.
- The ring is drawn **under** the Demon (layer 2.5), so it never hides the silhouette.
- **Impact:** the Demon's contact hitbox is active for **0.18 s** starting at the moment the warning ring completes, so the warning and the hit line up.

### 6.3 Demon HP tiers (visible)

- Demon HP is **tiered by wave** (D3, approved): **wave 1 Demons have 1 HP (1 pip); waves 2 and 3 Demons have 2 HP (2 pips).** Filled = remaining HP; empty = lost.
- Pips are 3 × 3 virtual-px squares in `GOLD_GLOW` (filled) and `INK` (empty). Pips replace the current `DEMON HP n` label.
- A Demon at 0 HP plays the banish animation (§6.5) and its pips go away with it.

### 6.4 Jonah's HP (8 HP)

- Hearts row, top-left (8, 8) virtual px. 8 hearts, 12 × 12 virtual px each, 2 px gap. Filled = remaining, outlined = lost.
- Each harmful Demon hit removes **1 heart** and grants 1.5 s protection (existing timer). During protection the hearts pulse once, not repeatedly.
- At 0 HP: recovery to the last Checkpoint with **full HP** (GDD 261). The card reads "Back to the last Checkpoint" (plain text, no failure penalty wording).

### 6.5 Banish (defeat) animation

- Use the existing `defeat` frames in `imp.tres` (frames 6–9). Sequence: green-core puff → cloud → cloud → sparkle. **Non-gory**, no blood, no body. It matches `scene-staging.md` ("non-gory overboard" and the Demon accents).
- Duration: 0.18 s to scale to nothing (existing `_run_defeat` tween). Keep it.

### 6.6 Threat budget (sanity check)

- Minimum hits to clear the storm (tiered HP, D3): W1 2 × 1 HP = 2 hits; W2 3 × 2 HP = 6; W3 4 × 2 HP = 8. Total **16 hits**. At 0.60 s per swing, the combat floor is about 10 s of swinging. The 6–8 minute target is mostly story pages, movement, and the rescue interlude. Combat time is not the constraint.

### 6.7 Restore grace (D10, D12; v1.1)

Any restore into the storm (Checkpoint recovery after 0 HP, or Continue into CP0 or CP3) starts a **2.0 s restore grace**:

- **No damage** to Jonah during the grace. `STORM_RESTORE_GRACE_SECONDS = 2.0` is a proposal, to tune in playtest.
- **No Demon warning starts** during the grace. Any warning pending at restore is cancelled and starts again after the grace.
- The grace is part of game time. Pause freezes it.
- It replaces the 1.5 s post-hit protection during the restore. It does not stack. Use the longer of the two timers.
- **Visual:** a steady gold outline on the hearts row for the grace, then a 0.2 s fade. No flashing (§5.4).
- **Scope (D12, Sally's reading):** the grace applies on **every** storm restore, not only when a Demon is nearby. A proximity-conditional rule is invisible to the player and hard to test. **Confirmed by johnh.**

---

## 7. Sent-storm cue vs. Demon cues (audio, specified here)

`scene-staging.md`: the sent-storm cue must be **distinct** from Demon hit and banish cues.

| Cue | When | Character |
| --- | --- | --- |
| Sent-storm | Storm framing (CP0 page), and on each wave start | Low wind swell and a single deep bell. Heard as the Lord's weather, not a monster. |
| Demon hit (Jonah lands a hit) | Each hit | Short, bright, one tone. Not the bell. |
| Demon banish | Demon defeat | Soft chime with airy decay. Not a growl or a scream. |
| Harmful hit (Jonah hurt) | Demon hits Jonah | Short low thud. No voice. |

Audio asset sourcing is not in this spec's scope. This table is the contract.

---

## 8. Overboard climax (E3-S03)

**Forced, not chosen.** No input prompt, no branch. The beat runs after wave 3 clears (beat 13).

Sequence (durations are targets):

1. **Hold (1.0 s).** Last Demon banishes. The camera holds on the deck. Sailors stay visible and still, on the near half.
2. **Captain line page** (`dlg.ship.overboard`). Controls locked. Captain speaks; Jonah's speaker bubble is secondary. Sailors do not move.
3. **Storm peak.** Sky-band brighten (one event, under 20% overlay). The deck's 1 px bob runs for 1.0 s.
4. **Throw.** Jonah's `fall` animation (`player.tres`) moves **off the rail edge**. Jonah leaves the frame. Nothing reaches Jonah's body on screen (no impact, no splash of blood).
5. **Fade to blue water.** Screen dims to `#1D3B53` over 1.0 s. The cut is **at the sea**, not at a body.
6. **Fish-entry boundary.** Atomic save at the fish-entry boundary (`chapter=great_fish`). Fish entry (beat 14) begins.

**Continue rules during the climax** (from `scene-staging.md` save matrix):

- **Continue during steps 1–5** (page in progress): resumes at **CP3** (D9). The climax restarts from its beginning, with Jonah on deck and the §6.7 restore grace. CP3 was written to disk at wave-3 clear, so Continue never lands mid-plunge.
- **Continue after step 6:** resumes at the fish-entry boundary, never mid-plunge (E3-S03-AC02).
- **Pause in the climax** freezes dialogue and animation. Map, save, and quit do not save mid-page.

**Gore and body rule.** No blood, no wounds, no body on screen, no impact animation for Jonah. The sea is the only thing Jonah reaches.

---

## 9. Joppa boarding (E3-S01)

### 9.1 Layout (extends `scenes/campaigns/jonah/joppa.tscn`)

- Add a **dock** along the south edge of the existing 16 px layout, with a **gangplank** tile leading to a **ship silhouette**. Ship art is custom or tentative (§10).
- Boarding trigger on the gangplank (`TransitionArea`-style, target `ship_deck`). Consistent with the existing `ExitPortal` pattern.
- The existing exit to the overworld stays. Boarding is one-way for this chapter.

### 9.2 Sailors (protected Innocents)

- At least **3 sailors** on the dock, visible from the start. They are protected Innocents, so **no sailor is ever a combat target**.
- NameTag + `[E] Talk` rhythm, as on the rest of the Campaign (16 px label, INK outline). Sailors use `harbor_friend.tres` (existing, 16 × 16) as the base. Add more from §10.
- Sailor **figures must not read as pirates.** The Monochrome Pirates figures (`0125–0127`, tentative) look like antagonists and would undercut "protected Innocents". Use them for props only (§10).

### 9.3 Captain

- The Captain is urgent, operational under pressure (`narrative-design.md`). Use a distinct silhouette: a hat or helmet shape different from the sailors, with the INK outline.
- The Captain has **no** combat role. The Captain's rescue cue (`dlg.ship.rescue`) points at a sailor or ship object, not at Demons.

### 9.4 Boarding trigger

- `dlg.ship.boarding` plays once when Jonah steps onto the gangplank. Controls lock for the page. Save boundary: boarding. Do not autosave mid-page (`scene-staging.md` matrix).

---

## 10. Asset mapping (Epic 3)

Status: **Verified** = seen on a contact sheet or read from the repo, and the index is confirmed. **Tentative** = read from a thumbnail sheet, confirm in engine. **Custom** = no corpus candidate; needs art.

| Need | Source | Index / path | Status | Notes |
| --- | --- | --- | --- | --- |
| Jonah | Existing prototype art | `art/characters/player/player.tres` | Verified (in repo) | Use `fall` for the throw. Confirm frame size in engine. |
| Demon | Existing prototype art | `art/characters/demons/imp.tres` (24 × 32) | Verified (in repo) | Idle 0–3, hit 4–5, defeat 6–9 (zoom check). Taller than a tile (§11 D7). |
| Protected sailor | Existing prototype art | `art/characters/npcs/harbor_friend.tres` (16 × 16) | Verified (in repo) | Fill contrast on deck is 1.2:1. Needs INK outline (§5.3). |
| More sailors | RTS Medieval (Pixel) townsfolk | `0080–0091` (blue/orange figures) | Tentative | Friendly tone. Not pirates. |
| Captain | RTS Medieval (Pixel) | `0085–0091` (helmeted figure, pick one) | Tentative | Pick a figure with a different hat from sailors. |
| Deck floor planks | Monochrome Pirates, remapped to `#E0C4A2`/`#C77857` | `0043–0047`, `0094` | Tentative | Monochrome; palette-remap per guide §3. Confirm in engine. |
| Rails / hull | Monochrome Pirates | `0009–0013`, `0111–0115` | Tentative | Pick one clean rail set. |
| Sails | Monochrome Pirates | `0015–0016`, `0083–0084` | Tentative | Low priority. |
| Rowboat / barrel / anchor (dock props) | Monochrome Pirates | `0100–0101`, `0102`, `0086` | Tentative | Props only. |
| Harbor water (Joppa) | Tiny Battle shoreline | `0003`, `0019`, `0037` | Verified (spot-checked, shortlist §8) | Use for harbor only. |
| Far sea / waves | None verified | — | **Custom** | Palette: `#1D3B53` (proposed), `#88B5C3` (sampled), `#E0F9FE` (sampled). |
| Rain / spray | None verified | — | **Custom** | Keep sparse (§5.2). |
| Lightning | None verified | — | **Custom** | Sky-band brighten only (§5.4). Light Masks are not a substitute. |
| Gangplank, dock edge, rope, crates | None verified | — | **Custom** | Simple 16 px tiles. |
| Ship silhouette (Joppa dock) | Tentative: Monochrome Pirates hull pieces | `0009–0013` | **Tentative / custom** | Likely needs custom art to read as a ship. |
| Hearts (HUD) | Monochrome RPG Tileset heart row (bottom row of `Preview.png`) | Indices not verified | Tentative | Confirm indices. Or reuse the existing HUD heart. |
| Keycap: Interact `E` | Input Prompts Pixel | `0359` | Verified | Shortlist §4. |
| Keycap: Attack `Z` / alt `F` | Input Prompts Pixel | `0427` / `0395` | Verified | Viewed on 0416–0449 and 0288–0415 sheets. |
| Keycap: Jump `Space` | Input Prompts Pixel | `0425` | Verified | |
| Keycap: Hint `H` | Input Prompts Pixel | `0397` | Verified | Hide `H` in `ship_deck`. No puzzle there. |
| Keycap: Pause `Esc` | Input Prompts Pixel | `0289` | Verified | |
| Left / Down arrow keycap | None found | — | **Open** | See shortlist §4. Not needed for Epic 3. |

---

## 11. Decisions (approved by johnh, 2026-12-10)

All eight recommendations were accepted except D3, which johnh changed to tiered HP. The table below records the outcome.

| ID | Question | Outcome | Why it matters |
| --- | --- | --- | --- |
| **D1** | Should sailors be hit-inert (attacks pass through them)? | **Yes.** Attacks pass through sailors. | GDD 303 says "cannot treat as a combat target". Today they accept the hit and react. |
| **D2** | Phase Checkpoint HP: full 8 HP? | **Yes, full 8 HP** (GDD 261). | Confirmed as the GDD rule. Confirm to lock it. |
| **D3** | Demon HP: 2 per Demon in all three waves? | **Approved: tiered.** Wave 1 = 1 HP, waves 2–3 = 2 HP. | Keeps the opening wave readable for an unupgraded player. 16 hits total (§6.6). |
| **D4** | Implement the GDD attack timing (0.20 / 0.18 / 0.22) now? | **Yes.** It supersedes the prototype's 0.2 s calibration (GDD 500). Movement allowed during recovery; attack not. | Code currently runs 0.2 s + 0.16 s cooldown. Story E3-S04-AC01 names the GDD values. |
| **D5** | Sailor art: Harbor Friend + RTS townsfolk (recommended), or Monochrome Pirates figures? | **Harbor Friend + RTS townsfolk.** Pirate figures are for props only. | Pirate figures read as antagonists and undercut "protected Innocents". |
| **D6** | Deck tone: `#E0C4A2` (recommended, Demon 3.18:1) or `#F8D9B3` (Demon 3.93:1, but deck is then lighter than the INK outline needs)? | **`#E0C4A2`.** Demon contrast passes at 3.18:1 and outlines stay strong. | §5.3. Deck is the main floor. |
| **D7** | Demon art: keep the 24 × 32 `imp` (1.5 × 2 tiles), or redraw at 16 × 16? | **Keep `imp` as is.** Mark Demons as a "tall tile" exception in the baseline. | Redraw costs an art pass. The imp reads well at 1.5×. Only the hitbox needs to be checked. |
| **D8** | CP1 after the wave-1 clear (beat script), or after the rescue (recommended)? | **After the rescue.** A later failure then never replays the rescue. | Keeps "rescue flag durable" true in every restore path (§4). |
| **D9** | Clearing wave 3 writes a real save, so Continue resumes at CP3. | **Approved: yes (johnh, v1.1).** Stored as durable flag `ship.cp3_reached`. | §4.1. Needs a Safe Resume Point on disk, not a local snapshot. |
| **D10** | Grace period on restore: no damage if the player is dumped into harm's way. | **Approved in principle (johnh, v1.1).** 2.0 s no damage, plus no Demon warnings during grace (§6.7). The value is a proposal. | Makes restores fair without changing the 8-HP baseline. |
| **D11** | Fish-entry stub in story 3-3. | **Approved: yes (johnh, v1.1).** A stub `great_fish` scene reusing the `blank_site` layout, with no puzzles. Epic 4 replaces it. | Lets the atomic save at step 6 run end to end before Epic 4. |
| **D12** | Reading of "if dumped into harm's way": does the grace apply only near a Demon, or on every storm restore? | **Confirmed by johnh: every storm restore (§6.7).** | Proximity-conditional grace is invisible to the player and hard to test. |
| **D13** | CP1 and CP2 stay local snapshots, not disk saves. | **Confirmed by johnh: CP1 and CP2 stay local.** | Only CP3 was specified. A quit before CP3 resumes at CP0. |

Non-blocking items found in the Phase B review (see `shortlist.md`):

- Down arrow keycap: not found in the Pixel set. Check `Input Prompts Pixel 1-Bit`. Not needed for Epic 3.
- Mountains and hills: **still open**. The RTS tiles checked are ground textures, not hills. Not needed for Epic 3 (the storm is at sea).
- Campfire flicker: not verified. Not needed for Epic 3.

---

## 12. Acceptance-criteria coverage

| AC | Covered by | Verification |
| --- | --- | --- |
| E3-S01-AC01: sailors visibly protected, storm sent by the Lord | §9.2, §4 beat 8, §7 (cue), §5.3 (outline rule) | Visual check at 1.5×: sailors readable against the deck. Dialogue page text reviewed. |
| E3-S01-AC02: Demons not credited with the storm | §4 beat 8 copy, §7 (Demon cues separate), §5.2 layering (Demons never in the sky band) | Text review against `dlg.ship.storm_escalation.1`. |
| E3-S02-AC01: three waves of 2, 3, 4 Demons, phase Checkpoints | §4 table (CP0–CP3), §6.6 | Counted in the storm test scene. |
| E3-S02-AC02: 8-HP unupgraded player can clear without upgrades or farming | §6.4, §6.6 (16 hits, D3 tiered HP) | Playtest with the unupgraded save. |
| E3-S02-AC03: Checkpoint restores sailors, wave state, HP, and story progress | §4 and §4.1 (CP0–CP3 save rules), §6.4 (full HP), §6.7 (restore grace) | Each restore tested against the declared phase. Rescue flag does not replay after CP3. |
| E3-S03-AC01: forced overboard, no choice | §8 (no prompt, no branch) | Input check: the climax has no choice UI. |
| E3-S03-AC02: Continue resolves at fish boundary | §8 (Continue rules), §4.1 (CP3 disk save, D9), §6.7 (grace on the Continue restore) | Test Continue at steps 1–5 (resumes at CP3 with grace) and at step 6 (fish entry). |
| E3-S04-AC01: 0.20 / 0.18 / 0.22 cycle, 1.5-tile reach, 0.6–0.8 s warning | §2, §6.1, §6.2 | D4 must be built. Then a timing test. |
| E3-S04-AC02: variation keeps waves, Checkpoints, and narrative stable | §5.1 (fixed floor band, fixed wave spawns), §4 (fixed boundaries) | Variation limited to deck dressing. Wave and checkpoint values are fixed. |

---

## 13. Implementation notes (for the architect and dev story)

1. **Wave state (corrected in v1.1).** `RunState.transient["demon_hp"]` is a single value. The architect review found that `SaveSchema.build_save` persists only `durable`, and `transient` resets on load. So wave state needs **no schema version bump and no migration**. Keep `"demon_hp": 2` in `FRESH_TRANSIENT` so the Epic 1 tests stay green. Add `"storm": {"wave": 0, "demons": []}` to `FRESH_TRANSIENT`. The only storm state that crosses a save is the durable flag `ship.cp3_reached` (D9), plus the existing rescue flag.
2. **New scene.** Add `ship_deck` to `GrayboxConfig` (`SHIP_DECK_SCENE`, `scene_path`, `scene_id_from_path`, `SAFE_SPAWNS`, `SAFE_SAVE_POSITIONS`) and to the Jonah campaign `scenes` list. Chapter id `ship_storm`, site id `ship_deck`.
3. **Sailors are Innocents.** `target_actor.gd` currently reacts to any attack. Add a flag so Innocents do not register hits from `attack_area` (D1).
4. **Attack timing.** Replace the single `ATTACK_DURATION_SECONDS` with startup / active / recovery phases (D4). The existing `_update_attack` loop is a starting point.
5. **Demon telegraph.** Add a warning state to the Demon (gold ring, 0.6–0.8 s), then an active hit window of 0.18 s.
6. **Save boundaries.** CP0 and the fish-entry boundary are autosave boundaries. CP3 writes a Safe Resume Point (D9). CP1 and CP2 are local snapshots (D13).
7. **Tests.** Headless: wave counts, checkpoint restore of sailors / HP / wave index, and sailor hit-inertness. Visual: the 1.5× contrast table (§5.3) as a one-off check.
8. **Architect review items (v1.1, must do before story 3-1).**
   - `GrayboxConfig`: add `SHIP_DECK_SCENE` and `GREAT_FISH_SCENE` (D11), with `scene_path`, `scene_id_from_path`, `SAFE_SPAWNS`, and `SAFE_SAVE_POSITIONS`.
   - `world_bounds`: `ship_deck` returns a 864 × 360 world rect. The 640 × 360 default fails `SaveSchema._validate_position` for any x ≥ 640.
   - `CampaignRegistry`: add `ship_deck` and `great_fish` to the `jonah` scenes list.
   - `transition_area.gd`: `@export_enum("town", "arena")` allows only two ids. Widen it.
   - `side_scroll_player.gd`: `consume_spawn("arena")` is hardcoded. Use the current scene id.
   - Checkpoints: `checkpoint.gd` hardcodes `"arena"`. Register `ship_deck-cp0` to `ship_deck-cp3` in `GrayboxConfig.SAFE_CHECKPOINTS`, and allow them in `SaveSchema._registered_checkpoint`.
   - Innocents (D1): add a `hit_inert` export on `target_actor.gd` and set it on sailors. Do **not** change `TargetState` globally. `tests/test_target_state.gd` expects innocents to react.
   - Attack timing (D4): keep `ATTACK_COOLDOWN_SECONDS` for `TargetState`. Add `ATTACK_STARTUP_SECONDS`, `ATTACK_ACTIVE_SECONDS`, `ATTACK_RECOVERY_SECONDS`, and a headless `PlayerAttackState` (IDLE → STARTUP → ACTIVE → RECOVERY).
   - Demon warning: a headless `DemonAttackState` owned by the Demon node (IDLE → WARNING 0.6–0.8 s → ACTIVE 0.18 s → COOLDOWN). Keep it off `TargetState`.
   - Tests, added to item 7: `PlayerAttackState` phase durations and recovery movement; `DemonAttackState` windows; `SaveSchema` validation of `ship_deck`, CP0–CP3, and `great_fish` Continue; restore grace blocks damage and warnings.

---

## 14. Next steps

1. Done: johnh answered D1–D8 (§11), and answered the architect's questions in v1.1 (D9, D11).
2. Done: johnh confirmed D12 (grace scope) and D13 (CP1–CP2 local), recorded in v1.2.
3. Sally updates `shortlist.md` with any Epic 3 asset tentative → verified changes after an in-engine pass.
4. Create the Epic 3 dev stories (`3-1` to `3-4`) from this spec, in the architect's build order (3-1, 3-4, 3-2, 3-3).

---

## 15. Change log

- **v1.0 (2026-12-10):** approved by johnh. Decisions D1–D8.
- **v1.1 (2026-12-10):** Adds D9–D13. D9 (CP3 disk save) and D11 (fish-entry stub) were answered by johnh. D12 and D13 are Sally's defaults, for johnh to confirm. Adds §4.1 save and restore rules and §6.7 restore grace. Corrects §13.1: no schema bump is needed. Adds §13.8 architect review items.
- **v1.2 (2026-12-10):** johnh confirmed D12 (grace on every storm restore) and D13 (CP1 and CP2 stay local). No other changes.
- **v1.3 (2026-12-11):** Fleshed out §5.2 storm deck & environment layering (stepped storm sky + clouds + ambient lightning cadence, animated 3-row far-sea waves, planked deck boards + balusters + mast/yardarm/furled sail/rigging + edge cargo props, and animated rain bounded above `y = 240`). Implemented in `storm_deck_backdrop.gd`, `storm_deck_visual.gd`, `ship_deck.tscn`, and `ship_deck.gd`.
