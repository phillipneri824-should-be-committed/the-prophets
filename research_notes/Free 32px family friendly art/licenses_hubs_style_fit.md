# Free 32px family-friendly art: hubs, licenses, style fit

Research notes for selecting free **32×32** pixel art for a parent-trusted children's biblical adventure with art direction **"historical-gentle expressive pixel art."** Project already requires reviewed license + intended-use records before approving external assets (`docs/asset-pipeline.md`, `assets/manifest.schema.json`). Prefer primary license deeds over forum summaries.

## What are the best hubs/catalogs for free 32x32 game art in 2025–2026 and how should each be searched/filtered?

### Takeaway
Use **Kenney** for CC0 coherent packs, **OpenGameArt (OGA)** for license-filtered 2D/pixel commons (including LPC), and **itch.io** for creator-tagged free packs with explicit Asset license fields—always open the pack page and downloadable LICENSE, never trust tags alone.

### Cited Findings
- Kenney markets “Thousands of completely free game assets” and catalogs assets with a **Pixel** filter; individual pack pages (e.g. Tiny Town, Pixel Platformer) label **CC0 License** on the download page — [Kenney home](https://kenney.nl/); [Tiny Town](https://kenney.nl/assets/tiny-town); [Pixel Platformer](https://kenney.nl/assets/pixel-platformer).
- Kenney’s itch All-in-1 bundle states assets may be used in **unlimited commercial projects (no attribution required)**, lists Asset license **Creative Commons Zero v1.0 Universal**, and declares **“No generative AI was used”** — [Kenney Game Assets All-in-1 on itch.io](https://kenney.itch.io/kenney-game-assets).
- OpenGameArt supports browsing **2D Art**, advanced search, and license-aware submission rules; FAQ confirms art may be used **even in commercial projects** if license terms are followed — [OGA FAQ](https://opengameart.org/content/faq); [OGA home/browse](https://opengameart.org/).
- Liberated Pixel Cup (LPC) targeted a **32×32 tile**, front-facing overhead orthographic RPG style, dual-licensed **CC BY-SA 3.0** and **GPLv3** for competition artwork — [About Liberated Pixel Cup](https://lpc.opengameart.org/); [LPC style guide](https://lpc.opengameart.org/static/LPC-Style-Guide/build/styleguide.html).
- Universal LPC Spritesheet Character Generator aggregates LPC character art; README lists per-layer licenses (**CC0, CC-BY, CC-BY-SA, OGA-BY, GPL**) and requires crediting authors for non-CC0 layers — [Universal LPC Generator README](https://github.com/liberatedpixelcup/Universal-LPC-Spritesheet-Character-Generator/blob/master/README.md).
- itch.io free Pixel Art catalog exposes filters for **Types** (Sprites, Characters, Tileset…), **Formats** including **32x32**, **Themes**, **Royalty Free**, and **AI Assistance** (**No AI** / AI Assisted / AI Graphics…) — [itch.io free Pixel Art assets](https://itch.io/game-assets/free/tag-pixel-art).
- Project pipeline already forbids unclear provenance and requires external assets to carry reviewed license + intended use before approval — [asset-pipeline.md](../../docs/asset-pipeline.md); [manifest.schema.json provenance](../../assets/manifest.schema.json).

### Inferences
- Practical hub priority for this project: (1) Kenney CC0 for props/UI/terrain scaffolding, (2) OGA with license filter CC0 / CC-BY / OGA-BY first, (3) itch with Free + 32x32 + Pixel Art + No AI, then verify creator page LICENSE, (4) GitHub only when the repo has a clear LICENSE and identifiable author (LPC generator is an example of a traceable GitHub hub).
- Search filters that matter more than keywords: **license**, **tile size**, **camera (top-down)**, **No AI**, **original author page**, presence of a downloadable license file.

### Gaps
- itch.io’s combined `tag-32x32` listing returned a Cloudflare interstitial in this research environment; filter UI was confirmed on the free Pixel Art listing, but live result counts for stacked filters should be re-checked in a browser.
- Kenney’s knowledge-base “license” article URL was not available (404/error); license claims are taken from pack pages + itch All-in-1, not a single Kenney legal FAQ page.
- No authoritative 2025–2026 ranked “best hub” survey was found; hub rankings below are operational, not popularity rankings.

---

## What license families are safest for indie distribution with attribution (CC0, CC-BY 3.0/4.0, MIT, Kenney custom, OGA-BY)? What must be credited how?

### Takeaway
Safest default for commercial indie distribution is **CC0** (or Kenney’s CC0 packs). Next-safest with attribution are **CC-BY 4.0 / 3.0** and **OGA-BY 3.0** (OGA-BY is the DRM-friendlier BY variant). Prefer **avoiding CC-BY-SA and GPL art** unless the team accepts ShareAlike/copyleft obligations. Credit with **TASL** (Title, Author, Source, License) plus change notes.

### Cited Findings
- **CC0 1.0**: affirmer waives copyright to the extent allowed; you may **copy, modify, distribute… even for commercial purposes, all without asking permission**; do not imply endorsement; trademarks/publicity rights unaffected — [CC0 1.0 Deed](https://creativecommons.org/publicdomain/zero/1.0/).
- **CC BY 4.0**: Share and Adapt **even commercially**; must give **appropriate credit**, link the license, and **indicate if changes were made**; no endorsement implication; no extra legal restrictions / effective TPM that restrict permitted uses — [CC BY 4.0 Deed](https://creativecommons.org/licenses/by/4.0/).
- **CC BY 3.0**: same Share/Adapt commercially + Attribution pattern; CC notes 4.0 is preferred for new licensing; pre-4.0 attribution more often expects **title** if supplied — [CC BY 3.0 Deed](https://creativecommons.org/licenses/by/3.0/); [Recommended practices for attribution (TASL)](https://wiki.creativecommons.org/wiki/Recommended_practices_for_attribution).
- **CC BY-SA 4.0**: commercial OK, but **ShareAlike** requires distributing adaptations under the **same license** — [CC BY-SA 4.0 Deed](https://creativecommons.org/licenses/by-sa/4.0/).
- **CC BY-NC 4.0**: **NonCommercial** — may not use the material for commercial purposes under the license; NC defined as “not primarily intended for or directed towards commercial advantage or monetary compensation” — [CC BY-NC 4.0 Deed](https://creativecommons.org/licenses/by-nc/4.0/); [NonCommercial interpretation](https://wiki.creativecommons.org/wiki/NonCommercial_interpretation).
- **OGA-BY 3.0**: FAQ states it is based on CC-BY 3.0 but **removes the restriction on technical measures** that prevent redistribution (e.g., DRM concerns); **not endorsed by Creative Commons**; OGA-BY content may be **relicensed under CC-BY 3.0**; full legal text requires attribution similar to CC-BY 3.0 and explicitly allows distribution under CC-BY 3.0 (section 8(g)) — [OGA-BY 3.0 FAQ](https://opengameart.org/content/oga-by-30-faq); [OGA-BY 3.0 legal text](http://static.opengameart.org/OGA-BY-3.0.txt).
- OGA FAQ summarizes: **CC0** = commercial OK, no credit required by license; **CC-BY** = commercial OK with credit, but FAQ warns DRM/store conflicts for standard CC-BY; **OGA-BY** = commercial OK with credit, designed so DRM platforms are not blocked by the anti-TPM clause; **GPL** art is risky for closed-source games — [OGA FAQ](https://opengameart.org/content/faq).
- OGA recommended credit format when artist gives no special notice: `"[asset name]" by [author] licensed [license(s)]: [asset url]` — [OGA FAQ](https://opengameart.org/content/faq).
- Kenney pack pages mark assets **CC0 License**; itch All-in-1: commercial use, **no attribution required**, CC0 — [Tiny Town](https://kenney.nl/assets/tiny-town); [Kenney All-in-1](https://kenney.itch.io/kenney-game-assets).
- MIT (software-oriented): permission to use/copy/modify/merge/publish/distribute/sublicense/sell, provided copyright + permission notice are included in copies — [OSI MIT License page](https://opensource.org/license/mit); example Kenney starter-kit repo uses MIT for that software package — [Starter-Kit-City-Builder LICENSE.md](https://raw.githubusercontent.com/KenneyNL/Starter-Kit-City-Builder/main/LICENSE.md).
- LPC generator maintainers warn: for DRM stores, prefer **CC0 and/or OGA-BY**; CC-BY / CC-BY-SA anti-TPM language is unclear for Steam/App Store encryption — [Universal LPC Generator README](https://github.com/liberatedpixelcup/Universal-LPC-Spritesheet-Character-Generator/blob/master/README.md).
- OGA FAQ: Apple App Store terms have been found to conflict with **GPL, LGPL, CC-BY-SA, and CC-BY**; permission from the artist may still help, but OGA cannot grant it — [OGA FAQ](https://opengameart.org/content/faq).

### Inferences
- **Project “safe list” for external packs**: CC0 (incl. Kenney CC0), CC-BY 4.0, CC-BY 3.0, OGA-BY 3.0/4.0 if present, MIT only when the pack truly uses MIT and notice can be retained.
- **Conditional / high friction**: CC-BY-SA (ShareAlike on art derivatives), GPL/LGPL art.
- **Reject for commercial children’s product**: CC-BY-NC*, CC-BY-ND*, “personal use only,” “no redistribution,” custom “free for non-commercial indie” without a standard deed, unclear “royalty free” without license text.
- Credit file should store TASL + mutations even for CC0 (courtesy + project provenance), and **must** for BY / OGA-BY.

### Gaps
- No single “Kenney custom license” distinct from CC0 was found on pack/itch pages in 2026 fetches; treat Kenney free packs as **CC0** unless a specific pack page says otherwise.
- Full Creative Commons FAQ answer bodies for commercial-use nuances were hard to extract from the FAQ SPA HTML; the NC interpretation wiki page is the clearer primary secondary source for NC meaning.
- Whether a sold Bible-adventure game is “commercial” under NC is intent-based; for this project, treat any paid/monetized distribution as commercial and **ban NC**.

---

## What common license pitfalls trip up game projects using free pixel art?

### Takeaway
The recurring traps are **NC/ND licenses**, **ShareAlike or GPL art in closed games**, **CC-BY DRM/store conflicts**, **mixed or reuploaded packs**, **using preview images**, **missing attribution / change marking**, and **AI or scraped packs without clear creator rights**.

### Cited Findings
- **NonCommercial**: NC licenses forbid commercial use under the license; NC is defined by primary purpose toward commercial advantage or monetary compensation — [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/); [NonCommercial interpretation](https://wiki.creativecommons.org/wiki/NonCommercial_interpretation). Project seed already bans NC/ND/unclear/no-redistribution imports — [next-iteration-seed.md §7.10](../../docs/next-iteration-seed.md).
- **ShareAlike**: adaptations must be shared under the same SA license — [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/); OGA FAQ warns users must be prepared to release **derivatives of the art** under the same SA license — [OGA FAQ](https://opengameart.org/content/faq).
- **DRM / stores vs CC-BY**: OGA FAQ states CC-BY’s “no additional restrictions” / TPM issue means art may not be usable on networks that use DRM (Apple iOS, Xbox, PSN called out; Steam/Android situational); OGA-BY exists specifically to remove that restriction — [OGA FAQ](https://opengameart.org/content/faq); [OGA-BY FAQ](https://opengameart.org/content/oga-by-30-faq).
- **Preview ≠ licensed download**: OGA FAQ — preview images/audio may be **All rights reserved**; do not use previews as assets — [OGA FAQ](https://opengameart.org/content/faq).
- **Reuploads / wrong author**: OGA forbids uploading others’ work without certainty of allowed license and correct Author field; plagiarism removals possible; OGA tries to verify PD/CC0 third-party uploads — [OGA FAQ](https://opengameart.org/content/faq).
- **Unclear texture/sample provenance**: OGA rejects submissions where authors cannot track source licenses (many texture sites are NC or incompatible) — [OGA FAQ](https://opengameart.org/content/faq).
- **License irrevocability**: if an artist later changes license terms on OGA, prior downloads remain under the **irrevocable** license obtained at the time (courteous compliance encouraged, not required) — [OGA FAQ](https://opengameart.org/content/faq).
- **Attribution failures**: CC BY requires credit, license link, and indicating changes (4.0 always when modified); wrong/missing attribution is a compliance failure — [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/); [TASL guide](https://wiki.creativecommons.org/wiki/Recommended_practices_for_attribution).
- **LPC composite packs**: generator art can mix CC0 + BY + BY-SA + OGA-BY + GPL layers; users must credit **all non-CC0 authors** used in a composed sprite — [Universal LPC Generator README](https://github.com/liberatedpixelcup/Universal-LPC-Spritesheet-Character-Generator/blob/master/README.md).
- **AI labeling on marketplaces**: itch exposes **AI Assistance** filters including **No AI**; Kenney All-in-1 explicitly states no generative AI — [itch free Pixel Art](https://itch.io/game-assets/free/tag-pixel-art); [Kenney All-in-1](https://kenney.itch.io/kenney-game-assets). OGA community was actively discussing what counts as ML-generated (forum topic observed on site chrome during fetch) — [OGA FAQ page chrome / forums](https://opengameart.org/content/faq).

### Inferences
- Treat “royalty free,” “free for games,” and “credit appreciated” as **non-licenses** until a deed/URL is found.
- Treat multi-author mashup ZIPs as high risk: license is only as permissive as the **most restrictive layer** you actually ship, and SA/GPL layers can poison a closed pipeline.
- For this project’s store goals, prefer **CC0 / OGA-BY** over plain **CC-BY** when DRM-bearing storefronts are possible; if using CC-BY, get written artist permission for store distribution or keep assets easily separable as the LPC README discusses (still legally gray—document risk).

### Gaps
- OGA FAQ question “multiple licenses listed—pick one?” appeared in the FAQ TOC; a clean dedicated answer body was not extractable from the HTML (likely accordion). The site’s own credit example uses **“or”** between licenses (`CC-BY 3.0, GPL 2.0, or GPL 3.0`), which is consistent with dual-licensing practice, but the explicit FAQ sentence should be re-read in-browser before relying on it as policy.
- No primary court case or GDC talk was retrieved here on asset-pack reupload litigation; treat reupload risk as operational/provenance risk backed by OGA’s own anti-plagiarism rules.

---

## How do "big head" / chibi / LPC proportions compare for readability in kids' adventure games at 32px?

### Takeaway
At **32px**, **squashed / big-head (≈2–3 heads tall)** silhouettes read better for kids than realistic proportions; LPC’s official character recipe is already **~2.5 heads tall**, roundish, with larger clothing bounds—aligned with a “big head as a plus” brief, while pure chibi (≈2 heads) can read even clearer for emotion if feet anchors stay stable.

### Cited Findings
- LPC style guide: characters are **“squashed, roundish, and not realistically proportioned”**; bases ≈ **two and a half heads tall**; base fits **32×48**, clothing **48×64**; black/near-black outlines; characters get **separate palettes** to stand out from backgrounds — [LPC styleguide](https://lpc.opengameart.org/static/LPC-Style-Guide/build/styleguide.html).
- LPC tile grid is **32×32** (optional 16×16 subtiles) because a square object/character footprint is designed around that size — [LPC styleguide](https://lpc.opengameart.org/static/LPC-Style-Guide/build/styleguide.html); [About LPC](https://lpc.opengameart.org/).
- Project art rules emphasize readable vocabulary at game scale: **1–2 px outline**, large color masses first, silhouette legible at actual scale, feet bottom-center anchors, collision smaller than visuals — [next-iteration-seed.md §7.3–7.9](../../docs/next-iteration-seed.md); [asset-pipeline.md](../../docs/asset-pipeline.md).
- LPC guide rationale: style inspired by 16-bit top-down games (Harvest Moon, Zelda LttP, Final Fantasy) chosen for **collaboration and versatility**, not hyper-detail — [LPC styleguide](https://lpc.opengameart.org/static/LPC-Style-Guide/build/styleguide.html).

### Inferences
- **LPC proportions**: already “big-head adjacent”; good readability template for top-down 32px adventure; watch clothing overflow (48×64) vs project footprint rules.
- **Chibi / big-head (≈2 heads)**: typically maximizes face/emotion pixels—strong for family tone and biblical character recognition; risk is toy-like tone if environment art stays more “historical-gentle.”
- **Realistic / elongated RPG proportions at 32px**: fewer face pixels, weaker emotion, easier to look muddy when downscaled or outlined inconsistently—poor default for kids’ readability.
- Prefer packs whose character height and foot contact match the project’s bottom-center feet anchor and 32px grid, even if head size is larger than LPC.

### Gaps
- No primary quantitative study (eye-tracking / kids’ readability A-B) was found comparing chibi vs LPC at 32px; comparison is based on LPC’s published proportion rules plus the project’s own readability constraints.
- “Chibi” is not a single standard; evaluate packs visually rather than by tag alone.

---

## What style-coherence rules help when mixing packs (palette locking, outline weight, camera angle top-down vs ortho)?

### Takeaway
Do not mix packs that disagree on **camera (top-down ~60° orthographic vs side-view vs true isometric)**, **outline weight/color**, or **palette/lighting ramps**; lock a project palette and remint foreign packs into it, or reject them.

### Cited Findings
- LPC style guide requires: **32×32 grid**; camera **top-down ≈ 60°**; **orthographic** (no vanishing-point perspective); toon shading with **medium-low texturing**; block in volumes before lines; lighting from **above** (slight left); **hue-shifted** ramps (highlights toward yellow, shadows toward purple); **no pure colors**; outlines **darker local color / dark, not black** for tiles/props (characters use black/near-black); drop shadows **#322125 @ 60% opacity**; dithering sparse/none — [LPC styleguide](https://lpc.opengameart.org/static/LPC-Style-Guide/build/styleguide.html).
- LPC preamble exists because commons art is hard to make **work together** without a shared style guide — [LPC styleguide](https://lpc.opengameart.org/static/LPC-Style-Guide/build/styleguide.html).
- Project already requires family **palette locks**, silhouette consistency, neighbor tile checks, and provenance before approval — [asset-pipeline.md](../../docs/asset-pipeline.md).
- Project seed: one coherent base palette; controlled dark outline (typically 1–2 px); no noise for its own sake; Kenney flat-color language is a **reference**, not a mandatory preserve — [next-iteration-seed.md §7.3](../../docs/next-iteration-seed.md).

### Inferences
- **Hard reject mismatches**: side-scroller packs with top-down packs; isometric diamond tiles with orthographic LPC-like tiles; thick black comic outlines next to selective/colored outlines; HD-detailed 32px next to flat 4-color Kenney.
- **Allow with mutation**: CC0/BY packs that match camera and outline, then **palette remap**, light outline unify, and shadow pass to project rules; record mutations in provenance.
- **Mixing rule of thumb**: one “authority” pack for characters, one for terrain; everything else must pass a side-by-side screenshot at in-game scale before import.

### Gaps
- LPC’s recommended collaborative palette image is part of the style guide assets; hex list was not fully transcribed here beyond the shadow color `#322125`.
- Project final locked palette is not yet approved (golden set still pending per pipeline); pack fit tests should wait on that lock when possible.

---

## Any known free packs or creators especially good for gentle/historical/family tone vs ones to avoid for kids' biblical content?

### Takeaway
Prefer **traceable CC0 / CC-BY / OGA-BY** creators with gentle top-down read (Kenney’s clean friendly CC0 packs as scaffolding; LPC for historical-fantasy 32px structure **only if ShareAlike/GPL obligations are acceptable or CC0/OGA-BY layers alone are used**). Avoid NC packs, ripped IP, horror/sexy “dark fantasy” packs, and AI-scraped bundles with no identifiable author.

### Cited Findings
- Kenney positions free assets as a **clean and friendly aesthetic**, commercial-friendly CC0, and explicitly non-AI on the All-in-1 page — [Kenney All-in-1](https://kenney.itch.io/kenney-game-assets); pack examples: [Tiny Town (16×16 CC0)](https://kenney.nl/assets/tiny-town), [Pixel Platformer (CC0)](https://kenney.nl/assets/pixel-platformer).
- LPC art direction is 16-bit overhead RPG / farming-sim adjacent (Harvest Moon, Zelda LttP, Final Fantasy), squashed friendly characters—not grimdark by default — [LPC styleguide](https://lpc.opengameart.org/static/LPC-Style-Guide/build/styleguide.html); [About LPC](https://lpc.opengameart.org/).
- LPC generator licensing is **layer-dependent**; most restrictive common layer is often **CC-BY-SA**, which still allows commercial games if SA terms are followed, but is heavier than CC0/OGA-BY — [Universal LPC Generator README](https://github.com/liberatedpixelcup/Universal-LPC-Spritesheet-Character-Generator/blob/master/README.md).
- itch free Pixel Art listing includes many fantasy/cute packs; licenses and AI status vary **per product**—filters alone are not clearance — [itch free Pixel Art](https://itch.io/game-assets/free/tag-pixel-art).
- Project bans ripped/extracted/NC/ND/unclear/no-redistribution assets and requires provenance review for generated output — [next-iteration-seed.md §7.10](../../docs/next-iteration-seed.md).
- Project tone: family-friendly biblical adventure; demons must read **harmless** with reserved accents; human/animal mutations must not drift into demon-like anatomy — [next-iteration-seed.md §7.3](../../docs/next-iteration-seed.md).

### Inferences
- **Good starting points (still gate individually)**: Kenney CC0 packs for UI/props/block-in; OGA CC0 searches for terrain; LPC **only** after license spreadsheet of every used layer; itch creators with Verified Account + clear CC0/CC-BY + No AI + top-down 32×32 screenshots that look gentle.
- **Avoid / auto-fail for this title**: packs featuring gore, sexualized characters, occult/horror demon aesthetics that conflict with “harmless demon,” modern meme IP, or “ripped from ROM/spritesheet” vibes; anything NC; anything without named creator + license URL.
- Kenney’s flat friendly look may be **tonally lighter / more toy-like** than “historical-gentle expressive”; useful as temporary scaffolding (as the project seed already notes), not automatic final art.

### Gaps
- No primary curated list of “best biblical kids’ pixel packs” was found; named itch packs on the popular free list were not license-audited one-by-one in this pass—do not treat popularity as clearance.
- Creator reputation can change; always re-verify the pack page at import time.

---

## Practical shortlist process: evaluate a candidate pack in under 10 minutes against provenance + fit gates

### Takeaway
Run a timed **provenance gate → license gate → style/fit gate → manifest draft**; fail fast on missing author/license or NC/SA/GPL surprises. Map survivors into the project’s `provenance` object: `origin`, `creator`, `source`, `license`, `intended_use`, `mutations`.

### Cited Findings
- External assets require reviewed **license** and **intended-use** record; unclear/incompatible provenance must not be approved — [asset-pipeline.md](../../docs/asset-pipeline.md).
- Manifest schema for provenance requires: `origin`, `creator`, `source`, `license`, `intended_use`, `mutations`; when `origin` is `external`, `license` must be a non-null string; validation includes a `provenance` pass/fail — [manifest.schema.json](../../assets/manifest.schema.json).
- Credits should record author, source, license, intended use, mutations — [next-iteration-seed.md §7.10](../../docs/next-iteration-seed.md).
- CC attribution best practice is **TASL** (Title, Author, Source, License), plus note modifications — [Recommended practices for attribution](https://wiki.creativecommons.org/wiki/Recommended_practices_for_attribution).
- OGA credit fallback and irrevocable-license note support capturing the **exact page URL and license version at download time** — [OGA FAQ](https://opengameart.org/content/faq).
- CC0 permits commercial use without permission; CC-BY requires credit + change indication; NC blocks commercial — [CC0](https://creativecommons.org/publicdomain/zero/1.0/); [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/); [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/).

### Inferences

**Under-10-minute checklist**

| Minute | Gate | Pass criteria | Fail fast |
| --- | --- | --- | --- |
| 0–2 | Provenance | Named real creator; canonical page URL; downloadable files match author | Anonymous mirror, “found on Google,” reupload of famous commercial sprites |
| 2–4 | License | Explicit deed: CC0 / CC-BY / OGA-BY (or MIT with notice). Save license URL + version. Dual-license? Record which one you choose | NC, ND, “free for personal use,” missing license, SA/GPL unless team pre-approved |
| 4–6 | Store/DRM risk | CC0 or OGA-BY preferred; if CC-BY, note store TPM risk | Ignoring BY TPM issues when targeting DRM stores |
| 6–8 | Style fit | Top-down ortho (or exact project camera); ~32px; outline 1–2px compatible; gentle palette; big-head/squashed OK; no gore/sexy/horror | Side-view-only into top-down game; noisy HD pixel; tone clash |
| 8–10 | Readability + mutations | Screenshot at in-game scale; feet/silhouette OK; list required remaps (palette, outline) as mutations | Needs full redraw to fit—don’t import as “external approved” |

**Provenance field mapping (external packs)**

| Manifest field | What to write |
| --- | --- |
| `origin` | `external` |
| `creator` | Legal/creator name or handle exactly as licensed (plus attribution parties if specified) |
| `source` | Canonical URL (OGA node, Kenney pack page, itch project page, GitHub tag/commit) + pack/version/date downloaded |
| `license` | Exact SPDX-like string + version, e.g. `CC0-1.0`, `CC-BY-4.0`, `OGA-BY-3.0` (not just “Creative Commons”) |
| `intended_use` | Specific sentence, e.g. “Commercial distribution in The Prophets family adventure; in-game sprites/tiles; attribution in credits” |
| `mutations` | Ordered list: e.g. `palette-remap-to-family-X`, `outline-reweight-1px`, `reanchor-feet-bottom-center`, `crop-to-32-grid` |

**Credit line template (BY / OGA-BY)**  
`"[Title]" by [Author] (source: [URL]) licensed [License URL]. Modifications: [brief].`

**CC0 courtesy line (optional legally, required by project provenance)**  
`"[Title]" by [Author] (source: [URL]) dedicated CC0 1.0. Mutations: […].`

### Gaps
- Automated validator does not yet fully enforce cross-record provenance richness beyond schema shape ([asset-pipeline.md](../../docs/asset-pipeline.md)); human review remains the gate.
- Intended-use wording may need legal review for storefront-specific cases (especially CC-BY + DRM).

---

## Source index (primary-first)

- [CC0 1.0 Deed](https://creativecommons.org/publicdomain/zero/1.0/)
- [CC BY 4.0 Deed](https://creativecommons.org/licenses/by/4.0/)
- [CC BY 3.0 Deed](https://creativecommons.org/licenses/by/3.0/)
- [CC BY-SA 4.0 Deed](https://creativecommons.org/licenses/by-sa/4.0/)
- [CC BY-NC 4.0 Deed](https://creativecommons.org/licenses/by-nc/4.0/)
- [CC NonCommercial interpretation](https://wiki.creativecommons.org/wiki/NonCommercial_interpretation)
- [CC Recommended practices for attribution](https://wiki.creativecommons.org/wiki/Recommended_practices_for_attribution)
- [OGA FAQ](https://opengameart.org/content/faq)
- [OGA-BY 3.0 FAQ](https://opengameart.org/content/oga-by-30-faq)
- [OGA-BY 3.0 legal text](http://static.opengameart.org/OGA-BY-3.0.txt)
- [Kenney.nl](https://kenney.nl/) / [Tiny Town](https://kenney.nl/assets/tiny-town) / [itch All-in-1](https://kenney.itch.io/kenney-game-assets)
- [LPC about](https://lpc.opengameart.org/) / [LPC styleguide](https://lpc.opengameart.org/static/LPC-Style-Guide/build/styleguide.html)
- [Universal LPC Generator README](https://github.com/liberatedpixelcup/Universal-LPC-Spritesheet-Character-Generator/blob/master/README.md)
- [itch.io free Pixel Art assets](https://itch.io/game-assets/free/tag-pixel-art)
- [OSI MIT License](https://opensource.org/license/mit)
- Project: [docs/asset-pipeline.md](../../docs/asset-pipeline.md), [assets/manifest.schema.json](../../assets/manifest.schema.json), [docs/next-iteration-seed.md](../../docs/next-iteration-seed.md)
