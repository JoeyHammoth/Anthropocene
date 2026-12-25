# Azure Integration

## Inbound: asset and posture ingestion

| Source | What it gives Anthropocene | Notes |
|---|---|---|
| **Azure Resource Graph** | Cross-subscription resource inventory | Populates `cloud_resource` nodes at tenant scale in one query surface |
| **Microsoft Defender for Cloud** | CSPM findings, recommendations, secure score | Ingested via the **Microsoft Graph Security API** (`alerts_v2` / the alerts-and-incidents resource), which federates Defender for Cloud alongside other Microsoft security providers |
| **Microsoft Entra ID** | Directory structure, service principal/app registration inventory | Also the basis for `docs/integrations/identity-and-sso.md`'s SSO integration |
| **Microsoft Sentinel** | SIEM correlation, incidents | Outbound target as well as an inbound source once Sentinel is onboarded to the unified Defender portal (incidents become queryable the same way as other Defender alerts) |

Microsoft's own direction of travel is consolidation: the legacy
per-product alert APIs are being retired in favor of the unified
Microsoft Graph Security API (`alerts_v2`, incidents), with Sentinel
alerts/incidents reachable the same way once onboarded to the Defender
portal. The Azure connector targets this unified surface rather than
any one product's legacy API, both because it's less to maintain and
because it's explicitly where Microsoft is pushing every integrator.

### Inbound connector sketch

```yaml
connector: azure
direction: inbound
auth: Entra ID app registration, delegated or application permissions:
      SecurityAlert.Read.All, SecurityIncident.Read.All (Graph Security API)
sync:
  asset_graph: hourly (Resource Graph query across subscriptions)
  findings: near-real-time (Graph Security API alerts_v2 / incidents)
```

## Outbound: pushing Anthropocene findings into the Defender ecosystem

Confirmed findings and generated detection content are written back as:

- **Microsoft Sentinel analytics rules / Sigma-via-translation** — the
  detection-engineering module's Sigma output
  (`docs/architecture/05-detection-engineering.md`) converts cleanly to
  Sentinel's KQL-based analytics rules via standard Sigma backends.
- **Custom alerts surfaced through the Graph Security API's alert
  update capability**, so status changes (e.g., a finding moving to
  `remediated`) sync back to whatever Defender-portal view a SOC
  analyst already has open.

```yaml
connector: azure
direction: outbound
auth: Entra ID app registration (SecurityAlert.ReadWrite.All or
      custom connector onboarding for Sentinel analytics rules)
mapping: anthropocene finding.schema.json -> Graph Security API alert
         resource; Sigma rules -> Sentinel KQL analytics rules
```

## Worked example

See [`docs/use-cases/azure-sentinel-detection-sync.md`](../use-cases/azure-sentinel-detection-sync.md)
for a scenario walking through: ingesting Resource Graph inventory to
scope an engagement, running the Caldera adapter, and syncing the
resulting Sigma rules into Sentinel as live analytics rules.
