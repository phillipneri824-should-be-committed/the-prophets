---
title: 'Corpus Shortlist: 16px Baseline (Kenney All-in-1)'
status: 'draft-for-review'
owner: 'UX (Sally)'
approver: 'johnh'
date: '2026-12-10'
baseline: '_bmad-output/planning-artifacts/decision-2026-12-10-16px-baseline.md'
catalog: 'H:\game-assets\catalog-2026-12-09-current.sqlite (status complete, update complete, 0 issues)'
corpus_root: 'H:\Kenney Game Assets All-in-1 3.8.0'
---

# Corpus Shortlist: 16px Baseline

This is a **favored starting set**, not a whitelist. Anything else in the
corpus at 16 × 16 can be used, provided it gets the same provenance record
(see [provenance-policy](../the-prophets-32px/provenance-policy.md)). The
favored set exists because these packs share one grid, one palette family,
and the same author, so mixing them stays consistent without much
mutation work.

**Deliberate narrative exceptions:** Consistency is "for the most part."
When a narrative beat calls for breaking the rules and switching to a
completely different look and feel — for example, Ezekiel's or Isaiah's
visions of the divine in cutscenes — the standard 16px Tiny asset rules
can go out the window intentionally.

**Evolving tiers:** Pack tiers below are a living starting point that will
evolve based on johnh's feedback and playtester feedback.

## Why these packs

- **Same grid and author.** All seven "Tiny" packs are 16 × 16 Kenney
  tiles. The baseline decision calls for 16px art.
- **Already live.** `art/packs/kenney_tiny_town/` and
  `art/packs/kenney_tiny_dungeon/` are byte-identical to the corpus copies
  (matched by SHA-256). The prototype's `terrain.tres` paints from them.
- **License.** Every pack's `License.txt` reads Creative Commons Zero (CC0).
  No attribution is required. Kenney asks for credit voluntarily, and we
  should credit anyway.

## How to read the tiers

| Tier | Meaning |
| --- | --- |
| **Favored** | Best fit for the current baseline. Start here. |
| **Also good** | Solid alternates. Use when a favored option does not fit. |
| **Situational** | Good for one job. Use when that job comes up. |

Tile indices are the number in `Tiles\tile_NNNN.png` inside each pack
folder under `H:\Kenney Game Assets All-in-1 3.8.0\2D assets\`. Each sheet in
`contact-sheets/` shows the index under every tile. Indices were read from
those sheets. **Confirm each one in-engine before committing it.**

---

## 1. Terrain

### Favored

| Need | Pack | Tile indices | Notes |
| --- | --- | --- | --- |
| Grass (plain, textured, flowers) | Tiny Town | 0000, 0001, 0002 | Flowers at 0002 are the most readable for a town. |
| Grass with pebbles | Tiny Town | 0043 | Variant for breaking up flat grass. |
| Grass-to-dirt edge | Tiny Town | 0012, 0013, 0014 | Green top, orange bottom. Reads as a path edge. |
| Dirt / road | Tiny Town | 0025, 0026, 0036–0042 | Orange path variants. |
| Sand | Tiny Dungeon | 0048–0053 | Tan floor tiles. Use for the shore or dry ground. |
| Stone (grey blocks) | Tiny Town | 0048–0050, 0060–0062, 0076–0079 | Mountain-adjacent stone and walls. |
| Paved stone | Tiny Town | 0108–0110 | Plain light grey paving. |
| Water with shoreline | Tiny Battle | 0003–0004, 0018–0022, 0036–0039, 0054–0057, 0072–0075, 0090–0093 | Shore tiles include grass and sand edges. Best coast source. |
| Roads (grey asphalt) | Tiny Battle | 0144–0147, 0162–0166 | Edge and corner pieces are present. |

### Also good

| Need | Pack | Tile indices | Notes |
| --- | --- | --- | --- |
| Snow / ice | Tiny Ski | 0000–0005, 0012–0015 | If a winter area ever appears. |
| Dirt path (farm style) | Tiny Farm | 0024, 0025, 0048–0051 | Brown path, useful next to crops. |

### Situational

| Need | Pack | Tile indices | Notes |
| --- | --- | --- | --- |
| Dungeon walls / brown rock | Tiny Dungeon | 0000–0003 | Use for cliffs or cave walls. |

---

## 2. Characters and creatures

### Favored (human figures)

| Need | Pack | Tile indices | Notes |
| --- | --- | --- | --- |
| Villagers / townsfolk | Tiny Dungeon | 0085–0088, 0109 | Orange and grey cloth. Good NPC base. |
| Armored figures | Tiny Dungeon | 0096–0100 | Helmeted figures. Read as guards or soldiers. |
| Farmers | Tiny Farm | 0108, 0109 | Hat and overalls. Good for rural NPCs. |

### Also good (human figures)

| Need | Pack | Tile indices | Notes |
| --- | --- | --- | --- |
| Kids | Tiny Ski | 0070, 0071, 0082, 0083 | Simple and readable. |
| City figures | Tiny City | 0108, 0120, 0121 | Modern clothing; likely off-tone. |

### Animals

| Need | Pack | Tile indices | Notes |
| --- | --- | --- | --- |
| Harmless animal (sheep) | Tiny Farm | 0120 | Looks like a sheep. Confirm in-engine. |
| Cow | Tiny Farm | 0121 | Alternate harmless animal. |
| Chicken | Tiny Farm | 0122 | Small, harmless. |

### Creatures (demon candidates)

The baseline reserves a demon accent for supernatural figures only. None of
these are approved as demons. Each needs review against the non-gory,
non-hostile rule first.

| Need | Pack | Tile indices | Notes |
| --- | --- | --- | --- |
| Ghost-like | Tiny Dungeon | 0121 | Pale and spectral. Possible small supernatural figure. |
| Red crab-monster | Tiny Dungeon | 0110 | Strong red accent. Check whether it reads as hostile. |
| Spider | Tiny Dungeon | 0122 | Possible hostile creature. |
| Green ghost | Tiny Dungeon | 0108 | Possible supernatural accent. |

---

## 3. Buildings and props

### Favored

| Need | Pack | Tile indices | Notes |
| --- | --- | --- | --- |
| Building walls and doors | Tiny Town | 0084–0091 | Plain doors and windows. Core town building set. |
| Red roofs | Tiny Town | 0052–0054, 0064–0066 | Rooftops and gables. |
| Wooden fences | Tiny Town | 0044–0047, 0068–0071 | Enclosures and boundaries. |
| Trees | Tiny Town | 0004–0011, 0016–0023 | Several pine and round variants. |
| Mushrooms and bushes | Tiny Town | 0029–0035 | Ground cover. |
| Doors (dungeon style) | Tiny Dungeon | 0045–0047 | For caves or interiors. |

### Also good

| Need | Pack | Tile indices | Notes |
| --- | --- | --- | --- |
| Town houses (brick) | Tiny City | 0000–0011 | Brick facades. Good stand-in for a highland or stone family. |
| Fences and planters | Tiny City | 0080–0083, 0129–0131 | Urban set. |
| Crops and farm props | Tiny Farm | 0017–0019, 0053–0057 | Fields and plants. |

### Gaps

No clear campfire, boat, mountain, or highland building family in the
Tiny set. See section 6.

---

## 4. Input and key glyphs (UI)

Source: `Icons\Input Prompts Pixel\Tiles\tile_NNNN.png`. These are 16 × 16
keyboard keys. Indices were read from zoomed sheets.

**These match the key bindings already in `project.godot`.**

| Action | Key | Tile index | Sheet |
| --- | --- | --- | --- |
| Move up | W | 358 | [more keys](contact-sheets/input_prompts_pixel_letters_halves.png) |
| Move left | A | 392 | [more keys](contact-sheets/input_prompts_pixel_more_keys.png) |
| Move down | S | 393 | [more keys](contact-sheets/input_prompts_pixel_more_keys.png) |
| Move right | D | 394 | [more keys](contact-sheets/input_prompts_pixel_more_keys.png) |
| Interact (`[E] Talk`) | E | 359 | [letters](contact-sheets/input_prompts_pixel_letters_halves.png) |
| Attack | Z | 427 | [more keys](contact-sheets/input_prompts_pixel_more_keys.png) |
| Attack (alt) | F | 395 | [more keys](contact-sheets/input_prompts_pixel_more_keys.png) |
| Jump | Space | 425 | [more keys](contact-sheets/input_prompts_pixel_more_keys.png) |
| Pause | Esc | 289 | [more keys](contact-sheets/input_prompts_pixel_more_keys.png) |
| Map | M | 433 | [more keys](contact-sheets/input_prompts_pixel_more_keys.png) |
| Hint | H | 397 | [more keys](contact-sheets/input_prompts_pixel_more_keys.png) |
| Puzzle reset | R | 360 | [letters](contact-sheets/input_prompts_pixel_letters_halves.png) |
| Enter (confirm) | Enter | 406 | [more keys](contact-sheets/input_prompts_pixel_more_keys.png) |

Not yet verified: arrow-key glyphs (bound as alternates in `project.godot`).

**Also good:** `Icons\Input Prompts Pixel 1-Bit`. Its monochrome set may suit
the ink-on-paper UI better. Compare the two in-engine before choosing.

**Not needed:** pixel UI kits. The storybook UI already uses paper
`StyleBoxFlat`s from `scripts/ui/ui_theme.gd`.

---

## 5. Optional: bitmap font

| Need | Pack | Tile indices | Notes |
| --- | --- | --- | --- |
| Pixel alphabet and numerals | Tiny Ski | 0084–0131 | Full A–Z, 0–9, and basic punctuation. A sprite font, not a TTF. Godot can use it through a bitmap font resource. |

Use this only if the team wants a pixel text face. The current UI uses
Godot's fallback font with outlines.

---

## 6. Style & Palette Reference (non-grid)

- **`2D assets\Sketch Desert`** (`Preview.png`, `Sample.png`, CC0): Isometric, so
  direct tile inclusion is limited, but **use it as a visual north star for
  towns, buildings, and custom/generated 16px assets**. Key cues to carry over:
  - **Palette:** sun-baked sandstone/limestone cream, warm terracotta clay,
    pale oasis sky-blue water, and fresh palm/awning greens.
  - **Architecture:** flat-roofed dwellings, small domes, arched doorways,
    exterior stone stairs, low courtyard walls, and cloth shade awnings.
  - **Mood:** warm, gentle, storybook ancient Near East — far closer to the
    game's tone than European medieval stone or modern city brick.

## 7. Gaps (not covered by the Tiny set)

These need a second search of the corpus, not the Tiny set:

- **Mountains and hills.** None in the Tiny packs. The 32px track's
  terrain authority is Brown Rock, which is not in the corpus.
- **Highland building family.** Tiny City brick houses are a stand-in only.
- **Campfire.** No clear campfire tile in the Tiny set.
- **Boats and coastal structures.** Tiny Battle has vehicles, not boats.
- **Arrow-key glyphs and gamepad glyphs.** Not verified in this pass.

## 8. Provenance & Verification Notes

- **`art/packs/tiny_dungeon_extras/`:** Sourced from
  [OpenGameArt — Tiny Dungeon Extras (Missing Walls Addon)](https://opengameart.org/content/tiny-dungeon-extras-missing-walls-addon),
  CC0 licensed (confirmed by johnh, 2026-12-10).
- **Spot-check results (2026-12-10, see `contact-sheets/asset_checks.png`):**
  - **Tiny Farm 0120 (sheep):** 16 × 16, clean transparency (`sha=724252700236`). Clearly reads as a sheep at 1× and 1.5× and matches the outline/palette language of the repo's animated `sheep.png`.
  - **Tiny Dungeon 0121 (ghost):** 16 × 16, clean transparency (`sha=28466ec899a6`). Readable spectral silhouette, non-gory; safe as a supernatural/demon candidate.
  - **Tiny Battle 0003 / 0019 / 0037 (shore & water):** 16 × 16 opaque tiles (`sha=d8e03be5de55`, `71f97abce10a`, `197207fcedcc`). The shoreline grass tone matches `Tiny Town 0000` cleanly at 1× and 1.5×.

## 9. Next steps (for review)

1. Evolve tiers as johnh and playtesters give feedback in-game.
2. Run a second corpus query for mountains, highland buildings, campfire, and boats when those scenes come up.
3. Record newly adopted tiles in a provenance entry per the policy.
