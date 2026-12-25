# Phase 6 — Enterprise Scale

**Goal:** `v1.0.0` — stable interfaces, multi-tenant, and genuinely
usable by a security team larger than "one person running the CLI."

## Deliverables

- [ ] Cloud and ecosystem connectors (`docs/integrations/`): AWS
      (Security Hub/Organizations/Cloud Control), Azure (Resource
      Graph/Microsoft Graph Security API/Sentinel), GCP (Cloud Asset
      Inventory/Security Command Center), SIEM/ticketing/ChatOps
      (Splunk, Elastic, Jira, Slack, PagerDuty), identity/SSO (Entra
      ID, Okta, generic OIDC), and Kubernetes/container inventory.
- [ ] Multi-tenant orchestrator: isolated asset/exploration graphs per
      organization, RBAC roles (`engagement:viewer`, `:operator`,
      `:approver`, `:admin`), SSO (OIDC/SAML).
- [ ] MCP server (`@anthropocene/mcp-server`) stabilized: exposes
      "request a scoped scan," "query findings," "open a remediation
      task" as MCP tools, so Claude, Codex, or any MCP-compatible agent
      can be a *consumer* of Anthropocene — itself gated by the same
      authorization-token model, never a bypass of it.
- [ ] SDKs stabilized and published: `@anthropocene/sdk` (Node/TS),
      `anthropocene` (Python), with a documented stability/semver
      guarantee from this release onward.
- [ ] Web console: engagement scoping, live findings, remediation PR
      status, detection coverage dashboards.
- [ ] Compliance exports: `docs/compliance/` mappings turned into
      generated evidence packages (NIST CSF function coverage, ATT&CK
      technique coverage, SOC 2-style control evidence) usable in an
      actual audit.
- [ ] PostgreSQL-backed graph storage for production/team deployments
      (SQLite remains supported for local/single-user use).
- [ ] Helm chart / Terraform module for self-hosted deployment.

## Acceptance criteria for `v1.0.0`

A security team of several people, with different roles, can run
concurrent engagements across a shared asset inventory, with SSO-backed
access control, and export a compliance evidence package — without any
core interface (token format, finding schema, adapter interface, CLI/SDK
surface) having changed since the last `0.x` minor release.
