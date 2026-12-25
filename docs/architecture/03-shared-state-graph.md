# Shared State: Asset Graph + Exploration Graph

Anthropocene separates "what exists" from "what we've learned about it,"
the same dual-graph idea published agentic offensive frameworks use —
applied here as shared defensive state rather than an attack chain.

## Asset graph (global, persistent)

A single source of truth for everything in scope across engagements.

- Nodes: `organization → root_domain → subdomain → ip → service → endpoint`,
  plus `repository`, `package`, and `cloud_resource` for non-network
  assets.
- Parent/child relationships and dedup keys are computed by the
  orchestrator, never trusted from adapter output directly.
- Supports **coverage queries**: "which assets have never been tested,"
  "which assets were last tested before CVE-2026-XXXXX was disclosed."

## Exploration graph (per-engagement, ephemeral by default)

The record of one engagement's activity.

- Nodes: `objective → task → observation → finding`, connected by edges
  like `spawns / derived_from / confirms / remediated_by`.
- Anchored to the asset graph the same way: an `exploration_anchor`
  links a task or finding to the concrete asset(s) it touched, powering
  **test coverage** views ("which in-scope assets did this engagement
  actually exercise").
- Unlike an attacker's exploration graph, every node here also carries
  its authorization-token reference, so any finding can be traced back
  to the exact scope and rules of engagement that produced it.

## Finding schema

All adapters normalize into one schema before anything downstream
consumes a result. A draft lives at
`docs/architecture/schemas/finding.schema.json`; conceptually:

```json
{
  "finding_id": "uuid",
  "engagement_token_id": "uuid",
  "adapter": "nuclei",
  "asset_ref": "asset-graph node id",
  "title": "string",
  "description": "string",
  "severity": "critical|high|medium|low|info",
  "cvss": "optional vector string",
  "attack_technique": "optional MITRE ATT&CK technique ID",
  "evidence": { "proof_of_vulnerability": "...", "reproduction_steps": "..." },
  "status": "unconfirmed|confirmed|false_positive|remediated|accepted_risk",
  "discovered_at": "ISO-8601",
  "format_version": "ocsf|sarif compatible envelope"
}
```

Choosing SARIF (for code-level findings) and OCSF (for everything else,
including infra/network findings) over a bespoke format means existing
SIEMs, code-scanning dashboards, and GitHub's own code scanning UI can
all ingest Anthropocene output with minimal glue.

## Why dedup matters here specifically

Running multiple adapters (say, Nuclei and a PentAGI-driven agentic
scan) against overlapping scope will — by design — produce overlapping
findings. The asset graph's anchoring is what lets the orchestrator
collapse "SQLi on /api/v2/search found by two different tools" into one
finding with two corroborating pieces of evidence, rather than opening
two remediation PRs for the same bug.

## Asset ingestion from connectors

The asset graph's nodes aren't only populated by adapters discovering
things during a scan — **connectors** (`docs/integrations/00-overview.md`)
populate it ahead of time from a cloud provider's or GitHub's own
inventory (AWS Organizations/Resource Groups, Azure Resource Graph, GCP
Cloud Asset Inventory, a GitHub App installation's repo list). This is
what makes policy-based scoping possible — e.g., a token whose `targets`
field is `asset-tag:ou:prod` or `github-org:<org>` rather than a
hand-maintained list, as shown in
`docs/use-cases/aws-multi-account-continuous-scanning.md` and
`docs/use-cases/github-org-wide-protection.md`. Connectors write to the
same graph adapters write to, but — unlike adapters — are never subject
to the authorization-token sandbox contract, since they only read
provider-side inventory/posture data, never act against a target.

## Storage

Reference implementation: PostgreSQL (asset graph persistent, exploration
graph partitioned per engagement with a retention policy), matching the
precedent of mature dual-graph CRS/pentest orchestration systems. A
lighter-weight SQLite backend is planned for local/single-user CLI use
(`docs/roadmap/phase-1-mvp.md`).
