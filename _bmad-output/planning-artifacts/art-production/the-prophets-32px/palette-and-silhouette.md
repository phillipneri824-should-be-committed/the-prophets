---
title: '32px Palette and Silhouette Locks'
status: 'pending-approval'
owner: 'Tony DaWundaful'
approver: 'Tony DaWundaful'
---

# Palette and Silhouette Locks

## Palette Architecture

The production package locks semantic roles, while final hex values require approver sign-off with the first coherent golden sheet.

| Semantic role | Required behavior | Candidate production band |
| --- | --- | --- |
| Outline/dark contact | 1–2 source pixels; never pure-noise texture | `#2F2730`–`#5A4A43` family, final lock after golden review |
| Friendly skin/cloth light | Warm readable values; no Demon accents | `#D9A56B`–`#F3D39A` and `#5B6F8A`–`#A6B6C8` bands |
| Grass/vegetation | 3–4 stepped values for shape, no interpolation | `#54753F`, `#719A52`, `#8EB866` candidate base |
| Dirt/road | 3 stepped earth values | `#6D4933`, `#956642`, `#AF7B4E` candidate base |
| Sand | 2–3 warm values distinct from skin | `#A88449`, `#D4B66B`, `#E4C982` candidate base |
| Stone | Cool-neutral values with low texture noise | `#6E7378`, `#91908A`, `#B7B1A2` proposed review band |
| Water/coast | Distinct blue/teal values, nonhuman accent-safe | `#315B6D`, `#4F8891`, `#91C3BC` proposed review band |
| Demon reserved accents | Supernatural-only violet/acid/ember | `#6A3E82`, `#9D6BC2`, `#D6B36A` proposed lock |

The disposable visual-foundation colors already in `assets/manifest.json` may inform terrain only. They do not approve a production palette.

## Silhouette Locks

### Friendly Human

- Two-to-two-and-a-half-head readable proportion.
- Clear torso/robe mass, feet, facing, and identity accessory.
- No horn, claw, tail, spectral aura, or Demon reserved accent.
- Jonah's costume silhouette and proportion persist across all frames.

### Animal

- Species-readable shape at 1x.
- Harmless pose and face.
- No supernatural palette.
- Attack causes a bounce/bleat/emote, never defeat or gore.

### Demon

- Non-human anatomy unmistakable at 1x.
- Scary-silly rather than body horror.
- Reserved accent band never used by friendly families.
- Defeat is puff/fade/squash/banishment only.

### Terrain and Architecture

- Route and passability read before detail.
- 1–2px edge rhythm remains stable.
- Architecture uses 32px-grid footprints while allowing larger visual silhouettes.
- Detail density stays lower behind dialogue and around Innocents.
