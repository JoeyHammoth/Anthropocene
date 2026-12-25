# SIEM, Ticketing, and ChatOps Integration

Beyond the cloud-native posture tools in `aws.md`/`azure.md`/`gcp.md`,
Anthropocene exports findings and detection content into the
general-purpose tools most security and engineering teams already run.
These are all **outbound-only** connectors — none of them are a source
of asset inventory the way a cloud provider is.

## SIEM

| Target | Format | Notes |
|---|---|---|
| **Splunk** | Sigma → SPL (via `sigma-cli`/`pySigma` Splunk backend) | Findings exported as OCSF JSON for the Splunk OCSF-aware apps; detection rules as native SPL searches |
| **Elastic / Elastic Security** | Sigma → ES|QL / EQL | Findings exported as ECS-mapped documents; Elastic's own OCSF-integration pattern (see its AWS Security Hub integration) is the model for how Anthropocene's OCSF output should land |
| **Microsoft Sentinel** | See `azure.md` | Covered there since it's part of the unified Microsoft Graph Security surface |

## Ticketing

| Target | What syncs | Notes |
|---|---|---|
| **Jira** | Findings → issues, remediation PR status → issue transitions | One Jira issue per finding, not per adapter run — keeps the asset-graph dedup logic (`docs/architecture/03-shared-state-graph.md`) as the source of truth for "is this a new problem or the same one" |
| **GitHub Issues/Projects** | See `github.md` and `docs/planning/agile-github-workflow.md` | The default for projects already living on GitHub; also how Anthropocene tracks its own backlog |

## ChatOps / notification

| Target | What's sent | Notes |
|---|---|---|
| **Slack** | Engagement start/stop notifications (per `rules_of_engagement.notify_on_start` in `docs/guides/authorization-tokens.md`), critical-finding alerts, honeypot hits | Honeypot hits (`docs/use-cases/honeypot-deception.md`) are high-signal enough to warrant immediate, no-triage-delay notification |
| **PagerDuty** | Honeypot hits, kill-switch events, budget-exceeded events | Reserved for things that need a human now, not a dashboard later — this list is intentionally short |

## Design principle: outbound connectors are dumb on purpose

None of these connectors make decisions — they format and forward.
Severity, deduplication, and status are all decided once, upstream, by
the orchestrator and the shared-state graph. This avoids the common
failure mode where "critical in Jira" and "critical in Slack" and
"critical in Splunk" silently drift out of sync because three
integrations each reimplemented their own notion of severity.

## Configuration

```yaml
# anthropocene.config.yml excerpt
exports:
  - sink: slack
    webhook: "${SLACK_WEBHOOK_URL}"
    events: [engagement_start, engagement_halt, honeypot_hit, finding_critical]
  - sink: jira
    project_key: "SEC"
    endpoint: "${JIRA_BASE_URL}"
    events: [finding_confirmed, finding_remediated]
  - sink: splunk
    hec_endpoint: "${SPLUNK_HEC_URL}"
    format: ocsf
