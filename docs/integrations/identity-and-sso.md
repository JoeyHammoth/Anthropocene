# Identity and Single Sign-On

Covers authentication for *human users* of Anthropocene (the CLI, SDK,
and eventual web console) — distinct from the per-engagement
authorization tokens in `docs/guides/authorization-tokens.md`, which
authorize *what an engagement may touch*, not *who may operate
Anthropocene itself*. Both matter, and they compose: a human
authenticates via SSO to get a role (`engagement:operator`, `:approver`,
etc., per `docs/architecture/01-authorization-layer.md`), and that role
determines whether they can issue, approve, or revoke a given
authorization token.

## Supported identity providers (target — Phase 6)

| Provider | Protocol | Notes |
|---|---|---|
| **Microsoft Entra ID** | OIDC / SAML 2.0 | Also the identity backbone for the Azure connector (`azure.md`); groups can double as role assignments |
| **Okta** | OIDC / SAML 2.0 | Group-to-role mapping configurable the same way as Entra ID |
| **Generic OIDC** | OIDC | Covers Google Workspace, Auth0, and any standards-compliant provider not explicitly listed |

## Role model

Matches `docs/architecture/01-authorization-layer.md`'s roles exactly,
so SSO group mapping is a direct lookup, not a separate permissions
system to maintain:

```yaml
sso:
  provider: oidc
  issuer: "https://login.example.com"
  role_mapping:
    "security-team-leads": "engagement:approver"
    "security-engineers": "engagement:operator"
    "read-only-auditors": "engagement:viewer"
```

## Why this is cross-cutting rather than its own connector category

Unlike the cloud/GitHub/SIEM connectors, identity isn't a data source
for the asset graph or a sink for findings — it's how every other
interface (CLI, SDK, MCP server, web console) establishes who's asking.
The MCP server specifically inherits this: per
`docs/guides/mcp-server.md`, an MCP client is configured with a
pre-issued token, and that token's issuance is itself gated by the
issuing human's SSO-derived role, closing the loop between "who can run
this" and "what they're allowed to point it at."

## Service-to-service auth (connectors themselves)

The cloud/GitHub connectors in this directory authenticate with their
own provider-native service identities (IAM roles, Entra ID app
registrations, GitHub App installations) — never with a human SSO
session. This keeps a connector's credential lifecycle independent of
any individual user's access, consistent with the credential-handling
principles in `docs/compliance/data-handling.md`.
