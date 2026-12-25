# `@anthropocene/mcp-server`

Model Context Protocol server exposing Anthropocene as agent tools. See
[`docs/guides/mcp-server.md`](../../docs/guides/mcp-server.md) — read
this before wiring it into any agent client; it documents the
authorization boundary this server does **not** bypass.

Status: scaffolded, implementation targeted for
[Phase 6](../../docs/roadmap/phase-6-enterprise-scale.md), though a
minimal read-only (`findings_query` only) version may land earlier —
see Discussions.

```bash
npm install -g @anthropocene/mcp-server
```
