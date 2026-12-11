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

### Arrow keys & Gamepad glyphs (`Icons\Input Prompts Pixel`)

Verified on contact sheets (sheets were checked tile by tile). Corrected 2026-12-10 after a review pass: the earlier draft mapped Down/Left and dark arrows to the wrong tiles.

| Action / Control | Tile index(es) | Status | Sheet |
| --- | --- | --- | --- |
| Arrow Up (`↑`) | 0166 (light keycap) | Verified | [0160–0287](contact-sheets/input_prompts_pixel_0160_0287.png) |
| Arrow Right (`→`) | 0167 (light keycap) | Verified | [0160–0287](contact-sheets/input_prompts_pixel_0160_0287.png) |
| Arrow Left | 0162 `<` chevron keycap (stand-in, not an arrow glyph) | Stand-in only | [0160–0287](contact-sheets/input_prompts_pixel_0160_0287.png) |
| Arrow Down | **None found** in `Input Prompts Pixel`. Check `Input Prompts Pixel 1-Bit`, or use a text `↓` | **Open** | — |
| Gamepad A / B / X / Y (light) | 0004–0007 | Verified | [0000–0159](contact-sheets/input_prompts_pixel_0000_0159.png) |
| Gamepad A / B / X / Y (dark) | 0042–0045 | Verified | [0000–0159](contact-sheets/input_prompts_pixel_0000_0159.png) |
| Gamepad D-pad (light) | 0034–0041 | Verified | [0000–0159](contact-sheets/input_prompts_pixel_0000_0159.png) |
| Gamepad D-pad (dark) | 0068–0075 | Verified | [0000–0159](contact-sheets/input_prompts_pixel_0000_0159.png) |
| Gamepad LT / RT / LB / RB (light) | 0551–0554 | Verified | [0450–0609](contact-sheets/input_prompts_pixel_0450_0609.png) |
| Gamepad LT / RT / LB / RB (dark) | 0585–0588 | Verified | [0450–0609](contact-sheets/input_prompts_pixel_0450_0609.png) |

Dark-keycap arrow tiles `0438–0441` are **plus signs** (`+`), not arrows. Do not use them.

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
  towns, buildings, and custom/generated 16px assets**. See the full sampled
  hex guide and 16×16 translation rules in
  [sketch-desert-16px-guide.md](sketch-desert-16px-guide.md).

## 7. Gap Pass Candidates (Phase B — Verified CC0)

Targeted read-only queries against `H:\game-assets\catalog-2026-12-09-current.sqlite`
closed the original Tiny-set gaps with 16 × 16 CC0 packs:

| Gap | Pack (CC0) | Tile indices / Assets | Notes & Contact Sheet |
| --- | --- | --- | --- |
| **Ship deck, hull, railings, sails** | `2D assets\Monochrome Pirates` | Plank/deck floor `0043–0047`, `0094` (verified by eye); railings/rails `0009–0013`, `0111–0115`; sails and hull tiles `0015–0016`, `0083–0084` (**tentative**) | 4-tone monochrome 16×16 — palette-remap onto `Sketch Desert` warm wood ramp for Epic 3 deck. Indices read from a thumbnail sheet; **confirm each in-engine**. [Sheet](contact-sheets/monochrome_pirates.png) |
| **Rowboat, anchor, harbor props, fish** | `2D assets\Monochrome Pirates` | Rowboat `0100–0101`; anchor `0086`; barrel `0102`; flag `0087`; fish `0119`; shark fin `0120`; sailors `0125–0127` | Direct Epic 3 Joppa harbor & storm-sea dressing. [Sheet](contact-sheets/monochrome_pirates.png) |
| **Mountains, hills, desert cliffs** | **Still open** | `RTS Medieval (Pixel)` tiles `0004`, `0027`, `0050` are *ground textures* (teal grass, brown dirt, sand), not hills. Grey stone floor `0025–0026` is the closest mountain-adjacent stand-in. | Needs a further corpus query. Do not treat as closed. [Sheet](contact-sheets/rts_medieval_pixel.png) |
| **Highland / Near Eastern awnings & tents** | `2D assets\RTS Medieval (Pixel)` & `2D assets\Roguelike Base Pack` | Tents `0170`; striped market stalls `0171–0172`; wooden palisades `0193–0194`; `Roguelike Base Pack` sandstone modular walls & arched doors | Warm desert/market vibe; pairs with `Sketch Desert` palette. [RTS Sheet](contact-sheets/rts_medieval_pixel.png) |
| **Campfire / flames & light masks** | `2D assets\RTS Medieval (Pixel)` & `2D assets\Light Masks` | Flame sprites `0183`, `0206` (static, single frame each as viewed; **flicker not verified**); `Light Masks` radial soft masks (`512×512`) | Flames are small and unverified as campfire art; treat as candidates. Pair `Light Masks` with `PointLight2D` for warm glow. Campfire still needs a proper pass. |
| **8-HP HUD hearts (optional)** | `2D assets\Monochrome RPG Tileset` | Empty / half / full hearts (bottom row of `Preview.png`) | 16×16 monochrome; easy tint for Epic 3 8-HP storm HUD. |

## 8. Provenance & Verification Notes

- **`art/packs/tiny_dungeon_extras/`:** Sourced from
  [OpenGameArt — Tiny Dungeon Extras (Missing Walls Addon)](https://opengameart.org/content/tiny-dungeon-extras-missing-walls-addon),
  CC0 licensed (confirmed by johnh, 2026-12-10).
- **Spot-check results (2026-12-10, see `contact-sheets/asset_checks.png`):**
  - **Tiny Farm 0120 (sheep):** 16 × 16, clean transparency (`sha=724252700236`). Clearly reads as a sheep at 1× and 1.5× and matches the outline/palette language of the repo's animated `sheep.png`.
  - **Tiny Dungeon 0121 (ghost):** 16 × 16, clean transparency (`sha=28466ec899a6`). Readable spectral silhouette, non-gory; safe as a supernatural/demon candidate.
  - **Tiny Battle 0003 / 0019 / 0037 (shore & water):** 16 × 16 opaque tiles (`sha=d8e03be5de55`, `71f97abce10a`, `197207fcedcc`). The shoreline grass tone matches `Tiny Town 0000` cleanly at 1× and 1.5×.
- **Phase B gap spot-checks (2026-12-10, all CC0):**
  - `Monochrome Pirates` rowboat `0100` (`sha=4333916cf091`), `0101` (`sha=e24ad11bbc45`), anchor `0086` (`sha=6c45e9e61ada`), deck `0094` (`sha=036dfb079644`).
  - `RTS Medieval (Pixel)` hills `0004` (`sha=66ed08fc3a15`), `0027` (`sha=f152446a84c4`), `0050` (`sha=9d94834377e3`), market awning `0171` (`sha=b1e51a9ec0e1`), flames `0183` (`sha=8aa455e5d1e9`), `0206` (`sha=4172cb753fdd`).

## 9. Next steps (for review)

1. Evolve tiers as johnh and playtesters give feedback in-game.
2. Run a second corpus query for mountains, highland buildings, campfire, and boats when those scenes come up.
3. Record newly adopted tiles in a provenance entry per the policy.
