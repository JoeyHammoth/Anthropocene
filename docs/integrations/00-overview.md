# Integrations Overview

Anthropocene's finding schema (`docs/architecture/schemas/finding.schema.json`)
was deliberately built OCSF-compatible from the start — which matters more
than it sounds like, because **the major cloud providers have converged on
OCSF as their own native security-finding format** over the course of 2026.
That convergence is the main reason this integration layer is tractable at
all: Anthropocene doesn't need a bespoke adapter per vendor finding format,
it needs one OCSF-shaped pipe in each direction per provider.

## Two directions of integration

1. **Inbound (asset + posture ingestion)** — pull what a cloud provider
   already knows about your environment into Anthropocene's asset graph
   (`docs/architecture/03-shared-state-graph.md`), so engagements can be
   scoped against real inventory instead of a hand-maintained list, and so
   existing posture findings (misconfigurations a CSPM already caught) sit
   in the same place as Anthropocene's own pentest findings.
2. **Outbound (finding + detection export)** — push Anthropocene's own
   confirmed findings and generated detection rules into the tools your
   team already watches, so "ran an agentic pentest adapter and found
   something" doesn't require anyone to learn a new dashboard.

## Why this is a first-class concern, not an afterthought

Two reasons specific to this project:

- **Authorization scoping needs ground truth.** `docs/guides/authorization-tokens.md`
  already flags that Anthropocene can verify a token is well-formed and
  signed, but not that the signer actually owns the target. Pulling asset
  ownership/tagging data from AWS Organizations, Azure Resource Graph, or
  GCP's Cloud Asset Inventory is the strongest available mitigation for
  that gap — see `docs/integrations/aws.md`, `azure.md`, `gcp.md`.
- **The organizations most worried about agentic attackers are already
  running cloud-native security tooling.** Shipping findings *out* to
  Security Hub, Microsoft Sentinel, or Security Command Center — rather
  than asking a team to adopt yet another dashboard — is what makes
  `docs/use-cases/continuous-purple-team.md` viable at enterprise scale.

## Integration map

| Surface | Direction | Doc |
|---|---|---|
| AWS (Security Hub, GuardDuty, Organizations, Config, Inspector) | In + Out | [`aws.md`](aws.md) |
| Azure (Defender for Cloud, Microsoft Sentinel, Entra ID, Resource Graph) | In + Out | [`azure.md`](azure.md) |
| Google Cloud (Security Command Center, Cloud Asset Inventory) | In + Out | [`gcp.md`](gcp.md) |
| GitHub (Advanced Security, code scanning, Dependabot, Projects, Apps) | In + Out | [`github.md`](github.md) |
| SIEM / ticketing (Splunk, Elastic, Jira, PagerDuty, Slack) | Out | [`siem-ticketing-chatops.md`](siem-ticketing-chatops.md) |
| Identity (Okta, Microsoft Entra ID, generic OIDC/SAML) | Cross-cutting | [`identity-and-sso.md`](identity-and-sso.md) |
| Kubernetes / container registries | In | [`kubernetes-and-containers.md`](kubernetes-and-containers.md) |

Each integration is implemented as a **connector**, architecturally
distinct from an adapter (`docs/architecture/02-adapter-layer.md`):
connectors move data about assets and findings; adapters run security
tools. A connector never executes a scan and never needs the
authorization-token sandbox contract an adapter needs — its own
credential scope (typically a cloud IAM role with read-only or
finding-write permissions) is the relevant boundary instead, documented
per-connector below.

## Roadmap placement

Connectors are deliberately **not** on the Phase 0–3 critical path (see
`docs/roadmap/ROADMAP.md`) — those phases are about getting the
authorization/adapter/remediation core right first. GitHub integration
is the exception, since Phase 1's CI use case already depends on it
loosely; see `docs/roadmap/phase-1-mvp.md` and `phase-2-emulation-integration.md`
for what ships early. Full cloud-provider connectors (AWS/Azure/GCP) are
scoped into Phase 6 (`docs/roadmap/phase-6-enterprise-scale.md`), where
multi-tenant and compliance-export work already assumes real asset
inventory.
