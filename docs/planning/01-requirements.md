# Requirements

Functional (FR) and non-functional (NFR) requirements, each with a
stable ID, MoSCoW priority, owning persona(s), and the architecture doc
or roadmap phase it traces to. IDs are referenced by user stories in
`02-user-stories.md` and should be referenced in PR descriptions and
GitHub issues per `03-agile-github-workflow.md`.

**MoSCoW key:** **M**ust have · **S**hould have · **C**ould have ·
**W**on't have (this cycle)

## Functional Requirements

### Authorization (`FR-AUTH`)

| ID | Requirement | MoSCoW | Persona(s) | Traces to |
|---|---|---|---|---|
| FR-AUTH-001 | The system must refuse any adapter action lacking a validly signed, unexpired authorization token. | **M** | SEC-ENGINEER, CISO | `01-authorization-layer.md`, Phase 0 |
| FR-AUTH-002 | The system must check token expiry and revocation on every adapter action, not only at job start. | **M** | SEC-ENGINEER | `01-authorization-layer.md`, Phase 0 |
| FR-AUTH-003 | The system must provide an immediate kill switch that halts a running engagement within seconds. | **M** | SOC-ANALYST, SEC-ENGINEER | `01-authorization-layer.md`, Phase 1 |
| FR-AUTH-004 | The system should support resolving scope against external asset metadata (cloud tags/labels) at token-issuance time. | **S** | SEC-ENGINEER, CISO | `docs/integrations/gcp.md`, Phase 6 |
| FR-AUTH-005 | The system could support delegated, time-boxed sub-tokens issued by an `engagement:operator` within a parent token's scope. | **C** | SEC-ENGINEER | Phase 6 |

### Adapters & Orchestration (`FR-ADAPT`, `FR-ORCH`)

| ID | Requirement | MoSCoW | Persona(s) | Traces to |
|---|---|---|---|---|
| FR-ADAPT-001 | The system must run every adapter in an isolated sandbox with no default network route. | **M** | SEC-ENGINEER, CISO | `02-adapter-layer.md`, Phase 1 |
| FR-ADAPT-002 | Every adapter must default to reporting-only mode. | **M** | all | `02-adapter-layer.md`, Phase 1 |
| FR-ADAPT-003 | The system must enforce a resource/time/LLM-token budget per adapter run, independent of adapter self-reporting. | **M** | SEC-ENGINEER, CISO | `02-adapter-layer.md`, Phase 1 |
| FR-ORCH-001 | The system must normalize every adapter's output into the shared finding schema before storage. | **M** | SOC-ANALYST | `03-shared-state-graph.md`, Phase 1 |
| FR-ORCH-002 | The system must deduplicate findings across adapters and connectors against a shared asset anchor. | **M** | SOC-ANALYST, ENG-LEAD | `03-shared-state-graph.md`, Phase 2 |
| FR-ADAPT-004 | The system should isolate content fetched from a scanned target from an LLM-driven adapter's instruction context. | **S** | SEC-ENGINEER | `02-adapter-layer.md`, Phase 3 |

### Remediation & Detection (`FR-REM`, `FR-DET`)

| ID | Requirement | MoSCoW | Persona(s) | Traces to |
|---|---|---|---|---|
| FR-REM-001 | The system must validate a generated patch against the original proof-of-vulnerability before opening a PR. | **M** | SEC-ENGINEER, ENG-LEAD | `04-remediation-loop.md`, Phase 4 |
| FR-REM-002 | The system must never auto-merge a generated patch under any configuration. | **M** | all | `04-remediation-loop.md`, Phase 4 |
| FR-REM-003 | The system should re-run the originating adapter after a remediation PR merges to confirm the fix holds. | **S** | SOC-ANALYST | `04-remediation-loop.md`, Phase 4 |
| FR-DET-001 | The system should generate a detection rule (Sigma or equivalent) for every confirmed finding. | **S** | SOC-ANALYST | `05-detection-engineering.md`, Phase 5 |
| FR-DET-002 | The system should ingest published agentic-offensive-framework advisories and propose behavioral detection rules. | **S** | SOC-ANALYST, CISO | `05-detection-engineering.md`, Phase 5 |
| FR-DET-003 | The system could support a honeypot/deception adapter whose any interaction is treated as a confirmed finding. | **C** | SOC-ANALYST | Phase 5 |

### Integrations (`FR-INTEG`)

| ID | Requirement | MoSCoW | Persona(s) | Traces to |
|---|---|---|---|---|
| FR-INTEG-001 | The system should ingest asset inventory from at least one major cloud provider. | **S** | SEC-ENGINEER, CISO | `docs/integrations/`, Phase 6 |
| FR-INTEG-002 | The system should export confirmed findings to at least one SIEM/posture tool per connected cloud provider. | **S** | SOC-ANALYST | `docs/integrations/`, Phase 6 |
| FR-INTEG-003 | The system must support scoping a GitHub-hosted engagement without per-repository configuration at the organization level. | **M** | ENG-LEAD, OSS-MAINTAINER | `docs/integrations/github.md`, Phase 1/2 |
| FR-INTEG-004 | The system could support Kubernetes workload/image inventory ingestion. | **C** | SEC-ENGINEER | `docs/integrations/kubernetes-and-containers.md`, Phase 6 |
| FR-INTEG-005 | The system won't (this cycle) support on-premises/air-gapped asset connectors. | **W** | SEC-ENGINEER | Deferred past v1.0.0 |

### Interfaces (`FR-CLI`, `FR-SDK`, `FR-MCP`)

| ID | Requirement | MoSCoW | Persona(s) | Traces to |
|---|---|---|---|---|
| FR-CLI-001 | The system must provide a CLI covering scope, scan, findings, and remediate operations. | **M** | SEC-ENGINEER, ENG-LEAD | `docs/guides/cli-reference.md`, Phase 1 |
| FR-SDK-001 | The system should provide typed SDKs (Node/TS and Python) generated from the same schema as the CLI/API. | **S** | SEC-ENGINEER | `docs/guides/sdk-reference.md`, Phase 1–6 |
| FR-MCP-001 | The system could expose an MCP server whose tools are bounded by a pre-issued, non-escalatable token. | **C** | SEC-ENGINEER, OSS-MAINTAINER | `docs/guides/mcp-server.md`, Phase 6 |

## Non-Functional Requirements

| ID | Requirement | MoSCoW | Persona(s) | Traces to |
|---|---|---|---|---|
| NFR-SEC-001 | Authorization must be enforced at a minimum of two independent points (admission control + network egress). | **M** | SEC-ENGINEER, CISO | `01-authorization-layer.md` |
| NFR-SEC-002 | Credentials must never be persisted beyond the lifetime of the engagement that requested them. | **M** | SEC-ENGINEER, CISO | `01-authorization-layer.md`, `data-handling.md` |
| NFR-COMP-001 | Every authorization check, adapter action, and finding must be written to an immutable, exportable audit log. | **M** | CISO | `01-authorization-layer.md`, `nist-csf-mapping.md` |
| NFR-COMP-002 | The system must be able to export compliance evidence mapped to at least ATT&CK and NIST CSF. | **S** | CISO | `docs/compliance/`, Phase 6 |
| NFR-REL-001 | A compromised or misbehaving adapter must not be able to affect another concurrent engagement's data or scope. | **M** | SEC-ENGINEER | `02-adapter-layer.md` |
| NFR-PERF-001 | A PR-gating scan (`FR-INTEG-003`'s use case) should complete within a CI-reasonable time budget (target: under 5 minutes for a typical repository). | **S** | ENG-LEAD | `docs/use-cases/ci-cd-pr-gate.md` |
| NFR-USAB-001 | A new adapter author should be able to scaffold and pass local conformance tests without reading orchestrator internals. | **S** | OSS-MAINTAINER | `docs/guides/writing-an-adapter.md` |
| NFR-MAINT-001 | The finding schema, token format, and adapter interface must not change without an RFC and documented migration path (pre-`v1.0.0` exceptions allowed per `GOVERNANCE.md`). | **M** | SEC-ENGINEER, OSS-MAINTAINER | `GOVERNANCE.md` |
| NFR-PORT-001 | The orchestrator should run equivalently on a single local SQLite instance and a multi-tenant PostgreSQL deployment. | **S** | SEC-ENGINEER | Phase 1, Phase 6 |
| NFR-SEC-003 | Any component sending content to a third-party LLM provider must document that provider's data-retention terms. | **M** | CISO | `data-handling.md` |

## Traceability note

This table is the contract between `docs/roadmap/` (when something
ships) and `docs/planning/02-user-stories.md` (why, for whom). A
roadmap phase deliverable with no `FR-*`/`NFR-*` reference, or a
requirement with no phase, is a signal to fix the roadmap or this
document — not something to let drift.
