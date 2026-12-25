# Phase 3 — Agentic Adapters

**Goal:** ship the first adapter for an actual agentic, LLM-driven
pentesting framework — the capability this whole project is named for
— under full authorization, sandboxing, and reporting-only constraints.

## Why PentAGI first

Among the frameworks named in the November 2026 CISA/Canadian Cyber
Centre advisory (ARTEX, Cairn, PentAGI, HexStrike, CyberStrikeAI),
PentAGI is the most tractable first integration: it is openly
documented, was "designed to lower technical barriers for entry-level
operators" (per Google GTIG's reporting, which cuts both ways — also
means a clean, learnable interface), and has a smaller abuse footprint
in public reporting than ARTEX, whose original repository was withdrawn
by its author after confirmed large-scale abuse. ARTEX, CAIRN, HexStrike,
and CyberStrikeAI remain candidates for later adapters via the
`adapter_proposal.yml` process in `GOVERNANCE.md` — each requires its
own abuse-history review at proposal time, not a blanket decision made
once here.

## Deliverables

- [ ] Hardened sandbox profile specifically for LLM-driven adapters:
      content-delimiting for anything fetched from a target before it
      reaches the agent's context (prompt-injection containment, see
      `docs/architecture/02-adapter-layer.md`), per-action egress
      checks (not just per-job), full transcript logging.
- [ ] PentAGI adapter, reporting-only mode only in this phase.
- [ ] LLM token budget enforcement wired into the orchestrator's
      existing budget control (extended from Phase 1), with real
      cost-per-finding metrics published.
- [ ] A documented, reproducible red-team exercise *against the adapter
      itself*: attempt prompt injection via a deliberately malicious
      local target, confirm the sandbox contract holds. Findings from
      this exercise become the seed of the project's own security test
      suite.
- [ ] Public write-up of what this adapter's output looks like compared
      to the lower-risk adapters from Phases 1–2 — cost, time-to-finding,
      false-positive rate — so users can make an informed choice about
      when the extra risk/cost is worth it.

## Acceptance criteria for `v0.3.0`

The PentAGI adapter passes all three sandbox-CI scenarios, the
prompt-injection red-team exercise is documented with no unresolved
critical findings, and "live"/exploitation mode remains disabled by
default pending a Phase 4+ review once the remediation loop exists to
act on what it finds.

## Explicit non-goals

Anthropocene will not, in this phase or later, vendor ARTEX, CAIRN,
HexStrike, or CyberStrikeAI source code. Any future adapter for these
points at a user-supplied, independently-obtained install — see
`NOTICE.md`.
