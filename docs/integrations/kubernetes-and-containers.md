# Kubernetes and Container Registries

## Inbound

| Source | What it gives Anthropocene | Notes |
|---|---|---|
| **Kubernetes API server** (read-only, via a scoped ServiceAccount) | Cluster/namespace/workload inventory | Extends the asset graph with `cluster → namespace → workload` nodes, anchored to the cloud-provider node that hosts the cluster (EKS/AKS/GKE) where applicable |
| **Container registries** (ECR, ACR, GCR/Artifact Registry, Docker Hub) | Image inventory, existing vulnerability scan results if the registry already scans | Deduplicated against Anthropocene's own container-scanning adapter output (e.g., a Trivy-based adapter) the same way GitHub Advanced Security findings are deduplicated in `github.md` |
| **GKE/EKS/AKS audit logs** | Cluster-level behavioral signal | Feeds the same burst-timing/volumetric detectors as cloud audit logs (`docs/architecture/05-detection-engineering.md`) — an agentic attacker that gains a foothold and starts enumerating the Kubernetes API behaves with the same "machine-speed" cadence this project's detection model already targets |

## Why this matters for the adapter sandbox specifically

Adapter sandboxes themselves run as containers
(`docs/architecture/02-adapter-layer.md`). A Kubernetes-aware
deployment of Anthropocene can run adapter sandboxes as short-lived
Jobs in a dedicated, network-policy-isolated namespace, which is a
stronger, more auditable containment boundary than a bare Docker host —
recommended for any production deployment running Phase 3's agentic
adapters (`docs/roadmap/phase-3-agentic-adapters.md`).

## Outbound

- Findings relevant to a specific workload/image are tagged with that
  asset's node, so "which running workloads are affected by this CVE"
  is a graph query, not a manual cross-reference.
- No separate outbound format — Kubernetes/registry findings flow
  through the same OCSF/SARIF export paths as everything else
  (`docs/integrations/siem-ticketing-chatops.md`).

## Status

Planned for Phase 6 alongside the other connectors
(`docs/roadmap/phase-6-enterprise-scale.md`), with the Helm
chart/Terraform module deliverable in that phase also defining the
recommended adapter-sandbox namespace and NetworkPolicy configuration
described above.
