---
title: '32px Golden Set'
status: 'golden-set-signed-off'
library_root: 'E:/libraries/sprites'
owner: 'Tony DaWundaful'
approver: 'Tony DaWundaful'
---

# Golden Set

The golden set below is signed off. Broad library generation may proceed under locked family rules in `assets/manifest.json`.

| Family | Required golden source | Frame / source contract | Required proof |
| --- | --- | --- | --- |
| Jonah | 4 top-down facings, idle, walk, jump/fall, attack; one story-state costume variant (no run — running is not a game mechanic) | 32x32 frames; feet anchor | Same head shape, robe silhouette, accessory, proportions, and feet anchor in every orientation |
| Friendly NPC | 4-facing human with idle/react | 32x32 | Clearly human and friendly; no supernatural palette accents |
| Animal | 4-facing harmless animal, idle/react; sheep or comparable agrarian animal preferred | 32x32 | Innocent readability and harmless hit reaction |
| Small Demon | side idle/hit/defeat plus optional 4-facing base if used in town systems | 48x48 or 64x64 | Unmistakable supernatural anatomy and non-gory puff/fade/banishment |
| Grass | 3 interior variants plus complete boundary tiles | 32x32 | Cardinal/corner compatibility with sand, dirt, stone, coast, and road |
| Sand | 3 interior variants plus grass/dirt/coast boundaries | 32x32 | No visible contour seam in all neighbor pairs |
| Dirt/road | straight, bend, crossing, cap, 3 variants | 32x32 | Continuous route and no false passability cue |
| Water | straight, bend, river/sea interior, 3-6 frame animation | 32x32 at 7 fps target | Looping surface and coast alignment |
| Coast | sand/grass/stone-to-water edges and corners | 32x32 | Cardinal and diagonal shoreline continuity |
| Stone | 3 variants plus grass/foothill boundaries | 32x32 | Readable ground without texture noise |
| Mountain/hill | base, slope, corner, foothill, summit/edge | 32x32 modules | Coherent landform at whole-scene scale |
| Coastal architecture | Joppa/tent/building family | 64x64–128x128 on a 32px footprint grid | One coherent regional silhouette, separate visual/collision/interaction bounds |
| Highland architecture | Gath-hepher/highland family | 64x64–128x128 on a 32px footprint grid | Regional distinction without palette incompatibility |
| Animated prop | one approved water/fire/cloth-equivalent prop | 32x32 or 32x64 at 7 fps target | Stable contact point and 3–6 frame loop |

## Current Candidate Status (2026-12-08)

Retargeted to Brown Rock + Lively NPCs via `tools/curate_golden_from_library.py` (not approved):

| Family | Candidate present | Notes |
| --- | --- | --- |
| Jonah | Yes — cast #2 + sheet signed off | Baseline `jonah.png` (74% sil, 54 colours); full motion sheet signed off 2026-12-08 (facings/walk/attack/jump/fall); no run planned |
| Friendly NPC | Yes — harbor_friend #2 + Lively | Selected NPC baseline + Lively elder/merchant/villager authority |
| Animal | Yes — sheep #1 signed off | `animal_sheep.png` = gen_202_1 (76% sil, 39 colours); old restyle archived; facings/react still follow-on; Lively dog remains authority |
| Small Demon | Yes — imp #2 selected | `demon_imp.png` (76% sil); still needs defeat/hit frames + non-gory pass |
| Terrain look | Yes — Brown Rock | Grass/rock/building look sheets; **not** final autotiles |
| Terrain generation | Yes — full set signed off | tile32 @ 0.8 interiors + grass↔sand/dirt + sand↔water; follow-on hill/mountain, foothills, full coast, roads signed off 2026-12-08 (`terrain_followon_*.png`) |
| Architecture | Yes — variation pool signed off | Keep all coastal/highland staged buildings as town/decorative variation (`architecture/`); footprints provisional 2×2 tiles |
| Animated prop | Yes — campfire signed off | Retain campfire A/B/C as decorative variants; 4-frame anim from A at ~7 fps (`props/campfire_anim/`) |

## Review Method

1. Render every sheet at 1x, 2x, and intended 1920x1080 game scale.
2. Review actor sheets as a contact sheet, not one frame at a time (`assets/golden/review/actor_contact.png`).
3. Review every terrain pair in complete neighbor grids with cardinal and corner cases (`assets/golden/review/neighbor_proof.png`).
4. Compare each friendly silhouette beside the Demon and reserved accent palette.
5. Test colliders and interaction bounds in a minimal Godot scene.
6. Record all checks in the manifest validation object.
7. Confirm proposed palette hexes in [palette-and-silhouette.md](./palette-and-silhouette.md).
