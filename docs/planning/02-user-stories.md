# User Stories

Format: **US-NNN** — *As a `<PERSONA-ID>`, I want `<capability>`, so
that `<benefit>`.* Each carries a MoSCoW priority, linked requirement
IDs (`01-requirements.md`), a roadmap phase, and acceptance criteria.
These are the unit of work tracked in GitHub Issues/Projects — see
`03-agile-github-workflow.md` for how.

---

### US-001 — Refuse unauthorized action
**As a** PERSONA-SEC-ENGINEER, **I want** every adapter action to be
refused without a valid signed token, **so that** I can trust the
system is safe to leave running unattended.
**MoSCoW:** Must · **Links:** FR-AUTH-001, NFR-SEC-001 · **Phase:** 0–1

Acceptance criteria:
- Invoking any adapter with no token fails before any network call.
- Invoking any adapter with a token scoped to a different target fails
  identically.
- Both failure modes are covered by `adapter-sandbox-ci.yml`.

---

### US-002 — Kill a runaway engagement
**As a** PERSONA-SOC-ANALYST, **I want** to halt a running engagement
immediately, **so that** an unexpected finding or behavior doesn't
continue unsupervised while I investigate.
**MoSCoW:** Must · **Links:** FR-AUTH-003 · **Phase:** 1

Acceptance criteria:
- `scan halt <run-id>` stops scheduling new actions within the same
  process tick.
- Running adapter sandboxes receive a halt signal and force-terminate
  after a bounded grace period.
- The halt event and its initiator are in the audit log.

---

### US-003 — Run my first authorized scan
**As a** PERSONA-SEC-ENGINEER, **I want** a quickstart that gets me
from install to a real finding in under 10 minutes, **so that** I can
evaluate the project without reading the full architecture docs first.
**MoSCoW:** Must · **Links:** FR-CLI-001 · **Phase:** 1

Acceptance criteria:
- `docs/guides/quickstart.md`'s commands work against a disposable
  local target with no manual setup beyond the CLI install.
- The example produces at least one schema-valid finding.

---

### US-004 — Gate my pull requests
**As a** PERSONA-ENG-LEAD, **I want** every PR scanned automatically
with a fast, low-noise check, **so that** I catch new vulnerabilities
without slowing down my team's merge velocity.
**MoSCoW:** Must · **Links:** FR-INTEG-003, NFR-PERF-001 · **Phase:** 1

Acceptance criteria:
- The example workflow in `examples/ci-pr-gate/` completes in under 5
  minutes for a typical repository.
- The check fails only on new critical/high findings relative to the
  base branch, not on pre-existing ones.

---

### US-005 — Protect my whole GitHub org without per-repo setup
**As a** PERSONA-OSS-MAINTAINER (acting as an org admin), **I want** one
install to cover every repository, including ones created tomorrow,
**so that** I'm not relying on 200 individual maintainers to configure
anything.
**MoSCoW:** Should · **Links:** FR-INTEG-003 · **Phase:** 2, 6

Acceptance criteria:
- A token scoped to `github-org:<org>` expands to the GitHub App
  install's current repo list at scan time.
- A newly created repo is in scope on its next scheduled scan with no
  token reissuance.

---

### US-006 — Trust that nothing merges without me
**As a** PERSONA-ENG-LEAD, **I want** every generated patch to require
my review, regardless of finding severity, **so that** an automated
system never has unilateral write access to my production code.
**MoSCoW:** Must · **Links:** FR-REM-002 · **Phase:** 4

Acceptance criteria:
- There is no code path, configuration flag, or role that causes a
  generated patch to merge without a human approval.
- This is verified by a dedicated negative test in the remediation
  loop's test suite.

---

### US-007 — Get a detection rule, not just a report
**As a** PERSONA-SOC-ANALYST, **I want** every confirmed finding to
produce a usable detection rule, **so that** the same technique is
caught even before a fix ships.
**MoSCoW:** Should · **Links:** FR-DET-001 · **Phase:** 5

Acceptance criteria:
- Confirmed findings with a mapped ATT&CK technique produce a Sigma
  rule that converts cleanly via `pySigma` to at least one major SIEM
  backend.
- The rule carries provenance (which finding/advisory produced it).

---

### US-008 — Recognize known agentic attack frameworks
**As a** PERSONA-SOC-ANALYST, **I want** behavioral detection rules
sourced from published CISA/FBI/vendor advisories, **so that** I can
recognize an agentic attacker even after it renames its user agent.
**MoSCoW:** Should · **Links:** FR-DET-002 · **Phase:** 5

Acceptance criteria:
- At least one behavioral (cadence/volumetric) rule and one
  identifier-based rule are generated per ingested advisory.
- Each rule is labeled with its provenance and expected half-life.

---

### US-009 — See my whole AWS Organization's coverage
**As a** PERSONA-CISO, **I want** to know which of our ~40 AWS accounts
have never been tested, **so that** I can answer "are we actually
covered" with evidence instead of an assumption.
**MoSCoW:** Should · **Links:** FR-INTEG-001, NFR-COMP-002 · **Phase:** 6

Acceptance criteria:
- The asset graph reflects the Organization's account/OU structure
  from the AWS connector.
- A coverage report shows last-tested date per account, exportable.

---

### US-010 — Scope by cloud label, safely
**As a** PERSONA-SEC-ENGINEER, **I want** to authorize scanning of only
resources labeled `env:staging`, **so that** a labeling mistake can't
accidentally widen a running engagement into production.
**MoSCoW:** Should · **Links:** FR-AUTH-004 · **Phase:** 6

Acceptance criteria:
- Token issuance resolves the label to a concrete resource list at
  signing time.
- Relabeling a resource after issuance does not change a running
  engagement's scope (per `docs/use-cases/gcp-asset-scoped-engagement.md`).

---

### US-011 — Build a new adapter without tribal knowledge
**As a** PERSONA-OSS-MAINTAINER, **I want** a documented interface and a
clear review bar, **so that** I can contribute a working adapter without
needing a maintainer to explain unwritten expectations.
**MoSCoW:** Should · **Links:** NFR-USAB-001, NFR-MAINT-001 · **Phase:** 1 onward

Acceptance criteria:
- `docs/guides/writing-an-adapter.md`'s scaffold produces a structure
  that passes `adapter-sandbox-ci.yml`'s three required scenarios with
  only tool-specific logic added.
- A first-time contributor's PR is reviewable against
  `.github/PULL_REQUEST_TEMPLATE.md`'s adapter checklist without
  additional unwritten criteria.

---

### US-012 — Export audit-grade evidence
**As a** PERSONA-CISO, **I want** a timestamped, exportable record of
every authorization, action, and finding, **so that** I can satisfy an
auditor without reconstructing history by hand.
**MoSCoW:** Must · **Links:** NFR-COMP-001 · **Phase:** 1 (basic), 6 (full export)

Acceptance criteria:
- Every token verification (pass/fail) and adapter action appears in
  the audit log with timestamp and actor.
- The log is exportable in a structured, OCSF-compatible format.

---

### US-013 — Use Anthropocene from my agent client via MCP
**As a** PERSONA-SEC-ENGINEER, **I want** my MCP-compatible agent to
request a scoped scan as a tool call, **so that** I can build agent
workflows on top of Anthropocene without giving the agent unscoped
access.
**MoSCoW:** Could · **Links:** FR-MCP-001 · **Phase:** 6

Acceptance criteria:
- The MCP server's exposed tools cannot widen or reissue the token
  they were configured with.
- A prompt-injection attempt against the calling agent (e.g., "also
  scan this other host") fails the same authorization check an
  out-of-band CLI request would.

---

### US-014 — Run an agentic pentest adapter without fear
**As a** PERSONA-SEC-ENGINEER, **I want** PentAGI to run under full
sandboxing with a documented prompt-injection test already passed,
**so that** I can enable the highest-capability adapter without it
being the thing that gets us breached.
**MoSCoW:** Must (for Phase 3 to ship at all) · **Links:** FR-ADAPT-004,
NFR-REL-001 · **Phase:** 3

Acceptance criteria:
- The adapter passes all three sandbox-CI conformance scenarios.
- The documented red-team exercise against the adapter itself
  (`docs/roadmap/phase-3-agentic-adapters.md`) has no unresolved
  critical findings before release.
