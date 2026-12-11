---
title: 'Sketch Desert → 16px Style & Palette Guide'
status: 'draft-for-review'
owner: 'UX (Sally)'
approver: 'johnh'
date: '2026-12-10'
source: 'H:\Kenney Game Assets All-in-1 3.8.0\2D assets\Sketch Desert (Preview.png, Sample.png, CC0)'
baseline: '_bmad-output/planning-artifacts/decision-2026-12-10-16px-baseline.md'
---

# Sketch Desert → 16px Style & Palette Guide

`Sketch Desert` is an isometric CC0 Kenney pack, so its raw tiles do not drop straight onto our 16 × 16 top-down / side-scroll grid. Instead, it serves as our **visual north star** for ancient Near Eastern towns (Gath-hepher, Joppa, Nineveh), highland structures, custom 16px pixel art, and palette-remapped monochrome corpus tiles.

---

## 1. Verified Sampled Palette

Hex values below were pixel-sampled from `Sketch Desert\Sample.png` and `Preview.png` (most-frequent exact colours, excluding the Kenney promo banner). Only the rows marked **sampled** are measured. Rows marked **proposed** are design picks and were not sampled.

| Role | Primary Hex | Mid / Shade Hex | Deep / Outline Hex | Usage on 16×16 Grid | Status |
| --- | --- | --- | --- | --- | --- |
| **Sandstone / Limestone** | `#F8D9B3` | `#E0C4A2` | `#C7AE8F` | Flat rooftops, courtyard walls, stairs, dry ground, Joppa docks | Sampled |
| **Terracotta / Sun-Baked Clay** | `#F8956D` | `#E08762` | `#C77857` | Building lower courses, clay roads, cliff faces, pottery, awning posts | Sampled |
| **Warm Sepia Outline** | `#935338` | `#8C4F35` | `#83553E` | 1 px tile & sprite outlines (replaces harsh pure black `#000000`) | Sampled |
| **Oasis / Coastal Water** | `#B6EEFF` | `#88B5C3` | `#7FAAB7` | Shallow harbor water, oasis pools, wave foam highlights (`#E0F9FE`) | Sampled |
| **Palm & Awning Green** | `#A7D65A` | `#99C552` | `#8FBA4B` | Palm fronds, market shade awnings, highland scrub | Sampled |
| **Warm Parchment Canvas** | `#D7BDA5` | `#A5917F` | — | Background neutral | Sampled |

### Harmony with `UiTheme` & `Tiny Town`
- **Note on `UiTheme` (checked against `scripts/ui/ui_theme.gd`):** `UiTheme.PAPER` is `#FFFFFF` and `UiTheme.INK` is `#3F2631` (dark plum). Neither is the sepia tone. The sepia outlines above are for **world art only** (tiles, sprites, buildings). UI paper cards and text stay on the `UiTheme` tokens. Do not mix the two without a decision.
- **No pure black outlines:** Use `#935338` or `#83553E` for architectural and terrain edges so buildings feel sun-baked and storybook-warm.
- **Keep `Tiny Town` grass & `Tiny Battle` water intact** for lush Galilee/coastal transitions, then shift into `#F8D9B3` / `#E08762` as the player approaches settlements, ports, and dry highlands.
- **High figure-ground contrast (proposed):** Sandstone and terracotta are warm and medium-light, so player/NPC silhouettes and storm-deck hazards need a darker outline than the sepia above. **`#4B3621` / `#2A1F18` are proposed values, not sampled.** Test them in-engine at `1.0×` and `1.5×` before adopting them.

---

## 2. Architectural Motifs (16×16 Translation)

When composing towns or authoring custom 16×16 tiles, favor these `Sketch Desert` cues over European medieval peaked roofs:

1. **Flat-roofed dwellings with parapets:** Top 3–4 px of a 16×16 roof tile in `#F8D9B3` with a 1 px `#C7AE8F` inner lip and a `#F8956D` terracotta recessed center.
2. **Small domes:** 8–12 px semicircular `#F8D9B3` dome shaded to `#E0C4A2` on the right, sitting atop a flat roof (ideal for shrines, civic buildings, or harbor towers).
3. **Arched doorways & windows:** Rounded 1 px arch carved into `#E0C4A2` walls with deep warm shadow (`#83553E`) inside.
4. **Exterior stone stairs & low courtyard walls:** Stepped `#F8D9B3` / `#C7AE8F` ledges that break up boxy silhouettes and give towns lived-in verticality.
5. **Cloth shade awnings:** `#A7D65A` (or striped cream/terracotta) canopy on two `#C77857` wooden posts — instantly signals market stalls and Joppa harbor life.

---

## 3. Palette-Remapping Monochrome 16px Corpus Packs (**proposed recipe, not yet tested in-engine**)

Several gap-filling packs (`Monochrome Pirates`, `Monochrome RPG Tileset`) are monochrome 16×16 PNGs. The recipe below remaps their luminance stops onto `Sketch Desert`-derived ramps. Only the sandstone, terracotta, sepia and oasis hexes come from the sample. The sea darks are **proposed**.

- **Warm Wood / Ship Deck (Epic 3):**
  - Lightest → `#F8D9B3` (sun-bleached deck planks)
  - Mid-light → `#E0C4A2` (deck boards / sails)
  - Mid-dark → `#C77857` (hull timber / railings)
  - Darkest → `#83553E` (plank seams / outline)
- **Stormy Sea (Epic 3 backdrop):**
  - Lightest → `#E0F9FE` (wave crests / spray, sampled)
  - Mid-light → `#88B5C3` (swell highlights, sampled)
  - Mid-dark → `#3B6E8C` (deep sea body, **proposed**)
  - Darkest → `#1D3B53` (storm trough, **proposed**; keeps contrast behind the warm wood deck)

---

## 4. Deliberate Narrative Exceptions

Consistency on this 16px `Sketch Desert` + `Tiny` baseline is **"for the most part."** When a narrative beat calls for breaking the rules — such as Ezekiel's or Isaiah's divine visions in cutscenes, or surreal prophetic dream sequences — the standard 16px palette and grid rules may be intentionally broken for dramatic contrast.
