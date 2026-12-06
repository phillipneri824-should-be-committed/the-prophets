# The Prophets

Fresh implementation of *The Prophets*, based on the approved
[next-iteration seed](docs/next-iteration-seed.md).

## Reset baseline

The previous implementation is preserved by the `prototype` release/tag and
the `archive/prototype-main` and `archive/prototype-develop` branches. This
history starts from a clean application baseline and does not carry forward
the prototype's 16px scene geometry, collision data, or generated resources.

## BMad

This repository uses project-local BMad **6.12.4** with:

- BMad Core
- BMad Method
- Creative Innovation Suite
- Test Architect
- BMad Game Dev Studio

The initial target is GitHub Copilot. BMad configuration and generated planning
artifacts remain repository-local under `_bmad/` and `_bmad-output/`.

## First implementation gate

Build the 32px Godot vertical slice described in the seed document before
expanding the asset library or reimplementing the full Jonah campaign.

Asset families, the 32px tile-unit contract, and approval checks are tracked in
the [asset pipeline](docs/asset-pipeline.md) and
[asset manifest](assets/manifest.json). The manifest currently lists planned
golden assets only; none are approved yet.
