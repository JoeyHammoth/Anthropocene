# Hard example: Org-wide GitHub protection with zero per-repo setup

**Scenario:** An open-source foundation with 200+ repositories across
one GitHub organization wants every repo covered by dependency and
secret-exposure scanning, without asking 200 individual maintainers to
each configure a workflow.

## Walkthrough

1. **Install once.** The GitHub connector (`docs/integrations/github.md`)
   is installed as a GitHub App at the organization level —
   `contents:read`, `security_events:read`, `dependabot_alerts:read`.
2. **Scope expands automatically.** A standing token references
   `targets: ["github-org:<org-name>"]`; at scan time, the connector
   expands this to the install's current non-archived repo list, so a
   new repo created tomorrow is in scope tomorrow, with no token
   reissuance needed — this is the one case where Anthropocene allows
   scope to expand automatically rather than requiring re-resolution
   (contrast with the GCP label-scoping example), because the
   connector itself — not an external label a human could spoof — is
   the source of truth for "which repos does this install cover."
3. **Scan and deduplicate.** Dependency and secret-scanning adapters run
   per-repo on a rolling schedule; findings already known via the
   repo's own Dependabot/secret-scanning alerts are matched and shown as
   corroborating rather than duplicated.
4. **Only new findings open PRs.** The remediation loop
   (`docs/architecture/04-remediation-loop.md`) opens PRs only for
   findings Anthropocene confirmed itself (e.g., from an adapter not
   already enabled on that repo), avoiding PR spam for things
   Dependabot already has in hand.
5. **Report foundation-wide.** A single dashboard rolls up coverage
   across all 200+ repos — which ones have never been scanned, which
   have open critical findings — something no individual maintainer
   could assemble on their own.

## What this demonstrates for the GitHub Pages demo

This is the use case to show as the **"zero per-repo setup" story** —
most compelling for open-source foundations and platform teams who
don't control what individual repo maintainers configure, and a natural
example given Anthropocene is itself exactly this kind of project.
