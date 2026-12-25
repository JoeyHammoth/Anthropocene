# Agile Practice via GitHub Issues and Projects

How `00-personas.md`, `01-requirements.md`, and `02-user-stories.md`
turn into tracked, prioritized work — entirely inside GitHub, with no
separate project-management tool required.

## Label taxonomy

Defined declaratively in [`.github/labels.yml`](../../.github/labels.yml)
and kept in sync via a label-sync Action (see that file's header
comment). Four label families, applied together on every issue:

| Family | Values | Purpose |
|---|---|---|
| `type:` | `user-story`, `requirement`, `bug`, `adapter`, `docs`, `chore` | What kind of work this is |
| `moscow:` | `must`, `should`, `could`, `wont` | MoSCoW priority — mirrors `01-requirements.md`/`02-user-stories.md` exactly |
| `persona:` | `soc-analyst`, `sec-engineer`, `eng-lead`, `oss-maintainer`, `ciso` | Which `docs/planning/00-personas.md` persona this serves |
| `phase:` | `0` through `6` | Which `docs/roadmap/` phase this belongs to |

A user story issue therefore looks like: `type:user-story`,
`moscow:must`, `persona:sec-engineer`, `phase:1` — four labels, fully
mechanical to derive from the story's own header in
`02-user-stories.md`.

When a story names more than one phase (or says "N onward"), use its
earliest phase as the single `phase:*` label and Project field value.
Keep the full phase span in the issue body; the board's Phase field is a
single-select.

## Issue template

[`user_story.yml`](../../.github/ISSUE_TEMPLATE/user_story.yml) captures
a story in the same shape as `02-user-stories.md` (persona, capability,
benefit, MoSCoW, linked requirement IDs, acceptance criteria) so a story
written directly as a GitHub issue and one promoted from the docs file
are structurally identical.

## GitHub Projects (v2) board

One org-level Project, fields:

| Field | Type | Values |
|---|---|---|
| Status | single select | `Backlog`, `Ready`, `In Progress`, `In Review`, `Done` |
| Priority | single select | `Must`, `Should`, `Could`, `Won't` — mirrors `moscow:*` labels |
| Phase | single select | `0`–`6` — mirrors `phase:*` labels |
| Persona | single select | mirrors `persona:*` labels |
| Iteration | iteration | 2-week cadence, for teams that want sprint-style planning on top of phase-based roadmapping |

### Why both labels and Project fields

Labels are the portable, git-visible source of truth (searchable in
issue lists, usable in `gh issue list --label`); Project fields are the
board/reporting layer GitHub's UI builds on top. Keeping them in sync
mechanically (next section) means nobody has to choose one over the
other.

## Automation

[`.github/workflows/project-automation.yml`](../../.github/workflows/project-automation.yml)
handles issue and pull request open, label, and lifecycle events:

1. Adds issues and pull requests to the linked user Project through the
   Projects v2 GraphQL API.
2. Sets the Project's `Priority`, `Phase`, and `Persona` fields from the
   issue's `moscow:*`, `phase:*`, and `persona:*` labels; issue and pull
   request lifecycle events update `Status`.

The workflow uses the repository Actions secret `PROJECTS_TOKEN`, which
must have Projects write access. Do not put the token in workflow files,
issue content, or commits.
For safety, automated PR synchronization runs only for human-authored
branches in this repository. Pull requests from forks and Dependabot are
skipped because GitHub does not provide repository Actions secrets to
those workflows; add them to the project and update their custom fields
manually.

## Definition of Ready / Definition of Done

**Ready** (can move `Backlog` → `Ready`):
- Linked to at least one `FR-*`/`NFR-*` ID from `01-requirements.md`.
- Has a named persona and a phase.
- Acceptance criteria are written, not "TBD."

**Done** (can move `In Review` → `Done`):
- Acceptance criteria verified (ideally by an automated test —
  `adapter-sandbox-ci.yml`'s scenarios are the model for what
  "verified," not "self-reported," looks like for this project).
- Any doc this story touches (`docs/architecture/`, `docs/guides/`) is
  updated in the same PR — per `CONTRIBUTING.md`, docs are a release
  blocker here, not a follow-up.

## Lightweight ceremonies

This project does not require Scrum-style daily standups, but does use:

- **Phase-boundary review**: each roadmap phase's own "Acceptance
  criteria" section (`docs/roadmap/phase-N-*.md`) functions as that
  phase's definition of done at the project level — reviewed by two
  maintainers before the phase is declared shipped, per `GOVERNANCE.md`.
- **Rolling backlog refinement**: new issues opened against `phase:*`
  labels for phases not yet started stay in `Backlog` until their phase
  opens, keeping the active board focused on current-phase work only.
- **Public roadmap as the single source of planning truth**: there is
  deliberately no separate internal roadmap — `docs/roadmap/ROADMAP.md`
  and the Project board are meant to always tell the same story.
