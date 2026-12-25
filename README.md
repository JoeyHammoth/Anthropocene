# Anthropocene

**A closed-loop, open-source platform that turns agentic pentesting systems into a defensive weapon against themselves.**

[![CI](https://github.com/JoeyHammoth/Anthropocene/actions/workflows/ci.yml/badge.svg)](https://github.com/JoeyHammoth/Anthropocene/actions/workflows/ci.yml)
[![CodeQL](https://github.com/JoeyHammoth/Anthropocene/actions/workflows/codeql.yml/badge.svg)](https://github.com/JoeyHammoth/Anthropocene/actions/workflows/codeql.yml)
[![License: AGPL v3](https://img.shields.io/badge/License-AGPL%20v3-blue.svg)](LICENSE)
[![Docs](https://img.shields.io/badge/docs-GitHub%20Pages-informational)](https://joeyhammoth.github.io/Anthropocene/)

## Why this exists

Since mid-2026, security agencies and threat-intel teams have documented criminal and state-linked groups using **autonomous, multi-agent pentesting frameworks** — ARTEX, CAIRN, PentAGI, HexStrike, CyberStrikeAI, and others — to run reconnaissance, exploitation, and data theft at machine speed, largely without human direction. CISA, the FBI, Microsoft, and Google's Threat Intelligence Group have all published advisories on this shift.

The uncomfortable truth: the same architecture that makes these tools dangerous in attackers' hands — shared state, parallel specialized agents, real-time tool execution, continuous replanning — is exactly what defenders need to keep up. A human SOC analyst cannot out-pace an agent swarm. Another agent swarm, aimed defensively and wrapped in authorization controls the attackers' tools don't have, can.

**Anthropocene is not another pentesting agent.** It is the orchestration, authorization, and remediation layer that sits *around* pentesting agents — including the same open-source frameworks attackers abuse — and turns a single scan into a closed loop: **simulate → detect → fix → verify → harden detections**, continuously, against your own infrastructure, with your consent recorded at every step.

## What it does

```
        ┌─────────────────────────────────────────────────────────┐
        │                     AUTHORIZATION LAYER                 │
        │   signed scope · rules of engagement · kill switch       │
        └───────────────────────────┬───────────────────────────┘
                                     │
        ┌────────────────────────────▼────────────────────────────┐
        │                      ORCHESTRATOR                        │
        │   shared asset + exploration graph · budget control      │
        └──────┬───────────────┬───────────────┬──────────────────┘
               │               │               │
        ┌──────▼──────┐ ┌──────▼──────┐ ┌──────▼──────┐
        │  ADAPTER:   │ │  ADAPTER:   │ │  ADAPTER:   │   ... pluggable
        │  Nuclei/ZAP │ │  Caldera    │ │  PentAGI /  │       adapters
        │  (sandboxed)│ │  (ATT&CK)   │ │  CAIRN /etc.│
        └──────┬──────┘ └──────┬──────┘ └──────┬──────┘
               │               │               │
        ┌──────▼───────────────▼───────────────▼──────┐
        │              NORMALIZED FINDINGS              │
        │         (SARIF / OCSF, deduplicated)           │
        └──────┬───────────────────────────┬────────────┘
               │                           │
        ┌──────▼──────────┐      ┌─────────▼─────────┐
        │  REMEDIATION     │      │  DETECTION         │
        │  agent (patch +  │      │  engineering       │
        │  human review)   │      │  (Sigma / SIEM)     │
        └──────┬───────────┘      └─────────┬──────────┘
               │                            │
               └─────────── RE-VERIFY ──────┘
```

1. **Authorize** a scoped, signed engagement against your own assets.
2. **Orchestrate** one or more pentesting adapters (classic scanners, ATT&CK emulation via Caldera, and — inside a hardened sandbox — agentic frameworks like PentAGI or CAIRN) against that scope.
3. **Normalize** every finding into one schema, deduplicated against a shared asset graph.
4. **Remediate**: route confirmed findings to patch-generation agents; every patch is validated against the original proof-of-vulnerability and opened as a human-reviewed pull request — nothing auto-merges.
5. **Detect**: every confirmed finding also produces a detection rule (Sigma, SIEM query, canary token) so the same technique is caught even before it's patched.
6. **Fingerprint the attackers**: a continuously-updated ruleset built from published CISA/FBI/Microsoft/GTIG indicators for known agentic-attack frameworks, so you can recognize *them* using the same tools you're using to test yourself.

## How you use it

| Interface | For |
|---|---|
| **CLI** (`anthropocene`) | Local use, CI/CD pipelines, one-off audits |
| **SDK** (`@anthropocene/sdk` for Node/TS, `anthropocene` for Python) | Building custom workflows, dashboards, integrations |
| **MCP server** (`@anthropocene/mcp-server`) | Letting Claude, Codex, or any MCP-compatible agent query findings, request a scoped scan, or open a remediation task as a tool call |
| **REST/gRPC API + web console** | Enterprise/team use, multi-tenant orchestration, SSO |

See [`docs/guides/quickstart.md`](docs/guides/quickstart.md) to get running in under 10 minutes.

## Project status

Anthropocene is in **Phase 0 (Foundations)** — see [`docs/roadmap/ROADMAP.md`](docs/roadmap/ROADMAP.md). The authorization layer, adapter interface, and finding schema are being designed openly before any pentesting adapter ships. If you're reading this early, the best way to contribute is in [Discussions](../../discussions) and on the design docs in `docs/architecture/`.

## Documentation

- [Architecture](docs/architecture/00-overview.md)
- [Roadmap](docs/roadmap/ROADMAP.md)
- [Quickstart](docs/guides/quickstart.md)
- [Writing an adapter](docs/guides/writing-an-adapter.md)
- [MCP server](docs/guides/mcp-server.md)
- [Compliance mappings](docs/compliance/mitre-attack-mapping.md)
- [Integrations](docs/integrations/00-overview.md) — AWS, Azure, GCP, GitHub, SIEM/ticketing, identity, Kubernetes
- [Use cases](docs/use-cases/) — including hard, cloud-provider-specific worked examples
- [Planning](docs/planning/00-personas.md) — personas, requirements, user stories, and GitHub Issues/Projects workflow
- Full docs site: **https://joeyhammoth.github.io/Anthropocene/** (built from `site/` and `docs/`)

## Responsible use

Anthropocene orchestrates tools that can take real action against real systems. It is built, by design, to make unauthorized use harder, not easier:

- No adapter runs against a non-localhost target without a signed authorization token (see [`docs/guides/authorization-tokens.md`](docs/guides/authorization-tokens.md)).
- Every run is logged immutably and exportable for audit.
- Live-exploitation adapters ship in reporting-only mode by default.
- See [`ACCEPTABLE_USE_POLICY.md`](ACCEPTABLE_USE_POLICY.md) and [`SECURITY.md`](SECURITY.md).

Use Anthropocene only against systems you own or are explicitly authorized to test. Unauthorized use of the underlying tools it orchestrates is illegal in most jurisdictions, and is a violation of this project's acceptable use policy regardless of law.

## License

AGPL-3.0 — see [`LICENSE`](LICENSE). This matches the license most agentic pentesting frameworks it integrates with already use, and ensures that anyone running a modified Anthropocene as a network service shares their changes back. See [`NOTICE.md`](NOTICE.md) for third-party license notes.

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md), [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md), and [`GOVERNANCE.md`](GOVERNANCE.md). New adapters go through additional review — see the [adapter proposal template](.github/ISSUE_TEMPLATE/adapter_proposal.yml).
