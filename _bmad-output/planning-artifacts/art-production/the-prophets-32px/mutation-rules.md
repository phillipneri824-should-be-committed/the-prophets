---
title: '32px Mutation and Generation Rules'
status: 'pending-approval'
owner: 'Tony DaWundaful'
approver: 'Tony DaWundaful'
---

# Mutation Rules

## Identity-Locked Regions

For every mutable family, record:

- Head/body proportion.
- Feet contact and anchor.
- Costume/prop silhouette.
- Orientation and camera class.
- Friendly versus Demon palette class.
- Source topology and interaction cues.

These regions never drift during recolor, expression, weathering, outfit, or LoRA mutation.

## Allowed Mutation Classes

| Class | Allowed | Forbidden |
| --- | --- | --- |
| Character expression | Eye/mouth pose, brow, handheld emote | Head reshape, feet shift, extra anatomy |
| Clothing | Material, small trim, story-state wear | Costume silhouette replacement, Demon accents |
| Terrain | Interior marks, localized color variation, frame phase | Edge/transition topology, passability cue |
| Architecture | Surface material, awning/trim, small props | Footprint, entrance position, regional silhouette |
| Animal | Coat marks and pose within species rules | Demon anatomy, hostile framing, defeated state |
| Demon | Pose, surface detail, approved supernatural accent | Human/animal sympathetic anatomy, gore |
| Prop | Loop pose and approved surface detail | Contact shift, collision-boundary drift |

## AI Generation Record

Every generated asset must preserve:

- Model.
- LoRA and strength, or null.
- Exact prompt.
- Seed when available.
- Sampler, steps, denoise, dimensions, and post-processing.
- Source/reference images and intended use.
- Manual edits in ordered mutation steps.

## External-Asset Mutation

External candidates must be mutated only within the asset's reviewed license. Record:

- Creator and source URL.
- License deed/terms snapshot.
- Download date and checksum.
- Intended use in the finished game.
- Ordered palette, outline, geometry, anchor, frame, and metadata changes.
- Whether raw files or derivatives may be redistributed.

## Hard Fail

- Unclear provenance, non-commercial terms, no-redistribution conflict, copied branded IP, missing attribution, ShareAlike use without explicit approval, or AI provenance uncertainty.
- Mutation that crosses the friendly/Demon palette boundary.
- Upscaling that does not preserve pixel grid or topology.
- Animated frame whose feet/contact moves unintentionally.
