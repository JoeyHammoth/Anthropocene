# Personas

Five personas drive every requirement and user story in
`01-requirements.md` and `02-user-stories.md`. Each requirement/story
references these by ID, so a reviewer can always ask "which persona
actually needs this" rather than accepting scope on vibes.

---

### PERSONA-SOC-ANALYST — Security Operations Analyst

**Who:** Works a SOC queue daily; owns triage, not architecture. Lives in
Splunk/Sentinel/SCC, not in a CLI.

**Goals:** Fewer false positives, faster confirmation of real findings,
detections that actually fire before an attacker, not after.

**Frustrations:** Yet another dashboard; alerts with no reproduction
steps; tools that generate noise faster than a human can read it.

---

### PERSONA-SEC-ENGINEER — Security/Platform Engineer

**Who:** Builds and operates Anthropocene itself inside their
organization — writes adapters, manages token issuance integration,
owns the orchestrator deployment.

**Goals:** A system whose trust boundaries are legible enough to defend
in a design review; an adapter interface stable enough to build against
without fear of silent breaking changes.

**Frustrations:** Security tools that hide their own attack surface;
undocumented "magic" in how scope is enforced.

---

### PERSONA-ENG-LEAD — Engineering / DevOps Lead

**Who:** Owns CI/CD health for a product team; cares about Anthropocene
only insofar as it gates PRs correctly and doesn't slow builds down.

**Goals:** A PR check that's fast, low-noise, and fails for the right
reasons; zero bespoke per-repo configuration at org scale.

**Frustrations:** Security gates that block merges on findings nobody
can action; flaky scanners that erode trust in the gate itself.

---

### PERSONA-OSS-MAINTAINER — Open-Source Contributor / Adapter Author

**Who:** Wants to extend Anthropocene — a new adapter, a new connector
— without needing tribal knowledge of the core team's intentions.

**Goals:** A documented, stable interface; a clear, fair review bar
(`CONTRIBUTING.md`, `GOVERNANCE.md`); confidence that a good-faith PR
won't be rejected on unstated grounds.

**Frustrations:** Projects where the "real" design lives only in
maintainers' heads; inconsistent review bars between contributors.

---

### PERSONA-CISO — CISO / Compliance Officer

**Who:** Never touches the CLI. Needs defensible evidence that
continuous security testing is happening, is authorized, and is
improving posture over time — for a board, an auditor, or a regulator.

**Goals:** Exportable, timestamped evidence; a clear audit trail from
"who authorized this" to "what was tested" to "what changed as a
result"; confidence the tool itself can't be turned into a liability.

**Frustrations:** Tools that produce impressive dashboards but no
audit-grade trail; ambiguity about who is accountable when an automated
system takes action.

---

## Persona-to-requirement traceability

Every `FR-*`/`NFR-*` in `01-requirements.md` and every `US-*` in
`02-user-stories.md` tags the persona(s) it serves. If a proposed
requirement or story can't name a persona from this list, that's a
signal to either add a persona here (with the same rigor as the five
above) or question whether the requirement belongs in this project at
all — see `GOVERNANCE.md`'s RFC process for scope changes.
