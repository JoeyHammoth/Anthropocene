# Google Cloud Integration

## Inbound: asset and posture ingestion

| Source | What it gives Anthropocene | Notes |
|---|---|---|
| **Cloud Asset Inventory** | Org/folder/project/resource hierarchy, IAM bindings, point-in-time and historical snapshots | Primary seed for the asset graph (`organization → folder → project → resource`) |
| **Security Command Center (SCC)** | CSPM findings, threat detections, vulnerability findings | SCC's own finding model maps cleanly to OCSF-style severity/category fields, consistent with the AWS/Azure connectors' shared target shape |
| **Cloud Logging / Cloud Monitoring** | Audit logs, alerting policies, incident notifications | Feeds the behavioral AOF-fingerprinting detectors in `docs/architecture/05-detection-engineering.md` — GCP audit-log volume/cadence is a direct input to burst-timing detection |
| **GKE audit logs + cluster posture** | Kubernetes-specific posture | Cross-referenced with `docs/integrations/kubernetes-and-containers.md` |

### Inbound connector sketch

```yaml
connector: gcp
direction: inbound
auth: service account with roles/cloudasset.viewer,
      roles/securitycenter.findingsViewer (org or folder level)
sync:
  asset_graph: hourly (Cloud Asset Inventory exportAssets / searchAllResources)
  findings: near-real-time (SCC findings API, filtered by org/folder scope)
```

## Outbound: pushing Anthropocene findings into SCC

Confirmed findings are written back to Security Command Center as
custom findings under an Anthropocene-registered source, so a team
whose posture dashboard is SCC sees pentest/emulation findings
alongside Cloud Asset Inventory-derived CSPM findings, filterable by
the same org/folder scope as everything else in SCC.

```yaml
connector: gcp
direction: outbound
auth: service account with roles/securitycenter.findingsEditor
      (scoped to the Anthropocene-registered finding source only)
mapping: anthropocene finding.schema.json -> SCC Finding resource
```

## Why Cloud Asset Inventory matters beyond posture

Cloud Asset Inventory's point-in-time and historical asset snapshots
are specifically useful for the authorization-layer gap flagged in
`docs/architecture/01-authorization-layer.md` ("this layer... cannot
verify real-world ownership of an IP range or domain on its own"): a
token-issuance integration can check a requested target against Cloud
Asset Inventory's current resource ownership/labels before signing,
turning the "who can issue a token" problem in
`docs/guides/authorization-tokens.md` into a scriptable check rather
than a purely manual one, for any target that's a GCP-managed resource.

## Worked example

See [`docs/use-cases/gcp-asset-scoped-engagement.md`](../use-cases/gcp-asset-scoped-engagement.md)
for a scenario: using Cloud Asset Inventory to auto-scope an
authorization token to only resources labeled `env:staging` in a given
folder, then running a scan and pushing results to SCC.
