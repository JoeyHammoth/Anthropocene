# Authorization Layer

This is the component that none of the public agentic offensive
frameworks have, and the reason Anthropocene exists as a separate layer
rather than "just run ARTEX yourself."

## Goals

- No adapter can act against a target without a cryptographically
  verifiable, scoped, time-bounded authorization.
- Authorization is checked **outside** the adapter process, so a
  compromised adapter cannot forge or bypass it.
- An engagement can be halted immediately (kill switch) by anyone with
  the right role, with the halt propagating to every running adapter
  within seconds.

## Authorization tokens

Every engagement is defined by a signed JSON object — see
`docs/guides/authorization-tokens.md` for the full format and worked
examples. Summary of required fields:

```json
{
  "token_id": "uuid",
  "issued_by": "org/role of the human approver",
  "issued_at": "ISO-8601 timestamp",
  "expires_at": "ISO-8601 timestamp",
  "scope": {
    "targets": ["cidr or hostname patterns"],
    "excluded_targets": ["explicit carve-outs, always wins over targets"],
    "allowed_adapters": ["nuclei", "zap", "caldera:t1059"],
    "allowed_modes": ["reporting-only"],
    "max_budget": { "wall_clock_minutes": 120, "llm_usd": 25, "adapter_cpu_hours": 4 }
  },
  "rules_of_engagement": {
    "allow_data_exfil_simulation": false,
    "allow_credential_use": false,
    "business_hours_only": true
  },
  "signature": "detached signature over the above, by the issuing key"
}
```

- Tokens are signed with an org-controlled key (Ed25519 recommended);
  the orchestrator verifies the signature and the `expires_at` window
  on every single adapter action request, not just at job start —
  revocation and expiry must take effect mid-run.
- `excluded_targets` always wins over `targets` in case of overlap —
  this is the one field evaluated last and unconditionally.
- Tokens are scoped to **specific adapters and modes**, not just hosts.
  A token that permits Nuclei in reporting mode does not implicitly
  permit CAIRN in live mode.

## Enforcement points

Authorization is checked at three independent points, so that a bug in
any one does not defeat the others (defense in depth):

1. **Orchestrator admission control** — before a job is scheduled at
   all, the requested scope is checked against the token.
2. **Network egress proxy** — every adapter sandbox routes outbound
   traffic through a proxy that only allows connections to hosts
   matching the token's `targets` (minus `excluded_targets`), checked
   per-connection, not just per-job. This is the backstop if an adapter
   is compromised or simply has a bug.
3. **Credential vault** — adapters receive short-lived, scoped
   credentials (if any) from a vault process, never long-lived secrets
   baked into configuration. The vault itself checks the same token.

## Kill switch

Any user with the `engagement:operator` or higher role can halt a
running engagement. On halt:

- The orchestrator stops scheduling new adapter actions immediately.
- A halt signal is sent to every running adapter sandbox; adapters are
  given a short grace period to stop cleanly, then the sandbox is
  force-terminated.
- The halt event and its reason are written to the audit log.

## What this layer explicitly does not do

It does not verify that the person requesting a token actually owns the
target — that's an organizational process (see
`docs/guides/authorization-tokens.md`, "Who can issue tokens"), not a
cryptographic one. Anthropocene can enforce *that a valid token exists and
matches scope*; it cannot verify real-world ownership of an IP range or
domain on its own. Deployments should tie token issuance to an existing
asset-inventory or CMDB source of truth wherever possible.

## Audit log

Every token verification (pass or fail), every adapter action, every
halt, and every finding is appended to an immutable, structured audit
log (append-only store; a simple deployment can use a write-once object
store bucket or a hash-chained local log). Exportable in OCSF-compatible
JSON for ingestion into existing SIEMs — see `docs/compliance/`.
