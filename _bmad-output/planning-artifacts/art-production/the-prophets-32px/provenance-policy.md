---
title: '32px Provenance and License Policy'
status: 'pending-approval'
owner: 'Tony DaWundaful'
approver: 'Tony DaWundaful'
---

# Provenance and License Policy

## Minimum Record

Every shipped or proposed asset record contains:

- Stable asset/family ID.
- Origin: handmade, generated, or external.
- Creator and canonical source.
- Exact license name/identifier and retained terms snapshot where available.
- Intended use in the finished game.
- Commercial-use decision.
- Redistribution decision for source and modified files.
- Attribution text and change notice.
- Download date and SHA-256 for external binaries.
- Complete ordered mutations.
- AI model/LoRA/prompt/seed/parameters when generated.
- Validation states for dimensions, anchor, palette, provenance, tile neighbors, and animation contact.

## License Classes

### Preferred

- CC0.
- CC-BY 3.0/4.0 with retained TASL attribution.
- OGA-BY 3.0 where selected.
- Verified itch terms permitting commercial finished-game use and the intended source/derivative distribution model.

### Conditional Approval

- CC-BY-SA/GPL when the project explicitly accepts the distribution and attribution consequences.
- Mixed-license packs when every used layer is identified.
- Commercial custom itch terms with retained page/license text.

### Reject

- CC-BY-NC, personal use only, non-commercial.
- CC-BY-ND or no-derivatives when mutation is required.
- Unclear, missing, or preview-only license.
- Stolen/reuploaded, branded-IP, or uncertain AI rights.
- Raw asset redistribution where terms permit finished-game use only.

## Reference Downloads

`assets/vendor/*/PROVENANCE.json` is a research record, not a license approval. Large downloaded `files/` and `source_page.html` are gitignored so the repository retains compact provenance while local investigation can reproduce or inspect the source.

## Re-fetch and Audit

- Non-itch candidates: `uv run --python 3.12 python tools/fetch_vendor_assets.py oga kenney direct github`
- Itch candidates: `uv run --python 3.12 --with playwright python tools/fetch_itch_packs.py`
- A production approval review must compare final selected files to recorded SHA-256 values and re-read the retained license terms.
