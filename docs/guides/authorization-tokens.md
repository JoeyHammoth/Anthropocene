# Authorization Tokens

The full specification for the artifact every engagement runs under.
See `docs/architecture/01-authorization-layer.md` for the enforcement
architecture — this doc is the format reference and operational guide.

## Who can issue a token

Anthropocene enforces that a token is *signed and well-formed*; it cannot,
on its own, verify that the signer actually owns the target infrastructure.
That's an organizational control, not a cryptographic one. Recommended
patterns, strongest first:

1. **Tied to an existing asset inventory / CMDB.** Token issuance is a
   thin wrapper that looks up the requested targets in your asset
   system and only signs if they're tagged as owned by the requesting
   team. This is the only pattern that gives real assurance.
2. **Tied to a bug bounty / VDP platform's scope API.** For third-party-
   authorized testing, pull the program's published scope directly
   rather than letting a human retype it.
3. **Manual approval workflow** (smallest deployments): a named approver
   role signs tokens by hand, with the scope visible in a human-readable
   diff before signing. Better than nothing; weakest of the three.

Whichever pattern you use, the signing key itself should be held by a
role separate from day-to-day engagement operators, and key rotation
should be documented (`docs/compliance/data-handling.md`).

## Full format

```json
{
  "token_id": "018f2e9e-...-uuid",
  "issued_by": "security-team@example.com",
  "issuer_role": "engagement:approver",
  "issued_at": "2026-12-24T09:00:00Z",
  "expires_at": "2026-12-24T17:00:00Z",
  "scope": {
    "targets": ["api.staging.example.com", "10.20.0.0/24"],
    "excluded_targets": ["10.20.0.5"],
    "allowed_adapters": ["nuclei", "zap"],
    "allowed_modes": ["reporting-only"],
    "max_budget": {
      "wall_clock_minutes": 120,
      "llm_usd": 0,
      "adapter_cpu_hours": 4
    }
  },
  "rules_of_engagement": {
    "allow_data_exfil_simulation": false,
    "allow_credential_use": false,
    "business_hours_only": true,
    "notify_on_start": ["#security-engagements"]
  },
  "signature": {
    "alg": "Ed25519",
    "key_id": "org-signing-key-2026",
    "value": "base64..."
  }
}
```

### Field notes

- `excluded_targets` is always evaluated last and always wins — if a
  host matches both `targets` and `excluded_targets`, it is excluded.
  This is the one deliberate asymmetry in the model, so that a broad
  `targets` entry can never accidentally re-include something a human
  explicitly carved out.
- `allowed_adapters` and `allowed_modes` are both required — a token
  that permits `nuclei` in `reporting-only` does not implicitly permit
  anything else. There is no wildcard mode.
- `max_budget` is enforced by the orchestrator independent of what any
  adapter reports about its own usage (see
  `docs/architecture/02-adapter-layer.md`).
- `expires_at` is checked on **every** adapter action request during a
  run, not just at job start, so a token expiring mid-scan halts the
  scan at that point rather than letting it finish.

## Revocation

```bash
anthropocene scope revoke <token-id>
```

Revocation is pushed to the orchestrator's live verification path
immediately; any adapter action attempted with a revoked token's ID
fails the next time it checks in (bounded by a short heartbeat
interval — see `docs/architecture/01-authorization-layer.md`'s kill
switch section).

## Common mistakes to avoid

- **Scoping to a domain without pinning subdomains/IPs explicitly** when
  you don't control the whole domain — prefer explicit hostnames/CIDRs
  over broad wildcard patterns.
- **Setting `expires_at` far in the future "to be safe."** Short-lived
  tokens, reissued per engagement, limit blast radius if a token is
  ever leaked.
- **Reusing one token across unrelated engagements.** One token per
  engagement keeps the audit log meaningful and keeps budgets from
  silently compounding.
