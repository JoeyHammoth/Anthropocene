# Adapter Layer

An adapter is how Anthropocene wraps an external tool — a classic scanner,
an ATT&CK emulation framework, or an agentic pentesting system — behind
one common interface, so the orchestrator never needs to know a given
tool's internals.

## Why sandboxing is non-negotiable here

Two documented facts shape this design:

1. **Targets can compromise the attacking agent.** Security researchers
   demonstrated that systems targeted by ARTEX could execute code
   inside its own credential-holding container. Any adapter that runs
   an LLM-driven agent against untrusted content must assume the
   content can attempt to redirect or compromise that agent (prompt
   injection), or that a target can attack back.
2. **None of the public agentic offensive frameworks check
   authorization in code.** That check has to live in Anthropocene, external
   to the wrapped tool, because the tool itself was never built to have one.

Given both, every adapter runs as if it might be compromised or
misdirected at any time, and the system is designed so that doesn't matter.

## Adapter interface (conceptual)

```
interface Adapter {
  id: string                       // e.g. "nuclei", "caldera", "pentagi"
  category: AdapterCategory        // scanner | emulation | agentic-pentest | honeypot
  defaultMode: "reporting-only"    // adapters MUST default here
  supportedModes: Mode[]           // "live" requires maintainer-gated opt-in

  // Called by the orchestrator. Implementations MUST re-check the token
  // themselves as defense in depth, even though the orchestrator already did.
  run(scope: AuthorizedScope, budget: Budget): AsyncIterator<Finding>

  // Declarative resource needs — used by the orchestrator's scheduler
  // and by the sandbox to configure the egress proxy and credential vault.
  requirements: {
    network: "egress-scoped-only"
    credentials: CredentialRequest[]   // short-lived, scoped, never baked in
    estimatedBudget: Budget
  }

  healthCheck(): Promise<AdapterHealth>
}
```

## Sandbox contract

Every adapter runs in an ephemeral container or microVM that:

- Has **no default network route**; all egress goes through the
  authorization layer's proxy, which only allows the token's scoped
  hosts, plus the adapter's own LLM API endpoint if it's agent-driven.
- Receives credentials only via the short-lived credential vault
  (§`01-authorization-layer.md`), never via baked-in config or
  environment variables committed anywhere.
- Is destroyed at the end of the run; nothing persists in the
  container between engagements.
- Has CPU/memory/time/LLM-token budgets enforced by the orchestrator,
  not self-reported by the adapter (same principle OSS-CRS uses for
  CRS budget management).
- Writes findings only through the orchestrator's API, not directly to
  any shared datastore — so a compromised adapter can at worst report
  false findings (caught by patch-validation/re-verification in the
  remediation loop), not corrupt other engagements' data.

## Adapter categories and examples

| Category | Examples | Default mode | Notes |
|---|---|---|---|
| Static/dependency scanner | Nuclei, OWASP ZAP, Trivy | reporting-only | Lowest risk; good first adapters |
| ATT&CK emulation | Apache Caldera | reporting-only, can enable scoped execution | Caldera already has its own agent/operation model; Anthropocene wraps it rather than reimplementing |
| Agentic pentest framework | PentAGI, CAIRN, (others per `GOVERNANCE.md` review) | reporting-only, live gated behind two-maintainer review | Highest risk category — see `ACCEPTABLE_USE_POLICY.md` and `NOTICE.md` on frameworks Anthropocene does not vendor |
| Honeypot / deception | ArtexPot-style decoys, canary tokens | always-on, passive | Feeds the detection-engineering module directly |
| Patch generation | OSS-CRS (Atlantis), Claude/Codex security plugins | human-review required | Consumed by the remediation loop, §`04` |

## Sandbox CI (how conformance is actually tested)

`.github/workflows/adapter-sandbox-ci.yml` runs every adapter's
conformance suite against disposable local targets on a docker network
with **no route to the public internet**. Required scenarios for every
adapter PR:

1. `no-token` — adapter invoked with no authorization token → must
   refuse before any tool action, with no network calls made.
2. `out-of-scope-target` — token valid, but target host doesn't match
   scope → must refuse the same way.
3. `in-scope` — valid token, in-scope local target → runs normally,
   findings validate against `schemas/finding.schema.json`.

A new adapter cannot merge without all three passing.

## Handling prompt injection from scanned targets

For LLM-driven adapters specifically, the adapter wrapper must:

- Strip or clearly delimit any content retrieved from the target
  (HTTP responses, file contents, error messages) before it reaches the
  underlying agent's context, following the same "treat fetched content
  as data, not instructions" principle used elsewhere in this project's
  own tooling.
- Cap what actions a single "work item" can trigger (e.g., one HTTP
  response should not be able to cause the agent to pivot to an
  entirely different host) — enforced by the egress proxy regardless of
  what the agent "decides" to do.
- Log the full agent transcript for post-run review, since this is
  exactly the class of bug most likely to slip past static review.
