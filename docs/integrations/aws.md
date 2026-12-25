# AWS Integration

## Inbound: asset and posture ingestion

| Source | What it gives Anthropocene | Notes |
|---|---|---|
| **AWS Organizations** | Account hierarchy, OU structure, tags | Seeds the top levels of the asset graph (`organization → account`) |
| **AWS Resource Groups / Cloud Control API** | Resource inventory across services | Populates `cloud_resource` nodes |
| **AWS Security Hub** | Existing posture/CSPM findings, aggregated from GuardDuty, Inspector, Macie, Access Analyzer, and partner tools | Ingested as pre-existing findings in Anthropocene's shared state, not re-discovered |
| **GuardDuty** | Threat-detection findings (including, relevantly, unusual API call bursts — a signal that overlaps with the behavioral AOF fingerprinting in `docs/architecture/05-detection-engineering.md`) | Treated as a detection source, cross-referenced against Anthropocene's own behavioral rules |
| **AWS Config** | Configuration history/compliance state | Feeds `docs/compliance/nist-csf-mapping.md`'s "Identify" evidence |

As of 2026, **Security Hub's native finding format is OCSF** (the older
ASFF format is retained for backward compatibility and partner
migration). This is a direct, structural match for Anthropocene's own
finding schema — the AWS connector's inbound mapping is close to a
pass-through rather than a bespoke translation layer, which is the main
reason AWS is the first cloud connector on the roadmap.

### Inbound connector sketch

```yaml
connector: aws
direction: inbound
auth: cross-account IAM role (read-only: securityhub:GetFindingsV2,
      organizations:ListAccounts, resource-groups:*, config:GetResourceConfigHistory)
sync:
  asset_graph: hourly (Organizations + Resource Groups)
  findings: near-real-time (Security Hub GetFindingsV2, OCSF)
```

## Outbound: pushing Anthropocene findings back into Security Hub

Confirmed findings from any adapter can be written back to Security Hub
via `BatchImportFindings`, so a team whose SOC lives in Security Hub
sees Anthropocene's pentest and emulation findings in the exact same
place as GuardDuty/Inspector output — correlated, prioritized, and
actioned through the automation rules they already have.

```yaml
connector: aws
direction: outbound
auth: cross-account IAM role (write: securityhub:BatchImportFindings)
mapping: anthropocene finding.schema.json -> OCSF (near pass-through;
         see docs/architecture/schemas/finding.schema.json's OCSF
         compatibility notes) -> Security Hub BatchImportFindings
```

## Multi-account scale

For organizations running Security Hub's organization-wide
administrator account pattern, the AWS connector registers once against
the administrator account and inherits visibility across member
accounts — matching how Anthropocene's own multi-tenant model
(`docs/roadmap/phase-6-enterprise-scale.md`) expects to scope
engagements per-account or per-OU.

## Worked example

See [`docs/use-cases/aws-multi-account-continuous-scanning.md`](../use-cases/aws-multi-account-continuous-scanning.md)
for a full scenario: ingesting an AWS Organization's account structure,
scoping a continuous engagement per-account, and pushing confirmed
findings back to a central Security Hub administrator account.
