# Sprint Change Proposal — Restore prototype Gath-hepher call

Date: 2026-12-08  
Trigger: Story 2.1 shipped BMAD `guard-duty` / `run-away` choice that undercut the flee-to-Joppa beat. User directed restoration of prototype epic-jonah-call flow (`5bbaa74` / `game/data/scenes/jonah_call.json`).

## Decision

All beats in Epic 2 (the first playable Jonah epic: Gath-hepher call, optional animal aid, and Joppa harbor/departure handoff) use the prototype (`5bbaa74`) as authority rather than the BMAD-only rewrites.

Story 2.1 follows the prototype call scene:

- Auto-start after town entry delay
- Heaven balloon + light (no God figure)
- Reply Memory key `call_reply` with `enemies` | `silent`
- Walk west; neighbour `text_by_reply`
- Active Gate → Joppa; `heard_call` + `narrative_charge=nineveh_warning` committed only on scene finish

## Artifact impact

- Narrative package beat-script / dialogue-map / scene-staging updated
- Implementation story 2.1 ACs retargeted
- Runtime Story Scene runner upgraded to prototype step kinds

## Out of scope

- Full overworld chapter-clear / Joppa boarding (later stories)
- Optional animal aid (E2-S02)
