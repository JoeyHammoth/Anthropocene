# Phase 4 — Remediation

**Goal:** close the loop from "confirmed finding" to "validated,
human-reviewed fix" — the capability OSS-CRS proved for fuzzing-found
memory-safety bugs, generalized across finding types.

## Deliverables

- [ ] Code-level patch generation integration: start by integrating
      with OSS-CRS's patch-validation pipeline (apply → rebuild → rerun
      PoV → rerun tests) rather than rebuilding it, and/or support
      Claude Security / Codex Security-style plugin output as an
      alternative patch source.
- [ ] PR automation: opens a PR with the diff, the PoV, and validation
      evidence attached, following the exact flow in
      `docs/architecture/04-remediation-loop.md`. No auto-merge path
      exists in the codebase, full stop — this is enforced by design,
      not by configuration default.
- [ ] Config/IaC remediation for at least one common finding class (e.g.,
      an open storage bucket or an overly permissive security group),
      with a Terraform/Pulumi diff proposal.
- [ ] Re-verification: on PR merge, automatically re-run the originating
      adapter scoped to just the fixed asset, and update the finding's
      `status` to `remediated` only once that passes.
- [ ] Metrics dashboard: time-to-PR, time-to-merge, patch validation pass
      rate, re-introduction rate (`docs/architecture/04-remediation-loop.md`).

## Acceptance criteria for `v0.4.0`

At least one real finding from a Phase 1–3 adapter run goes through the
full loop — PR opened, human-merged, re-verified — on a real (if small)
test project, end to end, with every step's audit trail intact.
