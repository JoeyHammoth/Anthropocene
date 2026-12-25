# NIST Cybersecurity Framework (CSF 2.0) Mapping

How Anthropocene's components map to CSF 2.0 functions, for teams that
need to show coverage in an audit or risk assessment context.

| CSF Function | Anthropocene component | Notes |
|---|---|---|
| **Govern (GV)** | `GOVERNANCE.md`, `ACCEPTABLE_USE_POLICY.md`, authorization-token issuance process | Org-level policy; Anthropocene provides the enforcement mechanism, not the policy itself |
| **Identify (ID)** | Asset graph (`docs/architecture/03-shared-state-graph.md`) | Continuous asset inventory, test-coverage queries |
| **Protect (PR)** | Remediation loop (`docs/architecture/04-remediation-loop.md`) | Patch generation + validated fixes reduce exposure window |
| **Detect (DE)** | Detection-engineering module (`docs/architecture/05-detection-engineering.md`) | Sigma rules, behavioral AOF fingerprinting, honeypot adapters |
| **Respond (RS)** | Kill switch, audit log, incident write-ups from honeypot hits | Halt capability + immutable record for incident response |
| **Recover (RC)** | Re-verification step in the remediation loop | Confirms a fix actually holds before closing a finding |

## Evidence Anthropocene can export today vs. planned

- **Available from Phase 1 (`v0.1.0`)**: audit log export, finding
  export (SARIF/OCSF), scope/token history.
- **Available from Phase 5 (`v0.5.0`)**: detection-rule corpus with
  provenance, honeypot interaction logs.
- **Available from Phase 6 (`v1.0.0`)**: generated compliance evidence
  packages (`docs/roadmap/phase-6-enterprise-scale.md`), combining the
  above into an audit-ready bundle.

This mapping is a starting point for your own control narrative, not a
certification or attestation — Anthropocene is a tool that produces
evidence; your organization's compliance program decides how that
evidence is used.
