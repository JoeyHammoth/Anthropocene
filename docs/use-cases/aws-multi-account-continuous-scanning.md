# Hard example: Continuous scanning across an AWS Organization

**Scenario:** A company with ~40 AWS accounts under one Organization
wants continuous, authorized scanning of every account's public-facing
surface, with results landing in the Security Hub administrator account
their SOC already watches.

## Walkthrough

1. **Connect.** Install the AWS connector (`docs/integrations/aws.md`)
   against the Organization's management account with a read-only
   cross-account role. Anthropocene's asset graph populates with every
   account, tagged by OU (`prod`, `staging`, `sandbox`).
2. **Scope by tag, not by hand.** Issue a standing token whose `targets`
   field references the asset graph's `ou:prod` tag rather than
   enumerating ~15 prod accounts' CIDRs individually:
   ```json
   "scope": { "targets": ["asset-tag:ou:prod"], "allowed_adapters": ["nuclei", "zap"], "allowed_modes": ["reporting-only"] }
   ```
3. **Run continuously.** The orchestrator schedules Nuclei/ZAP adapter
   runs against each account's internet-facing assets on a rolling
   basis, prioritized by the asset graph's "untested recently" coverage
   query (`docs/architecture/03-shared-state-graph.md`).
4. **Deduplicate against existing posture.** Security Hub findings
   already known for a given resource (e.g., an Inspector finding for
   the same CVE) are matched by asset anchor and shown as corroborating
   evidence rather than opened as a second finding.
5. **Push back.** Confirmed new findings are written to the Security
   Hub administrator account via `BatchImportFindings`, so the SOC's
   existing automation rules (e.g., auto-paging on critical findings in
   `prod`) apply to Anthropocene's output with zero new SOC-side
   configuration.
6. **Audit.** `docs/compliance/nist-csf-mapping.md`'s evidence export
   includes, per account, when it was last scanned and by which
   adapters — closing the "which of our 40 accounts have we actually
   tested" question a point-in-time pentest never answers.

## What this demonstrates for the GitHub Pages demo

This is the use case to show as a live or recorded demo of **scope
expressed as policy, not as a list** — the single clearest way to show
why the asset-graph + connector design in
`docs/architecture/03-shared-state-graph.md` pays for itself at scale.
