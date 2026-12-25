# Security Policy

Anthropocene orchestrates tools that can scan, exploit, and modify real
systems. Our own security bar has to be higher than a typical project's.

## Supported versions

Until `v1.0.0`, only the latest `0.x` minor release receives security
fixes — this project is pre-stable and moving quickly (see
`docs/roadmap/ROADMAP.md`). After `v1.0.0`, this table will list
supported major/minor lines and their end-of-support dates.

| Version | Supported |
|---|---|
| `0.x` (latest minor) | ✅ |
| `< latest 0.x` | ❌ |

## Reporting a vulnerability

**Do not open a public GitHub issue for a security vulnerability.**

Use **[GitHub Security Advisories](../../security/advisories/new)**
("Report a vulnerability" on the Security tab) for this repository.
This creates a private draft advisory visible only to maintainers until
a fix is ready.

If you cannot use GitHub Security Advisories, email
**security@anthropocene.dev** (set this up as a private alias before
launch) with:

- A description of the vulnerability and its impact.
- Steps to reproduce, ideally against a local/disposable target — never
  against a real target you don't control, even to demonstrate the bug.
- Affected version(s) and, if known, the affected component (core
  orchestrator, a specific adapter, the SDK, the MCP server).

We will acknowledge reports within **3 business days** and aim to
provide an initial assessment within **10 business days**. We follow
coordinated disclosure: we ask for **90 days** before public disclosure,
or earlier by mutual agreement once a fix ships.

## Categories we care about most

Given what this project does, these classes of bug get priority triage
even over typical "critical" classifications:

1. **Authorization bypass** — any path by which an adapter can act
   against a target outside its signed scope, or without a valid token
   at all.
2. **Sandbox/container escape** — any way an adapter (especially a
   wrapped agentic pentest tool) can access the orchestrator host,
   other tenants' data, or credentials outside its own scoped vault.
3. **Credential handling** — leakage of scoped tokens, target
   credentials, or LLM API keys via logs, error messages, or the shared
   state graph.
4. **Remediation-loop integrity** — any way a finding or a generated
   patch could be spoofed, or a patch could be auto-applied without
   human review (by design, nothing should auto-merge; a bug that makes
   that happen is critical).
5. **Prompt injection against orchestrator or adapter agents** — e.g., a
   scanned target returning content that redirects an LLM-driven
   adapter into acting outside its intent or scope. Agentic pentest
   tools have already been shown to be exploitable this way (see
   `docs/architecture/02-adapter-layer.md`); this project exists partly
   to contain that risk, so regressions here are treated as severe.

## Disclosure of third-party tool vulnerabilities

If, while using Anthropocene, you discover a vulnerability in a tool it
orchestrates (Nuclei, ZAP, Caldera, PentAGI, etc.) rather than in
Anthropocene itself, please report it to that project directly. We're
happy to help coordinate if it's unclear who owns the issue.

## Our own security practices

- Dependabot (`.github/dependabot.yml`) keeps dependencies current across
  every package manager in this repo.
- CodeQL (`.github/workflows/codeql.yml`) runs static analysis on every
  push and PR.
- Dependency review (`.github/workflows/dependency-review.yml`) blocks
  PRs that introduce known-vulnerable or newly-licensed-incompatible
  dependencies.
- Adapter sandbox CI (`.github/workflows/adapter-sandbox-ci.yml`) never
  runs against the public internet — only disposable local targets.
- Signed, tagged releases (`.github/workflows/release.yml`) with
  generated SBOMs once packages start shipping.

## Hall of thanks

We will credit reporters (with permission) in release notes and in a
`SECURITY_ACKNOWLEDGEMENTS.md` file once the first reports come in.
