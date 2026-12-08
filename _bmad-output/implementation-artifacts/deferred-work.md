# Deferred Work

- source_spec: `_bmad-output/implementation-artifacts/spec-transactional-save-boundaries.md`
  summary: A simultaneous failure of normal save rollback and all recovery-artifact restoration can leave a slot unreconciled on catastrophic storage failure.
  evidence: The save layer attempts in-memory artifact restoration, but a storage device that rejects both rename and restore cannot guarantee byte recovery. A fault-injection mode for failed restoration and a recovery workflow would settle the remaining behavior.
