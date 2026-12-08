---
stepsCompleted:
  - 'step-01-load-context'
  - 'step-02-define-thresholds'
  - 'step-03-gather-evidence'
  - 'step-04-evaluate-and-score'
  - 'step-04e-aggregate-nfr'
  - 'step-05-generate-report'
lastStep: 'step-05-generate-report'
lastSaved: '2026-12-07'
workflowType: 'testarch-nfr-assess'
inputDocuments:
  - '_bmad/tea/config.yaml'
  - '_bmad-output/planning-artifacts/prds/prd-the-prophets-2026-12-05/prd.md'
  - '_bmad-output/planning-artifacts/gdds/gdd-the-prophets-2026-12-05/gdd.md'
  - '_bmad-output/planning-artifacts/gdds/gdd-the-prophets-2026-12-05/epics.md'
  - '.agents/skills/bmad-testarch-nfr/resources/knowledge/adr-quality-readiness-checklist.md'
  - '.agents/skills/bmad-testarch-nfr/resources/knowledge/ci-burn-in.md'
  - '.agents/skills/bmad-testarch-nfr/resources/knowledge/test-quality.md'
  - '.agents/skills/bmad-testarch-nfr/resources/knowledge/playwright-config.md'
  - '.agents/skills/bmad-testarch-nfr/resources/knowledge/error-handling.md'
  - '.agents/skills/bmad-testarch-nfr/resources/knowledge/playwright-cli.md'
---

# Epic 1 NFR Evidence Audit

**Date:** 2026-12-07
**Overall Status:** FAIL

## Executive Summary

**Assessment:** 6 PASS, 1 CONCERNS, 1 FAIL

**Overall risk:** HIGH

**Gate decision:** BLOCKED

Epic 1 reliability evidence passed: 1,152 complete proving cycles ran for 1,800.098 seconds with zero errors, no lost slot, and no unsafe partial state; five consecutive full suites passed 102/102. Cold launch and ordinary returns also passed. The 10-minute 1920x1080 mixed-loop sample did not sustain 60 FPS, and the declared integrated-graphics/8 GB reference floor was not available on the test host. Later web/mobile portability remains unevidenced with an UNKNOWN threshold.

## Security Assessment

**Domain status:** N/A

No security NFR was declared by the supplied requirements. Generic security checklist items were not promoted into findings.

## Performance Assessment

**Domain status:** FAIL

### Sustain the mixed loop at 1920x1080 on integrated-graphics-class Windows hardware with 8 GB RAM

- **ID:** `performance-sustain-60-fps-during-the-mixed-loop`
- **Status:** FAIL
- **Threshold:** 60 FPS for 10 minutes on the integrated-graphics-class/8 GB reference host
- **Threshold Source:** `_bmad-output/planning-artifacts/gdds/gdd-the-prophets-2026-12-05/gdd.md`
- **Evidence:** `_bmad-output/test-artifacts/nfr/epic1-proving-loop.json` — A 1920x1080 GL Compatibility mixed loop sampled 35,541 frames over 600 seconds at 58.988 FPS average and 16.949 ms p95 frame time on an RTX 4080 SUPER / Ryzen 9 7900X / 64 GB RAM host; the integrated-graphics 8 GB reference floor was not exercised.

The measured high-end host missed the exact 60 FPS average threshold by 1.012 FPS, so the target cannot pass; rerunning only on faster hardware cannot close the missing integrated-GPU evidence.

### Cold launch completion

- **ID:** `performance-cold-launch`
- **Status:** PASS
- **Threshold:** Under 10 seconds
- **Threshold Source:** `_bmad-output/planning-artifacts/gdds/gdd-the-prophets-2026-12-05/gdd.md`
- **Evidence:** `_bmad-output/test-artifacts/nfr/epic1-proving-loop.json` — Three title-scene launches completed in 788 ms maximum, below 10 seconds.

### Ordinary Site, Chapter, or map return

- **ID:** `performance-ordinary-returns`
- **Status:** PASS
- **Threshold:** Under 2 seconds
- **Threshold Source:** `_bmad-output/planning-artifacts/gdds/gdd-the-prophets-2026-12-05/gdd.md`
- **Evidence:** `_bmad-output/test-artifacts/nfr/epic1-proving-loop.json` — 2,304 scene transitions completed at 50 ms p95 and 106 ms maximum; 1,152 map open/close cycles completed at 1 ms maximum, all below 2 seconds.

## Reliability Assessment

**Domain status:** PASS

### A successful Continue presents playable state without caregiver recovery

- **ID:** `reliability-continue-is-playable`
- **Status:** PASS
- **Threshold:** No recovery action required
- **Threshold Source:** `_bmad-output/planning-artifacts/prds/prd-the-prophets-2026-12-05/prd.md`
- **Evidence:**
  - `_bmad-output/test-artifacts/nfr/epic1-proving-loop.json` — 1,152 proving-loop cycles completed Continue and subsequent playthrough actions with zero errors and a valid final save.
  - `_bmad-output/test-artifacts/nfr/test-burn-in.log` — Five consecutive full suite runs each completed 102/102 passing tests, including Continue and safe-action coverage.

### Save writes occur at state boundaries that do not create partially replayable scenes

- **ID:** `reliability-safe-save-boundaries`
- **Status:** PASS
- **Threshold:** Zero unsafe partial-scene saves
- **Threshold Source:** `_bmad-output/planning-artifacts/prds/prd-the-prophets-2026-12-05/prd.md`
- **Evidence:**
  - `_bmad-output/test-artifacts/nfr/epic1-proving-loop.json` — The 30-minute run completed with zero unsafe final state and zero save/service errors.
  - `_bmad-output/test-artifacts/nfr/test-burn-in.log` — Five consecutive full suite runs each passed migration, rollback, unsafe-state, close/quit, and transactional-boundary tests.

### Meaningful progress survives ordinary failure and recovery

- **ID:** `reliability-meaningful-progress-survives-failure`
- **Status:** PASS
- **Threshold:** Zero durable-progress loss
- **Threshold Source:** `_bmad-output/planning-artifacts/prds/prd-the-prophets-2026-12-05/prd.md`
- **Evidence:**
  - `_bmad-output/test-artifacts/nfr/epic1-proving-loop.json` — Repeated checkpoint recovery and Continue cycles finished with valid completed Campaign state and no lost slot.
  - `_bmad-output/test-artifacts/nfr/test-burn-in.log` — Five consecutive full suite runs each passed durable inventory, checkpoint recovery, and failed-write preservation tests.

### Repeated launch/save/Continue/failure loop

- **ID:** `reliability-launch-save-recovery-burn-in`
- **Status:** PASS
- **Threshold:** 30 minutes without crash, lost slot, or unsafe partial state
- **Threshold Source:** `_bmad-output/planning-artifacts/gdds/gdd-the-prophets-2026-12-05/gdd.md`
- **Evidence:** `_bmad-output/test-artifacts/nfr/epic1-proving-loop.json` — A 1,800.098-second run completed 1,152 full create/play/fail/recover/Continue/complete cycles without crash, lost slot, or unsafe partial state.

## Maintainability Assessment

**Domain status:** CONCERNS

### Shared architecture must not prevent a later web or mobile build

- **ID:** `maintainability-later-portability`
- **Status:** CONCERNS
- **Threshold:** UNKNOWN
- **Threshold Source:** `_bmad-output/planning-artifacts/prds/prd-the-prophets-2026-12-05/prd.md`
- **Evidence:** none supplied

The declared requirement has no binary acceptance threshold and no supplied export/build or architecture proof.

## Recorded-Only NFR Criteria

These criteria are preserved without automated assessment.

| ID | Category | Label | Threshold | Threshold source | Assessment mode |
| --- | --- | --- | --- | --- | --- |
| `qos-visual-grid-coherence` | QoS/QoE | Player-visible art remains coherent with the approved scale system | Approved 32x32 grid and coherent 1080p readability | `_bmad-output/planning-artifacts/prds/prd-the-prophets-2026-12-05/prd.md` | RECORDED ONLY |
| `qos-synthetic-campaign-controls` | QoS/QoE | Complete the synthetic Campaign through movement, combat, puzzle, failure, Continue, and completion | All E1-S01 through E1-S04 acceptance criteria pass | `_bmad-output/planning-artifacts/gdds/gdd-the-prophets-2026-12-05/epics.md` | RECORDED ONLY |
| `deployability-windows-keyboard` | Deployability | Proving release is fully playable on Windows desktop with keyboard controls | Current Windows Godot build is playable without web/mobile/gamepad support | `_bmad-output/planning-artifacts/prds/prd-the-prophets-2026-12-05/prd.md` | RECORDED ONLY |

## Evidence Gaps

- **`maintainability-later-portability`:** Shared architecture must not prevent a later web or mobile build: no supplied implementation evidence.

## Recommended Actions

1. **Profile and restore the 60 FPS average — HIGH, 1–3 days, Development**
   - Re-run the retained harness with Godot profiler data and identify the repeated scene-transition/input-loop stalls responsible for the 58.988 FPS average.
   - Optimize until the 10-minute mixed loop sustains 60 FPS, then repeat on integrated-graphics-class hardware with 8 GB RAM.
   - Validation: 10-minute result reports `performance_pass: true` on the declared reference floor.

2. **Define later-portability evidence — MEDIUM, 0.5–1 day, Architecture**
   - Set a binary requirement such as successful headless/web and/or mobile export plus a smoke scene using the shared core.
   - Retain the command, build artifact, and smoke result.
   - Validation: the criterion has a defined threshold and at least one reproducible implementation evidence item.

## Gate YAML

```yaml
nfr_assessment:
  date: '2026-12-07'
  story_id: 'epic-1'
  feature_name: 'Epic 1 playable 32px foundation'
  categories:
    testability_automation: 'PASS'
    test_data_strategy: 'PASS'
    scalability_availability: 'N/A'
    disaster_recovery: 'N/A'
    security: 'N/A'
    monitorability: 'N/A'
    qos_qoe: 'FAIL'
    deployability: 'N/A'
  audited_domains:
    security: 'N/A'
    performance: 'FAIL'
    reliability: 'PASS'
    maintainability: 'CONCERNS'
  overall_status: 'FAIL'
  critical_issues: 0
  high_priority_issues: 1
  medium_priority_issues: 1
  concerns: 1
  blockers: true
  evidence_gaps: 1
  recommendations:
    - 'Profile and restore the 10-minute 60 FPS mixed-loop average.'
    - 'Repeat performance validation on integrated-graphics-class hardware with 8 GB RAM.'
    - 'Define and verify a binary later-portability threshold.'
```

## Sign-Off

**Overall Status:** FAIL

**Release Gate:** BLOCKED

**Next Action:** Address the performance failure and reference-host evidence, then rerun the NFR audit. Reliability is ready to proceed.

**Generated:** 2026-12-07
**Workflow:** testarch-nfr v5.0
