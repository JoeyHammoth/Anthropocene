# Quickstart

> This walks through the Phase 1 MVP flow (`docs/roadmap/phase-1-mvp.md`).
> Commands shown are the target interface design — check `CHANGELOG.md`
> for what's actually implemented in your installed version.

## Install

```bash
# CLI (Node-based)
npm install -g @anthropocene/cli

# or, Python-based workflows
pip install anthropocene
```

## 1. Scope an engagement

Authorization is required before anything runs — see
[`authorization-tokens.md`](authorization-tokens.md) for the full model.
For local testing, scope a disposable target:

```bash
anthropocene scope create \
  --target "127.0.0.1" \
  --target "docker-net:local-test" \
  --adapters nuclei \
  --mode reporting-only \
  --expires-in 2h \
  --out ./engagement.token.json
```

This produces a signed token. In a real deployment, token issuance is
tied to your asset inventory and requires an approving role — this
command is the local/dev equivalent.

## 2. Run a scan

```bash
anthropocene scan run \
  --adapter nuclei \
  --token ./engagement.token.json
```

## 3. Review findings

```bash
anthropocene findings list --token ./engagement.token.json
anthropocene findings export --format sarif --out findings.sarif
```

## 4. (Phase 4+) Let Anthropocene propose a fix

```bash
anthropocene remediate --finding <finding-id>
# Opens a PR against the repo referenced by the finding's asset_ref.
# Nothing merges automatically — see docs/architecture/04-remediation-loop.md.
```

## Using it in CI

See [`examples/ci-pr-gate/`](../../examples/ci-pr-gate/) for a GitHub
Actions job that scopes a token to the current repository, runs a scan
on every PR, and fails the check on new critical/high findings.

## Using it via the SDK

```ts
import { Anthropocene } from "@anthropocene/sdk";

const client = new Anthropocene({ tokenPath: "./engagement.token.json" });
const findings = await client.scan.run({ adapter: "nuclei" });
console.log(findings.filter(f => f.severity === "critical"));
```

```python
from anthropocene import Anthropocene

client = Anthropocene(token_path="./engagement.token.json")
findings = client.scan.run(adapter="nuclei")
print([f for f in findings if f.severity == "critical"])
```

## Using it via MCP

See [`mcp-server.md`](mcp-server.md) — once configured, an MCP-compatible
agent (Claude Code, Claude Cowork, or any MCP client) can call
`anthropocene.scan`, `anthropocene.findings.query`, and
`anthropocene.remediate.propose` as tools, scoped to whatever token you
configure the server with.

## Next steps

- [Writing an adapter](writing-an-adapter.md) if you want to wrap a tool
  not yet supported.
- [Architecture overview](../architecture/00-overview.md) for how it all
  fits together.
- [Use cases](../use-cases/) for fuller worked examples (CI gating,
  scheduled audits, continuous purple-teaming, honeypot deception).
