# Phase 2 — Emulation Integration

**Goal:** bring in ATT&CK-mapped adversary emulation via Apache
Caldera, and ship the first version of detection-rule generation.

## Why Caldera specifically, and second

Caldera already solves "run agent-executed techniques against enrolled
hosts safely for purple-teaming," has an ATT&CK-native data model, and
is itself moving toward AI-assisted ability authoring. Wrapping it
(rather than reimplementing adversary emulation) both reduces scope and
gives Anthropocene ATT&CK technique IDs on findings for free — which the
detection-engineering and compliance-mapping work in later phases both
depend on.

## Deliverables

- [ ] Caldera adapter: translates an Anthropocene scope + token into a
      Caldera "operation" against enrolled agents, maps Caldera's
      ability/technique IDs onto `finding.attack_technique`.
- [ ] A second, lower-risk adapter alongside it (OWASP ZAP) to prove
      the adapter interface generalizes beyond Nuclei's shape (CLI
      scanner vs. a stateful proxy-driven scan).
- [ ] First version of Sigma rule auto-generation
      (`docs/architecture/05-detection-engineering.md`) triggered from
      confirmed findings with an `attack_technique` set.
- [ ] `docs/compliance/mitre-attack-mapping.md` populated with real
      technique coverage data from actual runs, not just a static table.

- [ ] GitHub connector inbound path (`docs/integrations/github.md`):
      GitHub App installation, code-scanning/Dependabot/secret-scanning
      alert ingestion, and org-wide scope expansion
      (`targets: ["github-org:<org>"]`) — this is what Phase 1's PR-gate
      use case grows into at organization scale.

## Acceptance criteria for `v0.2.0`

Running the Caldera adapter against a lab target produces findings with
valid ATT&CK technique IDs, and at least one Sigma rule is generated and
validates against `pySigma`'s backend conversion for at least one major
SIEM target (Elastic or Splunk).
