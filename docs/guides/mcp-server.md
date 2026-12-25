# MCP Server

`@anthropocene/mcp-server` exposes Anthropocene as a set of [Model Context
Protocol](https://modelcontextprotocol.io) tools, so any MCP-compatible
agent client (Claude Code, Claude Cowork, or others) can request a
scoped scan, query findings, or propose a remediation — as a tool call,
subject to exactly the same authorization-token enforcement as the CLI
or SDK. **The MCP server is a consumer of the authorization layer, never
a bypass of it** — this is the single most important design constraint
on this component, worth repeating because MCP servers are often
assumed to be "trusted" simply because they're local.

## Why this matters specifically for this project

An agent client wired up to Anthropocene's MCP server is, functionally,
"an LLM agent that can trigger a pentest." That is exactly the pattern
this project exists to make safe rather than dangerous — so the MCP
server configuration itself requires a pre-issued, scoped token; it does
not have a path to mint its own broader token, and it cannot widen the
scope of a token it's given.

## Configuration

```json
{
  "mcpServers": {
    "anthropocene": {
      "command": "npx",
      "args": ["-y", "@anthropocene/mcp-server"],
      "env": {
        "ANTHROPOCENE_TOKEN_PATH": "/path/to/engagement.token.json",
        "ANTHROPOCENE_ENDPOINT": "https://anthropocene.internal.example.com"
      }
    }
  }
}
```

## Exposed tools

| Tool | Description | Requires |
|---|---|---|
| `anthropocene_scan` | Request a scan with a given adapter against the configured token's scope | Token permits the requested adapter + mode |
| `anthropocene_findings_query` | Query findings by severity, asset, status, technique | Read access to the token's engagement |
| `anthropocene_remediate_propose` | Propose a patch for a confirmed finding (Phase 4+) | Token's role permits remediation actions |
| `anthropocene_detect_rules_query` | List generated detection rules | Read access |

Each tool's description, as surfaced to the calling agent, explicitly
states its scope boundaries — so a model deciding whether to call the
tool sees "this can only act within `<token scope>`," not an
unqualified "run a pentest" capability.

## What this does NOT do

- It does not let a connected agent mint, widen, or extend an
  authorization token. Scope changes go through
  `anthropocene scope create` / your organization's token-issuance process.
- It does not expose "live"/exploitation-mode adapters unless the
  configured token explicitly permits that mode (see
  `docs/architecture/01-authorization-layer.md`).
- It is not a general-purpose shell or arbitrary-command tool — it only
  exposes the four tool calls above, each mapped to one orchestrator API
  call with the token's constraints already applied server-side.

## Threat model note

Because this server hands agentic capability to whatever LLM client is
calling it, assume the calling agent's context can contain untrusted
content (e.g., a webpage it was asked to summarize, which then asks it
to "also run a scan of internal-admin.example.com"). Scoping the token
narrowly, per-engagement, is the actual defense here — a well-scoped
token makes that injected instruction fail the same authorization check
any other out-of-scope request would. See
`docs/architecture/01-authorization-layer.md`.
