# Asset pipeline foundation

> **Status: paused (2026-12-10).** The 32px track is paused and v6 has
> returned to the 16px prototype baseline. See
> `_bmad-output/planning-artifacts/decision-2026-12-10-16px-baseline.md` for the
> active 16px art, map, and camera rules. The 32px manifest and golden-set
> validation tools referenced below were removed from the repository.

This document defines the first asset-production contract for the clean
32px iteration. It is a planning baseline, not a claim that the golden art
has been produced or approved.

## Scale and ownership

- One world unit equals one 32px tile.
- Source image dimensions and anchors are measured in pixels.
- Gameplay footprints, collision bounds, and interaction bounds are measured
  in tile units.
- Store asset paths relative to `assets/` with `/` separators so manifests
  remain portable across Windows, web, and mobile tooling.
- Keep each source asset and its metadata; generated atlases and engine import
  products are derived outputs, not the source of truth.

The [manifest](../assets/manifest.json) records the current golden-set plan and
family rules. The [JSON Schema](../assets/manifest.schema.json) is the
machine-readable contract. The family palettes are deliberately unlocked:
their exact colors must be chosen with and validated against approved golden
art, not guessed in this bootstrap.

## Family and asset records

Every asset belongs to one named family. Family policy records:

- Allowed frame sizes and anchor convention.
- Silhouette and orientation requirements.
- Allowed and forbidden palette colors once locked.
- Mutable versus identity/topology-locked regions.
- Animation expectations and tile-neighbor test cases.
- Minimum local variants needed before the family is accepted.

Each produced asset records its relative file path, source and frame
dimensions, anchor, footprint, palette, animation metadata, provenance, and
validation state. Family IDs and asset IDs must be unique; every asset's
`family_id` must resolve to a family in the same manifest. A generated asset
must preserve its model, LoRA (if used), prompt, seed (if available), and
generation parameters. External assets require a reviewed license and
intended-use record. Do not approve assets with unclear or incompatible
provenance.

The manifest may contain `planned` records without files or provenance.
Moving an asset out of `planned` requires those details; `approved` additionally
requires passing dimensions, anchor, palette, and provenance checks.
Do not approve an asset while its family policy is still `draft`. The JSON
Schema validates record shapes and required fields; it does not yet check
cross-record references, compare image pixels to a palette, or inspect image
dimensions. Until an automated asset validator exists, verify those conditions
in review before changing a record to `approved`.

## Golden set gate

Do not generate the broad library until this initial set is reviewed together:

- Jonah top-down facings and side-scroll action poses.
- One friendly person, one harmless animal, and one small supernatural demon.
- Grass, sand, dirt/road, water, coast, stone, and mountain/hill terrain.
- One coastal and one highland building family.
- One animated prop.

The manifest records these as planned. No placeholder palette values or
generated files are treated as approved assets.

## Validation before approval

Review each asset at intended in-game scale and check:

1. **Dimensions:** file dimensions and frame boundaries match the family rule;
   frame sizes are chosen from the declared options.
2. **Anchors and footprint:** characters use bottom-center feet anchors.
   Collision covers only the gameplay footprint, not hair, robes, tails,
   emotes, or attack effects. Buildings and large props keep visual size
   separate from collision and interaction bounds.
3. **Palette:** every used color is in the locked family palette; reserved
   supernatural accents do not appear on friendly people or animals.
4. **Silhouette and consistency:** required identity, facing, and contact
   points remain stable across frames and variants.
5. **Tile neighbors:** review complete transition sets together, including
   cardinal edges, corners, river bends, coastlines, roads/crossings, and
   terrain boundaries. A tile that only looks correct in isolation fails.
6. **Animation:** frame count and timing match the family target; contact
   points do not jitter. Demons use a harmless defeat transformation.
7. **Provenance:** verify source, author/creator, license, intended use, and
   mutation history. Record generation metadata for AI-produced files.

Record results in each asset's `validation` object. An asset is not approved
while a required check is `pending` or `fail`. `tile_neighbors` is required for
terrain tiles; `animation_contact` is required for animated assets. Non-
applicable checks must be marked `not_applicable`, not silently omitted.

## Local generative tooling (SpriteAI)

Master source art lives at `E:\libraries\sprites` (read-only for the generator).
Local LoRA / Comfy tooling lives at `G:\SpriteAI` — see `G:\SpriteAI\HANDOFF.md`.

Useful entry points:

```powershell
G:\SpriteAI\pipeline\run.bat restyle E:\libraries\sprites\the-prophets\characters\player\player.png --describe "jonah prophet robe hood sandals chibi" --name jonah_restyle
G:\SpriteAI\pipeline\run.bat gen "32x32 top-down grass path tile" --lora tile32 --lora-strength 0.8 --kind ground --name grass_probe
```

Character style target: `pxl32_v2` (chibi). Tile generation: `tile32` @ 0.8.
Nothing from SpriteAI enters the shipping game until it passes the golden-set
review and manifest validation gates.

## Current boundary

Run `tools/validate_golden_assets.py` to check signed-off goldens (dimensions,
anchors, palette proximity, provenance, tile-neighbor proofs, animation
contact) and emit Godot-scale review sheets under `assets/golden/review/`.
The latest report is `assets/golden/validation_report.json`.

Family policies in `assets/manifest.json` are `locked` as of 2026-12-08 after the
mountain/hill + full coast/road follow-on sign-off. Broad library generation may
proceed under those locked family rules; new assets still need provenance and
validation before `approved`.
