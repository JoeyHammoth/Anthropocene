# Phase 0 — Foundations

**Goal:** get the hard design questions right in the open, before any
code gives a false sense of "it works."

## Deliverables

- [ ] Authorization token format finalized (`docs/guides/authorization-tokens.md`),
      including signature scheme, revocation, and the "who can issue a
      token" organizational model.
- [ ] Adapter interface finalized (`docs/architecture/02-adapter-layer.md`),
      including the sandbox contract and the three required conformance
      scenarios (no-token, out-of-scope, in-scope).
- [ ] Finding schema v1 finalized and published as a JSON Schema
      (`docs/architecture/schemas/finding.schema.json`), with a stated
      SARIF/OCSF compatibility mapping.
- [ ] `GOVERNANCE.md`, `SECURITY.md`, `ACCEPTABLE_USE_POLICY.md`,
      `CODE_OF_CONDUCT.md` merged and socialized (this document set).
- [ ] A public RFC covering: why AGPL-3.0, why DCO not CLA, and the
      two-maintainer-approval bar for new adapters — so early
      contributors understand the trust model before, not after,
      building against it.
- [ ] A threat model document: enumerate what a compromised adapter,
      a malicious target, and a malicious insider can each do under
      this design, and what stops them.

## Explicitly out of scope for this phase

- No orchestrator code that executes anything against a real target.
- No adapter implementations — stub interfaces and mocks only, enough
  to validate the interface design with fake data.

## Exit criteria

Two or more maintainers sign off that: the authorization model has no
known bypass in design review, the adapter interface has been validated
against at least one real tool's actual CLI/API (as a paper exercise —
"if we wrote the Nuclei adapter against this interface today, would it
need the interface to change?"), and the threat model document has been
reviewed by at least one person outside the core maintainer group.
