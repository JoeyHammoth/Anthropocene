# CLI Reference

> Target design for the `anthropocene` CLI. Subject to change pre-`v1.0.0`
> per `docs/roadmap/ROADMAP.md`'s versioning policy.

## `anthropocene scope`

| Command | Description |
|---|---|
| `scope create` | Issue a new signed authorization token for an engagement |
| `scope inspect <token>` | Print a token's scope, budget, and expiry in human-readable form |
| `scope revoke <token-id>` | Revoke a token immediately (propagates to running engagements) |

## `anthropocene scan`

| Command | Description |
|---|---|
| `scan run --adapter <id> --token <path>` | Run one adapter against a scoped engagement |
| `scan status <run-id>` | Check progress / budget consumption of a running scan |
| `scan halt <run-id>` | Kill switch — halt a running scan immediately |

## `anthropocene findings`

| Command | Description |
|---|---|
| `findings list` | List findings for an engagement or asset |
| `findings show <finding-id>` | Full detail + evidence for one finding |
| `findings export --format <sarif\|ocsf\|json>` | Export findings |

## `anthropocene remediate`

| Command | Description |
|---|---|
| `remediate --finding <id>` | Generate + validate a patch, open a PR (Phase 4+) |
| `remediate status <finding-id>` | Check remediation-loop status for a finding |

## `anthropocene detect`

| Command | Description |
|---|---|
| `detect rules list` | List generated detection rules |
| `detect rules export --format sigma` | Export the detection corpus |
| `detect intel sync` | Manually trigger advisory ingestion (Phase 5+) |

## Global flags

| Flag | Description |
|---|---|
| `--token <path>` | Path to the authorization token for this command |
| `--output json\|table` | Output format |
| `--audit-log <path>` | Override the local audit log destination |
| `--config <path>` | Path to `anthropocene.config.yml` |

## Configuration file (`anthropocene.config.yml`)

```yaml
orchestrator:
  endpoint: "https://anthropocene.internal.example.com"  # omit for local/embedded mode
budget_defaults:
  wall_clock_minutes: 60
  llm_usd: 10
adapters_enabled:
  - nuclei
  - zap
audit_log:
  destination: "file://./anthropocene-audit.log"
```
