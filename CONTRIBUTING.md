# Contributing to Anthropocene

Thanks for considering contributing. This project touches real security
tooling, so a few things work differently than a typical repo.

## Before you write code

- **Read `docs/architecture/00-overview.md` and `GOVERNANCE.md` first.**
  The authorization layer and adapter interface are the load-bearing
  parts of this project; changes there need design discussion before a
  PR, not after.
- **Check open Discussions and the roadmap** (`docs/roadmap/ROADMAP.md`)
  so you're not duplicating in-flight design work.
- For anything that is "wrap a new offensive tool as an adapter," open
  an [adapter proposal issue](.github/ISSUE_TEMPLATE/adapter_proposal.yml)
  **before** writing code. See "Adding an adapter" below — these get
  extra review.

## Ways to contribute

- **Documentation**: architecture clarity, guides, compliance mappings,
  use-case writeups. Precise, example-driven docs are as valuable as code
  here.
- **Core orchestrator**: authorization enforcement, the shared asset/
  exploration graph, budget control, the finding schema.
- **Adapters**: wrappers for scanning/emulation/pentesting tools, each
  sandboxed and scope-checked (see `docs/guides/writing-an-adapter.md`).
- **Remediation and detection**: patch-generation integrations, Sigma
  rule generation, SIEM query templates.
- **Threat intel ingestion**: parsers for CISA/FBI/vendor advisories that
  feed the fingerprinting ruleset.
- **SDKs and MCP server**: the Node/TS and Python SDKs, and the MCP
  server that exposes Anthropocene as tools to agent clients.
- **Connectors**: inbound asset/posture ingestion and outbound
  finding/detection export for cloud providers, SIEMs, ticketing, and
  identity systems — see `docs/integrations/`. Lower risk than adapters
  (read-mostly, provider-native credentials, no sandbox contract), but
  still reviewed for credential-scope minimalism.
- **Planning**: personas, requirements, and user stories in
  `docs/planning/` are living documents — if you're proposing a feature,
  check whether it already has a persona and requirement ID before
  opening a PR; if not, add one as part of the same change.

## Development setup

```bash
git clone https://github.com/<org>/anthropocene.git
cd anthropocene
# Language-specific setup will land with Phase 1 (see docs/roadmap/phase-1-mvp.md).
# This section will be filled in with real commands once the orchestrator
# skeleton merges — until then, see docs/architecture/ for what's being built.
```

## Commit and PR conventions

- Use [Conventional Commits](https://www.conventionalcommits.org/)
  (`feat:`, `fix:`, `docs:`, `adapter:`, `security:`, etc.) — this drives
  the changelog and release automation in `.github/workflows/release.yml`.
- One logical change per PR. Large design changes should be a
  Discussion or an RFC-style doc in `docs/architecture/` before a PR
  implementing them.
- All PRs run CI (`.github/workflows/ci.yml`), CodeQL, and dependency
  review automatically. Adapter PRs additionally run
  `.github/workflows/adapter-sandbox-ci.yml`, which executes the adapter
  only against a local, isolated test target — never the internet.
- Sign off your commits (`git commit -s`) under the
  [Developer Certificate of Origin](https://developercertificate.org/).
  We use DCO instead of a CLA to keep contribution low-friction; see
  `GOVERNANCE.md` for why.

## Adding an adapter

Adapters are the highest-risk contribution type in this repo, because
they wrap tools that can take real action. Every adapter PR must:

1. Implement the interface in `docs/architecture/02-adapter-layer.md`
   exactly — including the mandatory authorization-token check and
   network egress allow-list.
2. Default to **reporting-only mode** (no exploitation, no write
   actions) unless a maintainer explicitly approves a "live" mode after
   security review.
3. Ship a Dockerfile/container definition with no persistent
   credentials baked in, and a documented resource/time/token budget.
4. Include conformance tests that run against a disposable local target
   (e.g., a deliberately vulnerable container like DVWA or
   `vulnerable-apps`), never a live internet host, in CI.
5. Document, in the PR description, what published CISA/vendor
   indicators (if any) exist for the tool being wrapped, and whether the
   tool itself has a documented abuse history. This isn't disqualifying
   — several legitimate pentest frameworks do — but it must be visible
   to reviewers and to users choosing whether to enable it.

Two or more maintainers must approve any adapter PR before merge (see
`GOVERNANCE.md`).

## Reporting bugs vs. reporting vulnerabilities

- **Bugs** in Anthropocene itself: use the
  [bug report template](.github/ISSUE_TEMPLATE/bug_report.yml).
- **Security vulnerabilities** in Anthropocene (e.g., an authorization
  bypass, a sandbox escape): **do not open a public issue.** Follow
  `SECURITY.md`.

## Style

- Favor explicit, typed code over clever code. This project's trust
  model depends on reviewers being able to read exactly what an adapter
  or the orchestrator will do.
- Every function that touches a credential, a network boundary, or the
  authorization check needs a comment explaining *why* it's safe, not
  just what it does.

## License of contributions

By contributing, you agree your contributions are licensed under this
project's AGPL-3.0 license (see `LICENSE`) and that you have the right
to make that grant (affirmed by your DCO sign-off).
