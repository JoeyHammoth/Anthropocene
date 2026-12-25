# SDK Reference

Two first-party SDKs: `@anthropocene/sdk` (Node/TypeScript) and
`anthropocene` (Python). Both wrap the same orchestrator API and track
the finding schema/token format together (see
`docs/roadmap/ROADMAP.md`'s versioning policy).

## Node / TypeScript

```ts
import { Anthropocene } from "@anthropocene/sdk";

const client = new Anthropocene({
  tokenPath: "./engagement.token.json",
  // or: endpoint: "https://anthropocene.internal.example.com", apiKey: "..."
});

// Scans
const run = await client.scan.run({ adapter: "nuclei" });
const findings = await client.findings.list({ severity: ["critical", "high"] });

// Remediation (Phase 4+)
const pr = await client.remediate.propose({ findingId: findings[0].finding_id });

// Detection (Phase 5+)
const rules = await client.detect.rules.list();
```

Fully typed — `Finding`, `AuthorizationToken`, `AdapterId`, and
`RemediationStatus` are exported types generated directly from
`docs/architecture/schemas/finding.schema.json`, so the SDK and the
schema can never drift silently.

## Python

```python
from anthropocene import Anthropocene

client = Anthropocene(token_path="./engagement.token.json")

run = client.scan.run(adapter="nuclei")
findings = client.findings.list(severity=["critical", "high"])

pr = client.remediate.propose(finding_id=findings[0].finding_id)  # Phase 4+
rules = client.detect.rules.list()  # Phase 5+
```

Models are `pydantic` classes generated from the same JSON Schema as the
Node SDK's types.

## Error handling

Every SDK method raises/rejects with a typed error distinguishing:

- `AuthorizationError` — token missing, expired, or out of scope. Never
  silently falls back to an unscoped call.
- `BudgetExceededError` — the engagement's resource/LLM budget was hit.
- `AdapterError` — the underlying tool failed; includes the adapter's
  raw output for debugging.

## Extending the SDK for a new adapter

Adapters are server-side (orchestrator) concepts; the SDK doesn't need
changes to support a new adapter — `client.scan.run({ adapter: "<new-id>" })`
works as soon as the orchestrator has that adapter registered. See
[`writing-an-adapter.md`](writing-an-adapter.md).
