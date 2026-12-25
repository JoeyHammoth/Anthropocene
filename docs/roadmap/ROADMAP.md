# Roadmap

Anthropocene ships in phases, deliberately ordered so the highest-risk
component (running agentic pentest tools) is the **last** thing added,
once authorization, sandboxing, and the remediation/detection loop are
already proven on lower-risk adapters. Each phase has its own doc with
concrete deliverables, acceptance criteria, and open questions.

| Phase | Focus | Target outcome |
|---|---|---|
| [0 — Foundations](phase-0-foundations.md) | Design-first: authorization token spec, adapter interface, finding schema, governance | RFCs merged, no adapter code yet |
| [1 — MVP](phase-1-mvp.md) | Orchestrator core + one low-risk adapter (Nuclei or ZAP) + CLI | `v0.1.0`: run an authorized scan end-to-end, see normalized findings |
| [2 — Emulation integration](phase-2-emulation-integration.md) | Apache Caldera adapter, ATT&CK mapping, first Sigma rule generation | `v0.2.0`: ATT&CK-mapped emulation runs through the same pipeline |
| [3 — Agentic adapters](phase-3-agentic-adapters.md) | First agentic pentest adapter (PentAGI), hardened sandbox, reporting-only | `v0.3.0`: an agentic framework runs under full authorization/containment |
| [4 — Remediation](phase-4-remediation.md) | Patch-generation integration (OSS-CRS-style), PR automation, validation pipeline | `v0.4.0`: finding → validated patch → human-reviewed PR |
| [5 — Threat intel + detection](phase-5-threat-intel.md) | CISA/FBI/vendor advisory ingestion, behavioral AOF fingerprinting, honeypot adapter | `v0.5.0`: closed loop from "attacker's tool" to "your detection rule" |
| [6 — Enterprise scale](phase-6-enterprise-scale.md) | Multi-tenant, RBAC/SSO, compliance exports, MCP server, SDKs stabilized | `v1.0.0`: production-grade for team/enterprise use |

## Cross-cutting tracks (run throughout, not phase-gated)

- **Documentation** — kept current with every phase; this repo treats
  docs as a release blocker, not an afterthought.
- **Security review** — every phase that adds a new trust boundary
  (new adapter category, new credential path) gets an explicit review
  recorded in a Security Advisory or a `docs/architecture/` addendum,
  per `GOVERNANCE.md`.
- **Community adapters** — the adapter interface is intentionally
  stable from Phase 1 onward specifically so the community can build
  adapters without waiting on core maintainers; Phase 3 is "Anthropocene
  ships its first agentic adapter," not "the first one anyone builds."

## Versioning

Semantic Versioning from `v0.1.0`. `0.x` releases may include breaking
changes to the finding schema, token format, or adapter interface **if**
accompanied by an RFC and migration guide (`GOVERNANCE.md`). Those
interfaces are expected to stabilize by `v1.0.0`.

## How to influence the roadmap

Open a Discussion, reference the relevant phase doc, and tag it `roadmap`.
Roadmap changes beyond reordering/re-scoping existing phases go through
the RFC process in `GOVERNANCE.md`.
