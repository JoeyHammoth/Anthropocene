# Adapters

Each subdirectory is one adapter: a sandboxed wrapper around an external
tool, implementing the interface in
[`../docs/architecture/02-adapter-layer.md`](../docs/architecture/02-adapter-layer.md).

| Adapter | Category | Status | Default mode |
|---|---|---|---|
| [`nuclei/`](nuclei/) | Static/template scanner | Planned — Phase 1 | reporting-only |
| [`zap/`](zap/) | Web application scanner | Planned — Phase 2 | reporting-only |
| [`caldera/`](caldera/) | ATT&CK emulation | Planned — Phase 2 | reporting-only |
| [`pentagi/`](pentagi/) | Agentic pentest framework | Planned — Phase 3 | reporting-only |

To propose a new adapter, use the
[adapter proposal issue template](../.github/ISSUE_TEMPLATE/adapter_proposal.yml)
— see `CONTRIBUTING.md`'s "Adding an adapter" section for the review bar.

**Adapters this project does not and will not vendor:** ARTEX, CAIRN,
HexStrike, CyberStrikeAI, or any framework currently without a clear,
redistributable license and an unambiguous provenance. See `NOTICE.md`.
Adapters for these can only point at a user-supplied, independently
obtained install, and require the full new-adapter review process.
