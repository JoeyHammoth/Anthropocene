# Architecture Overview

## Problem framing

Agentic offensive frameworks (AOFs) — ARTEX, CAIRN, PentAGI, HexStrike,
CyberStrikeAI, and the custom harnesses CISA/FBI/Google GTIG have
documented since mid-2026 — share a common shape: a planner agent
decomposes a goal into tasks, specialized worker agents execute real
tools against real infrastructure, and a shared state store lets
workers build on each other's findings without replanning from scratch.
None of the publicly documented frameworks enforce authorization in
code — GTIG and independent researchers have both noted this directly.

Anthropocene's thesis: **the same shape is the right shape for defense**,
provided authorization, containment, and a remediation/detection loop
are added back in as first-class, non-optional architecture — not as a
disclaimer in a README.

## The five layers

```
┌────────────────────────────────────────────────────────────────┐
│ 1. AUTHORIZATION LAYER                                          │
│    Signed scope tokens · rules of engagement · kill switch      │
│    docs/architecture/01-authorization-layer.md                  │
├────────────────────────────────────────────────────────────────┤
│ 2. ADAPTER LAYER                                                │
│    One sandboxed wrapper per tool (scanner, emulator, agentic    │
│    pentest framework) behind a common interface                 │
│    docs/architecture/02-adapter-layer.md                        │
├────────────────────────────────────────────────────────────────┤
│ 3. SHARED STATE (asset graph + exploration graph)                │
│    docs/architecture/03-shared-state-graph.md                   │
├────────────────────────────────────────────────────────────────┤
│ 4. REMEDIATION LOOP                                              │
│    Confirmed finding → patch agent → validated against PoV →    │
│    human-reviewed PR → re-verify                                 │
│    docs/architecture/04-remediation-loop.md                     │
├────────────────────────────────────────────────────────────────┤
│ 5. DETECTION ENGINEERING                                         │
│    Every confirmed finding + every known AOF indicator →         │
│    Sigma rule / SIEM query / canary                              │
│    docs/architecture/05-detection-engineering.md                │
└────────────────────────────────────────────────────────────────┘
```

Layers 1–3 form the **orchestrator core** (one deployable service).
Layers 4–5 are **pluggable consumers** of the normalized finding stream
layer 3 produces — they can run as separate services, which keeps the
core small and auditable.

## Request flow (happy path)

1. A user or CI pipeline requests a scan via the CLI, SDK, MCP server,
   or web console, specifying a target set and an engagement window.
2. The **authorization layer** checks the request against a signed scope
   token (see `01-authorization-layer.md`). No token, wrong scope, or
   expired window → hard refusal before any adapter is invoked.
3. The **orchestrator** schedules one or more adapters against the
   scope, enforcing a resource/time/LLM-token budget per run (modeled
   on OSS-CRS's budget-aware resource management).
4. Each **adapter** runs in an isolated sandbox with network egress
   locked to the signed scope's hosts only, and writes findings into
   the **shared state graph**, deduplicated against existing assets.
5. Confirmed findings are normalized (SARIF/OCSF) and fanned out to:
   - the **remediation loop**, which proposes and validates a patch and
     opens a human-reviewed PR; and
   - the **detection-engineering** module, which emits a Sigma rule or
     SIEM query so the technique is caught even before the patch lands.
6. Everything — the token used, every adapter action, every finding, every
   generated patch and rule — is written to an **immutable audit log**,
   exportable for compliance (see `docs/compliance/`).

## Design principles

1. **Authorization is enforced by the orchestrator, never trusted to the
   adapter.** A compromised or buggy adapter must not be able to act
   outside scope — the network and credential boundary is external to
   the adapter process.
2. **Reporting-only by default.** Every adapter ships with exploitation
   disabled until a maintainer-reviewed "live" mode is explicitly
   enabled per engagement, not per install.
3. **Nothing auto-merges.** The remediation loop never pushes a patch to
   a protected branch without human review — see `04-remediation-loop.md`.
4. **Treat every adapter as a potential confused deputy.** Pentest
   agents consume untrusted content from the systems they test. A
   malicious target can attempt prompt injection against an LLM-driven
   adapter. The sandbox and egress allow-list exist specifically to
   bound the blast radius when (not if) this happens.
5. **Everything is reproducible and exportable.** Findings, patches, and
   detections carry enough metadata (tool version, model version,
   prompt/config hash, timestamp) to reproduce or audit a run later.

## What Anthropocene is not

- It is not itself an exploit or payload generator. It orchestrates
  existing tools and does not ship offensive payloads.
- It does not vendor or redistribute frameworks with unclear provenance
  or a documented abuse history (see `NOTICE.md`). Supporting such a
  framework as an *adapter* is possible (pointing at a user-supplied
  install), but Anthropocene does not bundle or install it for you.
- It is not a SIEM, EDR, or ticketing system — it integrates with yours.
