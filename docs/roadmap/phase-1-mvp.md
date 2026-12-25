# Phase 1 — MVP

**Goal:** a real, if narrow, end-to-end path: request a scan → get
normalized, authorized, auditable findings. No remediation, no
detection generation, no agentic adapters yet.

## Deliverables

- [ ] Orchestrator core (admission control, scheduling, budget
      enforcement, audit log) — reference implementation in TypeScript
      or Go (pick one; see Discussion before PR per `GOVERNANCE.md`).
- [ ] SQLite-backed asset + exploration graph for single-user/local use;
      PostgreSQL backend deferred to Phase 6 scale work.
- [ ] One adapter: **Nuclei** (MIT-licensed, template-based, lowest
      operational risk, trivially sandboxable, well-documented CLI).
- [ ] `anthropocene` CLI: `anthropocene scope create`, `anthropocene scan run`,
      `anthropocene findings list/export`.
- [ ] Authorization token issuance + verification implemented exactly as
      specified in Phase 0's RFC — no shortcuts even for local/dev use.
- [ ] CI: `.github/workflows/ci.yml`, `codeql.yml`,
      `dependency-review.yml` all green on the initial merge.
- [ ] `adapter-sandbox-ci.yml` passing for the Nuclei adapter's three
      required conformance scenarios.

## Acceptance criteria for `v0.1.0`

A new user can, from a clean checkout:
1. Issue a scoped authorization token for `localhost` / a disposable
   container target.
2. Run `anthropocene scan run --adapter nuclei --token <token>`.
3. Get back findings conforming to `finding.schema.json`.
4. Confirm that the same command **fails** against an out-of-scope
   target, and **fails** with no token at all.
5. Export an audit log of the run.

## Explicitly out of scope

- Remediation, detection-rule generation, Caldera/agentic adapters,
  multi-tenant/RBAC, the web console, the MCP server. These are later
  phases on purpose — see `ROADMAP.md`.
