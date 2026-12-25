# Governance

Anthropocene uses a lightweight, maintainer-led governance model while the
project is young, with an explicit path to a more formal structure as it
grows. This mirrors how most healthy OSS security projects (Caldera,
OSS-CRS, Sigma) have scaled their decision-making.

## Roles

- **Maintainers** — have merge rights, set roadmap direction, and are
  listed in `.github/CODEOWNERS`. Maintainers are added by consensus of
  existing maintainers after a sustained pattern of high-quality
  contributions and good judgment on security trade-offs.
- **Adapter owners** — maintainers (or trusted contributors granted
  scoped access) responsible for a specific adapter's correctness and
  safety. An adapter owner does not need commit rights to the core
  orchestrator.
- **Contributors** — anyone who opens issues, discussions, or PRs.

## Decision-making

- Day-to-day changes: lazy consensus — if no maintainer objects within
  5 business days of a PR being ready for review, it can merge with one
  approval.
- **Core orchestrator, authorization layer, or adapter interface
  changes**: require **two maintainer approvals**, and should start as
  a short design doc or Discussion before the PR, per `CONTRIBUTING.md`.
- **New adapter acceptance** (especially for any framework with a
  documented abuse history, e.g. anything in the CISA agentic-offensive-
  framework advisory category): requires **two maintainer approvals**
  plus a recorded security review, and defaults to shipping disabled /
  reporting-only.
- **Breaking changes to the finding schema, token format, or public
  SDK/CLI/MCP interfaces**: require an RFC-style doc, a comment period
  of at least 2 weeks, and a documented migration path.
- Disagreements that can't resolve by discussion go to a maintainer vote
  (simple majority of active maintainers).

## Why DCO, not a CLA

We require the [Developer Certificate of Origin](https://developercertificate.org/)
(`git commit -s`) rather than a Contributor License Agreement. A CLA
adds friction and typically assigns extra rights to a single
organization; DCO keeps the project's copyright distributed among its
contributors, which fits an AGPL project meant to stay independently
forkable if, for example, a maintainer org's priorities ever diverged
from the community's.

## Adding and removing maintainers

- New maintainers are nominated by an existing maintainer and confirmed
  by lazy consensus (no objection within 2 weeks) among current
  maintainers.
- A maintainer who is inactive for 6+ months, or who violates
  `CODE_OF_CONDUCT.md`, may be moved to emeritus status or removed by
  maintainer vote.
- Emeritus maintainers are listed in `MAINTAINERS.md` (to be created at
  v0.1.0) for historical credit, without current merge rights.

## Security response authority

Any maintainer can act unilaterally and immediately to:
- Disable a published adapter or yank a release if it's found to bypass
  authorization checks or enable unauthorized access.
- Take down or edit a public Security Advisory disclosure timeline if
  active exploitation is discovered.

Such actions are reported to the full maintainer group within 24 hours,
with a post-incident writeup.

## Project roadmap ownership

The roadmap (`docs/roadmap/ROADMAP.md`) is maintained by consensus and
revisited at least quarterly. Significant scope changes (e.g., adding a
new pillar beyond the five architecture layers) require the RFC process
above.

## Evolving this document

As the maintainer group grows past roughly 10 active maintainers, we
intend to move to a steering-committee model (similar to OpenSSF
projects) with elected seats. This file will be updated when that
happens, following the amendment process: proposed by any maintainer,
adopted by two-thirds majority of active maintainers.
