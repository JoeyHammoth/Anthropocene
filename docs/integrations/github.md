# GitHub Integration

GitHub is the deepest integration in this project for an obvious
reason: Anthropocene itself lives on GitHub, its CI/CD is GitHub
Actions, and `docs/use-cases/ci-cd-pr-gate.md` already assumes it. This
doc covers the fuller integration surface beyond that single use case.

## Inbound: repository and organization inventory

| Source | What it gives Anthropocene | Notes |
|---|---|---|
| **GitHub Apps / organization installation** | Repository inventory across an org, install-scoped permissions (no PAT sprawl) | Preferred auth model over personal access tokens for any org-wide connector |
| **GitHub Advanced Security — code scanning API** | Existing SAST/CodeQL findings, in native SARIF | Ingested as pre-existing findings (same principle as AWS Security Hub in `aws.md`) rather than re-discovered |
| **Dependabot alerts API** | Dependency vulnerability findings | Deduplicated in the asset graph against Anthropocene's own dependency-scanning adapters, same asset anchor |
| **Secret scanning alerts API** | Exposed credential findings | Directly relevant to the authorization layer's credential-handling concerns (`docs/architecture/01-authorization-layer.md`) — a secret-scanning hit on a repo in scope should suppress, not duplicate, a similar finding from a Nuclei secret-detection template |

### Inbound connector sketch

```yaml
connector: github
direction: inbound
auth: GitHub App installation (org-level), permissions:
      contents:read, security_events:read, dependabot_alerts:read
sync:
  asset_graph: on install + webhook (repository created/archived)
  findings: webhook-driven (code_scanning_alert, dependabot_alert,
            secret_scanning_alert events) + periodic reconciliation
```

## Outbound: findings and remediation

- **Code scanning SARIF upload** — the exact pattern already used in
  `docs/use-cases/ci-cd-pr-gate.md`'s example workflow:
  `github/codeql-action/upload-sarif@v3`. This is the primary outbound
  path for any adapter whose findings map to a specific file/line.
- **Pull requests** — the remediation loop
  (`docs/architecture/04-remediation-loop.md`) opens its human-reviewed
  PRs through the standard GitHub PR API; no separate "GitHub
  connector" logic is needed here since this is core orchestrator
  behavior, not an optional integration.
- **Issues + GitHub Projects** — findings that aren't code-scoped (an
  infra/config finding, a honeypot hit) are opened as issues, labeled
  and added to a Project board automatically. See
  `docs/planning/agile-github-workflow.md` for the full label/field
  scheme this uses, which Anthropocene's own planning docs adopt for
  itself.

## Repository/org-wide protection

For an organization wanting "every repo in this GitHub org is in
scope," the GitHub connector's install-scoped inventory
(`contents:read` across all installed repos) is the natural source for
an authorization token's `targets` list — each repository becomes an
asset-graph node, and token scoping can be expressed as
`targets: ["github-org:<org-name>"]` rather than enumerating repos by
hand, with the connector expanding that at scan time to the current
install's repo list (so archived/removed repos silently drop out of
scope rather than requiring manual token updates).

## Worked example

See [`docs/use-cases/github-org-wide-protection.md`](../use-cases/github-org-wide-protection.md)
for a scenario: installing the GitHub App org-wide, auto-scoping a
standing token to all non-archived repos, running dependency/secret
adapters on a schedule, and deduplicating against existing Advanced
Security findings.
