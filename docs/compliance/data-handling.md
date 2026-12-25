# Data Handling

## What Anthropocene stores, and where

| Data | Where | Retention guidance |
|---|---|---|
| Authorization tokens | Orchestrator's token store (keys separate from token records) | Until `expires_at` + audit retention window |
| Asset graph | Orchestrator database (SQLite local / PostgreSQL team) | Persistent, org-controlled |
| Exploration graph (per engagement) | Same database, partitioned by engagement | Configurable; default 90 days, see below |
| Findings | Same database; exported copies wherever you send SARIF/OCSF | Org-controlled — findings often need to persist past the engagement itself for remediation tracking |
| Adapter transcripts (esp. LLM-driven adapters) | Adapter sandbox logs, shipped to the audit log on completion | Recommend 30–90 days; these can contain target response content, see below |
| Credentials | Short-lived credential vault only — never written to the asset/exploration graph or logs | Expire with the token; never persisted past the run |

## Sensitive content in transcripts

LLM-driven adapters (Phase 3+) may capture target response content
verbatim in their transcripts for debugging and prompt-injection
post-mortems (`docs/architecture/02-adapter-layer.md`). This can include
whatever the target returns — which, if the target is misconfigured,
could include real user data. Treat adapter transcripts with the same
sensitivity as the target's own data classification, and scope
retention/access accordingly. Do not assume transcripts are "just logs."

## Signing keys

The Ed25519 key used to sign authorization tokens
(`docs/guides/authorization-tokens.md`) should be managed by a secrets
manager (not committed, not environment-variable-only in CI), with
rotation documented and old keys retained only long enough to verify
historical tokens for audit purposes.

## LLM provider data handling

Any adapter or remediation component that calls out to an LLM API sends
whatever context it includes (target responses, code snippets, finding
details) to that provider, subject to the provider's own data-handling
terms. Deployments with strict data-residency requirements should:

- Prefer self-hosted/open-weight models for adapters that process raw
  target content, where feasible.
- Review the API data-retention policy of any commercial LLM provider
  used (Anthropic, OpenAI, Google, etc.) before enabling adapters or
  remediation features that send target content to them.

## GDPR / data-subject considerations

If scanning may incidentally surface personal data (e.g., a
misconfigured database an adapter detects as exposed, without
exfiltrating its contents), Anthropocene's default behavior is to record
*that an exposure exists* (finding metadata) without pulling the
underlying data into its own storage. Adapters must not treat "confirm
the vulnerability" as license to bulk-copy data they find — reporting-
only mode specifically means proof-of-vulnerability, not full
extraction. See `ACCEPTABLE_USE_POLICY.md` and
`docs/architecture/01-authorization-layer.md`'s rules-of-engagement
field (`allow_data_exfil_simulation`).
